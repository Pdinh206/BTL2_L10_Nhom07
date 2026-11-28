-- =====================================================================
-- MINH HỌA BỔ SUNG CHO BÁO CÁO: CHECK/UNIQUE (1.1) và chuỗi dẫn xuất (2.2.2)
-- Chạy sau BTL2_L10_Nhom07.sql:  mysql --force ... < minh_hoa_bao_cao.sql
-- Cả file nằm trong 1 giao dịch và ROLLBACK ở cuối.
-- =====================================================================
SET NAMES utf8mb4;
USE cellphones_btl2;
START TRANSACTION;

-- ---------- 1.1: ràng buộc kiểm tra ngay trong câu lệnh tạo bảng ----------
SELECT 'C1 [ĐÚNG] Giá bán 29.990.000 <= giá niêm yết 34.990.000' AS Ca;
UPDATE SAN_PHAM SET GiaBan = 29990000 WHERE MaSanPham = 1;
SELECT 'C2 [SAI] Giá bán 40.000.000 > giá niêm yết (CK_SP_GiaBan)' AS Ca;
UPDATE SAN_PHAM SET GiaBan = 40000000 WHERE MaSanPham = 1;
SELECT 'C3 [SAI] Số lượng giữ vượt số lượng có (CK_TKHO_SoLuongGiu, RB2)' AS Ca;
UPDATE TON_KHO SET SoLuongGiu = 99 WHERE MaCuaHang = 1 AND MaSanPham = 1;
SELECT 'C4 [SAI] Vận đơn Đã giao nhưng xóa thời điểm giao thực tế (CK_GV_ThucTe, RB5)' AS Ca;
UPDATE GIAO_VAN SET GiaoThucTe = NULL WHERE MaVanDon = 'GHN-250220-0001';
SELECT 'C5 [SAI] Số sao = 6 (CK_DG_SoSao, RB8)' AS Ca;
UPDATE DANH_GIA SET SoSao = 6 WHERE MaDanhGia = 1;
SELECT 'C6 [SAI] Trùng IMEI (UQ_BH_IMEI, RB12)' AS Ca;
UPDATE BAO_HANH SET SerialIMEI = '352134220000022' WHERE MaBaoHanh = 1;
SELECT 'C7 [SAI] Số lượng mục giỏ hàng bằng 0 (CK_MGH_SoLuong, RB9)' AS Ca;
UPDATE MUC_GIO_HANG SET SoLuong = 0 WHERE MaGio = 2 AND SoDong = 1;
SELECT 'C8 [SAI] Thanh toán chuyển khoản thành công nhưng thiếu mã tham chiếu (CK_TT_ThamChieu, RB6)' AS Ca;
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD9001', 'Chuyển khoản', 1000, 'Thành công', NULL, 13);

-- ---------- 1.1: trigger ràng buộc tiêu biểu ----------
SELECT 'R1 [ĐÚNG] Xác nhận đơn 13: giữ 1 AirPods tại CH4 (RB1, RB2)' AS Ca;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 13 WHERE MaDon = 13;
SELECT 'R1 Kết quả' AS Ca, SoLuongCo, SoLuongGiu FROM TON_KHO WHERE MaCuaHang = 4 AND MaSanPham = 10;
SELECT 'R2 [SAI] Xác nhận đơn mua iPhone 16 Pro Max tại CH5 đang hết hàng (RB1)' AS Ca;
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (21, '2026-11-25 10:00:00', 'Phạm Quốc Dũng', '0934567894', 'Nhận tại cửa hàng', 0, 4, 5);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES (21, 1, 1, 30990000, 0, 1);
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 14 WHERE MaDon = 21;
SELECT 'R3 [SAI] Đơn 11 đang chuẩn bị nhảy thẳng sang Hoàn tất (RB4)' AS Ca;
UPDATE DON_HANG SET TrangThaiXuLy = 'Hoàn tất' WHERE MaDon = 11;
SELECT 'R4 [SAI] Hủy đơn 12 đang giao (RB4)' AS Ca;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã hủy' WHERE MaDon = 12;
SELECT 'R5 [SAI] Sửa đơn giá đã chốt của đơn 11 (RB14)' AS Ca;
UPDATE CHI_TIET_DON_HANG SET DonGiaBanDaChot = 20000000 WHERE MaDon = 11 AND SoDong = 1;
SELECT 'R6 [SAI] Thu thêm 1.000 đồng cho đơn 11 đã trả đủ (RB6)' AS Ca;
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, TrangThai, MaDon) VALUES ('GD9011', 'Tiền mặt', 1000, 'Thành công', 11);

-- ---------- 2.2.2: kịch bản minh họa chuỗi ThanhTien -> TienHang -> TongPhaiTra -> TongChiTieu ----------
-- B1. Tạo đơn mới cho khách #7 (S-NULL, chưa có chi tiêu), nhận tại cửa hàng 4
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (20, '2026-11-25 09:00:00', 'Đặng Thùy Linh', '0399123457', 'Nhận tại cửa hàng', 0, 7, 4);
SELECT 'B1 Sau INSERT đơn' AS Buoc, TienHang, SoTienGiamThanhVien, SoTienGiamCapDon, TongPhaiTra FROM DON_HANG WHERE MaDon = 20;
-- B2. Thêm 2 dòng, KHÔNG truyền ThanhTien
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES
(20, 1, 1, 4690000, 0, 6),
(20, 2, 1, 4990000, 0, 10);
SELECT 'B2 Sau INSERT 2 dòng' AS Buoc, ct.SoDong, ct.ThanhTien, d.TienHang, d.TongPhaiTra
  FROM CHI_TIET_DON_HANG ct JOIN DON_HANG d USING (MaDon) WHERE MaDon = 20;
-- B3. Sửa dòng 1: mua 2 máy, giảm 190.000 trên dòng
UPDATE CHI_TIET_DON_HANG SET SoLuong = 2, MucGiamTrenDong = 190000 WHERE MaDon = 20 AND SoDong = 1;
SELECT 'B3 Sau UPDATE dòng 1' AS Buoc, ct.SoDong, ct.ThanhTien, d.TienHang, d.TongPhaiTra
  FROM CHI_TIET_DON_HANG ct JOIN DON_HANG d USING (MaDon) WHERE MaDon = 20;
-- B4. Xóa dòng 2
DELETE FROM CHI_TIET_DON_HANG WHERE MaDon = 20 AND SoDong = 2;
SELECT 'B4 Sau DELETE dòng 2' AS Buoc, TienHang, TongPhaiTra FROM DON_HANG WHERE MaDon = 20;
-- B5. Gắn phiếu CPS-NEW300 (trigger RB7 + hàm 2.4b ghi SoTienGiamCapDon)
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (20, 'CPS-NEW300');
SELECT 'B5 Sau gắn phiếu' AS Buoc, TienHang, SoTienGiamCapDon, TongPhaiTra FROM DON_HANG WHERE MaDon = 20;
-- B6 [SAI]. Đã thu 8.800.000 rồi hạ đơn giá làm tổng phải trả nhỏ hơn số đã thu
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD9020', 'Chuyển khoản', 8800000, 'Thành công', 'TEST-9020', 20);
SELECT 'B6 [SAI] Hạ đơn giá dòng 1 xuống 4.000.000' AS Buoc;
UPDATE CHI_TIET_DON_HANG SET DonGiaBanDaChot = 4000000 WHERE MaDon = 20 AND SoDong = 1;
SELECT 'B6 Sau lỗi: dữ liệu giữ nguyên' AS Buoc, ct.DonGiaBanDaChot, ct.ThanhTien, d.TienHang, d.TongPhaiTra
  FROM CHI_TIET_DON_HANG ct JOIN DON_HANG d USING (MaDon) WHERE MaDon = 20;
-- B7. Chuyển trạng thái tới Hoàn tất: cộng chi tiêu và xét hạng
SELECT 'B7 Trước hoàn tất' AS Buoc, k.TongChiTieu, h.TenHang FROM KHACH_HANG k JOIN HANG_THANH_VIEN h USING (MaHang) WHERE k.MaTaiKhoan = 7;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 13 WHERE MaDon = 20;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang chuẩn bị' WHERE MaDon = 20;
UPDATE DON_HANG SET TrangThaiXuLy = 'Sẵn sàng nhận' WHERE MaDon = 20;
UPDATE DON_HANG SET TrangThaiXuLy = 'Hoàn tất' WHERE MaDon = 20;
SELECT 'B7 Sau hoàn tất' AS Buoc, k.TongChiTieu, h.TenHang FROM KHACH_HANG k JOIN HANG_THANH_VIEN h USING (MaHang) WHERE k.MaTaiKhoan = 7;
-- B8. Sửa ghi chú của đơn đã hoàn tất: chi tiêu không bị cộng lần 2
UPDATE DON_HANG SET GhiChu = 'Khách hài lòng' WHERE MaDon = 20;
SELECT 'B8 Sau sửa ghi chú' AS Buoc, k.TongChiTieu, h.TenHang FROM KHACH_HANG k JOIN HANG_THANH_VIEN h USING (MaHang) WHERE k.MaTaiKhoan = 7;
SELECT 'B9 Tồn kho SP6 tại CH4 sau khi xuất 2 máy' AS Buoc, SoLuongCo, SoLuongGiu FROM TON_KHO WHERE MaCuaHang = 4 AND MaSanPham = 6;

-- ---------- 2.2.2: tiền giảm của phiếu được tính lại khi đơn Mới tạo thay đổi (sửa khi ghép) ----------
SELECT 'P1 Đơn mới 31 (1 AirPods 5.690.000) gắn phiếu CPS-NEW300: tối thiểu 3.000.000, giảm 300.000' AS Buoc;
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (31, '2026-11-25 11:00:00', 'Đặng Thùy Linh', '0399123457', 'Nhận tại cửa hàng', 0, 7, 4);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES (31, 1, 1, 5690000, 0, 10);
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (31, 'CPS-NEW300');
SELECT 'P1 Kết quả' AS Buoc, TienHang, SoTienGiamCapDon, TongPhaiTra FROM DON_HANG WHERE MaDon = 31;
UPDATE CHI_TIET_DON_HANG SET DonGiaBanDaChot = 1000000 WHERE MaDon = 31 AND SoDong = 1;
SELECT 'P2 Hạ giá còn 1.000.000 (dưới mức tối thiểu): phiếu giảm 0' AS Buoc, TienHang, SoTienGiamCapDon, TongPhaiTra FROM DON_HANG WHERE MaDon = 31;
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (30, '2026-11-25 10:00:00', 'Nguyễn Văn An', '0901234561', 'Nhận tại cửa hàng', 0, 1, 1);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES (30, 1, 1, 8990000, 0, 5);
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (30, 'CPS-SMEM5');
SELECT 'P3 Đơn 30: 1 máy 8.990.000 + phiếu 5%' AS Buoc, TienHang, SoTienGiamCapDon, TongPhaiTra FROM DON_HANG WHERE MaDon = 30;
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES (30, 2, 1, 8990000, 0, 5);
SELECT 'P4 Thêm 1 máy: phiếu 5% tính lại trên 17.980.000' AS Buoc, TienHang, SoTienGiamCapDon, TongPhaiTra FROM DON_HANG WHERE MaDon = 30;

ROLLBACK;
