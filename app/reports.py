from datetime import date
from decimal import Decimal
import re

from flask import Blueprint, render_template, request

from database import DatabaseError, procedure_rows, rows

reports = Blueprint("reports", __name__)

LOOKUPS = {
    "provinces": "SELECT DISTINCT JSON_QUOTE(DC_TinhThanhPho) FROM CUA_HANG ORDER BY 1",
    "products": """
        SELECT JSON_OBJECT('id', MaSanPham, 'sku', MaSKU, 'name', TenHienThi)
        FROM SAN_PHAM ORDER BY TenHienThi, MaSanPham
    """,
    "coupons": "SELECT JSON_QUOTE(MaPhieu) FROM PHIEU_GIAM_GIA ORDER BY MaPhieu",
    "customers": """
        SELECT JSON_OBJECT('id', kh.MaTaiKhoan, 'tier', h.TenHang)
        FROM KHACH_HANG kh JOIN HANG_THANH_VIEN h ON h.MaHang = kh.MaHang
        ORDER BY kh.MaTaiKhoan
    """,
}


@reports.app_template_filter("vi_number")
def format_number(value):
    decimal = Decimal(value)
    places = 0 if decimal == decimal.to_integral_value() else 2
    return f"{decimal:,.{places}f}".translate(str.maketrans(",.", ".,"))


def load_options():
    return {key: rows(query) for key, query in LOOKUPS.items()}


def default_filters():
    today = date.today().isoformat()
    limits = rows("""
        SELECT JSON_OBJECT('from', MIN(DATE(ThoiDiemDat)), 'to', MAX(DATE(ThoiDiemDat)))
        FROM DON_HANG WHERE TrangThaiXuLy = 'Hoàn tất'
    """)[0]
    return {
        "tu_ngay": limits["from"] or today,
        "den_ngay": limits["to"] or today,
        "tinh": "",
        "nguong": "0",
    }


def parse_amount(value, label):
    if not re.fullmatch(r"[0-9]{1,15}", value):
        raise ValueError(f"{label} phải là số nguyên không âm, tối đa 15 chữ số.")
    return int(value)


def parse_id(value, label):
    if not re.fullmatch(r"[0-9]{1,10}", value) or not 1 <= int(value) <= 2_147_483_647:
        raise ValueError(f"Hãy chọn {label}.")
    return int(value)


def parse_date(value):
    if not re.fullmatch(r"[0-9]{4}-[0-9]{2}-[0-9]{2}", value):
        raise ValueError("Hãy nhập đủ từ ngày và đến ngày.")
    try:
        day = date.fromisoformat(value)
    except ValueError as exc:
        raise ValueError("Ngày nhập không hợp lệ.") from exc
    if day.year < 1000:
        raise ValueError("Ngày phải thuộc khoảng năm 1000 đến 9999.")
    return day


def revenue(filters, provinces):
    start = parse_date(filters.get("tu_ngay", ""))
    end = parse_date(filters.get("den_ngay", ""))
    if start > end:
        raise ValueError("Từ ngày không được sau đến ngày.")
    province = filters.get("tinh", "")
    if province and province not in provinces:
        raise ValueError("Hãy chọn tỉnh/thành trong danh sách.")
    floor = parse_amount(filters.get("nguong", "") or "0", "Doanh thu tối thiểu")
    return procedure_rows(
        "sp_ThongKeDoanhThuCuaHang", start.isoformat(), end.isoformat(), province or None, floor
    )


@reports.get("/thong-ke")
def statistics():
    options = {key: [] for key in LOOKUPS}
    filters = {}
    stock = discount = result = None
    errors = {}
    status = 200
    values = request.args
    action = values.get("tac_vu", "doanh-thu")
    if action not in ("doanh-thu", "ton-kho", "giam-gia"):
        action = "doanh-thu"
    try:
        options = load_options()
        filters = default_filters()
        if "tac_vu" in values and (action == "doanh-thu" or "tu_ngay" in values):
            filters = {key: values.get(key, "") for key in filters}
    except DatabaseError as exc:
        errors["page"] = str(exc)
        status = 503
    else:
        try:
            result = revenue(filters, options["provinces"])
        except (ValueError, DatabaseError) as exc:
            errors["doanh-thu"] = str(exc)
            status = 422 if isinstance(exc, ValueError) or exc.business else 503

        try:
            if action == "ton-kho":
                product_id = parse_id(values.get("san_pham", ""), "sản phẩm")
                stock = rows("SELECT JSON_OBJECT('value', fn_TonKhoKhaDung(%s))", product_id)[0]["value"]
            elif action == "giam-gia":
                coupon = values.get("phieu", "").strip()
                if not coupon or len(coupon) > 20:
                    raise ValueError("Hãy chọn phiếu giảm giá.")
                customer_id = parse_id(values.get("khach", ""), "khách hàng")
                amount = parse_amount(values.get("tien_hang", ""), "Tiền hàng")
                discount = rows(
                    "SELECT JSON_OBJECT('value', fn_TinhTienGiamPhieu(%s, %s, %s))",
                    coupon, customer_id, amount,
                )[0]["value"]
        except (ValueError, DatabaseError) as exc:
            errors[action] = str(exc)
            status = 422 if isinstance(exc, ValueError) or exc.business else 503

    totals = {
        "orders": sum(int(row["SoDon"]) for row in result or []),
        "revenue": sum(int(row["DoanhThu"]) for row in result or []),
    }
    return render_template(
        "statistics.html", **options, filters=filters, results=result, errors=errors,
        values=values, stock=stock, discount=discount, totals=totals, standalone=False,
    ), status
