-- =====================================================================
-- TEST 1.1 – TRIGGER RÀNG BUỘC PHIẾU GIẢM GIÁ (RB7) & ĐÁNH GIÁ (RB8) (Long)
-- Database: cellphones_btl2
-- Thứ tự chạy: Schema & Dữ liệu mẫu -> 2.4.sql -> 1.1_trigger_long.sql -> test_1.1_long.sql
-- Toàn bộ dữ liệu test lấy 100% từ các Đơn hàng, Khách hàng, Sản phẩm, Phiếu có sẵn.
-- File chạy trong TRANSACTION và ROLLBACK ở cuối, bảo toàn 100% dữ liệu mẫu.
-- =====================================================================
USE cellphones_btl2;
SET NAMES utf8mb4;

START TRANSACTION;

-- =====================================================================
-- PHẦN 1: KIỂM THỬ TRIGGER RB7 TRÊN BẢNG AP_DUNG
--   (trg_ApDung_KiemTra & trg_ApDung_GhiGiam)
--   Sử dụng trực tiếp ĐƠN HÀNG THẬT #13 và #11 trong bảng DON_HANG:
--   - Đơn #13: Khách #7 (Đặng Thùy Linh, Hạng 1 S-NULL), đặt lúc 17/11/2026 08:20,
--              trạng thái 'Mới tạo', mua SP #10 (AirPods Pro 2) tiền hàng 5.690.000đ,
--              chưa gắn phiếu giảm giá nào.
--   - Đơn #11: Khách #2 (Trần Thanh Bình), trạng thái 'Đang chuẩn bị', chưa gắn phiếu.
-- =====================================================================

-- Xem trạng thái ban đầu của Đơn hàng #13 và Phiếu CPS-NEW300 trước khi gắn phiếu
SELECT 'Trạng thái Đơn #13 TRƯỚC khi áp dụng phiếu CPS-NEW300' AS BuocKiemTra,
       MaDon, ThoiDiemDat, TrangThaiXuLy, TienHang, SoTienGiamCapDon, TongPhaiTra, MaTK_KhachHang
FROM DON_HANG WHERE MaDon = 13;

-- Ca 1.1 (HỢP LỆ): Áp dụng phiếu 'CPS-NEW300' vào Đơn hàng thật #13
-- Kiểm tra RB7:
--   + Đơn #13 ở trạng thái 'Mới tạo', chưa dùng phiếu nào
--   + Thời điểm đặt (17/11/2026) nằm trong hạn của CPS-NEW300 (01/01/2025 - 31/12/2026)
--   + Phiếu đang 'Hoạt động', còn lượt dùng (313/2000: đơn mẫu 1, 3, 12 đã dùng 3 lượt)
--   + Tiền hàng 5.690.000đ >= mức tối thiểu 3.000.000đ
--   + Khách #7 ở Hạng 1 (S-NULL) nằm trong các hạng của CPS-NEW300 (Hạng 1, 2)
-- Kỳ vọng:
--   + Chèn vào AP_DUNG thành công
--   + trg_ApDung_GhiGiam gọi fn_TinhTienGiamPhieu ghi SoTienGiamCapDon = 300.000đ,
--     TongPhaiTra của Đơn #13 giảm từ 5.690.000đ xuống 5.390.000đ
--   + SoLuotDaDung của CPS-NEW300 tăng từ 313 lên 314
SELECT '1.1 Áp dụng hợp lệ phiếu CPS-NEW300 vào Đơn #13 (Kỳ vọng: Thành công, giảm 300.000đ)' AS TestCase;
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (13, 'CPS-NEW300');

SELECT 'Trạng thái Đơn #13 SAU khi áp dụng phiếu CPS-NEW300' AS BuocKiemTra,
       MaDon, TienHang, SoTienGiamCapDon, TongPhaiTra
FROM DON_HANG WHERE MaDon = 13;

SELECT 'Số lượt đã dùng của CPS-NEW300 SAU khi áp dụng (Kỳ vọng: 314)' AS BuocKiemTra,
       MaPhieu, SoLuotDaDung, SoLuotPhatHanh
FROM PHIEU_GIAM_GIA WHERE MaPhieu = 'CPS-NEW300';

-- Ca 1.2 (VI PHẠM RB7 - Mỗi đơn hàng chỉ được sử dụng tối đa 1 phiếu giảm giá):
-- Đơn #13 vừa gắn phiếu CPS-NEW300, thử gắn thêm phiếu thứ 2 (hoặc thử trên Đơn #12 đã có phiếu)
SELECT '1.2 Vi phạm RB7: Mỗi đơn chỉ dùng tối đa 1 phiếu (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
-- [Ghép] Câu sai dưới đây đã được mở ra, mong đợi lỗi SQLSTATE 45000:
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (13, 'CPS-GIAM500K');

-- Xóa tạm dòng AP_DUNG của Đơn #13 để kiểm thử tiếp các điều kiện RB7 khác trên Đơn #13
DELETE FROM AP_DUNG WHERE MaDon = 13;

-- Ca 1.3 (VI PHẠM RB7 - Thời điểm đặt đơn nằm ngoài khoảng thời gian hiệu lực của phiếu):
-- Đơn #13 đặt ngày 17/11/2026 08:20.
-- Phiếu 'CPS-BF2026' (Black Friday) có hiệu lực từ 20/11/2026 đến 30/11/2026 (đơn đặt trước ngày phiếu bắt đầu),
-- hoặc phiếu 'CPS-TET2025' có hiệu lực từ 15/01/2025 đến 28/02/2025 (đã hết hạn trước ngày đặt đơn).
SELECT '1.3 Vi phạm RB7: Thời điểm đặt đơn nằm ngoài hạn hiệu lực của phiếu CPS-TET2025 (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
-- [Ghép] Câu sai dưới đây đã được mở ra, mong đợi lỗi SQLSTATE 45000:
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (13, 'CPS-TET2025');

-- Ca 1.4 (VI PHẠM RB7 - Phiếu không đang hoạt động / đang Tạm dừng):
-- Phiếu 'CPS-HSSV' trong bảng PHIEU_GIAM_GIA có TrangThai = 'Tạm dừng'
SELECT '1.4 Vi phạm RB7: Phiếu CPS-HSSV đang ở trạng thái Tạm dừng (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
-- [Ghép] Câu sai dưới đây đã được mở ra, mong đợi lỗi SQLSTATE 45000:
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (13, 'CPS-HSSV');

-- Ca 1.5 (VI PHẠM RB7 - Giá trị đơn chưa đạt mức tối thiểu của phiếu):
-- Đơn #13 có TienHang = 5.690.000đ, nhưng phiếu 'CPS-GIAM500K' yêu cầu tối thiểu 10.000.000đ
-- Kỳ vọng:
--   + Hàm fn_TinhTienGiamPhieu trả về 0đ (không báo lỗi, giữ nguyên phiếu cho khách, tiền giảm = 0)
--   + Nếu cố tình INSERT vào bảng AP_DUNG thì trigger trg_ApDung_KiemTra chặn lại (loại khỏi AP_DUNG)
SELECT '1.5 Tiền hàng 5.69tr < mức tối thiểu 10tr của CPS-GIAM500K (Hàm trả về tiền giảm = 0, không mất phiếu)' AS TestCase,
       fn_TinhTienGiamPhieu('CPS-GIAM500K', 7, 5690000) AS SoTienGiam;
-- [Ghép] Câu sai dưới đây đã được mở ra, mong đợi lỗi SQLSTATE 45000:
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (13, 'CPS-GIAM500K');

-- Ca 1.6 (VI PHẠM RB7 - Hạng thành viên của khách không nằm trong các hạng mà phiếu dành cho):
-- Đơn #13 đủ 5.690.000đ (>= 5.000.000đ của CPS-SMEM5), NHƯNG Khách #7 đang ở Hạng 1 (S-NULL),
-- trong khi phiếu 'CPS-SMEM5' chỉ dành cho Hạng 3, 4, 5.
SELECT '1.6 Vi phạm RB7: Khách #7 (Hạng 1) dùng phiếu CPS-SMEM5 dành cho Hạng 3, 4, 5 (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
-- [Ghép] Câu sai dưới đây đã được mở ra, mong đợi lỗi SQLSTATE 45000:
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (13, 'CPS-SMEM5');

-- Ca 1.7 (VI PHẠM RB7 - Phiếu đã hết lượt sử dụng):
-- Giả lập phiếu CPS-NEW300 đã dùng hết 2000/2000 lượt phát hành
UPDATE PHIEU_GIAM_GIA SET SoLuotDaDung = SoLuotPhatHanh WHERE MaPhieu = 'CPS-NEW300';
SELECT '1.7 Vi phạm RB7: Phiếu CPS-NEW300 đã hết lượt sử dụng (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
-- [Ghép] Câu sai dưới đây đã được mở ra, mong đợi lỗi SQLSTATE 45000:
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (13, 'CPS-NEW300');
UPDATE PHIEU_GIAM_GIA SET SoLuotDaDung = 313 WHERE MaPhieu = 'CPS-NEW300';

-- Ca 1.8 (VI PHẠM RB7 - Đơn hàng không ở trạng thái 'Mới tạo'):
-- Đơn hàng thật #11 (của Khách #2, tiền hàng 25.490.000đ) đang ở trạng thái 'Đang chuẩn bị'
SELECT '1.8 Vi phạm RB7: Áp phiếu cho Đơn #11 đang ở trạng thái Đang chuẩn bị (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
-- [Ghép] Câu sai dưới đây đã được mở ra, mong đợi lỗi SQLSTATE 45000:
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (11, 'CPS-GIAM500K');


-- =====================================================================
-- PHẦN 2: KIỂM THỬ TRIGGER RB8 TRÊN BẢNG DANH_GIA
--   (trg_DanhGia_Insert & trg_DanhGia_Update)
--   Sử dụng lịch sử mua hàng có thật trong CSDL:
--   - Khách #2 (Trần Thanh Bình) đã mua SP #9 (iPad Air M2) trong Đơn #8 ('Hoàn tất'), chưa đánh giá SP #9.
--   - Khách #2 chưa từng mua SP #4 (Samsung Galaxy S25 Ultra).
--   - Khách #2 có đặt SP #8 (MacBook Air M3) trong Đơn #11 nhưng đơn đang 'Đang chuẩn bị' (chưa Hoàn tất).
--   - Khách #4 (Phạm Quốc Dũng) có đặt SP #2 (iPhone 15) trong Đơn #9 nhưng đơn 'Đã hủy'.
-- =====================================================================

-- Ca 2.1 (HỢP LỆ): Khách #2 đánh giá SP #9 đã mua trong Đơn #8 ('Hoàn tất')
SELECT '2.1 Hợp lệ RB8: Khách #2 đánh giá SP #9 đã mua trong Đơn hoàn tất #8 (Kỳ vọng: Thành công)' AS TestCase;
INSERT INTO DANH_GIA (SoSao, NoiDung, MaTK_KhachHang, MaSanPham)
VALUES (5, 'iPad Air M2 màn hình đẹp, pin khỏe, dùng học tập và làm việc rất mượt!', 2, 9);

SELECT MaDanhGia, SoSao, NoiDung, TrangThaiHienThi, MaTK_KhachHang, MaSanPham
FROM DANH_GIA WHERE MaTK_KhachHang = 2 AND MaSanPham = 9;

-- Ca 2.2 (VI PHẠM RB8 - Khách chưa từng mua sản phẩm):
-- Khách #2 đánh giá SP #4 (Samsung Galaxy S25 Ultra) mà khách #2 chưa từng mua
SELECT '2.2 Vi phạm RB8: Khách #2 đánh giá SP #4 chưa từng mua (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
-- [Ghép] Câu sai dưới đây đã được mở ra, mong đợi lỗi SQLSTATE 45000:
INSERT INTO DANH_GIA (SoSao, NoiDung, MaTK_KhachHang, MaSanPham) VALUES (1, 'Chưa mua nhưng vào đánh giá', 2, 4);

-- Ca 2.3 (VI PHẠM RB8 - Khách có đặt mua nhưng đơn hàng CHƯA Hoàn tất):
-- Khách #2 có mua SP #8 trong Đơn #11, nhưng Đơn #11 đang ở trạng thái 'Đang chuẩn bị'
SELECT '2.3 Vi phạm RB8: Khách #2 đánh giá SP #8 thuộc Đơn #11 chưa Hoàn tất (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
-- [Ghép] Câu sai dưới đây đã được mở ra, mong đợi lỗi SQLSTATE 45000:
INSERT INTO DANH_GIA (SoSao, NoiDung, MaTK_KhachHang, MaSanPham) VALUES (5, 'Đơn đang chuẩn bị chưa hoàn tất', 2, 8);

-- Ca 2.4 (VI PHẠM RB8 - Khách có đặt mua nhưng đơn hàng ĐÃ HỦY):
-- Khách #4 có đặt SP #2 trong Đơn #9, nhưng Đơn #9 có trạng thái 'Đã hủy'
SELECT '2.4 Vi phạm RB8: Khách #4 đánh giá SP #2 thuộc Đơn #9 đã hủy (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
-- [Ghép] Câu sai dưới đây đã được mở ra, mong đợi lỗi SQLSTATE 45000:
INSERT INTO DANH_GIA (SoSao, NoiDung, MaTK_KhachHang, MaSanPham) VALUES (3, 'Đơn đã hủy nhưng vẫn đánh giá', 4, 2);

-- Ca 2.5 (VI PHẠM RB8 KHI UPDATE - Sửa đánh giá sang sản phẩm khách chưa mua hoàn tất):
SELECT '2.5 Vi phạm RB8 khi UPDATE: Đổi MaSanPham của đánh giá sang SP #4 chưa mua (Kỳ vọng: Báo lỗi 45000)' AS TestCase;
-- [Ghép] Câu sai dưới đây đã được mở ra, mong đợi lỗi SQLSTATE 45000:
UPDATE DANH_GIA SET MaSanPham = 4 WHERE MaTK_KhachHang = 2 AND MaSanPham = 9;

-- Ca 2.6 (HỢP LỆ KHI UPDATE - Sửa số sao và nội dung đánh giá):
SELECT '2.6 Hợp lệ khi UPDATE: Sửa số sao và nội dung đánh giá của Khách #2 cho SP #9 (Kỳ vọng: Thành công)' AS TestCase;
UPDATE DANH_GIA
   SET SoSao = 4, NoiDung = 'Dùng 1 tuần thấy rất ổn, màn hình sắc nét.'
 WHERE MaTK_KhachHang = 2 AND MaSanPham = 9;

SELECT MaDanhGia, SoSao, NoiDung, MaTK_KhachHang, MaSanPham
FROM DANH_GIA WHERE MaTK_KhachHang = 2 AND MaSanPham = 9;

ROLLBACK;
