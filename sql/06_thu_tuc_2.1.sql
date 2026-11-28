-- =====================================================================
-- 2.1 THỦ TỤC THÊM / SỬA / XÓA TRÊN BẢNG SAN_PHAM
-- Người thực hiện: Hồ Lê Ngọc Quang
-- =====================================================================
SET NAMES utf8mb4;
USE cellphones_btl2;

-- =====================================================================
-- 2.1 THỦ TỤC THÊM / SỬA / XÓA TRÊN BẢNG SAN_PHAM          (Quang)
--   sp_KiemTraSanPham : kiểm tra dữ liệu, dùng chung cho thêm và sửa
--   sp_ThemSanPham    : thêm sản phẩm mới
--   sp_SuaSanPham     : sửa thông tin sản phẩm
--   sp_XoaSanPham     : xóa sản phẩm nhập nhầm (chưa phát sinh giao dịch)
-- Chạy trên database cellphones_btl2 (schema.sql của Phúc).
-- Mọi lỗi báo bằng SIGNAL SQLSTATE '45000' kèm câu tiếng Việt nói rõ sai gì.
-- Giá hiển thị trong câu lỗi theo dạng 25.000.000.
-- Tham số chuỗi khai báo rộng hơn cột để thủ tục tự báo "quá dài" bằng câu
-- dễ hiểu, thay vì MySQL báo lỗi Data too long chung chung.
-- =====================================================================
-- ---------------------------------------------------------------------
-- sp_KiemTraSanPham
-- p_MaSanPham = NULL khi thêm mới; khi sửa là mã sản phẩm đang sửa
-- (để không tự báo trùng với chính nó).
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_KiemTraSanPham;
DELIMITER $$
CREATE PROCEDURE sp_KiemTraSanPham(
    IN p_MaSanPham       INT,
    IN p_MaSKU           VARCHAR(255),
    IN p_TenHienThi      VARCHAR(255),
    IN p_ThuongHieu      VARCHAR(255),
    IN p_DongMay         VARCHAR(255),
    IN p_Mau             VARCHAR(255),
    IN p_DungLuong       VARCHAR(255),
    IN p_CauHinh         VARCHAR(255),
    IN p_GiaNiemYet      DECIMAL(15,0),
    IN p_GiaBan          DECIMAL(15,0),
    IN p_ThoiGianBaoHanh INT,
    IN p_TinhTrang       VARCHAR(255),
    IN p_MaDanhMuc       INT
)
BEGIN
    DECLARE v_msg       VARCHAR(255);
    DECLARE v_trung     INT;
    DECLARE v_trangThai VARCHAR(20);
    DECLARE v_tenDM     VARCHAR(100);

    -- Tên sản phẩm
    IF p_TenHienThi IS NULL OR TRIM(p_TenHienThi) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tên sản phẩm không được để trống';
    END IF;
    IF CHAR_LENGTH(TRIM(p_TenHienThi)) > 150 THEN
        SET v_msg = CONCAT('Tên sản phẩm dài ', CHAR_LENGTH(TRIM(p_TenHienThi)), ' ký tự, tối đa 150 ký tự');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Mã SKU: bắt buộc, tối đa 30 ký tự, đúng định dạng, chưa có ở sản phẩm khác
    IF p_MaSKU IS NULL OR TRIM(p_MaSKU) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Mã SKU không được để trống';
    END IF;
    IF CHAR_LENGTH(TRIM(p_MaSKU)) > 30 THEN
        SET v_msg = CONCAT('Mã SKU dài ', CHAR_LENGTH(TRIM(p_MaSKU)), ' ký tự, tối đa 30 ký tự');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF NOT REGEXP_LIKE(TRIM(p_MaSKU), '^[A-Z0-9-]+$', 'c') THEN
        SET v_msg = CONCAT('Mã SKU "', TRIM(p_MaSKU), '" chỉ được gồm chữ in hoa, chữ số và dấu gạch ngang');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    SELECT MaSanPham INTO v_trung
    FROM SAN_PHAM
    WHERE MaSKU = TRIM(p_MaSKU)
      AND (p_MaSanPham IS NULL OR MaSanPham <> p_MaSanPham)
    LIMIT 1;
    IF v_trung IS NOT NULL THEN
        SET v_msg = CONCAT('Mã SKU "', TRIM(p_MaSKU), '" đã được dùng cho sản phẩm #', v_trung);
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Các thuộc tính xác định phiên bản máy: bắt buộc và không quá độ dài cột
    IF p_ThuongHieu IS NULL OR TRIM(p_ThuongHieu) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Thương hiệu không được để trống';
    END IF;
    IF CHAR_LENGTH(TRIM(p_ThuongHieu)) > 50 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Thương hiệu tối đa 50 ký tự';
    END IF;
    IF p_DongMay IS NULL OR TRIM(p_DongMay) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dòng máy không được để trống';
    END IF;
    IF CHAR_LENGTH(TRIM(p_DongMay)) > 100 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dòng máy tối đa 100 ký tự';
    END IF;
    IF p_Mau IS NULL OR TRIM(p_Mau) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Màu không được để trống';
    END IF;
    IF CHAR_LENGTH(TRIM(p_Mau)) > 50 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Màu tối đa 50 ký tự';
    END IF;
    IF p_DungLuong IS NULL OR TRIM(p_DungLuong) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dung lượng không được để trống (phụ kiện ghi "Không áp dụng")';
    END IF;
    IF CHAR_LENGTH(TRIM(p_DungLuong)) > 30 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dung lượng tối đa 30 ký tự';
    END IF;
    IF p_CauHinh IS NULL OR TRIM(p_CauHinh) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cấu hình không được để trống (ví dụ "8GB RAM")';
    END IF;
    IF CHAR_LENGTH(TRIM(p_CauHinh)) > 50 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cấu hình tối đa 50 ký tự';
    END IF;

    -- Danh mục phải tồn tại và đang hiển thị
    IF p_MaDanhMuc IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Phải chọn danh mục cho sản phẩm';
    END IF;
    SELECT TrangThai, Ten INTO v_trangThai, v_tenDM FROM DANH_MUC WHERE MaDanhMuc = p_MaDanhMuc;
    IF v_trangThai IS NULL THEN
        SET v_msg = CONCAT('Danh mục #', p_MaDanhMuc, ' không tồn tại');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF v_trangThai = 'Ẩn' THEN
        SET v_msg = CONCAT('Danh mục "', LEFT(v_tenDM, 40), '" đang bị ẩn, không đưa sản phẩm vào được');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Giá: niêm yết > 0, 0 < giá bán <= niêm yết
    IF p_GiaNiemYet IS NULL OR p_GiaNiemYet <= 0 THEN
        SET v_msg = CONCAT('Giá niêm yết phải lớn hơn 0 (đang nhập ', IFNULL(FORMAT(p_GiaNiemYet, 0, 'de_DE'), 'trống'), ')');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF p_GiaBan IS NULL OR p_GiaBan <= 0 THEN
        SET v_msg = CONCAT('Giá bán phải lớn hơn 0 (đang nhập ', IFNULL(FORMAT(p_GiaBan, 0, 'de_DE'), 'trống'), ')');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF p_GiaBan > p_GiaNiemYet THEN
        SET v_msg = CONCAT('Giá bán ', FORMAT(p_GiaBan, 0, 'de_DE'),
                           ' không được lớn hơn giá niêm yết ', FORMAT(p_GiaNiemYet, 0, 'de_DE'));
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Bảo hành (tháng) không âm
    IF p_ThoiGianBaoHanh IS NULL OR p_ThoiGianBaoHanh < 0 THEN
        SET v_msg = CONCAT('Thời gian bảo hành không được âm (đang nhập ', IFNULL(p_ThoiGianBaoHanh, 'trống'), ' tháng)');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Tình trạng máy: Mới hoặc Cũ
    IF p_TinhTrang IS NULL OR p_TinhTrang NOT IN ('Mới', 'Cũ') THEN
        SET v_msg = CONCAT('Tình trạng "', LEFT(IFNULL(p_TinhTrang, ''), 30), '" không hợp lệ, chỉ nhận: Mới, Cũ');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Không trùng phiên bản (RB15): cùng thương hiệu, dòng máy, màu, dung lượng, cấu hình, tình trạng
    SET v_trung = NULL;
    SELECT MaSanPham INTO v_trung
    FROM SAN_PHAM
    WHERE ThuongHieu = TRIM(p_ThuongHieu)
      AND DongMay    = TRIM(p_DongMay)
      AND Mau        = TRIM(p_Mau)
      AND DungLuong  = TRIM(p_DungLuong)
      AND CauHinh    = TRIM(p_CauHinh)
      AND TinhTrang  = p_TinhTrang
      AND (p_MaSanPham IS NULL OR MaSanPham <> p_MaSanPham)
    LIMIT 1;
    IF v_trung IS NOT NULL THEN
        SET v_msg = CONCAT('Phiên bản này đã có ở sản phẩm #', v_trung,
                           ' (cùng thương hiệu, dòng máy, màu, dung lượng, cấu hình, tình trạng)');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- sp_ThemSanPham: kiểm tra rồi thêm, trả về mã sản phẩm vừa tạo.
-- Sản phẩm mới luôn ở trạng thái 'Đang kinh doanh'.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_ThemSanPham;
DELIMITER $$
CREATE PROCEDURE sp_ThemSanPham(
    IN p_MaSKU           VARCHAR(255),
    IN p_TenHienThi      VARCHAR(255),
    IN p_ThuongHieu      VARCHAR(255),
    IN p_DongMay         VARCHAR(255),
    IN p_Mau             VARCHAR(255),
    IN p_DungLuong       VARCHAR(255),
    IN p_CauHinh         VARCHAR(255),
    IN p_TinhTrang       VARCHAR(255),
    IN p_GiaNiemYet      DECIMAL(15,0),
    IN p_GiaBan          DECIMAL(15,0),
    IN p_ThoiGianBaoHanh INT,
    IN p_MoTa            TEXT,
    IN p_MaDanhMuc       INT
)
BEGIN
    CALL sp_KiemTraSanPham(NULL, p_MaSKU, p_TenHienThi, p_ThuongHieu, p_DongMay, p_Mau,
                           p_DungLuong, p_CauHinh, p_GiaNiemYet, p_GiaBan,
                           p_ThoiGianBaoHanh, p_TinhTrang, p_MaDanhMuc);

    INSERT INTO SAN_PHAM (MaSKU, TenHienThi, ThuongHieu, DongMay, Mau, DungLuong, CauHinh, TinhTrang,
                          GiaNiemYet, GiaBan, ThoiGianBaoHanh, MoTa, TrangThaiKinhDoanh, MaDanhMuc)
    VALUES (TRIM(p_MaSKU), TRIM(p_TenHienThi), TRIM(p_ThuongHieu), TRIM(p_DongMay), TRIM(p_Mau),
            TRIM(p_DungLuong), TRIM(p_CauHinh), IF(p_TinhTrang = 'Cũ', 'Cũ', 'Mới'), p_GiaNiemYet, p_GiaBan, p_ThoiGianBaoHanh,
            p_MoTa, 'Đang kinh doanh', p_MaDanhMuc);

    SELECT LAST_INSERT_ID() AS MaSanPham,
           CONCAT('Đã thêm sản phẩm "', TRIM(p_TenHienThi), '"') AS ThongBao;
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- sp_SuaSanPham: sản phẩm phải tồn tại, kiểm tra như khi thêm,
-- và cho phép đổi trạng thái kinh doanh (dùng khi muốn ngừng bán
-- một sản phẩm đã có giao dịch thay vì xóa).
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_SuaSanPham;
DELIMITER $$
CREATE PROCEDURE sp_SuaSanPham(
    IN p_MaSanPham          INT,
    IN p_MaSKU              VARCHAR(255),
    IN p_TenHienThi         VARCHAR(255),
    IN p_ThuongHieu         VARCHAR(255),
    IN p_DongMay            VARCHAR(255),
    IN p_Mau                VARCHAR(255),
    IN p_DungLuong          VARCHAR(255),
    IN p_CauHinh            VARCHAR(255),
    IN p_TinhTrang          VARCHAR(255),
    IN p_GiaNiemYet         DECIMAL(15,0),
    IN p_GiaBan             DECIMAL(15,0),
    IN p_ThoiGianBaoHanh    INT,
    IN p_MoTa               TEXT,
    IN p_TrangThaiKinhDoanh VARCHAR(255),
    IN p_MaDanhMuc          INT
)
BEGIN
    DECLARE v_msg VARCHAR(255);

    IF p_MaSanPham IS NULL OR NOT EXISTS (SELECT 1 FROM SAN_PHAM WHERE MaSanPham = p_MaSanPham) THEN
        SET v_msg = CONCAT('Không tìm thấy sản phẩm #', IFNULL(p_MaSanPham, '(trống)'), ' để sửa');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    IF p_TrangThaiKinhDoanh IS NULL OR p_TrangThaiKinhDoanh NOT IN ('Đang kinh doanh', 'Ngừng kinh doanh') THEN
        SET v_msg = CONCAT('Trạng thái kinh doanh "', LEFT(IFNULL(p_TrangThaiKinhDoanh, ''), 30),
                           '" không hợp lệ, chỉ nhận: Đang kinh doanh, Ngừng kinh doanh');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    CALL sp_KiemTraSanPham(p_MaSanPham, p_MaSKU, p_TenHienThi, p_ThuongHieu, p_DongMay, p_Mau,
                           p_DungLuong, p_CauHinh, p_GiaNiemYet, p_GiaBan,
                           p_ThoiGianBaoHanh, p_TinhTrang, p_MaDanhMuc);

    UPDATE SAN_PHAM
    SET MaSKU              = TRIM(p_MaSKU),
        TenHienThi         = TRIM(p_TenHienThi),
        ThuongHieu         = TRIM(p_ThuongHieu),
        DongMay            = TRIM(p_DongMay),
        Mau                = TRIM(p_Mau),
        DungLuong          = TRIM(p_DungLuong),
        CauHinh            = TRIM(p_CauHinh),
        TinhTrang          = IF(p_TinhTrang = 'Cũ', 'Cũ', 'Mới'),
        GiaNiemYet         = p_GiaNiemYet,
        GiaBan             = p_GiaBan,
        ThoiGianBaoHanh    = p_ThoiGianBaoHanh,
        MoTa               = p_MoTa,
        TrangThaiKinhDoanh = IF(p_TrangThaiKinhDoanh = 'Ngừng kinh doanh', 'Ngừng kinh doanh', 'Đang kinh doanh'),
        MaDanhMuc          = p_MaDanhMuc
    WHERE MaSanPham = p_MaSanPham;

    SELECT p_MaSanPham AS MaSanPham,
           CONCAT('Đã cập nhật sản phẩm "', TRIM(p_TenHienThi), '"') AS ThongBao;
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- sp_XoaSanPham
-- Mục đích: gỡ sản phẩm nhập nhầm (sai SKU, tạo trùng...) khi nó CHƯA
-- phát sinh giao dịch nào. Được xóa khi: chưa nằm trong đơn hàng nào,
-- không nằm trong giỏ hàng nào, chưa có đánh giá và không còn máy tồn kho.
-- Sản phẩm đã bán thì phải giữ lại để đơn hàng, bảo hành, doanh thu cũ
-- còn tra cứu được -> báo lỗi và gợi ý chuyển sang 'Ngừng kinh doanh'.
-- Khi xóa được: xóa luôn ảnh và các dòng tồn kho bằng 0 của sản phẩm.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_XoaSanPham;
DELIMITER $$
CREATE PROCEDURE sp_XoaSanPham(IN p_MaSanPham INT)
BEGIN
    DECLARE v_msg  VARCHAR(255);
    DECLARE v_ten  VARCHAR(150);
    DECLARE v_dem  INT;

    SELECT TenHienThi INTO v_ten FROM SAN_PHAM WHERE MaSanPham = p_MaSanPham;
    IF v_ten IS NULL THEN
        SET v_msg = CONCAT('Không tìm thấy sản phẩm #', IFNULL(p_MaSanPham, '(trống)'), ' để xóa');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    SELECT COUNT(DISTINCT MaDon) INTO v_dem FROM CHI_TIET_DON_HANG WHERE MaSanPham = p_MaSanPham;
    IF v_dem > 0 THEN
        SET v_msg = CONCAT('Sản phẩm #', p_MaSanPham, ' đã có trong ', v_dem,
                           ' đơn hàng nên không xóa được. Hãy chuyển sang Ngừng kinh doanh');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    SELECT COUNT(*) INTO v_dem FROM MUC_GIO_HANG WHERE MaSanPham = p_MaSanPham;
    IF v_dem > 0 THEN
        SET v_msg = CONCAT('Sản phẩm #', p_MaSanPham, ' đang nằm trong ', v_dem,
                           ' giỏ hàng của khách nên không xóa được');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    SELECT COUNT(*) INTO v_dem FROM DANH_GIA WHERE MaSanPham = p_MaSanPham;
    IF v_dem > 0 THEN
        SET v_msg = CONCAT('Sản phẩm #', p_MaSanPham, ' đã có ', v_dem,
                           ' đánh giá của khách nên không xóa được. Hãy chuyển sang Ngừng kinh doanh');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    SELECT IFNULL(SUM(SoLuongCo), 0) INTO v_dem FROM TON_KHO WHERE MaSanPham = p_MaSanPham;
    IF v_dem > 0 THEN
        SET v_msg = CONCAT('Sản phẩm #', p_MaSanPham, ' còn ', v_dem,
                           ' máy trong kho các cửa hàng nên không xóa được');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    DELETE FROM TON_KHO      WHERE MaSanPham = p_MaSanPham;
    DELETE FROM ANH_SAN_PHAM WHERE MaSanPham = p_MaSanPham;
    DELETE FROM SAN_PHAM     WHERE MaSanPham = p_MaSanPham;

    SELECT p_MaSanPham AS MaSanPham,
           CONCAT('Đã xóa sản phẩm "', v_ten, '"') AS ThongBao;
END$$
DELIMITER ;
