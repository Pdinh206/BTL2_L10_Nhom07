-- =====================================================================
-- 2.2.1 TRIGGER KIỂM TRA RÀNG BUỘC BẢO HÀNH (RB12)
-- Người thực hiện: Đinh Hữu Phúc
-- =====================================================================
SET NAMES utf8mb4;
USE cellphones_btl2;

-- 2.2.1 Trigger bảo hành (RB12)

DROP TRIGGER IF EXISTS trg_BaoHanh_Insert;
DROP TRIGGER IF EXISTS trg_BaoHanh_Update;
DROP TRIGGER IF EXISTS trg_CTDH_BaoHanh_Update;

DELIMITER //

-- Thêm bảo hành
CREATE TRIGGER trg_BaoHanh_Insert
BEFORE INSERT ON BAO_HANH
FOR EACH ROW
BEGIN
  DECLARE vTrangThaiDon  VARCHAR(20);
  DECLARE vNgayDat       DATE;
  DECLARE vSoLuong       INT;
  DECLARE vThangBH       INT;
  DECLARE vTenSP         VARCHAR(150);
  DECLARE vDaCo          INT;
  DECLARE vMsg           VARCHAR(255);

  SELECT d.TrangThaiXuLy, DATE(d.ThoiDiemDat), ct.SoLuong, sp.ThoiGianBaoHanh, sp.TenHienThi
    INTO vTrangThaiDon, vNgayDat, vSoLuong, vThangBH, vTenSP
    FROM CHI_TIET_DON_HANG ct
    JOIN DON_HANG d  ON d.MaDon = ct.MaDon
    JOIN SAN_PHAM sp ON sp.MaSanPham = ct.MaSanPham
   WHERE ct.MaDon = NEW.MaDon AND ct.SoDong = NEW.SoDong;

  IF vTrangThaiDon IS NULL THEN
    SET vMsg = CONCAT('Không có dòng ', NEW.SoDong, ' trong đơn hàng ', NEW.MaDon, '.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = vMsg;
  END IF;

  -- Đơn phải hoàn tất
  IF vTrangThaiDon <> 'Hoàn tất' THEN
    SET vMsg = CONCAT('Đơn hàng ', NEW.MaDon, ' đang ở trạng thái "', vTrangThaiDon,
                      '", chỉ tạo bảo hành cho đơn đã hoàn tất.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = vMsg;
  END IF;

  -- Không vượt số lượng
  SELECT COUNT(*) INTO vDaCo
    FROM BAO_HANH
   WHERE MaDon = NEW.MaDon AND SoDong = NEW.SoDong;
  IF vDaCo + 1 > vSoLuong THEN
    SET vMsg = CONCAT('Dòng ', NEW.SoDong, ' của đơn ', NEW.MaDon, ' chỉ có ', vSoLuong,
                      ' sản phẩm, đã có đủ ', vDaCo, ' hồ sơ bảo hành.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = vMsg;
  END IF;

  -- Sản phẩm phải có bảo hành
  IF vThangBH = 0 THEN
    SET vMsg = CONCAT('Sản phẩm "', LEFT(vTenSP, 60), '" không có bảo hành.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = vMsg;
  END IF;

  -- Ngày bắt đầu hợp lệ
  IF NEW.NgayBatDau < vNgayDat THEN
    SET vMsg = CONCAT('Ngày bắt đầu bảo hành ', DATE_FORMAT(NEW.NgayBatDau, '%d/%m/%Y'),
                      ' sớm hơn ngày đặt đơn ', DATE_FORMAT(vNgayDat, '%d/%m/%Y'), '.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = vMsg;
  END IF;

  -- Tính ngày hết hạn
  SET NEW.NgayHetHan = DATE_ADD(NEW.NgayBatDau, INTERVAL vThangBH MONTH);

  -- Chỉ tiếp nhận khi còn hạn
  IF NEW.TrangThai IN ('Đã tiếp nhận', 'Đang xử lý') AND CURDATE() > NEW.NgayHetHan THEN
    SET vMsg = CONCAT('Thiết bị ', NEW.SerialIMEI, ' đã hết hạn bảo hành từ ',
                      DATE_FORMAT(NEW.NgayHetHan, '%d/%m/%Y'), ', không thể tiếp nhận.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = vMsg;
  END IF;
END //

-- Sửa bảo hành
CREATE TRIGGER trg_BaoHanh_Update
BEFORE UPDATE ON BAO_HANH
FOR EACH ROW
BEGIN
  DECLARE vNgayDat  DATE;
  DECLARE vThangBH  INT;
  DECLARE vMsg      VARCHAR(255);

  -- Hồ sơ gắn với một thiết bị cố định, không chuyển sang dòng khác
  IF NEW.MaDon <> OLD.MaDon OR NEW.SoDong <> OLD.SoDong THEN
    SET vMsg = CONCAT('Hồ sơ bảo hành ', OLD.MaBaoHanh, ' gắn với dòng ', OLD.SoDong, ' của đơn ', OLD.MaDon,
                      ', không thể chuyển sang dòng đơn hàng khác.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = vMsg;
  END IF;

  SELECT DATE(d.ThoiDiemDat), sp.ThoiGianBaoHanh
    INTO vNgayDat, vThangBH
    FROM CHI_TIET_DON_HANG ct
    JOIN DON_HANG d  ON d.MaDon = ct.MaDon
    JOIN SAN_PHAM sp ON sp.MaSanPham = ct.MaSanPham
   WHERE ct.MaDon = NEW.MaDon AND ct.SoDong = NEW.SoDong;

  -- Ngày bắt đầu hợp lệ
  IF NEW.NgayBatDau < vNgayDat THEN
    SET vMsg = CONCAT('Ngày bắt đầu bảo hành ', DATE_FORMAT(NEW.NgayBatDau, '%d/%m/%Y'),
                      ' sớm hơn ngày đặt đơn ', DATE_FORMAT(vNgayDat, '%d/%m/%Y'), '.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = vMsg;
  END IF;

  -- Tính ngày hết hạn
  SET NEW.NgayHetHan = DATE_ADD(NEW.NgayBatDau, INTERVAL vThangBH MONTH);

  -- Chỉ tiếp nhận khi còn hạn
  IF NEW.TrangThai IN ('Đã tiếp nhận', 'Đang xử lý')
     AND OLD.TrangThai NOT IN ('Đã tiếp nhận', 'Đang xử lý')
     AND CURDATE() > NEW.NgayHetHan THEN
    SET vMsg = CONCAT('Thiết bị ', NEW.SerialIMEI, ' đã hết hạn bảo hành từ ',
                      DATE_FORMAT(NEW.NgayHetHan, '%d/%m/%Y'), ', không thể tiếp nhận.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = vMsg;
  END IF;
END //

-- Sửa dòng chi tiết đơn đã có bảo hành
CREATE TRIGGER trg_CTDH_BaoHanh_Update
BEFORE UPDATE ON CHI_TIET_DON_HANG
FOR EACH ROW PRECEDES trg_CTDH_GiaBatBien_Update   -- chạy trước để báo lỗi theo RB12
BEGIN
  DECLARE vSoBH INT;
  DECLARE vMsg  VARCHAR(255);

  SELECT COUNT(*) INTO vSoBH
    FROM BAO_HANH
   WHERE MaDon = OLD.MaDon AND SoDong = OLD.SoDong;

  IF vSoBH > 0 THEN
    -- Không giảm số lượng xuống dưới số hồ sơ bảo hành
    IF NEW.SoLuong < vSoBH THEN
      SET vMsg = CONCAT('Dòng ', OLD.SoDong, ' của đơn ', OLD.MaDon, ' đã có ', vSoBH,
                        ' hồ sơ bảo hành, không thể giảm số lượng xuống ', NEW.SoLuong, '.');
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = vMsg;
    END IF;

    -- Không đổi sản phẩm
    IF NEW.MaSanPham <> OLD.MaSanPham THEN
      SET vMsg = CONCAT('Dòng ', OLD.SoDong, ' của đơn ', OLD.MaDon,
                        ' đã có bảo hành, không thể đổi sang sản phẩm khác.');
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = vMsg;
    END IF;
  END IF;
END //

DELIMITER ;
