-- Kiểm thử 2.1: sp_ThemSanPham, sp_SuaSanPham, sp_XoaSanPham. Chạy sau BTL2_L10_Nhom07.sql.
-- Workbench: bật Query > Continue on SQL Script Error để chạy hết file. Cả file ROLLBACK ở cuối.
SET NAMES utf8mb4;
USE cellphones_btl2;
START TRANSACTION;

-- T1 [ĐÚNG] Thêm Galaxy Z Flip7 vào danh mục Samsung.
SELECT 'T1 | Thêm sản phẩm hợp lệ' AS CaKiemThu;
CALL sp_ThemSanPham('SS-ZFLIP7-256-XANH', 'Samsung Galaxy Z Flip7 12GB 256GB Xanh Navy', 'Samsung', 'Galaxy Z Flip7',
     'Xanh Navy', '256GB', '12GB RAM', 'Mới', 28990000, 26990000, 12, 'Màn hình gập 6.9 inch', 6);

-- T2 [SAI] Giá bán lớn hơn giá niêm yết.
SELECT 'T2 | Giá bán > giá niêm yết' AS CaKiemThu;
CALL sp_ThemSanPham('IP15-256-HONG', 'iPhone 15 256GB Hồng', 'Apple', 'iPhone 15', 'Hồng', '256GB', '6GB RAM', 'Mới', 22990000, 25000000, 12, NULL, 5);

-- S1 [ĐÚNG] Giảm giá bán Galaxy A56 (#5) xuống 8.490.000.
SELECT 'S1 | Sửa giá bán hợp lệ' AS CaKiemThu;
CALL sp_SuaSanPham(5, 'SS-A56-128-DEN', 'Samsung Galaxy A56 5G 8GB 128GB Đen', 'Samsung', 'Galaxy A56 5G', 'Đen', '128GB', '8GB RAM', 'Mới',
     9990000, 8490000, 12, NULL, 'Đang kinh doanh', 6);

-- S2 [SAI] Đổi SKU của Galaxy A56 (#5) thành SKU đã có của Galaxy S25 Ultra (#4).
SELECT 'S2 | SKU trùng sản phẩm khác' AS CaKiemThu;
CALL sp_SuaSanPham(5, 'SS-S25U-256-XAM', 'Samsung Galaxy A56 5G 8GB 128GB Đen', 'Samsung', 'Galaxy A56 5G', 'Đen', '128GB', '8GB RAM', 'Mới',
     9990000, 8490000, 12, NULL, 'Đang kinh doanh', 6);

-- X1 [ĐÚNG] Xóa sản phẩm vừa thêm nhầm ở T1 (chưa có giao dịch).
SELECT 'X1 | Xóa sản phẩm chưa có giao dịch' AS CaKiemThu;
SET @spMoi := (SELECT MaSanPham FROM SAN_PHAM WHERE MaSKU = 'SS-ZFLIP7-256-XANH');
CALL sp_XoaSanPham(@spMoi);

-- X2 [SAI] Xóa iPhone 15 (#2) đã có trong đơn hàng.
SELECT 'X2 | Xóa sản phẩm đã bán' AS CaKiemThu;
CALL sp_XoaSanPham(2);

ROLLBACK;
