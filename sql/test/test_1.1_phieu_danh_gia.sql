-- =====================================================================
-- TEST 1.1 – trigger phiếu giảm giá (RB7) và đánh giá (RB8)
-- =====================================================================
USE cellphones_btl2;
SET NAMES utf8mb4;

START TRANSACTION;

-- =====================================================================
-- PHẦN 1: KIỂM THỬ TRIGGER RB7 TRÊN BẢNG AP_DUNG
-- =====================================================================

-- Xem trạng thái ban đầu của Đơn hàng #13 và Phiếu CPS-NEW300 trước khi gắn phiếu
SELECT 'Trạng thái Đơn #13 TRƯỚC khi áp dụng phiếu CPS-NEW300' AS BuocKiemTra,
       MaDon, ThoiDiemDat, TrangThaiXuLy, TienHang, SoTienGiamCapDon, TongPhaiTra, MaTK_KhachHang
FROM DON_HANG WHERE MaDon = 13;

-- Ca 1.1 (HỢP LỆ): Áp dụng phiếu 'CPS-NEW300' vào Đơn hàng thật #13
SELECT '1.1 Áp dụng hợp lệ phiếu CPS-NEW300 vào Đơn #13 (Kỳ vọng: Thành công, giảm 300.000đ)' AS TestCase;
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (13, 'CPS-NEW300');

SELECT 'Trạng thái Đơn #13 SAU khi áp dụng phiếu CPS-NEW300' AS BuocKiemTra,
       MaDon, TienHang, SoTienGiamCapDon, TongPhaiTra
FROM DON_HANG WHERE MaDon = 13;

SELECT 'Số lượt đã dùng của CPS-NEW300 SAU khi áp dụng (Kỳ vọng: 314)' AS BuocKiemTra,
       MaPhieu, SoLuotDaDung, SoLuotPhatHanh
FROM PHIEU_GIAM_GIA WHERE MaPhieu = 'CPS-NEW300';

-- Ca 1.2 (VI PHẠM RB7 - Mỗi đơn hàng chỉ được sử dụng tối đa 1 phiếu giảm giá):
SELECT '1.2 Vi phạm RB7: Mỗi đơn chỉ dùng tối đa 1 phiếu (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (13, 'CPS-GIAM500K');

-- Xóa tạm dòng AP_DUNG của Đơn #13 để kiểm thử tiếp các điều kiện RB7 khác trên Đơn #13
DELETE FROM AP_DUNG WHERE MaDon = 13;

-- Ca 1.3 (VI PHẠM RB7 - Thời điểm đặt đơn nằm ngoài khoảng thời gian hiệu lực của phiếu):
SELECT '1.3 Vi phạm RB7: Thời điểm đặt đơn nằm ngoài hạn hiệu lực của phiếu CPS-TET2025 (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (13, 'CPS-TET2025');

-- Ca 1.4 (VI PHẠM RB7 - Phiếu không đang hoạt động / đang Tạm dừng):
SELECT '1.4 Vi phạm RB7: Phiếu CPS-HSSV đang ở trạng thái Tạm dừng (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (13, 'CPS-HSSV');

-- Ca 1.5 (VI PHẠM RB7 - Giá trị đơn chưa đạt mức tối thiểu của phiếu):
SELECT '1.5 Tiền hàng 5.69tr < mức tối thiểu 10tr của CPS-GIAM500K (Hàm trả về tiền giảm = 0, không mất phiếu)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-GIAM500K', 7, 5690000) AS SoTienGiam;
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (13, 'CPS-GIAM500K');

-- Ca 1.6 (VI PHẠM RB7 - Hạng thành viên của khách không nằm trong các hạng mà phiếu dành cho):
SELECT '1.6 Vi phạm RB7: Khách #7 (Hạng 1) dùng phiếu CPS-SMEM5 dành cho Hạng 3, 4, 5 (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (13, 'CPS-SMEM5');

-- Ca 1.7 (VI PHẠM RB7 - Phiếu đã hết lượt sử dụng):
UPDATE PHIEU_GIAM_GIA SET SoLuotDaDung = SoLuotPhatHanh WHERE MaPhieu = 'CPS-NEW300';
SELECT '1.7 Vi phạm RB7: Phiếu CPS-NEW300 đã hết lượt sử dụng (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (13, 'CPS-NEW300');
UPDATE PHIEU_GIAM_GIA SET SoLuotDaDung = 313 WHERE MaPhieu = 'CPS-NEW300';

-- Ca 1.8 (VI PHẠM RB7 - Đơn hàng không ở trạng thái 'Mới tạo'):
SELECT '1.8 Vi phạm RB7: Áp phiếu cho Đơn #11 đang ở trạng thái Đang chuẩn bị (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (11, 'CPS-GIAM500K');


-- =====================================================================
-- PHẦN 2: KIỂM THỬ TRIGGER RB8 TRÊN BẢNG DANH_GIA
-- =====================================================================

-- Ca 2.1 (HỢP LỆ): Khách #2 đánh giá SP #9 đã mua trong Đơn #8 ('Hoàn tất')
SELECT '2.1 Hợp lệ RB8: Khách #2 đánh giá SP #9 đã mua trong Đơn hoàn tất #8 (Kỳ vọng: Thành công)' AS TestCase;
INSERT INTO DANH_GIA (SoSao, NoiDung, MaTK_KhachHang, MaSanPham)
VALUES (5, 'iPad Air M2 màn hình đẹp, pin khỏe, dùng học tập và làm việc rất mượt!', 2, 9);

SELECT MaDanhGia, SoSao, NoiDung, TrangThaiHienThi, MaTK_KhachHang, MaSanPham
FROM DANH_GIA WHERE MaTK_KhachHang = 2 AND MaSanPham = 9;

-- Ca 2.2 (VI PHẠM RB8 - Khách chưa từng mua sản phẩm):
SELECT '2.2 Vi phạm RB8: Khách #2 đánh giá SP #4 chưa từng mua (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
INSERT INTO DANH_GIA (SoSao, NoiDung, MaTK_KhachHang, MaSanPham) VALUES (1, 'Chưa mua nhưng vào đánh giá', 2, 4);

-- Ca 2.3 (VI PHẠM RB8 - Khách có đặt mua nhưng đơn hàng CHƯA Hoàn tất):
SELECT '2.3 Vi phạm RB8: Khách #2 đánh giá SP #8 thuộc Đơn #11 chưa Hoàn tất (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
INSERT INTO DANH_GIA (SoSao, NoiDung, MaTK_KhachHang, MaSanPham) VALUES (5, 'Đơn đang chuẩn bị chưa hoàn tất', 2, 8);

-- Ca 2.4 (VI PHẠM RB8 - Khách có đặt mua nhưng đơn hàng ĐÃ HỦY):
SELECT '2.4 Vi phạm RB8: Khách #4 đánh giá SP #2 thuộc Đơn #9 đã hủy (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
INSERT INTO DANH_GIA (SoSao, NoiDung, MaTK_KhachHang, MaSanPham) VALUES (3, 'Đơn đã hủy nhưng vẫn đánh giá', 4, 2);

-- Ca 2.5 (VI PHẠM RB8 KHI UPDATE - Sửa đánh giá sang sản phẩm khách chưa mua hoàn tất):
SELECT '2.5 Vi phạm RB8 khi UPDATE: Đổi MaSanPham của đánh giá sang SP #4 chưa mua (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
UPDATE DANH_GIA SET MaSanPham = 4 WHERE MaTK_KhachHang = 2 AND MaSanPham = 9;

-- Ca 2.6 (HỢP LỆ KHI UPDATE - Sửa số sao và nội dung đánh giá):
SELECT '2.6 Hợp lệ khi UPDATE: Sửa số sao và nội dung đánh giá của Khách #2 cho SP #9 (Kỳ vọng: Thành công)' AS TestCase;
UPDATE DANH_GIA
   SET SoSao = 4, NoiDung = 'Dùng 1 tuần thấy rất ổn, màn hình sắc nét.'
 WHERE MaTK_KhachHang = 2 AND MaSanPham = 9;

SELECT MaDanhGia, SoSao, NoiDung, MaTK_KhachHang, MaSanPham
FROM DANH_GIA WHERE MaTK_KhachHang = 2 AND MaSanPham = 9;

ROLLBACK;
