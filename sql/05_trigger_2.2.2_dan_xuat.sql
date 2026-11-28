-- =====================================================================
-- 2.2.2 TRIGGER TÍNH THUỘC TÍNH DẪN XUẤT TongPhaiTra (RB3, RB11)
-- Người thực hiện: Nguyễn Hoài Phú
-- =====================================================================
SET NAMES utf8mb4;
USE cellphones_btl2;

-- 8 trigger dẫn xuất: RB3, RB11; khóa dữ liệu đã chốt để bảo toàn chuỗi tính.

DROP TRIGGER IF EXISTS trg_CTDH_ThanhTien_Insert;
DELIMITER $$
CREATE TRIGGER trg_CTDH_ThanhTien_Insert
BEFORE INSERT ON CHI_TIET_DON_HANG
FOR EACH ROW
BEGIN
  DECLARE vTrangThai VARCHAR(20) DEFAULT NULL;
  SELECT TrangThaiXuLy INTO vTrangThai FROM DON_HANG
    WHERE MaDon = NEW.MaDon FOR UPDATE;
  IF vTrangThai IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Đơn hàng của chi tiết không tồn tại.';
  END IF;
  IF vTrangThai <> 'Mới tạo' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chỉ được thêm chi tiết vào đơn mới tạo.';
  END IF;
  SET NEW.ThanhTien = NEW.SoLuong * NEW.DonGiaBanDaChot - NEW.MucGiamTrenDong;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_CTDH_ThanhTien_Update;
DELIMITER $$
CREATE TRIGGER trg_CTDH_ThanhTien_Update
BEFORE UPDATE ON CHI_TIET_DON_HANG
FOR EACH ROW FOLLOWS trg_CTDH_GiaBatBien_Update
BEGIN
  SET NEW.ThanhTien = NEW.SoLuong * NEW.DonGiaBanDaChot - NEW.MucGiamTrenDong;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_CTDH_TienHang_Insert;
DELIMITER $$
CREATE TRIGGER trg_CTDH_TienHang_Insert
AFTER INSERT ON CHI_TIET_DON_HANG
FOR EACH ROW
BEGIN
UPDATE DON_HANG SET TienHang = TienHang WHERE MaDon = NEW.MaDon;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_CTDH_TienHang_Update;
DELIMITER $$
CREATE TRIGGER trg_CTDH_TienHang_Update
AFTER UPDATE ON CHI_TIET_DON_HANG
FOR EACH ROW
BEGIN
  DECLARE vTrangThai VARCHAR(20);
  SELECT TrangThaiXuLy INTO vTrangThai FROM DON_HANG
    WHERE MaDon = OLD.MaDon FOR UPDATE;

  UPDATE DON_HANG SET TienHang = TienHang WHERE MaDon = OLD.MaDon;

  UPDATE DON_HANG SET TienHang = TienHang WHERE MaDon = NEW.MaDon;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_CTDH_TienHang_Delete;
DELIMITER $$
CREATE TRIGGER trg_CTDH_TienHang_Delete
AFTER DELETE ON CHI_TIET_DON_HANG
FOR EACH ROW
BEGIN
  DECLARE vTrangThai VARCHAR(20);
  SELECT TrangThaiXuLy INTO vTrangThai FROM DON_HANG
    WHERE MaDon = OLD.MaDon FOR UPDATE;

  IF vTrangThai <> 'Mới tạo' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chỉ được xóa chi tiết của đơn mới tạo.';
  END IF;

  UPDATE DON_HANG SET TienHang = TienHang WHERE MaDon = OLD.MaDon;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_DonHang_TongPhaiTra_Insert;
DELIMITER $$
CREATE TRIGGER trg_DonHang_TongPhaiTra_Insert
BEFORE INSERT ON DON_HANG
FOR EACH ROW
BEGIN
  IF NEW.TrangThaiXuLy <> 'Mới tạo' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Đơn hàng phải bắt đầu ở trạng thái Mới tạo.';
  END IF;
  SET NEW.TienHang = 0;
  SET NEW.SoTienGiamThanhVien = 0;
  SET NEW.SoTienGiamCapDon = 0;
  SET NEW.TongPhaiTra = GREATEST(NEW.PhiGiaoHang, 0);
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_DonHang_TongPhaiTra_Update;
DELIMITER $$
CREATE TRIGGER trg_DonHang_TongPhaiTra_Update
BEFORE UPDATE ON DON_HANG
FOR EACH ROW PRECEDES trg_DonHang_TrangThai_Update
BEGIN
  DECLARE vTienHang DECIMAL(30,0) DEFAULT 0;
  DECLARE vTyLe DECIMAL(5,2) DEFAULT 0;
  DECLARE vMucToiDa DECIMAL(15,0) DEFAULT NULL;
  DECLARE vDaThanhToan DECIMAL(30,0) DEFAULT 0;
  DECLARE vMaPhieu VARCHAR(20) DEFAULT NULL;
  -- FOR SHARE là current read: nhìn thấy dữ liệu mới nhất sau khi chờ khóa.
  -- Không FOR UPDATE trên bảng chi tiết đang kích hoạt trigger (lỗi 1442).
  SELECT COALESCE(SUM(ThanhTien), 0) INTO vTienHang
    FROM CHI_TIET_DON_HANG WHERE MaDon = OLD.MaDon FOR SHARE;
  SET NEW.TienHang = vTienHang;
  IF OLD.TrangThaiXuLy = 'Mới tạo' THEN
    SELECT h.TyLeGiam, h.MucGiamToiDa INTO vTyLe, vMucToiDa
      FROM KHACH_HANG k JOIN HANG_THANH_VIEN h ON h.MaHang = k.MaHang
      WHERE k.MaTaiKhoan = NEW.MaTK_KhachHang FOR SHARE;
    SET NEW.SoTienGiamThanhVien = LEAST(
      ROUND(NEW.TienHang * vTyLe / 100), COALESCE(vMucToiDa, NEW.TienHang));
    -- Tiền hàng đổi khi đơn còn Mới tạo: tính lại tiền giảm của phiếu đã gắn bằng hàm 2.4b
    -- (RB7). Phiếu không còn đủ điều kiện (ví dụ tiền hàng dưới mức tối thiểu) thì giảm 0.
    IF NEW.TienHang <> OLD.TienHang THEN
      SELECT MaPhieu INTO vMaPhieu FROM AP_DUNG WHERE MaDon = OLD.MaDon;
      IF vMaPhieu IS NOT NULL THEN
        SET @ap_dung_thoi_diem_dat = NEW.ThoiDiemDat;
        SET NEW.SoTienGiamCapDon = fn_TinhTienGiamPhieu(vMaPhieu, NEW.MaTK_KhachHang, NEW.TienHang);
        SET @ap_dung_thoi_diem_dat = NULL;
      END IF;
    END IF;
  ELSE
    -- Chốt giảm theo hạng khi rời Mới tạo, không áp hạng tương lai vào đơn cũ.
    SET NEW.SoTienGiamThanhVien = OLD.SoTienGiamThanhVien;
    IF NEW.SoTienGiamCapDon <> OLD.SoTienGiamCapDon
       OR NEW.PhiGiaoHang <> OLD.PhiGiaoHang THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Đơn đã chốt không được đổi giảm cấp đơn hoặc phí giao hàng.';
    END IF;
  END IF;
  SET NEW.TongPhaiTra = GREATEST(NEW.TienHang - NEW.SoTienGiamThanhVien
    - NEW.SoTienGiamCapDon + NEW.PhiGiaoHang, 0);
  SELECT COALESCE(SUM(SoTien), 0) INTO vDaThanhToan
    FROM THANH_TOAN WHERE MaDon = OLD.MaDon AND TrangThai = 'Thành công' FOR SHARE;
  IF vDaThanhToan > NEW.TongPhaiTra THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tổng phải trả mới nhỏ hơn số tiền đã thanh toán thành công.';
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_DonHang_ChiTieu_Update;
DELIMITER $$
CREATE TRIGGER trg_DonHang_ChiTieu_Update
AFTER UPDATE ON DON_HANG
FOR EACH ROW
BEGIN
  DECLARE vChenhLech DECIMAL(30,0) DEFAULT 0;
  DECLARE vChiTieu DECIMAL(15,0);
  DECLARE vHang INT DEFAULT NULL;
  SET vChenhLech = IF(NEW.TrangThaiXuLy = 'Hoàn tất', NEW.TongPhaiTra, 0)
                - IF(OLD.TrangThaiXuLy = 'Hoàn tất', OLD.TongPhaiTra, 0);
  IF vChenhLech <> 0 THEN
    -- Cộng phần chênh lệch nguyên tử, tránh cộng lặp khi sửa ghi chú.
    UPDATE KHACH_HANG SET TongChiTieu = TongChiTieu + vChenhLech
      WHERE MaTaiKhoan = NEW.MaTK_KhachHang;
    SELECT TongChiTieu INTO vChiTieu FROM KHACH_HANG
      WHERE MaTaiKhoan = NEW.MaTK_KhachHang FOR UPDATE;
    SELECT MaHang INTO vHang FROM HANG_THANH_VIEN
      WHERE NguongChiTieu <= vChiTieu
      ORDER BY NguongChiTieu DESC LIMIT 1 FOR SHARE;
    IF vHang IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chưa có hạng thành viên phù hợp với tổng chi tiêu.';
    END IF;
    UPDATE KHACH_HANG SET MaHang = vHang WHERE MaTaiKhoan = NEW.MaTK_KhachHang;
  END IF;
END$$
DELIMITER ;
