-- Kiểm thử 1.1: ràng buộc CHECK và trigger ràng buộc. Chạy sau BTL2_L10_Nhom07.sql.
-- Workbench: bật Query > Continue on SQL Script Error để chạy hết file. Cả file ROLLBACK ở cuối.
SET NAMES utf8mb4;
USE cellphones_btl2;
START TRANSACTION;

-- C1 [SAI] Giá bán lớn hơn giá niêm yết (CHECK).
SELECT 'C1 | Giá bán 40.000.000 > giá niêm yết 34.990.000' AS CaKiemThu;
UPDATE SAN_PHAM SET GiaBan = 40000000 WHERE MaSanPham = 1;

-- T1 [ĐÚNG] Xác nhận đơn 13: trigger giữ 1 AirPods ở cửa hàng 4 (RB1, RB2).
SELECT 'T1 | Xác nhận đơn 13, số giữ tăng từ 0 lên 1' AS CaKiemThu;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 13 WHERE MaDon = 13;
SELECT SoLuongCo, SoLuongGiu FROM TON_KHO WHERE MaCuaHang = 4 AND MaSanPham = 10;

-- T2 [SAI] Đơn đang chuẩn bị chuyển thẳng sang Hoàn tất (RB4).
SELECT 'T2 | Sai trình tự trạng thái đơn' AS CaKiemThu;
UPDATE DON_HANG SET TrangThaiXuLy = 'Hoàn tất' WHERE MaDon = 11;

ROLLBACK;
