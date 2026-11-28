-- Kiểm thử 2.2.2: trigger tính thuộc tính dẫn xuất (thành tiền, tiền hàng, tổng phải trả, tổng chi tiêu).
-- Chạy sau BTL2_L10_Nhom07.sql. Các câu lệnh không truyền cột tiền nào. Cả file ROLLBACK ở cuối.
SET NAMES utf8mb4;
USE cellphones_btl2;
START TRANSACTION;

-- B1 [ĐÚNG] Tạo đơn 20 cho khách #7 và thêm 2 dòng: trigger tính tiền hàng, tổng phải trả.
SELECT 'B1 | Tạo đơn và thêm 2 dòng' AS CaKiemThu;
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (20, '2026-11-25 09:00:00', 'Đặng Thùy Linh', '0399123457', 'Nhận tại cửa hàng', 0, 7, 4);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham)
VALUES (20, 1, 1, 4690000, 0, 6), (20, 2, 1, 4990000, 0, 10);
SELECT TienHang, TongPhaiTra FROM DON_HANG WHERE MaDon = 20;

-- B2 [ĐÚNG] Xóa dòng 2 và gắn phiếu giảm 300.000: tính lại.
SELECT 'B2 | Xóa dòng và gắn phiếu' AS CaKiemThu;
DELETE FROM CHI_TIET_DON_HANG WHERE MaDon = 20 AND SoDong = 2;
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (20, 'CPS-NEW300');
SELECT TienHang, SoTienGiamCapDon, TongPhaiTra FROM DON_HANG WHERE MaDon = 20;

-- B3 [ĐÚNG] Hoàn tất đơn: cộng tổng phải trả vào chi tiêu của khách #7 và xét lên hạng.
SELECT 'B3 | Hoàn tất đơn, cộng chi tiêu và xét hạng' AS CaKiemThu;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 13 WHERE MaDon = 20;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang chuẩn bị' WHERE MaDon = 20;
UPDATE DON_HANG SET TrangThaiXuLy = 'Sẵn sàng nhận' WHERE MaDon = 20;
UPDATE DON_HANG SET TrangThaiXuLy = 'Hoàn tất' WHERE MaDon = 20;
SELECT k.TongChiTieu, h.TenHang FROM KHACH_HANG k JOIN HANG_THANH_VIEN h USING (MaHang) WHERE k.MaTaiKhoan = 7;

ROLLBACK;
