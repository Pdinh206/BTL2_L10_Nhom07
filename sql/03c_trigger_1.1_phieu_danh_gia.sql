-- =====================================================================
-- 1.1 TRIGGER RÀNG BUỘC: phiếu giảm giá, đánh giá (RB7, RB8)
-- =====================================================================
SET NAMES utf8mb4;
USE cellphones_btl2;

-- Xóa trigger cũ nếu có
DROP TRIGGER IF EXISTS trg_ApDung_HuyPhieu;
DROP TRIGGER IF EXISTS trg_ApDung_ChanSua;

-- =====================================================================
-- PHẦN 1: TRIGGER CHO PHIẾU GIẢM GIÁ TRÊN BẢNG AP_DUNG (RB7)
-- =====================================================================

-- ---------------------------------------------------------------------
-- trg_ApDung_KiemTra (BEFORE INSERT ON AP_DUNG): kiểm tra điều kiện áp dụng phiếu (RB7),
-- gọi fn_TinhTienGiamPhieu; trả về 0 thì chặn không cho gắn phiếu.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_ApDung_KiemTra;
DELIMITER $$
CREATE TRIGGER trg_ApDung_KiemTra
BEFORE INSERT ON AP_DUNG
FOR EACH ROW
BEGIN
    DECLARE v_trangThaiDon VARCHAR(20);
    DECLARE v_thoiDiemDat  DATETIME;
    DECLARE v_maKH         INT;
    DECLARE v_tienHang     DECIMAL(15,0);
    DECLARE v_phieuDaCo    VARCHAR(20);
    DECLARE v_tienGiam     DECIMAL(15,0) DEFAULT 0;
    DECLARE v_msg          VARCHAR(255);

    SELECT TrangThaiXuLy, ThoiDiemDat, MaTK_KhachHang, TienHang
    INTO v_trangThaiDon, v_thoiDiemDat, v_maKH, v_tienHang
    FROM DON_HANG
    WHERE MaDon = NEW.MaDon;

    IF v_trangThaiDon IS NULL THEN
        SET v_msg = CONCAT('Đơn hàng #', IFNULL(NEW.MaDon, '(trống)'), ' không tồn tại.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    IF v_trangThaiDon <> 'Mới tạo' THEN
        SET v_msg = LEFT(CONCAT('Đơn hàng #', NEW.MaDon, ' đang ở trạng thái "', v_trangThaiDon,
                                '", chỉ đơn "Mới tạo" mới được áp dụng phiếu giảm giá (RB7).'), 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    SELECT MaPhieu INTO v_phieuDaCo FROM AP_DUNG WHERE MaDon = NEW.MaDon LIMIT 1;
    IF v_phieuDaCo IS NOT NULL THEN
        SET v_msg = LEFT(CONCAT('Đơn hàng #', NEW.MaDon, ' đã dùng phiếu "', v_phieuDaCo,
                                '", mỗi đơn chỉ được sử dụng tối đa 1 phiếu giảm giá (RB7).'), 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM PHIEU_GIAM_GIA WHERE MaPhieu = NEW.MaPhieu) THEN
        SET v_msg = LEFT(CONCAT('Mã phiếu giảm giá "', IFNULL(NEW.MaPhieu, '(trống)'), '" không tồn tại.'), 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Các điều kiện của phiếu (đang hoạt động, còn hạn theo thời điểm đặt đơn, còn lượt,
    -- đủ giá trị tối thiểu, đúng hạng thành viên) do hàm 2.4b kiểm tra; trả về 0 là không dùng được.
    SET @ap_dung_thoi_diem_dat = v_thoiDiemDat;
    SET v_tienGiam = fn_TinhTienGiamPhieu(NEW.MaPhieu, v_maKH, v_tienHang);
    SET @ap_dung_thoi_diem_dat = NULL;

    IF v_tienGiam <= 0 THEN
        SET v_msg = LEFT(CONCAT('Phiếu "', NEW.MaPhieu, '" không dùng được cho đơn #', NEW.MaDon,
                                ' (tạm dừng, hết hạn, hết lượt, chưa đủ giá trị tối thiểu hoặc sai hạng).'), 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- trg_ApDung_GhiGiam (AFTER INSERT ON AP_DUNG): ghi tiền giảm vào DON_HANG.SoTienGiamCapDon
-- và tăng số lượt đã dùng của phiếu.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_ApDung_GhiGiam;
DELIMITER $$
CREATE TRIGGER trg_ApDung_GhiGiam
AFTER INSERT ON AP_DUNG
FOR EACH ROW
BEGIN
    DECLARE v_maKH         INT;
    DECLARE v_thoiDiemDat  DATETIME;
    DECLARE v_tienHang     DECIMAL(15,0);
    DECLARE v_tienGiam     DECIMAL(15,0) DEFAULT 0;

    SELECT MaTK_KhachHang, ThoiDiemDat, TienHang
    INTO v_maKH, v_thoiDiemDat, v_tienHang
    FROM DON_HANG
    WHERE MaDon = NEW.MaDon;

    IF v_tienHang = 0 THEN
        SELECT COALESCE(SUM(SoLuong * DonGiaBanDaChot - MucGiamTrenDong), 0)
        INTO v_tienHang
        FROM CHI_TIET_DON_HANG
        WHERE MaDon = NEW.MaDon;
    END IF;

    SET @ap_dung_thoi_diem_dat = v_thoiDiemDat;
    SET v_tienGiam = fn_TinhTienGiamPhieu(NEW.MaPhieu, v_maKH, v_tienHang);
    SET @ap_dung_thoi_diem_dat = NULL;

    UPDATE DON_HANG
       SET SoTienGiamCapDon = COALESCE(v_tienGiam, 0),
           TongPhaiTra      = GREATEST(TienHang - SoTienGiamThanhVien - COALESCE(v_tienGiam, 0) + PhiGiaoHang, 0)
     WHERE MaDon = NEW.MaDon;

    UPDATE PHIEU_GIAM_GIA
       SET SoLuotDaDung = SoLuotDaDung + 1
     WHERE MaPhieu = NEW.MaPhieu;
END$$
DELIMITER ;

-- =====================================================================
-- PHẦN 2: TRIGGER CHO ĐÁNH GIÁ SẢN PHẨM TRÊN BẢNG DANH_GIA (RB8)
-- =====================================================================

-- ---------------------------------------------------------------------
-- trg_DanhGia_Insert (RB8): chỉ đánh giá sản phẩm đã mua trong một đơn đã hoàn tất.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_DanhGia_Insert;
DELIMITER $$
CREATE TRIGGER trg_DanhGia_Insert
BEFORE INSERT ON DANH_GIA
FOR EACH ROW
BEGIN
    DECLARE v_daMua INT DEFAULT 0;
    DECLARE v_msg   VARCHAR(255);

    SELECT COUNT(*) INTO v_daMua
    FROM DON_HANG d
    JOIN CHI_TIET_DON_HANG ct ON ct.MaDon = d.MaDon
    WHERE d.MaTK_KhachHang = NEW.MaTK_KhachHang
      AND ct.MaSanPham = NEW.MaSanPham
      AND d.TrangThaiXuLy = 'Hoàn tất';

    IF v_daMua = 0 THEN
        SET v_msg = CONCAT('Khách hàng #', NEW.MaTK_KhachHang,
                           ' chưa từng mua sản phẩm #', NEW.MaSanPham,
                           ' trong đơn hàng hoàn tất nào nên không được đánh giá (RB8).');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- trg_DanhGia_Update (RB8): kiểm tra lại khi đổi khách hàng hoặc sản phẩm của đánh giá.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_DanhGia_Update;
DELIMITER $$
CREATE TRIGGER trg_DanhGia_Update
BEFORE UPDATE ON DANH_GIA
FOR EACH ROW
BEGIN
    DECLARE v_daMua INT DEFAULT 0;
    DECLARE v_msg   VARCHAR(255);

    IF NEW.MaTK_KhachHang <> OLD.MaTK_KhachHang OR NEW.MaSanPham <> OLD.MaSanPham THEN
        SELECT COUNT(*) INTO v_daMua
        FROM DON_HANG d
        JOIN CHI_TIET_DON_HANG ct ON ct.MaDon = d.MaDon
        WHERE d.MaTK_KhachHang = NEW.MaTK_KhachHang
          AND ct.MaSanPham = NEW.MaSanPham
          AND d.TrangThaiXuLy = 'Hoàn tất';

        IF v_daMua = 0 THEN
            SET v_msg = CONCAT('Khách hàng #', NEW.MaTK_KhachHang,
                               ' chưa từng mua sản phẩm #', NEW.MaSanPham,
                               ' trong đơn hàng hoàn tất nào nên không được chuyển đánh giá sang (RB8).');
            SET v_msg = LEFT(v_msg, 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
        END IF;
    END IF;
END$$
DELIMITER ;
