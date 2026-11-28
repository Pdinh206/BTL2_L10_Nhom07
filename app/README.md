# Ứng dụng quản lý sản phẩm

Ứng dụng Flask gồm 3 màn hình kết nối tới CSDL `cellphones_btl2`:

- **Thêm/sửa/xóa sản phẩm** (`/`): gọi `sp_ThemSanPham`, `sp_SuaSanPham`, `sp_XoaSanPham` (mục 2.1).
- **Danh sách** (`/danh-sach`): gọi `sp_TimSanPhamConHang` (mục 2.3), lọc và sắp xếp.
- **Thống kê** (`/thong-ke`): gọi `sp_ThongKeDoanhThuCuaHang` (mục 2.3), `fn_TonKhoKhaDung` và `fn_TinhTienGiamPhieu` (mục 2.4).

## Chạy trên Windows

Cần Python 3.10 trở lên, MySQL 8.0 trở lên (có `mysql.exe`) và CSDL đã nạp từ `BTL2_L10_Nhom07.sql`.

Cách nhanh: bấm đúp `chay_app.bat` và nhập mật khẩu MySQL. Hoặc chạy trong thư mục này:

```powershell
python -m pip install -r requirements.txt
$env:MYSQL_BIN = 'C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe'
$env:DB_USER = 'root'
$env:DB_PASSWORD = Read-Host -Prompt 'Mật khẩu MySQL' -MaskInput
python app.py
```

Mở http://127.0.0.1:5000/danh-sach. Có thể đổi `DB_HOST`, `DB_PORT`, `DB_NAME`, `APP_PORT` bằng biến môi trường; nếu `mysql` đã có trong `PATH` thì bỏ dòng `MYSQL_BIN`.
