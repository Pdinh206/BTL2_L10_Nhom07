-- =====================================================================
-- 1.1 TRIGGER RÀNG BUỘC: giao vận, tài khoản, danh mục, giỏ hàng (RB5, RB9, RB10)
-- Người thực hiện: Hồ Lê Ngọc Quang
-- =====================================================================
SET NAMES utf8mb4;
USE cellphones_btl2;

-- =====================================================================
-- 1.1 TRIGGER RÀNG BUỘC NGỮ NGHĨA (phần của Quang) – 7 trigger
--   RB5  : trg_GiaoVan_Insert, trg_GiaoVan_Update
--   (chuyên biệt hóa rời nhau) : trg_KhachHang_Insert, trg_NhanVien_Insert
--   RB10 : trg_DanhMuc_Update
--   RB9  : trg_GioHang_Insert, trg_GioHang_Update
-- Các ràng buộc này cần dữ liệu ở bảng khác hoặc cần duyệt nhiều dòng,
-- nên không viết được bằng CHECK trong câu lệnh tạo bảng.
-- =====================================================================
-- ---------------------------------------------------------------------
-- RB5 – Giao vận: chỉ tạo vận đơn cho đơn "Giao tận nơi"; thời điểm giao
-- dự kiến và giao thực tế không được sớm hơn lúc đặt đơn.
-- (Phần "chỉ có giao thực tế khi trạng thái là đã giao" làm bằng CHECK
-- trong bảng GIAO_VAN.)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_GiaoVan_Insert;
DELIMITER $$
CREATE TRIGGER trg_GiaoVan_Insert
BEFORE INSERT ON GIAO_VAN
FOR EACH ROW
BEGIN
    DECLARE v_hinhThuc VARCHAR(30);
    DECLARE v_ngayDat  DATETIME;
    DECLARE v_msg      VARCHAR(255);

    SELECT HinhThucNhanHang, ThoiDiemDat INTO v_hinhThuc, v_ngayDat
    FROM DON_HANG WHERE MaDon = NEW.MaDon;

    IF v_ngayDat IS NULL THEN
        SET v_msg = CONCAT('Đơn hàng #', IFNULL(NEW.MaDon, '(trống)'), ' không tồn tại nên không gắn vận đơn được');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    IF v_hinhThuc <> 'Giao tận nơi' THEN
        SET v_msg = CONCAT('Đơn #', NEW.MaDon, ' có hình thức "', v_hinhThuc,
                           '" nên không tạo vận đơn được, chỉ đơn Giao tận nơi mới có vận đơn');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF NEW.GiaoDuKien < v_ngayDat THEN
        SET v_msg = CONCAT('Ngày giao dự kiến ', DATE_FORMAT(NEW.GiaoDuKien, '%d/%m/%Y %H:%i'),
                           ' sớm hơn lúc đặt đơn ', DATE_FORMAT(v_ngayDat, '%d/%m/%Y %H:%i'));
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF NEW.GiaoThucTe < v_ngayDat THEN
        SET v_msg = CONCAT('Ngày giao thực tế ', DATE_FORMAT(NEW.GiaoThucTe, '%d/%m/%Y %H:%i'),
                           ' sớm hơn lúc đặt đơn ', DATE_FORMAT(v_ngayDat, '%d/%m/%Y %H:%i'));
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_GiaoVan_Update;
DELIMITER $$
CREATE TRIGGER trg_GiaoVan_Update
BEFORE UPDATE ON GIAO_VAN
FOR EACH ROW
BEGIN
    DECLARE v_hinhThuc VARCHAR(30);
    DECLARE v_ngayDat  DATETIME;
    DECLARE v_msg      VARCHAR(255);

    SELECT HinhThucNhanHang, ThoiDiemDat INTO v_hinhThuc, v_ngayDat
    FROM DON_HANG WHERE MaDon = NEW.MaDon;

    IF v_ngayDat IS NULL THEN
        SET v_msg = CONCAT('Đơn hàng #', IFNULL(NEW.MaDon, '(trống)'), ' không tồn tại nên không gắn vận đơn được');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Chỉ xét hình thức nhận khi vận đơn bị chuyển sang đơn khác
    IF NEW.MaDon <> OLD.MaDon AND v_hinhThuc <> 'Giao tận nơi' THEN
        SET v_msg = CONCAT('Không chuyển vận đơn sang đơn #', NEW.MaDon, ' được vì đơn này có hình thức "',
                           v_hinhThuc, '"');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF NEW.GiaoDuKien < v_ngayDat THEN
        SET v_msg = CONCAT('Ngày giao dự kiến ', DATE_FORMAT(NEW.GiaoDuKien, '%d/%m/%Y %H:%i'),
                           ' sớm hơn lúc đặt đơn ', DATE_FORMAT(v_ngayDat, '%d/%m/%Y %H:%i'));
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF NEW.GiaoThucTe < v_ngayDat THEN
        SET v_msg = CONCAT('Ngày giao thực tế ', DATE_FORMAT(NEW.GiaoThucTe, '%d/%m/%Y %H:%i'),
                           ' sớm hơn lúc đặt đơn ', DATE_FORMAT(v_ngayDat, '%d/%m/%Y %H:%i'));
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- Chuyên biệt hóa TÀI KHOẢN rời nhau (disjoint): một tài khoản không được
-- vừa là khách hàng vừa là nhân viên.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_KhachHang_Insert;
DELIMITER $$
CREATE TRIGGER trg_KhachHang_Insert
BEFORE INSERT ON KHACH_HANG
FOR EACH ROW
BEGIN
    DECLARE v_msg VARCHAR(255);
    IF EXISTS (SELECT 1 FROM NHAN_VIEN WHERE MaTaiKhoan = NEW.MaTaiKhoan) THEN
        SET v_msg = CONCAT('Tài khoản #', NEW.MaTaiKhoan,
                           ' đã là nhân viên nên không đăng ký làm khách hàng được');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_NhanVien_Insert;
DELIMITER $$
CREATE TRIGGER trg_NhanVien_Insert
BEFORE INSERT ON NHAN_VIEN
FOR EACH ROW
BEGIN
    DECLARE v_msg VARCHAR(255);
    IF EXISTS (SELECT 1 FROM KHACH_HANG WHERE MaTaiKhoan = NEW.MaTaiKhoan) THEN
        SET v_msg = CONCAT('Tài khoản #', NEW.MaTaiKhoan,
                           ' đã là khách hàng nên không thêm làm nhân viên được');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- RB10 – Danh mục: danh mục cha mới không được là chính nó hoặc nằm trong
-- cây con của nó (nếu không sẽ tạo vòng lặp cha-con).
-- Cách kiểm tra: đi ngược lên từ danh mục cha mới qua các đời cha; nếu gặp
-- lại chính danh mục đang sửa thì danh mục cha mới nằm trong cây con của nó.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_DanhMuc_Update;
DELIMITER $$
CREATE TRIGGER trg_DanhMuc_Update
BEFORE UPDATE ON DANH_MUC
FOR EACH ROW
BEGIN
    DECLARE v_msg   VARCHAR(255);
    DECLARE v_vong  INT DEFAULT 0;

    IF NEW.MaDanhMucCha IS NOT NULL AND NOT (NEW.MaDanhMucCha <=> OLD.MaDanhMucCha) THEN
        IF NOT EXISTS (SELECT 1 FROM DANH_MUC WHERE MaDanhMuc = NEW.MaDanhMucCha) THEN
            SET v_msg = CONCAT('Danh mục cha #', NEW.MaDanhMucCha, ' không tồn tại');
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
        END IF;
        IF NEW.MaDanhMucCha = NEW.MaDanhMuc THEN
            SET v_msg = CONCAT('Danh mục #', NEW.MaDanhMuc, ' không thể là danh mục cha của chính nó');
            SET v_msg = LEFT(v_msg, 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
        END IF;

        WITH RECURSIVE ToTien (MaDanhMuc, MaDanhMucCha) AS (
            SELECT MaDanhMuc, MaDanhMucCha FROM DANH_MUC WHERE MaDanhMuc = NEW.MaDanhMucCha
            UNION ALL
            SELECT d.MaDanhMuc, d.MaDanhMucCha
            FROM DANH_MUC d JOIN ToTien t ON d.MaDanhMuc = t.MaDanhMucCha
            WHERE t.MaDanhMuc <> NEW.MaDanhMuc
        )
        SELECT COUNT(*) INTO v_vong FROM ToTien WHERE MaDanhMuc = NEW.MaDanhMuc;

        IF v_vong > 0 THEN
            SET v_msg = CONCAT('Không đặt danh mục #', NEW.MaDanhMucCha, ' làm cha của danh mục #', NEW.MaDanhMuc,
                               ' vì #', NEW.MaDanhMucCha, ' đang là danh mục con của #', NEW.MaDanhMuc);
            SET v_msg = LEFT(v_msg, 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
        END IF;
    END IF;
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- RB9 – Giỏ hàng: mỗi khách hàng có tối đa 1 giỏ 'Hoạt động'.
-- (Việc cộng dồn số lượng khi thêm trùng sản phẩm vào giỏ làm ở app.)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_GioHang_Insert;
DELIMITER $$
CREATE TRIGGER trg_GioHang_Insert
BEFORE INSERT ON GIO_HANG
FOR EACH ROW
BEGIN
    DECLARE v_gioCu INT;
    DECLARE v_msg   VARCHAR(255);

    IF NEW.TrangThai = 'Hoạt động' THEN
        SELECT MaGio INTO v_gioCu FROM GIO_HANG
        WHERE MaTK_KhachHang = NEW.MaTK_KhachHang AND TrangThai = 'Hoạt động'
        LIMIT 1;
        IF v_gioCu IS NOT NULL THEN
            SET v_msg = CONCAT('Khách hàng #', NEW.MaTK_KhachHang, ' đã có giỏ #', v_gioCu,
                               ' đang hoạt động, không tạo thêm giỏ được');
            SET v_msg = LEFT(v_msg, 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
        END IF;
    END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_GioHang_Update;
DELIMITER $$
CREATE TRIGGER trg_GioHang_Update
BEFORE UPDATE ON GIO_HANG
FOR EACH ROW
BEGIN
    DECLARE v_gioCu INT;
    DECLARE v_msg   VARCHAR(255);

    -- Chỉ cần xét khi giỏ (lại) trở thành đang hoạt động hoặc đổi sang khách khác
    IF NEW.TrangThai = 'Hoạt động'
       AND (OLD.TrangThai <> 'Hoạt động' OR NEW.MaTK_KhachHang <> OLD.MaTK_KhachHang) THEN
        SELECT MaGio INTO v_gioCu FROM GIO_HANG
        WHERE MaTK_KhachHang = NEW.MaTK_KhachHang AND TrangThai = 'Hoạt động'
          AND MaGio <> NEW.MaGio
        LIMIT 1;
        IF v_gioCu IS NOT NULL THEN
            SET v_msg = CONCAT('Khách hàng #', NEW.MaTK_KhachHang, ' đã có giỏ #', v_gioCu,
                               ' đang hoạt động, không mở lại giỏ #', NEW.MaGio, ' được');
            SET v_msg = LEFT(v_msg, 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
        END IF;
    END IF;
END$$
DELIMITER ;
