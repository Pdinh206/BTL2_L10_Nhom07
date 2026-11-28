-- =====================================================================
-- TEST 2.4 – fn_TonKhoKhaDung & fn_TinhTienGiamPhieu           (Long)
-- Database: cellphones_btl2
-- Dữ liệu kiểm thử: LẤY 100% TỪ CÁC ĐƠN HÀNG VÀ BẢNG THỰC TẾ TRONG CSDL
-- File nằm trong giao dịch và ROLLBACK ở cuối, không làm đổi dữ liệu mẫu.
-- =====================================================================
-- [Ghép] Dữ liệu mẫu được nạp SAU trigger tồn kho nên các đơn đã xuất hàng đã trừ kho:
--   đơn 7 xuất 1 SP#1 tại CH1, đơn 10 xuất 1 SP#3 tại CH1 -> kỳ vọng A1, A2, A3 giảm 1.
USE cellphones_btl2;
SET NAMES utf8mb4;

START TRANSACTION;

-- =====================================================================
-- PHẦN A: KIỂM THỬ HÀM 2.4a - fn_TonKhoKhaDung(p_MaSanPham)
-- =====================================================================

-- Ca A1: Tra cứu sản phẩm #1 (iPhone 16 Pro Max 256GB Titan Sa Mạc)
-- Đối chiếu bảng TON_KHO: CH1 có 15, CH2 có 8, CH3 có 10, CH5 có 0.
-- Tất cả các cửa hàng đều đang hoạt động.
-- Kỳ vọng: Tổng tồn khả dụng = 14 + 8 + 10 + 0 = 32
SELECT 'A1. Tồn khả dụng sản phẩm #1 (Kỳ vọng: 32)' AS TestCase,
       fn_TonKhoKhaDung(1) AS TonKhoKhaDung_SP1;

-- Ca A2: Tra cứu sản phẩm #3 (iPhone 13 128GB Cũ đẹp)
-- Đối chiếu bảng TON_KHO: chỉ có CH1 có 5 máy, giữ 0.
-- Kỳ vọng: 5
SELECT 'A2. Tồn khả dụng sản phẩm #3 (Kỳ vọng: 4)' AS TestCase,
       fn_TonKhoKhaDung(3) AS TonKhoKhaDung_SP3;

-- Ca A3: Kiểm tra biến động tồn kho khi có cửa hàng Tạm đóng hoặc bị Giữ hàng
-- Cập nhật thử: CH1 giữ 3 máy của SP1; CH2 chuyển sang 'Tạm đóng'
UPDATE TON_KHO SET SoLuongGiu = 3 WHERE MaCuaHang = 1 AND MaSanPham = 1;
UPDATE CUA_HANG SET TrangThaiHoatDong = 'Tạm đóng' WHERE MaCuaHang = 2;
-- Kỳ vọng: CH1 còn (14 - 3) = 11; CH2 tạm đóng (bỏ qua = 0); CH3 có 10; CH5 có 0. Tổng = 21.
SELECT 'A3. Tồn khả dụng SP1 khi CH1 giữ 3 máy, CH2 tạm đóng (Kỳ vọng: 21)' AS TestCase,
       fn_TonKhoKhaDung(1) AS TonKhoKhaDung_BienDong;
-- Phục hồi lại dữ liệu thử
UPDATE TON_KHO SET SoLuongGiu = 0 WHERE MaCuaHang = 1 AND MaSanPham = 1;
UPDATE CUA_HANG SET TrangThaiHoatDong = 'Đang hoạt động' WHERE MaCuaHang = 2;

-- Ca A4: Kiểm tra sản phẩm không tồn tại trong hệ thống (Kỳ vọng: Báo lỗi 45000)
-- [Ghép] Câu sai dưới đây đã được mở ra, mong đợi lỗi SQLSTATE 45000:
SELECT fn_TonKhoKhaDung(9999);


-- =====================================================================
-- PHẦN B: KIỂM THỬ HÀM 2.4b - fn_TinhTienGiamPhieu(MaPhieu, MaTK_KH, TienHang)
-- DỮ LIỆU ĐƯỢC LẤY TRỰC TIẾP TỪ CÁC ĐƠN HÀNG THẬT TRONG BẢNG DON_HANG
-- =====================================================================

-- Ca B1: Lấy từ Đơn hàng thật #12 trong bảng DON_HANG
-- Khách hàng: Võ Minh Khang (MaTaiKhoan = 6, MaHang = 1 S-NULL)
-- Mua: 2 máy Samsung Galaxy A56, Tiền hàng = 18.780.000đ
-- Phiếu áp dụng trong bảng AP_DUNG: CPS-NEW300 (giảm 300.000đ cho đơn từ 3tr, hạng 1 và 2)
-- Kỳ vọng: Giảm đúng 300.000đ (Khớp 100% với cột SoTienGiamCapDon của Đơn #12)
SELECT 'B1. Đơn hàng thật #12 của khách #6 Khang (Kỳ vọng: 300.000)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-NEW300', 6, 18780000) AS TienGiam;

-- Ca B2: Lấy từ Đơn hàng thật #5 trong bảng DON_HANG
-- Khách hàng: Hoàng Thị Mai (MaTaiKhoan = 5)
-- Mua: 1 máy Galaxy S25 Ultra, Tiền hàng = 27.990.000đ
-- Phiếu áp dụng trong bảng AP_DUNG: CPS-GIAM500K (giảm 500.000đ cho đơn từ 10tr, mọi hạng)
-- Kỳ vọng: Giảm đúng 500.000đ (Khớp 100% với cột SoTienGiamCapDon của Đơn #5)
SELECT 'B2. Đơn hàng thật #5 của khách #5 Mai (Kỳ vọng: 500.000)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-GIAM500K', 5, 27990000) AS TienGiam;

-- Ca B3: Lấy từ Đơn hàng thật #8 - ÁP DỤNG PHIẾU GIẢM % (CPS-SMEM5: Giảm 5%)
-- Khách hàng: Trần Thanh Bình (MaTaiKhoan = 2, đã tích lũy đủ hạng Smember)
-- Mua trong Đơn #8: 1 máy iPad Air M2 (SP #9) và 2 củ sạc Anker Nano 20W (SP #11), Tiền hàng = 15.570.000đ
-- Phiếu áp dụng trong bảng AP_DUNG: CPS-SMEM5 (Giảm 5%, tối đa 1.000.000đ cho đơn từ 5tr)
-- Tính toán: 15.570.000 x 5% = 778.500đ (< 1.000.000đ mức trần tối đa)
-- Kỳ vọng: Giảm đúng 778.500đ (Khớp 100% với cột SoTienGiamCapDon của Đơn #8 trong bảng DON_HANG)
SELECT 'B3. Đơn hàng thật #8 giảm 5% CPS-SMEM5 (Kỳ vọng: 778.500)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-SMEM5', 2, 15570000) AS TienGiam;

-- Ca B4: Ca từ chối do SAI HẠNG THÀNH VIÊN
-- Khách hàng #1 (Nguyễn Văn An, chi tiêu 73.871.730đ, đang ở Hạng 5 S-VIP)
-- Cố tình áp dụng phiếu CPS-NEW300 (phiếu chỉ dành cho thành viên mới Hạng 1 và 2)
-- Kỳ vọng: Trả về 0đ (Hàm từ chối chiết khấu vì khách VIP không được nhận ưu đãi thành viên mới)
SELECT 'B4. Khách VIP #1 (hạng 5) dùng phiếu CPS-NEW300 (Kỳ vọng: 0 do sai hạng)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-NEW300', 1, 5000000) AS TienGiam;

-- Ca B5: Ca từ chối do TIỀN HÀNG CHƯA ĐẠT MỨC TỐI THIỂU CỦA PHIẾU
-- Phiếu CPS-GIAM500K yêu cầu đơn từ 10.000.000đ trở lên. Khách #6 mua đơn 8.000.000đ (< 10tr)
-- Kỳ vọng: Trả về 0đ (Hàm từ chối vì chưa đủ giá trị tối thiểu)
SELECT 'B5. Dùng CPS-GIAM500K nhưng tiền hàng 8tr < 10tr (Kỳ vọng: 0 do thiếu tiền)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-GIAM500K', 6, 8000000) AS TienGiam;

-- Ca B6: Ca từ chối do PHIẾU ĐANG TẠM DỪNG
-- Phiếu CPS-HSSV (đang có TrangThai = 'Tạm dừng' trong bảng PHIEU_GIAM_GIA)
-- Kỳ vọng: Trả về 0đ
SELECT 'B6. Phiếu CPS-HSSV đang Tạm dừng (Kỳ vọng: 0)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-HSSV', 6, 5000000) AS TienGiam;

-- Ca B7: Ca từ chối do PHIẾU ĐÃ HẾT HẠN SỬ DỤNG
-- Phiếu CPS-TET2025 (đã kết thúc ngày 28/02/2025 trong bảng PHIEU_GIAM_GIA)
-- Kỳ vọng: Trả về 0đ
SELECT 'B7. Phiếu CPS-TET2025 đã hết hạn từ 28/02/2025 (Kỳ vọng: 0)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-TET2025', 6, 25000000) AS TienGiam;

-- Ca B8: Kiểm tra tham số đầu vào không hợp lệ (Kỳ vọng: Báo lỗi 45000)
-- [Ghép] Câu sai dưới đây đã được mở ra, mong đợi lỗi SQLSTATE 45000:
SELECT fn_TinhTienGiamPhieu('MA-KHONG-TON-TAI', 6, 5000000);
SELECT fn_TinhTienGiamPhieu('CPS-NEW300', 9999, 5000000);
SELECT fn_TinhTienGiamPhieu('CPS-NEW300', 6, -100000);

-- Ca B9: Bảng đối chiếu tự động giữa kết quả hàm fn_TinhTienGiamPhieu và cột SoTienGiamCapDon
--        trên các Đơn hàng thật (#5, #8, #12) trong bảng DON_HANG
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
