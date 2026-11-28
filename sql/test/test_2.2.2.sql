-- Chạy sau BTL2_L10_Nhom07.sql. Mọi dữ liệu thử được ROLLBACK.
-- Test dừng bằng SIGNAL nếu kết quả không đúng. Tự bắt các lỗi dự kiến.
SET NAMES utf8mb4;
USE cellphones_btl2;
DROP PROCEDURE IF EXISTS sp_Phu_TestAssert;
DROP PROCEDURE IF EXISTS sp_Phu_TestLoi;
DELIMITER $$
CREATE PROCEDURE sp_Phu_TestAssert(IN pDieuKien BOOLEAN, IN pTen VARCHAR(128))
BEGIN
  IF pDieuKien IS NULL OR NOT pDieuKien THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = pTen;
  END IF;
  SELECT CONCAT('PASS | ', pTen) AS KetQua;
END$$
CREATE PROCEDURE sp_Phu_TestLoi(IN pSQL TEXT, IN pMauLoi VARCHAR(128), IN pTen VARCHAR(128))
BEGIN
  DECLARE vLoi BOOLEAN DEFAULT FALSE;
  DECLARE vMa INT;
  DECLARE vThongBao TEXT;
  DECLARE vChuanBi BOOLEAN DEFAULT FALSE;
  BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
      GET DIAGNOSTICS CONDITION 1 vMa = MYSQL_ERRNO, vThongBao = MESSAGE_TEXT;
      IF vChuanBi THEN DEALLOCATE PREPARE phu_stmt; END IF;
      IF vMa <> 1644 OR LOCATE(pMauLoi, vThongBao) = 0 THEN RESIGNAL; END IF;
      SET vLoi = TRUE;
    END;
    SET @phu_sql = pSQL;
    PREPARE phu_stmt FROM @phu_sql;
    SET vChuanBi = TRUE;
    EXECUTE phu_stmt;
    DEALLOCATE PREPARE phu_stmt;
  END;
  CALL sp_Phu_TestAssert(vLoi, pTen);
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_Phu_TestDanXuat;
DELIMITER $$
CREATE PROCEDURE sp_Phu_TestDanXuat()
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  INSERT INTO DON_HANG(TenNguoiNhan,SDT,HinhThucNhanHang,MaTK_KhachHang,MaCuaHang,PhiGiaoHang,DC_Duong,DC_TinhThanhPho) VALUES ('Phú kiểm thử','0901234567','Giao tận nơi',7,1,30000,'Đường thử','TP. Hồ Chí Minh'); SET @d1=LAST_INSERT_ID();
  CALL sp_Phu_TestAssert((SELECT TienHang=0 AND TongPhaiTra=30000 FROM DON_HANG WHERE MaDon=@d1), 'DX01 Đơn rỗng chỉ có phí giao');
  INSERT INTO CHI_TIET_DON_HANG(MaDon,SoDong,SoLuong,DonGiaBanDaChot,MucGiamTrenDong,MaSanPham) VALUES (@d1,1,2,2000000,100000,2);
  CALL sp_Phu_TestAssert((SELECT ThanhTien=3900000 FROM CHI_TIET_DON_HANG WHERE MaDon=@d1 AND SoDong=1), 'DX02 Tính thành tiền trước tổng đơn');
  INSERT INTO CHI_TIET_DON_HANG(MaDon,SoDong,SoLuong,DonGiaBanDaChot,MucGiamTrenDong,MaSanPham) VALUES (@d1,2,1,100000,0,11);
  CALL sp_Phu_TestAssert((SELECT TienHang=4000000 AND TongPhaiTra=4030000 FROM DON_HANG WHERE MaDon=@d1), 'DX03 Cộng nhiều dòng và phí giao');
  UPDATE CHI_TIET_DON_HANG SET SoLuong=3, MucGiamTrenDong=200000 WHERE MaDon=@d1 AND SoDong=1;
  CALL sp_Phu_TestAssert((SELECT TienHang=5900000 FROM DON_HANG WHERE MaDon=@d1), 'DX04 Sửa lượng và giảm trên dòng');
  DELETE FROM CHI_TIET_DON_HANG WHERE MaDon=@d1 AND SoDong=2;
  CALL sp_Phu_TestAssert((SELECT TienHang=5800000 FROM DON_HANG WHERE MaDon=@d1), 'DX05 Xóa dòng cập nhật tổng');
  INSERT INTO DON_HANG(TenNguoiNhan,SDT,HinhThucNhanHang,MaTK_KhachHang,MaCuaHang,PhiGiaoHang,DC_Duong,DC_TinhThanhPho) VALUES ('Phú kiểm thử','0901234567','Nhận tại cửa hàng',7,1,0,'Đường thử','TP. Hồ Chí Minh'); SET @d2=LAST_INSERT_ID();
  UPDATE CHI_TIET_DON_HANG SET MaDon=@d2 WHERE MaDon=@d1;
  CALL sp_Phu_TestAssert((SELECT TienHang=0 FROM DON_HANG WHERE MaDon=@d1) AND (SELECT TienHang=5800000 FROM DON_HANG WHERE MaDon=@d2), 'DX06 Chuyển dòng cập nhật cả hai đơn');
  UPDATE KHACH_HANG SET MaHang=3 WHERE MaTaiKhoan=7; UPDATE DON_HANG SET GhiChu="Tính lại hạng" WHERE MaDon=@d2;
  CALL sp_Phu_TestAssert((SELECT SoTienGiamThanhVien=29000 AND TongPhaiTra=5771000 FROM DON_HANG WHERE MaDon=@d2), 'DX07 Giảm theo hạng hiện tại khi còn mới');
  UPDATE HANG_THANH_VIEN SET MucGiamToiDa=10000 WHERE MaHang=3; UPDATE DON_HANG SET SoTienGiamCapDon=500000 WHERE MaDon=@d2;
  CALL sp_Phu_TestAssert((SELECT SoTienGiamThanhVien=10000 AND TongPhaiTra=5290000 FROM DON_HANG WHERE MaDon=@d2), 'DX08 Áp trần giảm theo hạng và giảm cấp đơn');
  UPDATE DON_HANG SET SoTienGiamCapDon=99999999 WHERE MaDon=@d2;
  CALL sp_Phu_TestAssert((SELECT TongPhaiTra=0 FROM DON_HANG WHERE MaDon=@d2), 'DX09 Tổng phải trả không âm');
  UPDATE DON_HANG SET SoTienGiamCapDon=0 WHERE MaDon=@d2;
  UPDATE DON_HANG SET TrangThaiXuLy='Đã xác nhận' WHERE MaDon=@d2;
  UPDATE KHACH_HANG SET MaHang=5 WHERE MaTaiKhoan=7; UPDATE DON_HANG SET SoTienGiamThanhVien=999999 WHERE MaDon=@d2;
  CALL sp_Phu_TestAssert((SELECT SoTienGiamThanhVien=10000 FROM DON_HANG WHERE MaDon=@d2), 'DX10 Giữ giảm lịch sử sau xác nhận');
  CALL sp_Phu_TestLoi('UPDATE CHI_TIET_DON_HANG SET DonGiaBanDaChot=1 WHERE MaDon=@d2', 'đơn giá', 'DX11 Chặn sửa đơn giá đã chốt');
  UPDATE DON_HANG SET TrangThaiXuLy='Đang chuẩn bị' WHERE MaDon=@d2;
  UPDATE DON_HANG SET TrangThaiXuLy='Sẵn sàng nhận' WHERE MaDon=@d2;
  SELECT TongChiTieu INTO @ct FROM KHACH_HANG WHERE MaTaiKhoan=7; SELECT TongPhaiTra INTO @t FROM DON_HANG WHERE MaDon=@d2;
  UPDATE DON_HANG SET TrangThaiXuLy='Hoàn tất' WHERE MaDon=@d2;
  CALL sp_Phu_TestAssert((SELECT TongChiTieu=@ct+@t AND MaHang=2 FROM KHACH_HANG WHERE MaTaiKhoan=7), 'DX12 Hoàn tất tăng chi tiêu và xét lại hạng');
  UPDATE DON_HANG SET GhiChu="Đã nhận đủ" WHERE MaDon=@d2;
  CALL sp_Phu_TestAssert((SELECT TongChiTieu=@ct+@t FROM KHACH_HANG WHERE MaTaiKhoan=7), 'DX13 Sửa ghi chú không cộng chi tiêu hai lần');
  CALL sp_Phu_TestLoi('UPDATE DON_HANG SET TrangThaiXuLy=''Đang chuẩn bị'' WHERE MaDon=@d2', 'sai trình tự', 'DX14 Đơn hoàn tất không được quay lui');
  INSERT INTO DON_HANG(TenNguoiNhan,SDT,HinhThucNhanHang,MaTK_KhachHang,MaCuaHang,PhiGiaoHang,DC_Duong,DC_TinhThanhPho) VALUES ('Phú kiểm thử','0901234567','Nhận tại cửa hàng',7,1,0,'Đường thử','TP. Hồ Chí Minh'); SET @d3=LAST_INSERT_ID();
  INSERT INTO CHI_TIET_DON_HANG(MaDon,SoDong,SoLuong,DonGiaBanDaChot,MucGiamTrenDong,MaSanPham) VALUES (@d3,1,1,60000000,0,2);
  UPDATE DON_HANG SET TrangThaiXuLy='Đã xác nhận' WHERE MaDon=@d3;
  UPDATE DON_HANG SET TrangThaiXuLy='Đang chuẩn bị' WHERE MaDon=@d3;
  UPDATE DON_HANG SET TrangThaiXuLy='Sẵn sàng nhận' WHERE MaDon=@d3;
  UPDATE DON_HANG SET TrangThaiXuLy='Hoàn tất' WHERE MaDon=@d3;
  CALL sp_Phu_TestAssert((SELECT MaHang=5 FROM KHACH_HANG WHERE MaTaiKhoan=7), 'DX15 Vượt ngưỡng 50 triệu lên S VIP');
  CALL sp_Phu_TestAssert((SELECT SoTienGiamThanhVien=10000 FROM DON_HANG WHERE MaDon=@d2), 'DX16 Lên hạng không đổi đơn lịch sử');
  UPDATE DON_HANG SET TienHang=1,TongPhaiTra=1 WHERE MaDon=@d3;
  CALL sp_Phu_TestAssert((SELECT TienHang=60000000 AND TongPhaiTra=60000000 FROM DON_HANG WHERE MaDon=@d3), 'DX17 Ghi tay tổng tiền được tính lại');
  ROLLBACK;
END$$
DELIMITER ;
CALL sp_Phu_TestDanXuat();
DROP PROCEDURE IF EXISTS sp_Phu_TestDanXuat;
DROP PROCEDURE IF EXISTS sp_Phu_TestLoi;
DROP PROCEDURE IF EXISTS sp_Phu_TestAssert;
