-- Kiểm thử 2.2.1: trigger bảo hành (RB12). Chạy sau BTL2_L10_Nhom07.sql.
-- Workbench: bật Query > Continue on SQL Script Error để chạy hết file. Cả file ROLLBACK ở cuối.
SET NAMES utf8mb4;
USE cellphones_btl2;
START TRANSACTION;

-- T1 [ĐÚNG] Thêm bảo hành củ sạc đơn 8, nhập sai ngày hết hạn: trigger tự tính lại (+18 tháng).
SELECT 'T1 | Thêm bảo hành, ngày hết hạn tự tính' AS CaKiemThu;
INSERT INTO BAO_HANH (SerialIMEI, LoaiBaoHanh, NgayBatDau, NgayHetHan, MaDon, SoDong)
VALUES ('ANK20W-TEST-0001', 'Chính hãng', '2026-06-17', '2000-01-01', 8, 2);
SELECT SerialIMEI, NgayBatDau, NgayHetHan FROM BAO_HANH WHERE SerialIMEI = 'ANK20W-TEST-0001';

-- T2 [SAI] Đơn 11 chưa hoàn tất.
SELECT 'T2 | Đơn chưa hoàn tất' AS CaKiemThu;
INSERT INTO BAO_HANH (SerialIMEI, LoaiBaoHanh, NgayBatDau, NgayHetHan, MaDon, SoDong)
VALUES ('C02TEST00011', 'Chính hãng', '2026-11-17', '2026-11-18', 11, 1);

-- T3 [SAI] Tiếp nhận máy đã hết hạn bảo hành.
SELECT 'T3 | Tiếp nhận máy hết hạn' AS CaKiemThu;
UPDATE BAO_HANH SET TrangThai = 'Đã tiếp nhận', MaTK_NVTiepNhan = 11 WHERE MaBaoHanh = 1;

ROLLBACK;
