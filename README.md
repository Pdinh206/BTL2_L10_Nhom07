# BTL2 Hệ cơ sở dữ liệu (CO2013) – Lớp L10 – Nhóm 07

Đề tài: **Hệ thống quản lý bán lẻ trực tuyến CellphoneS**. CSDL `cellphones_btl2` trên MySQL 8.0 gồm 22 bảng, 27 trigger, 6 thủ tục, 2 hàm, kèm ứng dụng web Flask 3 màn hình.

| Thành viên | Phần phụ trách |
|---|---|
| Đinh Hữu Phúc | 1.1 Tạo bảng, 1.2 Dữ liệu mẫu, 2.2.1 Trigger bảo hành |
| Nguyễn Hoài Phú | 2.2.2 Trigger dẫn xuất, trigger ràng buộc đơn hàng – tồn kho – thanh toán |
| Hồ Lê Ngọc Quang | 2.1 Thủ tục thêm/sửa/xóa, trigger ràng buộc giao vận – danh mục – giỏ hàng |
| Nguyễn Đỗ Bảo Long | 2.4 Hàm, trigger ràng buộc phiếu giảm giá – đánh giá |
| Nguyễn Quốc Thắng | 2.3 Thủ tục truy vấn, 3 Ứng dụng |

## Cấu trúc

| Đường dẫn | Nội dung |
|---|---|
| [`BTL2_L10_Nhom07.sql`](BTL2_L10_Nhom07.sql) | Tệp tổng hợp: chạy một lần là có đủ CSDL |
| [`sql/01_tao_bang.sql`](sql/01_tao_bang.sql) | 1.1 Tạo 22 bảng (khóa chính, khóa ngoại, CHECK, UNIQUE) |
| [`sql/02_ham_2.4.sql`](sql/02_ham_2.4.sql) | 2.4 Hàm `fn_TonKhoKhaDung`, `fn_TinhTienGiamPhieu` |
| [`sql/03a_trigger_1.1_don_hang.sql`](sql/03a_trigger_1.1_don_hang.sql) | 1.1 Trigger RB1, RB2, RB4, RB6, RB14 |
| [`sql/03b_trigger_1.1_giao_van_gio_hang.sql`](sql/03b_trigger_1.1_giao_van_gio_hang.sql) | 1.1 Trigger RB5, RB9, RB10, chuyên biệt hóa rời nhau |
| [`sql/03c_trigger_1.1_phieu_danh_gia.sql`](sql/03c_trigger_1.1_phieu_danh_gia.sql) | 1.1 Trigger RB7, RB8 |
| [`sql/04_trigger_2.2.1_bao_hanh.sql`](sql/04_trigger_2.2.1_bao_hanh.sql) | 2.2.1 Trigger kiểm tra ràng buộc bảo hành (RB12) |
| [`sql/05_trigger_2.2.2_dan_xuat.sql`](sql/05_trigger_2.2.2_dan_xuat.sql) | 2.2.2 Trigger tính tổng phải trả, chi tiêu, hạng (RB3, RB11) |
| [`sql/06_thu_tuc_2.1.sql`](sql/06_thu_tuc_2.1.sql) | 2.1 Thủ tục thêm, sửa, xóa sản phẩm |
| [`sql/06b_thu_tuc_2.3.sql`](sql/06b_thu_tuc_2.3.sql) | 2.3 Thủ tục truy vấn |
| [`sql/07_du_lieu_mau.sql`](sql/07_du_lieu_mau.sql) | 1.2 Dữ liệu mẫu |
| [`sql/test/`](sql/test) | Câu lệnh kiểm thử (mỗi tệp chạy trong transaction và `ROLLBACK` ở cuối) |
| [`app/`](app) | Ứng dụng Flask: Danh sách, Thêm/sửa/xóa sản phẩm, Thống kê |

## Chạy trên Windows

1. **Nạp CSDL**: bấm đúp `chay_csdl.bat` và nhập mật khẩu MySQL root, hoặc chạy:
   ```
   mysql -u root -p --default-character-set=utf8mb4 < BTL2_L10_Nhom07.sql
   ```
   `chay_csdl.bat test` nạp CSDL rồi chạy tất cả tệp kiểm thử, kết quả lưu ở `ket_qua_test/`.
2. **Chạy ứng dụng** (cần Python 3.10+): `pip install -r app/requirements.txt`, rồi bấm đúp `app/chay_app.bat` và nhập mật khẩu MySQL. Ứng dụng mở tại http://127.0.0.1:5000/danh-sach.
