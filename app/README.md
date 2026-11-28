# Ứng dụng quản lý sản phẩm

Ứng dụng Flask render HTML để tìm kiếm, lọc, thêm, sửa và xóa sản phẩm trong MySQL. Màn hình 3.1 cung cấp biểu mẫu quản lý sản phẩm. Màn hình 3.2 lấy danh sách từ `sp_TimSanPhamConHang` ở mục 2.3a và mở lại biểu mẫu 3.1 cho các thao tác thêm, sửa, xóa.

## Chạy ứng dụng trên Windows

Cần Python 3.10 trở lên, MySQL 8.0 trở lên, chương trình dòng lệnh `mysql.exe` và cơ sở dữ liệu `cellphones_btl2` đã cài các thủ tục từ `2.1.sql` của Quang và `2.3.sql` của Thắng. Có thể dùng môi trường Python đã cài Flask 3.1.

Chạy các lệnh dưới đây trong thư mục có `app.py`.

```powershell
python -m pip install -r requirements.txt
$env:MYSQL_BIN = 'C:\duong-dan-den-mysql\bin\mysql.exe'
$env:DB_HOST = '127.0.0.1'
$env:DB_PORT = '3306'
$env:DB_USER = 'root'
$env:DB_NAME = 'cellphones_btl2'
$env:DB_PASSWORD = Read-Host -Prompt 'Mật khẩu MySQL' -MaskInput
python app.py
```

Nếu `mysql` đã nằm trong `PATH` thì bỏ dòng `MYSQL_BIN`. Mở [màn hình 3.1](http://127.0.0.1:5000/) hoặc [màn hình 3.2](http://127.0.0.1:5000/danh-sach). Đặt `APP_PORT` nếu cần đổi cổng Flask. Tài khoản MySQL cần đọc `SAN_PHAM`, `DANH_MUC` và `CUA_HANG`, đồng thời có quyền gọi các thủ tục mà ứng dụng sử dụng.

## Kiểm thử với dữ liệu mẫu

Xem [KIEM_THU.md](../KIEM_THU.md) để mở bản MySQL portable và thực hiện các ca thử trên ba màn hình. Menu **Thống kê** yêu cầu hai hàm trong `2.4.sql` của Long.

## Xuất lại HTML ngoại tuyến của mục 3.3

Từ thư mục `app`, sau khi cấu hình kết nối đến dữ liệu mẫu, chạy:

```powershell
python tools/export_demo_33.py ../BTL2_Muc_3.3_Chrome.html --as-of 2026-11-27
```
