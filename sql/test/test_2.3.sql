-- Kiểm thử 2.3: sp_TimSanPhamConHang, sp_ThongKeDoanhThuCuaHang. Chạy sau BTL2_L10_Nhom07.sql.
-- Workbench: bật Query > Continue on SQL Script Error để chạy hết file.
SET NAMES utf8mb4;
USE cellphones_btl2;

-- 2.3a [ĐÚNG] Lọc theo từ khóa, hãng, cửa hàng và khoảng giá.
SELECT '2.3a | iPhone Apple còn hàng tại cửa hàng 1' AS CaKiemThu;
CALL sp_TimSanPhamConHang('iPhone', 'Apple', 1, 10000000, 50000000);

-- 2.3b [ĐÚNG] Lọc tỉnh và lọc nhóm cửa hàng có doanh thu đạt ngưỡng.
SELECT '2.3b | TP. Hồ Chí Minh đạt doanh thu tối thiểu' AS CaKiemThu;
CALL sp_ThongKeDoanhThuCuaHang('2025-01-01', '2026-12-31', 'TP. Hồ Chí Minh', 10000000);

-- Ca lỗi đặt cuối để các ca hợp lệ chạy được khi Workbench dừng ở lỗi.
SELECT '2.3a | Sai thứ tự khoảng giá' AS CaKiemThu;
CALL sp_TimSanPhamConHang(NULL, NULL, NULL, 20000000, 10000000);
