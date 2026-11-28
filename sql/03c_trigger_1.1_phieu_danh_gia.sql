-- =====================================================================
-- 1.1 TRIGGER RÀNG BUỘC: phiếu giảm giá, đánh giá (RB7, RB8)
-- Người thực hiện: Nguyễn Đỗ Bảo Long
-- =====================================================================
SET NAMES utf8mb4;
USE cellphones_btl2;

-- =====================================================================
-- 1.1 TRIGGER RÀNG BUỘC NGỮ NGHĨA (phần của Long) – 4 trigger
--   RB7 : trg_ApDung_KiemTra   (BEFORE INSERT ON AP_DUNG)
--   RB7 : trg_ApDung_GhiGiam   (AFTER INSERT ON AP_DUNG)
--   RB8 : trg_DanhGia_Insert   (BEFORE INSERT ON DANH_GIA)
--   RB8 : trg_DanhGia_Update   (BEFORE UPDATE ON DANH_GIA)
-- 
-- Nội dung Ràng buộc 7 (BTL1):
--   "Điều kiện áp dụng phiếu giảm giá. Phiếu Giảm Giá chỉ được áp dụng khi
--    thời điểm đặt Đơn Hàng nằm trong khoảng thời gian hiệu lực của phiếu,
--    phiếu đang hoạt động, còn lượt sử dụng, giá trị đơn đạt mức tối thiểu
--    và hạng thành viên của Khách Hàng nằm trong các hạng mà phiếu dành cho.
--    Mỗi Đơn Hàng chỉ được sử dụng tối đa một Phiếu Giảm Giá. Số tiền giảm
--    không được vượt quá mức giảm tối đa của phiếu và không được vượt quá
--    tiền hàng của đơn."
--
-- Nội dung Ràng buộc 8 (BTL1):
--   "Đánh giá từ giao dịch hợp lệ. Khách Hàng chỉ được tạo Đánh Giá cho một
--    Sản Phẩm nếu khách hàng đó có ít nhất một Đơn Hàng đã hoàn tất chứa
--    Sản Phẩm tương ứng."
--
-- Lưu ý: Chạy file 2.4.sql trước file này vì trg_ApDung_KiemTra và
--        trg_ApDung_GhiGiam có gọi hàm fn_TinhTienGiamPhieu.
-- Database: cellphones_btl2
-- =====================================================================
-- Xóa các trigger phụ cũ (nếu từng chạy bản trước) để giữ đúng 4 trigger theo phân công
DROP TRIGGER IF EXISTS trg_ApDung_HuyPhieu;
DROP TRIGGER IF EXISTS trg_ApDung_ChanSua;

-- =====================================================================
-- PHẦN 1: TRIGGER CHO PHIẾU GIẢM GIÁ TRÊN BẢNG AP_DUNG (RB7)
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. trg_ApDung_KiemTra (BEFORE INSERT ON AP_DUNG)
-- Mục đích: Kiểm tra toàn diện điều kiện áp dụng phiếu giảm giá theo RB7
--           và gọi hàm fn_TinhTienGiamPhieu (ra 0 thì chặn không cho vào AP_DUNG):
--   - Đơn hàng phải tồn tại và đang ở trạng thái 'Mới tạo'.
--   - Mỗi Đơn Hàng chỉ được sử dụng tối đa một Phiếu Giảm Giá.
--   - Phiếu Giảm Giá phải tồn tại và đang hoạt động.
--   - Thời điểm đặt Đơn Hàng nằm trong khoảng thời gian hiệu lực của phiếu.
--   - Phiếu còn lượt sử dụng (SoLuotDaDung < SoLuotPhatHanh).
--   - Giá trị đơn (TienHang) đạt mức tối thiểu (GiaTriDonToiThieu).
--   - Hạng thành viên của Khách Hàng nằm trong các hạng mà phiếu dành cho.
--   - Gọi hàm fn_TinhTienGiamPhieu: nếu trả về 0 thì chặn không cho gắn vào AP_DUNG
--     (phiếu vẫn giữ nguyên lượt trong PHIEU_GIAM_GIA, đơn hàng giữ SoTienGiamCapDon = 0).
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_ApDung_KiemTra;
DELIMITER $$
CREATE TRIGGER trg_ApDung_KiemTra
BEFORE INSERT ON AP_DUNG
FOR EACH ROW
BEGIN
    DECLARE v_trangThaiDon     VARCHAR(20);
    DECLARE v_thoiDiemDat      DATETIME;
    DECLARE v_maKH             INT;
    DECLARE v_tienHang         DECIMAL(15,0);
    DECLARE v_phieuDaCo        VARCHAR(20);

    DECLARE v_trangThaiPhieu   VARCHAR(20);
    DECLARE v_batDau           DATETIME;
    DECLARE v_ketThuc          DATETIME;
    DECLARE v_phatHanh         INT;
    DECLARE v_daDung           INT;
    DECLARE v_donToiThieu      DECIMAL(15,0);
    DECLARE v_tenPhieu         VARCHAR(150);

    DECLARE v_maHangKH         INT;
    DECLARE v_hopLe            INT DEFAULT 0;
    DECLARE v_tienGiam         DECIMAL(15,0) DEFAULT 0;
    DECLARE v_msg              VARCHAR(255);

    -- 1. Kiểm tra đơn hàng có tồn tại không
    SELECT TrangThaiXuLy, ThoiDiemDat, MaTK_KhachHang, TienHang
    INTO v_trangThaiDon, v_thoiDiemDat, v_maKH, v_tienHang
    FROM DON_HANG
    WHERE MaDon = NEW.MaDon;

    IF v_trangThaiDon IS NULL THEN
        SET v_msg = CONCAT('Đơn hàng #', IFNULL(NEW.MaDon, '(trống)'), ' không tồn tại.');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Chỉ đơn hàng ở trạng thái 'Mới tạo' mới được áp dụng phiếu giảm giá
    IF v_trangThaiDon <> 'Mới tạo' THEN
        SET v_msg = CONCAT('Đơn hàng #', NEW.MaDon, ' đang ở trạng thái "', v_trangThaiDon,
                           '", chỉ đơn "Mới tạo" mới được áp dụng phiếu giảm giá (RB7).');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- 2. Mỗi Đơn Hàng chỉ được sử dụng tối đa một Phiếu Giảm Giá (RB7)
    SELECT MaPhieu INTO v_phieuDaCo
    FROM AP_DUNG
    WHERE MaDon = NEW.MaDon
    LIMIT 1;

    IF v_phieuDaCo IS NOT NULL THEN
        SET v_msg = CONCAT('Đơn hàng #', NEW.MaDon, ' đã dùng phiếu "', v_phieuDaCo,
                           '", mỗi đơn chỉ được sử dụng tối đa 1 phiếu giảm giá (RB7).');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Nếu cột TienHang trên DON_HANG chưa được tính (khi nạp dữ liệu mẫu trước trigger 2.2.2),
    -- lấy tổng tiền hàng từ các dòng CHI_TIET_DON_HANG của đơn
    IF v_tienHang = 0 THEN
        SELECT COALESCE(SUM(SoLuong * DonGiaBanDaChot - MucGiamTrenDong), 0)
        INTO v_tienHang
        FROM CHI_TIET_DON_HANG
        WHERE MaDon = NEW.MaDon;
    END IF;

    -- 3. Kiểm tra sự tồn tại và các điều kiện của Phiếu Giảm Giá (RB7)
    SELECT TenChuongTrinh, TrangThai, ThoiDiemBatDau, ThoiDiemKetThuc,
           SoLuotPhatHanh, SoLuotDaDung, GiaTriDonToiThieu
    INTO v_tenPhieu, v_trangThaiPhieu, v_batDau, v_ketThuc,
         v_phatHanh, v_daDung, v_donToiThieu
    FROM PHIEU_GIAM_GIA
    WHERE MaPhieu = NEW.MaPhieu;

    IF v_tenPhieu IS NULL THEN
        SET v_msg = CONCAT('Mã phiếu giảm giá "', IFNULL(NEW.MaPhieu, '(trống)'), '" không tồn tại trong hệ thống.');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- 3.1. Phiếu phải đang hoạt động (RB7)
    IF v_trangThaiPhieu <> 'Hoạt động' THEN
        SET v_msg = CONCAT('Phiếu "', NEW.MaPhieu, '" đang ở trạng thái "', v_trangThaiPhieu,
                           '", không thể áp dụng (RB7).');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- 3.2. Thời điểm đặt Đơn Hàng nằm trong khoảng thời gian hiệu lực của phiếu (RB7)
    IF v_thoiDiemDat < v_batDau OR v_thoiDiemDat > v_ketThuc THEN
        SET v_msg = CONCAT('Thời điểm đặt đơn ', DATE_FORMAT(v_thoiDiemDat, '%d/%m/%Y %H:%i'),
                           ' nằm ngoài hạn hiệu lực của phiếu "', NEW.MaPhieu, '" (RB7).');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- 3.3. Phiếu còn lượt sử dụng (RB7)
    IF v_daDung >= v_phatHanh THEN
        SET v_msg = CONCAT('Phiếu "', NEW.MaPhieu, '" đã hết lượt sử dụng (đã dùng ',
                           v_daDung, '/', v_phatHanh, ' lượt) (RB7).');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- 3.4. Giá trị đơn đạt mức tối thiểu (RB7)
    IF v_tienHang < v_donToiThieu THEN
        SET v_msg = CONCAT('Tiền hàng ', FORMAT(v_tienHang, 0, 'vi_VN'),
                           'đ chưa đạt mức tối thiểu ', FORMAT(v_donToiThieu, 0, 'vi_VN'),
                           'đ của phiếu "', NEW.MaPhieu, '" (RB7).');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- 3.5. Hạng thành viên của Khách Hàng nằm trong các hạng mà phiếu dành cho (RB7)
    SELECT MaHang INTO v_maHangKH
    FROM KHACH_HANG
    WHERE MaTaiKhoan = v_maKH;

    SELECT COUNT(*) INTO v_hopLe
    FROM PHIEU_DANH_CHO_HANG
    WHERE MaPhieu = NEW.MaPhieu
      AND MaHang = v_maHangKH;

    IF v_hopLe = 0 THEN
        SET v_msg = CONCAT('Hạng thành viên của khách hàng #', v_maKH,
                           ' không nằm trong các hạng mà phiếu "', NEW.MaPhieu, '" dành cho (RB7).');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- 4. Gọi hàm 2.4b fn_TinhTienGiamPhieu theo đúng thời điểm đặt đơn;
    --    nếu trả về 0 thì chặn không cho chèn vào bảng AP_DUNG (RB7)
    SET @ap_dung_thoi_diem_dat = v_thoiDiemDat;
    SET v_tienGiam = fn_TinhTienGiamPhieu(NEW.MaPhieu, v_maKH, v_tienHang);
    SET @ap_dung_thoi_diem_dat = NULL;

    IF v_tienGiam <= 0 THEN
        SET v_msg = CONCAT('Phiếu "', NEW.MaPhieu, '" không thỏa điều kiện áp dụng cho đơn #',
                           NEW.MaDon, ' (RB7).');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- 2. trg_ApDung_GhiGiam (AFTER INSERT ON AP_DUNG)
-- Mục đích: Sau khi gắn phiếu vào đơn hàng thành công (RB7):
--   - Gọi hàm fn_TinhTienGiamPhieu để tính số tiền giảm (đảm bảo không
--     vượt quá mức giảm tối đa của phiếu và không vượt quá tiền hàng của đơn).
--   - Ghi số tiền giảm vào DON_HANG.SoTienGiamCapDon (và cập nhật TongPhaiTra).
--   - Tăng số lượt đã dùng của phiếu (PHIEU_GIAM_GIA.SoLuotDaDung + 1).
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

    -- Lấy thông tin khách hàng, thời điểm đặt và tiền hàng của đơn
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

    -- Gọi hàm 2.4b fn_TinhTienGiamPhieu theo thời điểm đặt đơn
    SET @ap_dung_thoi_diem_dat = v_thoiDiemDat;
    SET v_tienGiam = fn_TinhTienGiamPhieu(NEW.MaPhieu, v_maKH, v_tienHang);
    SET @ap_dung_thoi_diem_dat = NULL;

    -- Ghi số tiền giảm vào DON_HANG.SoTienGiamCapDon và cập nhật TongPhaiTra
    -- (Nếu đã cài trigger 2.2.2 của Phú thì trigger BEFORE UPDATE trên DON_HANG
    --  của Phú cũng sẽ tự tính lại TongPhaiTra theo đúng công thức này)
    UPDATE DON_HANG
       SET SoTienGiamCapDon = COALESCE(v_tienGiam, 0),
           TongPhaiTra      = GREATEST(TienHang - SoTienGiamThanhVien - COALESCE(v_tienGiam, 0) + PhiGiaoHang, 0)
     WHERE MaDon = NEW.MaDon;

    -- Tăng số lượt đã dùng của phiếu lên 1
    UPDATE PHIEU_GIAM_GIA
       SET SoLuotDaDung = SoLuotDaDung + 1
     WHERE MaPhieu = NEW.MaPhieu;
END$$
DELIMITER ;

-- =====================================================================
-- PHẦN 2: TRIGGER CHO ĐÁNH GIÁ SẢN PHẨM TRÊN BẢNG DANH_GIA (RB8)
-- =====================================================================

-- ---------------------------------------------------------------------
-- 3. trg_DanhGia_Insert (BEFORE INSERT ON DANH_GIA)
-- Mục đích: Kiểm tra RB8 - Khách Hàng chỉ được tạo Đánh Giá cho một
--           Sản Phẩm nếu khách hàng đó có ít nhất một Đơn Hàng đã
--           Hoàn tất chứa Sản Phẩm tương ứng.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_DanhGia_Insert;
DELIMITER $$
CREATE TRIGGER trg_DanhGia_Insert
BEFORE INSERT ON DANH_GIA
FOR EACH ROW
BEGIN
    DECLARE v_daMua INT DEFAULT 0;
    DECLARE v_msg   VARCHAR(255);

    -- Kiểm tra khách hàng có đơn hoàn tất nào chứa sản phẩm này không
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
-- 4. trg_DanhGia_Update (BEFORE UPDATE ON DANH_GIA)
-- Mục đích: Kiểm tra RB8 khi cập nhật Đánh Giá - nếu thay đổi khách hàng
--           hoặc sản phẩm của đánh giá thì khách hàng mới cũng phải có
--           ít nhất một Đơn Hàng đã Hoàn tất chứa sản phẩm đó.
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
