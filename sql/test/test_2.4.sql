-- Kiểm thử 2.4: fn_TonKhoKhaDung, fn_TinhTienGiamPhieu. Chạy sau BTL2_L10_Nhom07.sql.
-- Workbench: bật Query > Continue on SQL Script Error để chạy hết file.
SET NAMES utf8mb4;
USE cellphones_btl2;

-- A1 [ĐÚNG] Tồn khả dụng sản phẩm #1 ở các cửa hàng đang hoạt động: 14 + 8 + 10 + 0 = 32.
-- B1 [ĐÚNG] Phiếu CPS-SMEM5 giảm 5%, tối đa 1.000.000, đơn 15.570.000: 778.500.
-- B2 [ĐÚNG] Khách hạng S-VIP dùng phiếu CPS-NEW300 chỉ dành cho hạng 1, 2: 0.
SELECT fn_TonKhoKhaDung(1)                             AS A1_TonKhaDung,
       fn_TinhTienGiamPhieu('CPS-SMEM5', 2, 15570000)  AS B1_TienGiam,
       fn_TinhTienGiamPhieu('CPS-NEW300', 1, 5000000)  AS B2_TienGiam;

-- A2 [SAI] Sản phẩm không tồn tại.
SELECT 'A2 | Sản phẩm không tồn tại' AS CaKiemThu;
SET @TonKho = fn_TonKhoKhaDung(9999);
