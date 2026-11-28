-- =====================================================================
-- TEST 1.1 – 7 trigger ràng buộc của Quang
-- Dùng dữ liệu mẫu trong schema.sql của Phúc (database cellphones_btl2).
-- Chạy sau: schema + dữ liệu mẫu -> 1.1_trigger_quang.sql.
--
-- MySQL Workbench mặc định dừng ở lỗi đầu tiên. Để chạy hết file:
--   menu Query -> bật "Continue on SQL Script Error", rồi Execute (Ctrl+Shift+Enter).
-- Hoặc chạy từng ca: đặt con trỏ vào câu lệnh rồi Ctrl+Enter.
-- Dòng lệnh: mysql --force -u <user> -p < test_1.1_quang.sql
--
-- Mỗi trigger có ít nhất 1 ca đúng và 1 ca sai. Cả file ROLLBACK ở cuối.
-- =====================================================================
USE cellphones_btl2;
SET NAMES utf8mb4;
START TRANSACTION;

-- ===== trg_KhachHang_Insert, trg_NhanVien_Insert (chuyên biệt hóa rời nhau) =====
SELECT 'K1 Tài khoản mới #15 đăng ký làm khách hàng (mong đợi: thành công)' AS TestCase;
INSERT INTO TAI_KHOAN (MaTaiKhoan, ThuDienTu, SoDienThoai, MatKhau) VALUES (15, 'thao.ngo@gmail.com', '0905123459', SHA2('Cps@123456', 256));
INSERT INTO KHACH_HANG (MaTaiKhoan, MaKhachHang, Ho, Ten, GioiTinh) VALUES (15, 'KH009', 'Ngô Phương', 'Thảo', 'Nữ');

SELECT 'K2 Thêm khách An (tài khoản #1) làm nhân viên (mong đợi lỗi: Tài khoản #1 đã là khách hàng)' AS TestCase;
INSERT INTO NHAN_VIEN (MaTaiKhoan, MaNhanVien, Ho, Ten, ChucVu, VaiTroTruyCap, NgayLamViec, MaCuaHang)
VALUES (1, 'NV007', 'Nguyễn Văn', 'An', 'Nhân viên bán hàng', 'Bán hàng', '2026-11-19', 1);

SELECT 'K3 Thêm nhân viên Minh (tài khoản #9) làm khách hàng (mong đợi lỗi: Tài khoản #9 đã là nhân viên)' AS TestCase;
INSERT INTO KHACH_HANG (MaTaiKhoan, MaKhachHang, Ho, Ten) VALUES (9, 'KH010', 'Lê Hoàng', 'Minh');

SELECT 'K4 Tài khoản mới #16 vào làm nhân viên (mong đợi: thành công)' AS TestCase;
INSERT INTO TAI_KHOAN (MaTaiKhoan, ThuDienTu, SoDienThoai, MatKhau) VALUES (16, 'quan.ly@nv.cps.vn', '0281111016', SHA2('Cps@123456', 256));
INSERT INTO NHAN_VIEN (MaTaiKhoan, MaNhanVien, Ho, Ten, ChucVu, VaiTroTruyCap, NgayLamViec, MaCuaHang)
VALUES (16, 'NV007', 'Lý Thanh', 'Quân', 'Nhân viên bán hàng', 'Bán hàng', '2026-11-19', 3);

-- ===== trg_GioHang_Insert, trg_GioHang_Update (RB9) =====
SELECT 'G1 Khách An (#1) đang có giỏ 2 hoạt động, tạo thêm giỏ (mong đợi lỗi: đã có giỏ #2 đang hoạt động)' AS TestCase;
INSERT INTO GIO_HANG (TrangThai, MaTK_KhachHang) VALUES ('Hoạt động', 1);

SELECT 'G2 Khách Dũng (#4) chưa có giỏ nào, tạo giỏ (mong đợi: thành công)' AS TestCase;
INSERT INTO GIO_HANG (TrangThai, MaTK_KhachHang) VALUES ('Hoạt động', 4);

SELECT 'G3 Mở lại giỏ 1 (đã đặt hàng) của khách An khi An đang có giỏ 2 (mong đợi lỗi: không mở lại giỏ #1 được)' AS TestCase;
UPDATE GIO_HANG SET TrangThai = 'Hoạt động' WHERE MaGio = 1;

SELECT 'G4 Mở lại giỏ 4 (đã hủy) của khách Chi, Chi không có giỏ nào đang hoạt động (mong đợi: thành công)' AS TestCase;
UPDATE GIO_HANG SET TrangThai = 'Hoạt động', ThoiDiemCapNhat = NOW() WHERE MaGio = 4;

SELECT 'G5 Chuyển giỏ 6 của khách Linh sang khách Bình đang có giỏ 3 (mong đợi lỗi: Khách hàng #2 đã có giỏ #3 đang hoạt động)' AS TestCase;
UPDATE GIO_HANG SET MaTK_KhachHang = 2 WHERE MaGio = 6;
SELECT MaGio, MaTK_KhachHang, TrangThai FROM GIO_HANG ORDER BY MaTK_KhachHang, MaGio;

-- ===== trg_DanhMuc_Update (RB10) =====
-- Cây mẫu: Điện thoại(1) > iPhone(5), Samsung(6)... ; Phụ kiện(4) > Tai nghe(11), Sạc - Cáp(12), Ốp lưng(13)
SELECT 'D1 Chuyển Ốp lưng (13) sang dưới Điện thoại (1) (mong đợi: thành công)' AS TestCase;
UPDATE DANH_MUC SET MaDanhMucCha = 1 WHERE MaDanhMuc = 13;

SELECT 'D2 Đặt Điện thoại (1) làm cha của chính nó (mong đợi lỗi: không thể là danh mục cha của chính nó)' AS TestCase;
UPDATE DANH_MUC SET MaDanhMucCha = 1 WHERE MaDanhMuc = 1;

SELECT 'D3 Đặt iPhone (5) làm cha của Điện thoại (1), mà iPhone đang là con của Điện thoại (mong đợi lỗi: #5 đang là danh mục con của #1)' AS TestCase;
UPDATE DANH_MUC SET MaDanhMucCha = 5 WHERE MaDanhMuc = 1;

SELECT 'D4 Đặt Ốp lưng (13, giờ là cháu của Điện thoại) làm cha của Điện thoại (mong đợi lỗi: #13 đang là danh mục con của #1)' AS TestCase;
UPDATE DANH_MUC SET MaDanhMucCha = 13 WHERE MaDanhMuc = 1;

SELECT 'D5 Đặt cha là danh mục #999 không tồn tại (mong đợi lỗi: Danh mục cha #999 không tồn tại)' AS TestCase;
UPDATE DANH_MUC SET MaDanhMucCha = 999 WHERE MaDanhMuc = 13;

SELECT 'D6 Chỉ đổi tên danh mục, không đổi cha (mong đợi: thành công, trigger không chặn)' AS TestCase;
UPDATE DANH_MUC SET Ten = 'Điện thoại di động' WHERE MaDanhMuc = 1;
SELECT MaDanhMuc, Ten, MaDanhMucCha FROM DANH_MUC WHERE MaDanhMuc IN (1, 5, 13);

-- ===== trg_GiaoVan_Insert, trg_GiaoVan_Update (RB5) =====
-- Đơn mới giao tận nơi cho khách Dũng, đặt lúc 2026-11-19 09:00
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, DC_SoNha, DC_Duong, DC_PhuongXa, DC_TinhThanhPho,
                      PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (14, '2026-11-19 09:00:00', 'Phạm Quốc Dũng', '0934567894', 'Giao tận nơi', '77', 'Nguyễn Văn Linh', 'Phường Hải Châu', 'Đà Nẵng',
        30000, 4, 5);

SELECT 'V1 Tạo vận đơn cho đơn 14 (giao tận nơi), dự kiến 21/11 (mong đợi: thành công)' AS TestCase;
INSERT INTO GIAO_VAN (MaVanDon, DonViVanChuyen, LoaiDichVu, GiaoDuKien, MaDon)
VALUES ('GHN-261119-0014', 'Giao Hàng Nhanh', 'Tiêu chuẩn', '2026-11-21 18:00:00', 14);

SELECT 'V2 Tạo vận đơn cho đơn 13 (nhận tại cửa hàng) (mong đợi lỗi: chỉ đơn Giao tận nơi mới có vận đơn)' AS TestCase;
INSERT INTO GIAO_VAN (MaVanDon, DonViVanChuyen, LoaiDichVu, GiaoDuKien, MaDon)
VALUES ('GHN-261119-0013', 'Giao Hàng Nhanh', 'Tiêu chuẩn', '2026-11-21 18:00:00', 13);

SELECT 'V3 Tạo vận đơn có ngày giao dự kiến trước lúc đặt (mong đợi lỗi: Ngày giao dự kiến ... sớm hơn lúc đặt đơn ...)' AS TestCase;
DELETE FROM GIAO_VAN WHERE MaVanDon = 'GHN-261119-0014';
INSERT INTO GIAO_VAN (MaVanDon, DonViVanChuyen, LoaiDichVu, GiaoDuKien, MaDon)
VALUES ('GHN-261119-0014', 'Giao Hàng Nhanh', 'Tiêu chuẩn', '2026-11-18 18:00:00', 14);
INSERT INTO GIAO_VAN (MaVanDon, DonViVanChuyen, LoaiDichVu, GiaoDuKien, MaDon)
VALUES ('GHN-261119-0014', 'Giao Hàng Nhanh', 'Tiêu chuẩn', '2026-11-21 18:00:00', 14);

SELECT 'V4 Ghi đã giao lúc 08:30 ngày 19/11, trước lúc đặt 09:00 (mong đợi lỗi: Ngày giao thực tế ... sớm hơn lúc đặt đơn ...)' AS TestCase;
UPDATE GIAO_VAN SET TrangThai = 'Đã giao', GiaoThucTe = '2026-11-19 08:30:00' WHERE MaVanDon = 'GHN-261119-0014';

SELECT 'V5 Ghi đã giao lúc 15:20 ngày 20/11 (mong đợi: thành công)' AS TestCase;
UPDATE GIAO_VAN SET TrangThai = 'Đã giao', GiaoThucTe = '2026-11-20 15:20:00' WHERE MaVanDon = 'GHN-261119-0014';

SELECT 'V6 Chuyển vận đơn của đơn 12 sang đơn 11 (nhận tại cửa hàng) (mong đợi lỗi: không chuyển vận đơn sang đơn #11 được)' AS TestCase;
UPDATE GIAO_VAN SET MaDon = 11 WHERE MaVanDon = 'GHN-261117-0005';
SELECT 'V7 Tạo vận đơn cho đơn #999 không tồn tại (mong đợi lỗi: Đơn hàng #999 không tồn tại)' AS TestCase;
INSERT INTO GIAO_VAN (MaVanDon, DonViVanChuyen, LoaiDichVu, GiaoDuKien, MaDon)
VALUES ('GHN-261119-0999', 'Giao Hàng Nhanh', 'Tiêu chuẩn', '2026-11-21 18:00:00', 999);
SELECT MaVanDon, MaDon, TrangThai, GiaoDuKien, GiaoThucTe FROM GIAO_VAN WHERE MaDon IN (12, 14);

ROLLBACK;
