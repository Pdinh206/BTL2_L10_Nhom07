-- Chạy sau 2.3.sql trên dữ liệu mẫu của BTL2.
-- MySQL Workbench: chạy từng CALL [SAI] để quan sát lỗi 45000.
SET NAMES utf8mb4;
USE cellphones_btl2;

-- 2.3a [ĐÚNG] Toàn bộ sản phẩm theo giá, kể cả sản phẩm không có tồn kho.
SELECT '2.3a | Toàn bộ sản phẩm' AS CaKiemThu;
CALL sp_TimSanPhamConHang(NULL, NULL, NULL, NULL, NULL);

-- 2.3a [ĐÚNG] Lọc theo từ khóa, hãng, cửa hàng và khoảng giá.
SELECT '2.3a | iPhone Apple còn hàng tại cửa hàng 1' AS CaKiemThu;
CALL sp_TimSanPhamConHang('iPhone', 'Apple', 1, 10000000, 50000000);

-- 2.3b [ĐÚNG] Tổng hợp đơn hoàn tất của các cửa hàng, lấy cả ngày cuối.
SELECT '2.3b | Doanh thu theo cửa hàng' AS CaKiemThu;
CALL sp_ThongKeDoanhThuCuaHang('2025-01-01', '2026-12-31', NULL, 0);

-- 2.3b [ĐÚNG] Lọc tỉnh và lọc nhóm cửa hàng có doanh thu đạt ngưỡng.
SELECT '2.3b | TP. Hồ Chí Minh đạt doanh thu tối thiểu' AS CaKiemThu;
CALL sp_ThongKeDoanhThuCuaHang('2025-01-01', '2026-12-31', 'TP. Hồ Chí Minh', 10000000);

-- Các ca lỗi được đặt cuối để các ca hợp lệ chạy được khi Workbench dừng ở lỗi.
SELECT '2.3a | Sai thứ tự khoảng giá' AS CaKiemThu;
CALL sp_TimSanPhamConHang(NULL, NULL, NULL, 20000000, 10000000);

SELECT '2.3a | Giá âm' AS CaKiemThu;
CALL sp_TimSanPhamConHang(NULL, NULL, NULL, -1, NULL);

SELECT '2.3b | Sai thứ tự khoảng ngày' AS CaKiemThu;
CALL sp_ThongKeDoanhThuCuaHang('2026-12-31', '2025-01-01', NULL, 0);

SELECT '2.3b | Thiếu từ ngày' AS CaKiemThu;
CALL sp_ThongKeDoanhThuCuaHang(NULL, '2026-12-31', NULL, 0);

SELECT '2.3b | Doanh thu tối thiểu âm' AS CaKiemThu;
CALL sp_ThongKeDoanhThuCuaHang('2025-01-01', '2026-12-31', NULL, -1);
