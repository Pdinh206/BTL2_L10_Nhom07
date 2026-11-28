-- =====================================================================
-- TEST 2.1 – sp_ThemSanPham, sp_SuaSanPham, sp_XoaSanPham      (Quang)
-- Dùng dữ liệu mẫu trong schema.sql của Phúc (database cellphones_btl2).
-- Chạy sau: schema + dữ liệu mẫu -> 2.1.sql.
--
-- MySQL Workbench mặc định dừng ở lỗi đầu tiên. Để chạy hết file:
--   menu Query -> bật "Continue on SQL Script Error", rồi Execute (Ctrl+Shift+Enter).
-- Hoặc chạy từng ca: đặt con trỏ vào câu CALL rồi Ctrl+Enter.
-- Dòng lệnh: mysql --force -u <user> -p < test_2.1.sql
--
-- Cả file nằm trong 1 giao dịch và ROLLBACK ở cuối, không làm đổi dữ liệu mẫu.
-- =====================================================================
USE cellphones_btl2;
SET NAMES utf8mb4;
START TRANSACTION;

-- =================== sp_ThemSanPham ===================
SELECT 'T1 Thêm hợp lệ: Galaxy Z Flip7 vào danh mục Samsung (mong đợi: thành công, trả mã sản phẩm)' AS TestCase;
CALL sp_ThemSanPham('SS-ZFLIP7-256-XANH', 'Samsung Galaxy Z Flip7 12GB 256GB Xanh Navy', 'Samsung', 'Galaxy Z Flip7',
                    'Xanh Navy', '256GB', '12GB RAM', 'Mới', 28990000, 26990000, 12,
                    'Màn hình gập 6.9 inch, màn hình ngoài 4.1 inch', 6);
SET @spMoi := (SELECT MaSanPham FROM SAN_PHAM WHERE MaSKU = 'SS-ZFLIP7-256-XANH');

SELECT 'T2 Tên rỗng (mong đợi lỗi: Tên sản phẩm không được để trống)' AS TestCase;
CALL sp_ThemSanPham('IP15-256-HONG', '   ', 'Apple', 'iPhone 15', 'Hồng', '256GB', '6GB RAM', 'Mới', 25990000, 24490000, 12, NULL, 5);

SELECT 'T3 SKU sai định dạng (mong đợi lỗi: chỉ được gồm chữ in hoa, chữ số và dấu gạch ngang)' AS TestCase;
CALL sp_ThemSanPham('ip15 256 hong', 'iPhone 15 256GB Hồng', 'Apple', 'iPhone 15', 'Hồng', '256GB', '6GB RAM', 'Mới', 25990000, 24490000, 12, NULL, 5);

SELECT 'T4 SKU dài quá 30 ký tự (mong đợi lỗi: Mã SKU dài 33 ký tự, tối đa 30 ký tự)' AS TestCase;
CALL sp_ThemSanPham('IP15-256-HONG-CHINH-HANG-VN-A-NEW', 'iPhone 15 256GB Hồng', 'Apple', 'iPhone 15', 'Hồng', '256GB', '6GB RAM', 'Mới', 25990000, 24490000, 12, NULL, 5);

SELECT 'T5 SKU trùng sản phẩm #2 iPhone 15 128GB Đen (mong đợi lỗi: đã được dùng cho sản phẩm #2)' AS TestCase;
CALL sp_ThemSanPham('IP15-128-DEN', 'iPhone 15 256GB Hồng', 'Apple', 'iPhone 15', 'Hồng', '256GB', '6GB RAM', 'Mới', 25990000, 24490000, 12, NULL, 5);

SELECT 'T6 Danh mục không tồn tại (mong đợi lỗi: Danh mục #99 không tồn tại)' AS TestCase;
CALL sp_ThemSanPham('IP15-256-HONG', 'iPhone 15 256GB Hồng', 'Apple', 'iPhone 15', 'Hồng', '256GB', '6GB RAM', 'Mới', 25990000, 24490000, 12, NULL, 99);

SELECT 'T7 Danh mục đang ẩn (mong đợi lỗi: Danh mục "Ốp lưng" đang bị ẩn)' AS TestCase;
UPDATE DANH_MUC SET TrangThai = 'Ẩn' WHERE MaDanhMuc = 13;
CALL sp_ThemSanPham('OP-IP15-SILICON', 'Ốp lưng iPhone 15 Silicone MagSafe', 'Apple', 'Silicone Case iPhone 15', 'Hồng',
                    'Không áp dụng', 'MagSafe', 'Mới', 1290000, 990000, 6, NULL, 13);
UPDATE DANH_MUC SET TrangThai = 'Hiển thị' WHERE MaDanhMuc = 13;

SELECT 'T8 Giá niêm yết bằng 0 (mong đợi lỗi: Giá niêm yết phải lớn hơn 0)' AS TestCase;
CALL sp_ThemSanPham('IP15-256-HONG', 'iPhone 15 256GB Hồng', 'Apple', 'iPhone 15', 'Hồng', '256GB', '6GB RAM', 'Mới', 0, 24490000, 12, NULL, 5);

SELECT 'T9 Giá bán lớn hơn giá niêm yết (mong đợi lỗi: Giá bán 25.000.000 không được lớn hơn giá niêm yết 22.990.000)' AS TestCase;
CALL sp_ThemSanPham('IP15-256-HONG', 'iPhone 15 256GB Hồng', 'Apple', 'iPhone 15', 'Hồng', '256GB', '6GB RAM', 'Mới', 22990000, 25000000, 12, NULL, 5);

SELECT 'T10 Bảo hành âm (mong đợi lỗi: Thời gian bảo hành không được âm)' AS TestCase;
CALL sp_ThemSanPham('IP15-256-HONG', 'iPhone 15 256GB Hồng', 'Apple', 'iPhone 15', 'Hồng', '256GB', '6GB RAM', 'Mới', 25990000, 24490000, -3, NULL, 5);

SELECT 'T11 Tình trạng không hợp lệ (mong đợi lỗi: Tình trạng "Like new" không hợp lệ, chỉ nhận: Mới, Cũ)' AS TestCase;
CALL sp_ThemSanPham('IP15-256-HONG', 'iPhone 15 256GB Hồng', 'Apple', 'iPhone 15', 'Hồng', '256GB', '6GB RAM', 'Like new', 25990000, 24490000, 12, NULL, 5);

SELECT 'T12 Trùng phiên bản với sản phẩm #2 nhưng khác SKU (mong đợi lỗi: Phiên bản này đã có ở sản phẩm #2)' AS TestCase;
CALL sp_ThemSanPham('IP15-128-DEN-NEW', 'iPhone 15 128GB Đen (nhập lại)', 'Apple', 'iPhone 15', 'Đen', '128GB', '6GB RAM', 'Mới', 22990000, 21490000, 12, NULL, 5);

SELECT 'T13 Cùng máy như #2 nhưng tình trạng Cũ (mong đợi: thành công, vì là phiên bản khác)' AS TestCase;
CALL sp_ThemSanPham('IP15-128-DEN-CU', 'iPhone 15 128GB Đen (Cũ đẹp)', 'Apple', 'iPhone 15', 'Đen', '128GB', '6GB RAM', 'Cũ', 22990000, 15490000, 6, NULL, 5);

SELECT 'T14 Gõ tình trạng chữ thường "cũ" (mong đợi: thành công, lưu đúng là "Cũ")' AS TestCase;
CALL sp_ThemSanPham('SS-S25U-256-XAM-CU', 'Samsung Galaxy S25 Ultra 256GB Xám Titan (Cũ đẹp)', 'Samsung', 'Galaxy S25 Ultra', 'Xám Titan', '256GB', '12GB RAM', 'cũ', 33380000, 21990000, 6, NULL, 6);
SELECT MaSKU, TinhTrang FROM SAN_PHAM WHERE MaSKU = 'SS-S25U-256-XAM-CU';

-- =================== sp_SuaSanPham ===================
SELECT 'S1 Sửa hợp lệ: giảm giá bán Galaxy A56 (#5) từ 8.990.000 xuống 8.490.000 (mong đợi: thành công)' AS TestCase;
CALL sp_SuaSanPham(5, 'SS-A56-128-DEN', 'Samsung Galaxy A56 5G 8GB 128GB Đen', 'Samsung', 'Galaxy A56 5G', 'Đen', '128GB', '8GB RAM', 'Mới',
                   9990000, 8490000, 12, 'Exynos 1580, màn hình 6.7 inch Super AMOLED 120Hz, pin 5000mAh, sạc 45W', 'Đang kinh doanh', 6);
SELECT MaSanPham, GiaBan FROM SAN_PHAM WHERE MaSanPham = 5;

SELECT 'S2 Sửa sản phẩm không tồn tại (mong đợi lỗi: Không tìm thấy sản phẩm #999 để sửa)' AS TestCase;
CALL sp_SuaSanPham(999, 'X-1', 'X', 'Apple', 'X', 'Đen', '128GB', '8GB RAM', 'Mới', 1000, 1000, 12, NULL, 'Đang kinh doanh', 5);

SELECT 'S3 Đổi SKU của #5 thành SKU của #4 (mong đợi lỗi: Mã SKU "SS-S25U-256-XAM" đã được dùng cho sản phẩm #4)' AS TestCase;
CALL sp_SuaSanPham(5, 'SS-S25U-256-XAM', 'Samsung Galaxy A56 5G 8GB 128GB Đen', 'Samsung', 'Galaxy A56 5G', 'Đen', '128GB', '8GB RAM', 'Mới',
                   9990000, 8490000, 12, NULL, 'Đang kinh doanh', 6);

SELECT 'S4 Sửa #5 thành đúng phiên bản của #4 (mong đợi lỗi: Phiên bản này đã có ở sản phẩm #4)' AS TestCase;
CALL sp_SuaSanPham(5, 'SS-A56-128-DEN', 'Samsung Galaxy A56 5G 8GB 128GB Đen', 'Samsung', 'Galaxy S25 Ultra', 'Xám Titan', '256GB', '12GB RAM', 'Mới',
                   9990000, 8490000, 12, NULL, 'Đang kinh doanh', 6);

SELECT 'S5 Trạng thái kinh doanh sai (mong đợi lỗi: Trạng thái kinh doanh "Tạm ẩn" không hợp lệ)' AS TestCase;
CALL sp_SuaSanPham(5, 'SS-A56-128-DEN', 'Samsung Galaxy A56 5G 8GB 128GB Đen', 'Samsung', 'Galaxy A56 5G', 'Đen', '128GB', '8GB RAM', 'Mới',
                   9990000, 8490000, 12, NULL, 'Tạm ẩn', 6);

SELECT 'S6 Giá bán lớn hơn giá niêm yết khi sửa (mong đợi lỗi: Giá bán 10.490.000 không được lớn hơn giá niêm yết 9.990.000)' AS TestCase;
CALL sp_SuaSanPham(5, 'SS-A56-128-DEN', 'Samsung Galaxy A56 5G 8GB 128GB Đen', 'Samsung', 'Galaxy A56 5G', 'Đen', '128GB', '8GB RAM', 'Mới',
                   9990000, 10490000, 12, NULL, 'Đang kinh doanh', 6);

SELECT 'S7 Mở bán lại Galaxy S24 FE (#12) đang Ngừng kinh doanh (mong đợi: thành công)' AS TestCase;
CALL sp_SuaSanPham(12, 'SS-S24FE-128-XANH', 'Samsung Galaxy S24 FE 5G 8GB 128GB Xanh dương', 'Samsung', 'Galaxy S24 FE', 'Xanh dương', '128GB', '8GB RAM', 'Mới',
                   16690000, 10990000, 12, 'Exynos 2400e, màn hình 6.7 inch Dynamic AMOLED 2X, camera 50MP', 'Đang kinh doanh', 6);
SELECT MaSanPham, GiaBan, TrangThaiKinhDoanh FROM SAN_PHAM WHERE MaSanPham = 12;

-- =================== sp_XoaSanPham ===================
SELECT 'X1 Xóa iPhone 15 (#2) đã có trong đơn 1 và 9 (mong đợi lỗi: đã có trong 2 đơn hàng... Hãy chuyển sang Ngừng kinh doanh)' AS TestCase;
CALL sp_XoaSanPham(2);

SELECT 'X2 Xóa Redmi Note 14 (#6) chưa bán nhưng đang nằm trong giỏ 2 của khách An (mong đợi lỗi: đang nằm trong 1 giỏ hàng)' AS TestCase;
CALL sp_XoaSanPham(6);

SELECT 'X3 Xóa ốp lưng (#13) chưa bán, không trong giỏ, nhưng còn 10 cái ở cửa hàng 1 (mong đợi lỗi: còn 10 máy trong kho)' AS TestCase;
CALL sp_XoaSanPham(13);

SELECT 'X4 Xóa sản phẩm không tồn tại (mong đợi lỗi: Không tìm thấy sản phẩm #999 để xóa)' AS TestCase;
CALL sp_XoaSanPham(999);

SELECT 'X5 Xóa Z Flip7 vừa thêm ở T1 (nhập nhầm), có ảnh và dòng tồn kho = 0 (mong đợi: thành công)' AS TestCase;
INSERT INTO ANH_SAN_PHAM (MaSanPham, DiaChiAnh) VALUES (@spMoi, 'images/sanpham/ss-zflip7-256-xanh-1.jpg');
INSERT INTO TON_KHO (MaCuaHang, MaSanPham, SoLuongCo) VALUES (1, @spMoi, 0);
CALL sp_XoaSanPham(@spMoi);
SELECT COUNT(*) AS ConLaiSauKhiXoa FROM SAN_PHAM WHERE MaSanPham = @spMoi;

SELECT 'X6 Với sản phẩm đã bán, cách đúng là chuyển #2 sang Ngừng kinh doanh (mong đợi: thành công)' AS TestCase;
CALL sp_SuaSanPham(2, 'IP15-128-DEN', 'iPhone 15 128GB Đen', 'Apple', 'iPhone 15', 'Đen', '128GB', '6GB RAM', 'Mới',
                   22990000, 21490000, 12, 'Chip A16 Bionic, màn hình 6.1 inch Dynamic Island, camera 48MP, cổng USB-C', 'Ngừng kinh doanh', 5);
SELECT MaSanPham, TrangThaiKinhDoanh FROM SAN_PHAM WHERE MaSanPham = 2;

ROLLBACK;
