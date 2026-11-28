-- =====================================================================
-- 1.1 TRIGGER RÀNG BUỘC: đơn hàng, tồn kho, thanh toán (RB1, RB2, RB4, RB6, RB14)
-- Người thực hiện: Nguyễn Hoài Phú
-- =====================================================================
SET NAMES utf8mb4;
USE cellphones_btl2;

-- 5 trigger ràng buộc: RB1, RB2, RB4, RB6, RB14.

DROP TRIGGER IF EXISTS trg_DonHang_TrangThai_Update;
DELIMITER $$
CREATE TRIGGER trg_DonHang_TrangThai_Update
BEFORE UPDATE ON DON_HANG
FOR EACH ROW
BEGIN
  DECLARE vHopLe BOOLEAN DEFAULT FALSE;
  IF NEW.MaDon <> OLD.MaDon THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không được thay đổi mã đơn hàng.';
  END IF;
  IF OLD.TrangThaiXuLy <> 'Mới tạo' AND
     (NEW.MaTK_KhachHang <> OLD.MaTK_KhachHang OR NEW.MaCuaHang <> OLD.MaCuaHang
      OR NEW.HinhThucNhanHang <> OLD.HinhThucNhanHang) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Đơn đã chốt không được đổi khách hàng, cửa hàng hoặc hình thức nhận.';
  END IF;
  IF NEW.TrangThaiXuLy <> OLD.TrangThaiXuLy THEN
    SET vHopLe =
      (OLD.TrangThaiXuLy = 'Mới tạo' AND NEW.TrangThaiXuLy IN ('Đã xác nhận', 'Đã hủy'))
      OR (OLD.TrangThaiXuLy = 'Đã xác nhận' AND NEW.TrangThaiXuLy IN ('Đang chuẩn bị', 'Đã hủy'))
      OR (OLD.TrangThaiXuLy = 'Đang chuẩn bị' AND NEW.TrangThaiXuLy = 'Đã hủy')
      OR (OLD.TrangThaiXuLy = 'Đang chuẩn bị' AND
          ((NEW.HinhThucNhanHang = 'Giao tận nơi' AND NEW.TrangThaiXuLy = 'Đang giao')
           OR (NEW.HinhThucNhanHang = 'Nhận tại cửa hàng' AND NEW.TrangThaiXuLy = 'Sẵn sàng nhận')))
      OR (OLD.TrangThaiXuLy IN ('Đang giao', 'Sẵn sàng nhận') AND NEW.TrangThaiXuLy = 'Hoàn tất');
    IF NOT vHopLe THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chuyển trạng thái đơn hàng sai trình tự hoặc đã quá hạn được hủy.';
    END IF;
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_CTDH_GiaBatBien_Update;
DELIMITER $$
CREATE TRIGGER trg_CTDH_GiaBatBien_Update
BEFORE UPDATE ON CHI_TIET_DON_HANG
FOR EACH ROW
BEGIN
  DECLARE vCu VARCHAR(20) DEFAULT NULL;
  DECLARE vMoi VARCHAR(20) DEFAULT NULL;
  -- Khóa hai đơn theo mã tăng dần khi chuyển chi tiết để giảm deadlock.
  IF NEW.MaDon < OLD.MaDon THEN
    SELECT TrangThaiXuLy INTO vMoi FROM DON_HANG WHERE MaDon = NEW.MaDon FOR UPDATE;
    SELECT TrangThaiXuLy INTO vCu FROM DON_HANG WHERE MaDon = OLD.MaDon FOR UPDATE;
  ELSE
    SELECT TrangThaiXuLy INTO vCu FROM DON_HANG WHERE MaDon = OLD.MaDon FOR UPDATE;
    SELECT TrangThaiXuLy INTO vMoi FROM DON_HANG WHERE MaDon = NEW.MaDon FOR UPDATE;
  END IF;
  IF vMoi IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Đơn hàng đích của chi tiết không tồn tại.';
  END IF;
  IF vCu <> 'Mới tạo' AND NEW.DonGiaBanDaChot <> OLD.DonGiaBanDaChot THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không được sửa đơn giá đã chốt của đơn đã xác nhận hoặc đã hủy.';
  END IF;
  IF (vCu <> 'Mới tạo' OR vMoi <> 'Mới tạo') AND
      (NEW.MaDon <> OLD.MaDon OR NEW.SoDong <> OLD.SoDong
       OR NEW.MaSanPham <> OLD.MaSanPham OR NEW.SoLuong <> OLD.SoLuong
       OR NEW.MucGiamTrenDong <> OLD.MucGiamTrenDong) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Đơn đã chốt không được đổi sản phẩm, số lượng, mức giảm hoặc chuyển chi tiết.';
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_DonHang_TonKho_Update;
DELIMITER $$
CREATE TRIGGER trg_DonHang_TonKho_Update
BEFORE UPDATE ON DON_HANG
FOR EACH ROW FOLLOWS trg_DonHang_TrangThai_Update
BEGIN
  DECLARE vHet BOOLEAN DEFAULT FALSE;
  DECLARE vMaSP INT;
  DECLARE vSoLuong BIGINT;
  DECLARE vThaoTac VARCHAR(10) DEFAULT NULL;
  DECLARE vSoDong INT DEFAULT 0;
  DECLARE vLoi VARCHAR(128);
  -- Gộp sản phẩm lặp ở nhiều dòng; không kiểm tra riêng từng dòng.
  DECLARE cHang CURSOR FOR
    SELECT MaSanPham, SUM(SoLuong) FROM CHI_TIET_DON_HANG
      WHERE MaDon = OLD.MaDon GROUP BY MaSanPham ORDER BY MaSanPham FOR SHARE;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET vHet = TRUE;
  IF OLD.TrangThaiXuLy = 'Mới tạo' AND NEW.TrangThaiXuLy = 'Đã xác nhận' THEN
    SET vThaoTac = 'GIU';
  ELSEIF OLD.TrangThaiXuLy IN ('Đã xác nhận', 'Đang chuẩn bị')
      AND NEW.TrangThaiXuLy = 'Đã hủy' THEN
    SET vThaoTac = 'TRA';
  ELSEIF OLD.TrangThaiXuLy = 'Đang chuẩn bị'
      AND NEW.TrangThaiXuLy IN ('Đang giao', 'Sẵn sàng nhận') THEN
    SET vThaoTac = 'XUAT';
  END IF;
  IF vThaoTac IS NOT NULL THEN
    OPEN cHang;
    lap: LOOP
      FETCH cHang INTO vMaSP, vSoLuong;
      IF vHet THEN LEAVE lap; END IF;
      SET vSoDong = vSoDong + 1;
      IF vThaoTac = 'GIU' THEN
        -- UPDATE có điều kiện tự khóa dòng kho; kiểm tra và giữ là một thao tác.
        UPDATE TON_KHO SET SoLuongGiu = SoLuongGiu + vSoLuong
          WHERE MaCuaHang = NEW.MaCuaHang AND MaSanPham = vMaSP
            AND SoLuongCo - SoLuongGiu >= vSoLuong;
      ELSEIF vThaoTac = 'TRA' THEN
        UPDATE TON_KHO SET SoLuongGiu = SoLuongGiu - vSoLuong
          WHERE MaCuaHang = OLD.MaCuaHang AND MaSanPham = vMaSP AND SoLuongGiu >= vSoLuong;
      ELSE
        UPDATE TON_KHO SET SoLuongCo = SoLuongCo - vSoLuong, SoLuongGiu = SoLuongGiu - vSoLuong
          WHERE MaCuaHang = OLD.MaCuaHang AND MaSanPham = vMaSP
            AND SoLuongCo >= vSoLuong AND SoLuongGiu >= vSoLuong;
      END IF;
      IF ROW_COUNT() <> 1 THEN
        SET vLoi = CONCAT('Kho cửa hàng ', NEW.MaCuaHang, ', sản phẩm ', vMaSP,
          ': thiếu tồn khả dụng hoặc số giữ không khớp.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = vLoi;
      END IF;
    END LOOP;
    CLOSE cHang;
    IF vSoDong = 0 AND vThaoTac = 'GIU' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không thể xác nhận đơn hàng chưa có chi tiết.';
    END IF;
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_ThanhToan_Insert;
DELIMITER $$
CREATE TRIGGER trg_ThanhToan_Insert
BEFORE INSERT ON THANH_TOAN
FOR EACH ROW
BEGIN
  DECLARE vTong DECIMAL(15,0) DEFAULT NULL;
  DECLARE vDaTra DECIMAL(30,0) DEFAULT 0;
  DECLARE vKhoa INT;

  SELECT TongPhaiTra INTO vTong FROM DON_HANG WHERE MaDon = NEW.MaDon FOR UPDATE;

  IF vTong IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Đơn hàng của giao dịch thanh toán không tồn tại.';
  END IF;
  IF NEW.TrangThai = 'Thành công' THEN
    -- FOR SHARE đọc hiện tại kể cả khi transaction đã có snapshot cũ.
    SELECT COALESCE(SUM(SoTien), 0) INTO vDaTra FROM THANH_TOAN
      WHERE MaDon = NEW.MaDon AND TrangThai = 'Thành công'  FOR SHARE;
    IF vDaTra + NEW.SoTien > vTong THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tổng thanh toán thành công vượt tổng phải trả của đơn hàng.';
    END IF;
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_ThanhToan_Update;
DELIMITER $$
CREATE TRIGGER trg_ThanhToan_Update
BEFORE UPDATE ON THANH_TOAN
FOR EACH ROW
BEGIN
  DECLARE vTong DECIMAL(15,0) DEFAULT NULL;
  DECLARE vDaTra DECIMAL(30,0) DEFAULT 0;
  DECLARE vKhoa INT;

  IF OLD.MaDon < NEW.MaDon THEN
    SELECT MaDon INTO vKhoa FROM DON_HANG WHERE MaDon = OLD.MaDon FOR UPDATE;
    SELECT TongPhaiTra INTO vTong FROM DON_HANG WHERE MaDon = NEW.MaDon FOR UPDATE;
  ELSE
    SELECT TongPhaiTra INTO vTong FROM DON_HANG WHERE MaDon = NEW.MaDon FOR UPDATE;
    SELECT MaDon INTO vKhoa FROM DON_HANG WHERE MaDon = OLD.MaDon FOR UPDATE;
  END IF;

  IF vTong IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Đơn hàng của giao dịch thanh toán không tồn tại.';
  END IF;
  IF NEW.TrangThai = 'Thành công' THEN
    -- FOR SHARE đọc hiện tại kể cả khi transaction đã có snapshot cũ.
    SELECT COALESCE(SUM(SoTien), 0) INTO vDaTra FROM THANH_TOAN
      WHERE MaDon = NEW.MaDon AND TrangThai = 'Thành công'  AND MaGiaoDich <> OLD.MaGiaoDich FOR SHARE;
    IF vDaTra + NEW.SoTien > vTong THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tổng thanh toán thành công vượt tổng phải trả của đơn hàng.';
    END IF;
  END IF;
END$$
DELIMITER ;
