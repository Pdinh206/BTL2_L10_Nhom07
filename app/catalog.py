from flask import Blueprint, render_template, request, url_for

from database import DatabaseError, procedure_rows, rows

catalog = Blueprint("catalog", __name__)
FILTER_NAMES = ("tu_khoa", "thuong_hieu", "cua_hang", "gia_tu", "gia_den")
SORTABLE = {
    "ten": ("TenHienThi", "Sản phẩm", str.casefold),
    "gia": ("GiaBan", "Giá bán", int),
    "ton": ("TonKhaDung", "Tồn khả dụng", int),
}


def catalog_parameters(args):
    return {
        key: args[key]
        for key in (*FILTER_NAMES, "sap_xep", "thu_tu")
        if args.get(key)
    }


def validate_filters(filters, brands, stores):
    errors = {}
    keyword = filters.get("tu_khoa", "").strip()
    brand = filters.get("thuong_hieu", "").strip()
    store = filters.get("cua_hang", "")
    if len(keyword) > 150:
        errors["tu_khoa"] = "Từ khóa tối đa 150 ký tự."
    if brand and brand not in brands:
        errors["thuong_hieu"] = "Hãy chọn thương hiệu trong danh sách."
    store_ids = {str(option["MaCuaHang"]): option["MaCuaHang"] for option in stores}
    if store and store not in store_ids:
        errors["cua_hang"] = "Hãy chọn một cửa hàng trong danh sách."

    prices = []
    for key in ("gia_tu", "gia_den"):
        value = filters.get(key, "").strip()
        if value and (not value.isascii() or not value.isdecimal() or len(value) > 15):
            errors[key] = "Nhập giá nguyên không âm, tối đa 15 chữ số."
            prices.append(None)
        else:
            prices.append(int(value) if value else None)
    low, high = prices
    if low is not None and high is not None and low > high:
        errors["gia_den"] = "Giá đến phải lớn hơn hoặc bằng giá từ."

    return (keyword or None, brand or None, store_ids.get(store), low, high), errors


@catalog.get("/danh-sach")
def listing():
    filters = catalog_parameters(request.args)
    order = filters.get("thu_tu", "tang")
    sort = filters.get("sap_xep", "gia")
    if sort not in SORTABLE or order not in ("tang", "giam"):
        sort, order = "gia", "tang"
    filters.update(sap_xep=sort, thu_tu=order)
    products = []
    errors = {}
    database_error = None
    status = 200
    brands = []
    stores = []

    try:
        brands = rows("SELECT JSON_QUOTE(ThuongHieu) FROM SAN_PHAM GROUP BY ThuongHieu ORDER BY ThuongHieu")
        stores = rows("""
            SELECT JSON_OBJECT('MaCuaHang', MaCuaHang, 'Ten', Ten, 'Tinh', DC_TinhThanhPho)
            FROM CUA_HANG ORDER BY Ten, MaCuaHang
        """)
        args, errors = validate_filters(filters, brands, stores)
        if errors:
            status = 422
        else:
            products = procedure_rows("sp_TimSanPhamConHang", *args)
            field, _, convert = SORTABLE[sort]
            products.sort(key=lambda row: int(row["MaSanPham"]))
            products.sort(key=lambda row: convert(row[field]), reverse=order == "giam")
    except DatabaseError as exc:
        database_error = str(exc)
        status = 422 if exc.business else 503

    def sort_url(key):
        direction = "giam" if sort == key and order == "tang" else "tang"
        return url_for("catalog.listing", **{**filters, "sap_xep": key, "thu_tu": direction})

    return render_template(
        "catalog.html", products=products, filters=filters, brands=brands, stores=stores,
        errors=errors, database_error=database_error, sort=sort, order=order,
        sort_fields=SORTABLE, sort_url=sort_url,
    ), status
