import os
import re
import secrets

from flask import Flask, abort, flash, redirect, render_template, request, session, url_for

from catalog import catalog, catalog_parameters
from database import DatabaseError, call, rows
from reports import reports

app = Flask(__name__)
app.config.update(
    SECRET_KEY=os.getenv("APP_SECRET_KEY") or secrets.token_hex(32),
    MAX_CONTENT_LENGTH=256 * 1024,
    SESSION_COOKIE_SAMESITE="Lax",
    SESSION_COOKIE_NAME="cellphones_btl2",
)
app.register_blueprint(catalog)
app.register_blueprint(reports)

TEXT_FIELDS = (
    ("MaSKU", "Mã SKU", 30),
    ("TenHienThi", "Tên sản phẩm", 150),
    ("ThuongHieu", "Thương hiệu", 50),
    ("DongMay", "Dòng máy", 100),
    ("Mau", "Màu", 50),
    ("DungLuong", "Dung lượng", 30),
    ("CauHinh", "Cấu hình", 50),
)
CONDITIONS = ("Mới", "Cũ")
STATUSES = ("Đang kinh doanh", "Ngừng kinh doanh")


def product_form(product_id=None):
    if product_id is None:
        return {"TinhTrang": "Mới", "ThoiGianBaoHanh": 12}
    product = rows(
        """
        SELECT JSON_OBJECT(
            'MaSKU', MaSKU, 'TenHienThi', TenHienThi, 'ThuongHieu', ThuongHieu,
            'DongMay', DongMay, 'Mau', Mau, 'DungLuong', DungLuong, 'CauHinh', CauHinh,
            'TinhTrang', TinhTrang, 'GiaNiemYet', GiaNiemYet, 'GiaBan', GiaBan,
            'ThoiGianBaoHanh', ThoiGianBaoHanh, 'MoTa', MoTa,
            'TrangThaiKinhDoanh', TrangThaiKinhDoanh, 'MaDanhMuc', MaDanhMuc
        )
        FROM SAN_PHAM WHERE MaSanPham = %s
        """,
        product_id,
    )
    if not product:
        abort(404, description="Sản phẩm đã bị xóa hoặc không tồn tại.")
    return product[0]


def validate(form, categories, editing):
    values = {}
    errors = {}

    for key, label, limit in TEXT_FIELDS:
        value = form.get(key, "").strip()
        values[key] = value
        if not value:
            errors[key] = f"{label} không được để trống."
        elif len(value) > limit:
            errors[key] = f"{label} tối đa {limit} ký tự."

    if "MaSKU" not in errors and not re.fullmatch(r"[A-Z0-9-]+", values["MaSKU"]):
        errors["MaSKU"] = "Mã SKU chỉ gồm chữ in hoa, chữ số và dấu gạch ngang."

    for key, label, lower, upper in (
        ("GiaNiemYet", "Giá niêm yết", 1, 999_999_999_999_999),
        ("GiaBan", "Giá bán", 1, 999_999_999_999_999),
        ("ThoiGianBaoHanh", "Bảo hành", 0, 2_147_483_647),
        ("MaDanhMuc", "Danh mục", 1, 2_147_483_647),
    ):
        value = form.get(key, "").strip()
        if re.fullmatch(r"[0-9]{1,15}", value) and lower <= int(value) <= upper:
            values[key] = int(value)
        else:
            errors[key] = (
                "Hãy chọn danh mục."
                if key == "MaDanhMuc"
                else f"{label} phải là số nguyên từ {lower:,} đến {upper:,}.".replace(",", ".")
            )

    category_ids = {category["MaDanhMuc"] for category in categories if category["TrangThai"] == "Hiển thị"}
    if "MaDanhMuc" in values and values["MaDanhMuc"] not in category_ids:
        errors["MaDanhMuc"] = "Hãy chọn danh mục đang hiển thị."
    if not {"GiaBan", "GiaNiemYet"} & errors.keys() and values["GiaBan"] > values["GiaNiemYet"]:
        errors["GiaBan"] = "Giá bán không được lớn hơn giá niêm yết."

    for key, choices, message in (
        ("TinhTrang", CONDITIONS, "Hãy chọn tình trạng Mới hoặc Cũ."),
        ("TrangThaiKinhDoanh", STATUSES, "Hãy chọn trạng thái kinh doanh hợp lệ."),
    ):
        if key == "TrangThaiKinhDoanh" and not editing:
            continue
        value = form.get(key)
        if value not in choices:
            errors[key] = message
        values[key] = value

    values["MoTa"] = form.get("MoTa", "").strip() or None
    if values["MoTa"] and len(values["MoTa"].encode("utf8")) > 65_535:
        errors["MoTa"] = "Mô tả vượt quá dung lượng lưu trữ của MySQL."

    if errors:
        return (), errors

    arguments = [values[key] for key, _, _ in TEXT_FIELDS]
    arguments.extend(
        values[key] for key in ("TinhTrang", "GiaNiemYet", "GiaBan", "ThoiGianBaoHanh", "MoTa")
    )
    if editing:
        arguments.append(values["TrangThaiKinhDoanh"])
    arguments.append(values["MaDanhMuc"])
    return arguments, {}


@app.get("/san-pham/chon")
def choose_product():
    product_id = request.args.get("ma", type=int)
    if not product_id or not 1 <= product_id <= 2_147_483_647:
        return redirect(url_for("products"))
    return redirect(url_for("products", product_id=product_id))


@app.route("/", defaults={"product_id": None}, methods=["GET", "POST"])
@app.route("/san-pham/<int:product_id>", methods=["GET", "POST"])
def products(product_id):
    if product_id is not None and not 1 <= product_id <= 2_147_483_647:
        abort(404, description="Mã sản phẩm không hợp lệ.")

    from_list = request.args.get("danh_sach") == "1"
    filters = catalog_parameters(request.args) if from_list else {}
    editor_parameters = {"danh_sach": 1, **filters} if from_list else {}
    list_url = url_for("catalog.listing", **filters)

    operation = request.form.get("action") if request.method == "POST" else None
    if request.method == "POST":
        token = request.form.get("csrf", "")
        if not secrets.compare_digest(session.get("csrf", ""), token) or not token:
            abort(400, description="Phiên thao tác đã hết hạn. Hãy tải lại trang.")
        if operation not in ("save", "delete") or operation == "delete" and product_id is None:
            abort(400, description="Thao tác không hợp lệ.")

    try:
        existing = product_form(product_id)
        choices = rows("""
            SELECT JSON_OBJECT('MaSanPham', MaSanPham, 'MaSKU', MaSKU, 'TenHienThi', TenHienThi)
            FROM SAN_PHAM ORDER BY TenHienThi, MaSanPham
        """)
        categories = rows("""
            SELECT JSON_OBJECT('MaDanhMuc', MaDanhMuc, 'Ten', Ten, 'TrangThai', TrangThai)
            FROM DANH_MUC ORDER BY Ten, MaDanhMuc
        """)
    except DatabaseError as exc:
        return render_template("error.html", message=str(exc)), 503

    values = existing
    errors = {}
    database_error = None
    status = 200
    if operation:
        try:
            if operation == "delete":
                _, message = call("sp_XoaSanPham", product_id)
                flash(message)
                return redirect(list_url if from_list else url_for("products"), code=303)

            values = request.form
            args, errors = validate(values, categories, editing=product_id is not None)
            if errors:
                status = 422
            else:
                if product_id is None:
                    saved_id, message = call("sp_ThemSanPham", *args)
                else:
                    saved_id, message = call("sp_SuaSanPham", product_id, *args)
                flash(message)
                return redirect(list_url if from_list else url_for("products", product_id=saved_id), code=303)
        except DatabaseError as exc:
            database_error = str(exc)
            status = 409 if exc.business else 503

    if "csrf" not in session:
        session["csrf"] = secrets.token_hex(32)
    return render_template(
        "products.html", product_id=product_id, existing=existing, values=values,
        choices=choices, categories=categories, text_fields=TEXT_FIELDS, conditions=CONDITIONS,
        statuses=STATUSES, errors=errors, database_error=database_error,
        confirming=product_id is not None and request.args.get("xoa") == "1",
        editor_parameters=editor_parameters, list_url=list_url, from_list=from_list,
    ), status


@app.errorhandler(400)
@app.errorhandler(404)
def show_error(error):
    return render_template("error.html", message=error.description), error.code


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=int(os.getenv("APP_PORT", "5000")))
