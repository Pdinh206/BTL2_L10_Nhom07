-- =====================================================================
-- TEST 2.4 – fn_TonKhoKhaDung, fn_TinhTienGiamPhieu
-- =====================================================================
USE cellphones_btl2;
SET NAMES utf8mb4;

START TRANSACTION;

-- =====================================================================
-- PHẦN A: KIỂM THỬ HÀM 2.4a - fn_TonKhoKhaDung(p_MaSanPham)
-- =====================================================================

-- Ca A1: Tra cứu sản phẩm #1 (iPhone 16 Pro Max 256GB Titan Sa Mạc)
SELECT 'A1. Tồn khả dụng sản phẩm #1 (Kỳ vọng: 32)' AS TestCase,
       fn_TonKhoKhaDung(1) AS TonKhoKhaDung_SP1;

-- Ca A2: Tra cứu sản phẩm #3 (iPhone 13 128GB Cũ đẹp)
SELECT 'A2. Tồn khả dụng sản phẩm #3 (Kỳ vọng: 4)' AS TestCase,
       fn_TonKhoKhaDung(3) AS TonKhoKhaDung_SP3;

-- Ca A3: Kiểm tra biến động tồn kho khi có cửa hàng Tạm đóng hoặc bị Giữ hàng
UPDATE TON_KHO SET SoLuongGiu = 3 WHERE MaCuaHang = 1 AND MaSanPham = 1;
UPDATE CUA_HANG SET TrangThaiHoatDong = 'Tạm đóng' WHERE MaCuaHang = 2;
-- Kỳ vọng: CH1 còn (14 - 3) = 11; CH2 tạm đóng (bỏ qua = 0); CH3 có 10; CH5 có 0. Tổng = 21.
SELECT 'A3. Tồn khả dụng SP1 khi CH1 giữ 3 máy, CH2 tạm đóng (Kỳ vọng: 21)' AS TestCase,
       fn_TonKhoKhaDung(1) AS TonKhoKhaDung_BienDong;
-- Phục hồi lại dữ liệu thử
UPDATE TON_KHO SET SoLuongGiu = 0 WHERE MaCuaHang = 1 AND MaSanPham = 1;
UPDATE CUA_HANG SET TrangThaiHoatDong = 'Đang hoạt động' WHERE MaCuaHang = 2;

-- Ca A4: Kiểm tra sản phẩm không tồn tại trong hệ thống (Kỳ vọng: Báo lỗi 45000)
SELECT fn_TonKhoKhaDung(9999);


-- =====================================================================
-- PHẦN B: KIỂM THỬ HÀM 2.4b - fn_TinhTienGiamPhieu(MaPhieu, MaTK_KH, TienHang)
-- =====================================================================

-- Ca B1: Lấy từ Đơn hàng thật #12 trong bảng DON_HANG
SELECT 'B1. Đơn hàng thật #12 của khách #6 Khang (Kỳ vọng: 300.000)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-NEW300', 6, 18780000) AS TienGiam;

-- Ca B2: Lấy từ Đơn hàng thật #5 trong bảng DON_HANG
SELECT 'B2. Đơn hàng thật #5 của khách #5 Mai (Kỳ vọng: 500.000)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-GIAM500K', 5, 27990000) AS TienGiam;

-- Ca B3: Lấy từ Đơn hàng thật #8 - ÁP DỤNG PHIẾU GIẢM % (CPS-SMEM5: Giảm 5%)
SELECT 'B3. Đơn hàng thật #8 giảm 5% CPS-SMEM5 (Kỳ vọng: 778.500)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-SMEM5', 2, 15570000) AS TienGiam;

-- Ca B4: Ca từ chối do SAI HẠNG THÀNH VIÊN
SELECT 'B4. Khách VIP #1 (hạng 5) dùng phiếu CPS-NEW300 (Kỳ vọng: 0 do sai hạng)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-NEW300', 1, 5000000) AS TienGiam;

-- Ca B5: Ca từ chối do TIỀN HÀNG CHƯA ĐẠT MỨC TỐI THIỂU CỦA PHIẾU
SELECT 'B5. Dùng CPS-GIAM500K nhưng tiền hàng 8tr < 10tr (Kỳ vọng: 0 do thiếu tiền)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-GIAM500K', 6, 8000000) AS TienGiam;

-- Ca B6: Ca từ chối do PHIẾU ĐANG TẠM DỪNG
SELECT 'B6. Phiếu CPS-HSSV đang Tạm dừng (Kỳ vọng: 0)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-HSSV', 6, 5000000) AS TienGiam;

-- Ca B7: Ca từ chối do PHIẾU ĐÃ HẾT HẠN SỬ DỤNG
SELECT 'B7. Phiếu CPS-TET2025 đã hết hạn từ 28/02/2025 (Kỳ vọng: 0)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-TET2025', 6, 25000000) AS TienGiam;

-- Ca B8: Kiểm tra tham số đầu vào không hợp lệ (Kỳ vọng: Báo lỗi 45000)
SELECT fn_TinhTienGiamPhieu('MA-KHONG-TON-TAI', 6, 5000000);
SELECT fn_TinhTienGiamPhieu('CPS-NEW300', 9999, 5000000);
SELECT fn_TinhTienGiamPhieu('CPS-NEW300', 6, -100000);

-- Ca B9: Bảng đối chiếu tự động giữa kết quả hàm fn_TinhTienGiamPhieu và cột SoTienGiamCapDon
SELECT d.MaDon,
       d.MaTK_KhachHang,
       ad.MaPhieu,
       d.TienHang,
       d.SoTienGiamCapDon AS TienGiam_TrongBangDonHang,
       fn_TinhTienGiamPhieu(ad.MaPhieu, d.MaTK_KhachHang, d.TienHang) AS TienGiam_HamTinhRa
FROM DON_HANG d
JOIN AP_DUNG ad ON ad.MaDon = d.MaDon
WHERE d.MaDon IN (5, 8, 12)
ORDER BY d.MaDon;

ROLLBACK;
