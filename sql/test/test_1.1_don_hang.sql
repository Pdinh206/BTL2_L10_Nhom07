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

DROP PROCEDURE IF EXISTS sp_Phu_TestRangBuoc;
DELIMITER $$
CREATE PROCEDURE sp_Phu_TestRangBuoc()
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  INSERT INTO DON_HANG(TenNguoiNhan,SDT,HinhThucNhanHang,MaTK_KhachHang,MaCuaHang,PhiGiaoHang,DC_Duong,DC_TinhThanhPho) VALUES ('Phú kiểm thử','0901234567','Nhận tại cửa hàng',7,1,0,'Đường thử','TP. Hồ Chí Minh'); SET @d1=LAST_INSERT_ID();
  INSERT INTO CHI_TIET_DON_HANG(MaDon,SoDong,SoLuong,DonGiaBanDaChot,MucGiamTrenDong,MaSanPham) VALUES (@d1,1,2,100000,0,2);
  INSERT INTO CHI_TIET_DON_HANG(MaDon,SoDong,SoLuong,DonGiaBanDaChot,MucGiamTrenDong,MaSanPham) VALUES (@d1,2,3,100000,0,2);
  SELECT SoLuongCo,SoLuongGiu INTO @co,@giu FROM TON_KHO WHERE MaCuaHang=1 AND MaSanPham=2;
  UPDATE DON_HANG SET TrangThaiXuLy='Đã xác nhận' WHERE MaDon=@d1;
  CALL sp_Phu_TestAssert((SELECT SoLuongGiu=@giu+5 AND SoLuongCo=@co FROM TON_KHO WHERE MaCuaHang=1 AND MaSanPham=2), 'RB01 Giữ tổng sản phẩm ở nhiều dòng');
  UPDATE DON_HANG SET GhiChu="Không giữ hai lần" WHERE MaDon=@d1;
  CALL sp_Phu_TestAssert((SELECT SoLuongGiu=@giu+5 FROM TON_KHO WHERE MaCuaHang=1 AND MaSanPham=2), 'RB02 Giữ một lần khi xác nhận');
  CALL sp_Phu_TestLoi('UPDATE CHI_TIET_DON_HANG SET SoLuong=1 WHERE MaDon=@d1', 'Đơn đã chốt', 'RB03 Chặn đổi lượng sau xác nhận');
  CALL sp_Phu_TestLoi('DELETE FROM CHI_TIET_DON_HANG WHERE MaDon=@d1', 'Chỉ được xóa', 'RB04 Chặn xóa chi tiết đã giữ hàng');
  CALL sp_Phu_TestLoi('INSERT INTO CHI_TIET_DON_HANG(MaDon,SoDong,SoLuong,DonGiaBanDaChot,MaSanPham) VALUES (@d1,3,1,100000,2)', 'Chỉ được thêm', 'RB05 Chặn thêm dòng sau xác nhận');
  CALL sp_Phu_TestLoi('UPDATE DON_HANG SET MaCuaHang=2 WHERE MaDon=@d1', 'không được đổi', 'RB06 Chặn đổi kho sau giữ hàng');
  UPDATE DON_HANG SET TrangThaiXuLy='Đã hủy' WHERE MaDon=@d1;
  CALL sp_Phu_TestAssert((SELECT SoLuongGiu=@giu AND SoLuongCo=@co FROM TON_KHO WHERE MaCuaHang=1 AND MaSanPham=2), 'RB07 Hủy trước xuất hoàn lại số giữ');
  CALL sp_Phu_TestLoi('UPDATE DON_HANG SET TrangThaiXuLy=''Mới tạo'' WHERE MaDon=@d1', 'sai trình tự', 'RB08 Đơn hủy không được mở lại');
  INSERT INTO DON_HANG(TenNguoiNhan,SDT,HinhThucNhanHang,MaTK_KhachHang,MaCuaHang,PhiGiaoHang,DC_Duong,DC_TinhThanhPho) VALUES ('Phú kiểm thử','0901234567','Nhận tại cửa hàng',7,1,0,'Đường thử','TP. Hồ Chí Minh'); SET @d2=LAST_INSERT_ID();
  INSERT INTO CHI_TIET_DON_HANG(MaDon,SoDong,SoLuong,DonGiaBanDaChot,MucGiamTrenDong,MaSanPham) VALUES (@d2,1,2,100000,0,2);
  UPDATE DON_HANG SET TrangThaiXuLy='Đã xác nhận' WHERE MaDon=@d2;
  UPDATE DON_HANG SET TrangThaiXuLy='Đang chuẩn bị' WHERE MaDon=@d2;
  UPDATE DON_HANG SET TrangThaiXuLy='Sẵn sàng nhận' WHERE MaDon=@d2;
  CALL sp_Phu_TestAssert((SELECT SoLuongCo=@co-2 AND SoLuongGiu=@giu FROM TON_KHO WHERE MaCuaHang=1 AND MaSanPham=2), 'RB09 Xuất trừ số có và số giữ');
  CALL sp_Phu_TestLoi('UPDATE DON_HANG SET TrangThaiXuLy=''Đã hủy'' WHERE MaDon=@d2', 'sai trình tự', 'RB10 Không hủy khi sẵn sàng nhận');
  UPDATE DON_HANG SET TrangThaiXuLy='Hoàn tất' WHERE MaDon=@d2;
  CALL sp_Phu_TestAssert((SELECT SoLuongCo=@co-2 FROM TON_KHO WHERE MaCuaHang=1 AND MaSanPham=2), 'RB11 Hoàn tất không trừ kho lần nữa');
  INSERT INTO DON_HANG(TenNguoiNhan,SDT,HinhThucNhanHang,MaTK_KhachHang,MaCuaHang,PhiGiaoHang,DC_Duong,DC_TinhThanhPho) VALUES ('Phú kiểm thử','0901234567','Nhận tại cửa hàng',7,1,0,'Đường thử','TP. Hồ Chí Minh'); SET @d3=LAST_INSERT_ID();
  INSERT INTO CHI_TIET_DON_HANG(MaDon,SoDong,SoLuong,DonGiaBanDaChot,MucGiamTrenDong,MaSanPham) VALUES (@d3,1,100000,100000,0,2);
  CALL sp_Phu_TestLoi('UPDATE DON_HANG SET TrangThaiXuLy=''Đã xác nhận'' WHERE MaDon=@d3', 'thiếu tồn', 'RB12 Chặn xác nhận vượt tồn');
  CALL sp_Phu_TestAssert((SELECT TrangThaiXuLy="Mới tạo" FROM DON_HANG WHERE MaDon=@d3), 'RB13 Thiếu tồn rollback trạng thái');
  INSERT INTO DON_HANG(TenNguoiNhan,SDT,HinhThucNhanHang,MaTK_KhachHang,MaCuaHang,PhiGiaoHang,DC_Duong,DC_TinhThanhPho) VALUES ('Phú kiểm thử','0901234567','Nhận tại cửa hàng',7,1,0,'Đường thử','TP. Hồ Chí Minh'); SET @d4=LAST_INSERT_ID();
  INSERT INTO CHI_TIET_DON_HANG(MaDon,SoDong,SoLuong,DonGiaBanDaChot,MucGiamTrenDong,MaSanPham) VALUES (@d4,1,1,100000,0,2);
  INSERT INTO CHI_TIET_DON_HANG(MaDon,SoDong,SoLuong,DonGiaBanDaChot,MucGiamTrenDong,MaSanPham) VALUES (@d4,2,1,100000,0,12);
  SELECT SoLuongGiu INTO @truoc FROM TON_KHO WHERE MaCuaHang=1 AND MaSanPham=2;
  CALL sp_Phu_TestLoi('UPDATE DON_HANG SET TrangThaiXuLy=''Đã xác nhận'' WHERE MaDon=@d4', 'thiếu tồn', 'RB14 Thiếu dòng kho ở sản phẩm sau');
  CALL sp_Phu_TestAssert((SELECT SoLuongGiu=@truoc FROM TON_KHO WHERE MaCuaHang=1 AND MaSanPham=2), 'RB15 Rollback cả sản phẩm đã giữ trước lỗi');
  INSERT INTO DON_HANG(TenNguoiNhan,SDT,HinhThucNhanHang,MaTK_KhachHang,MaCuaHang,PhiGiaoHang,DC_Duong,DC_TinhThanhPho) VALUES ('Phú kiểm thử','0901234567','Nhận tại cửa hàng',7,1,0,'Đường thử','TP. Hồ Chí Minh'); SET @d5=LAST_INSERT_ID();
  CALL sp_Phu_TestLoi('UPDATE DON_HANG SET TrangThaiXuLy=''Đã xác nhận'' WHERE MaDon=@d5', 'chưa có chi tiết', 'RB16 Không xác nhận đơn rỗng');
  INSERT INTO CHI_TIET_DON_HANG(MaDon,SoDong,SoLuong,DonGiaBanDaChot,MucGiamTrenDong,MaSanPham) VALUES (@d5,1,1,100000,0,2);
  CALL sp_Phu_TestLoi('UPDATE DON_HANG SET TrangThaiXuLy=''Hoàn tất'' WHERE MaDon=@d5', 'sai trình tự', 'RB17 Không bỏ qua trạng thái');
  UPDATE DON_HANG SET TrangThaiXuLy='Đã xác nhận' WHERE MaDon=@d5;
  UPDATE DON_HANG SET TrangThaiXuLy='Đang chuẩn bị' WHERE MaDon=@d5;
  CALL sp_Phu_TestLoi('UPDATE DON_HANG SET TrangThaiXuLy=''Đang giao'' WHERE MaDon=@d5', 'sai trình tự', 'RB18 Nhận tại cửa hàng không chuyển đang giao');
  INSERT INTO DON_HANG(TenNguoiNhan,SDT,HinhThucNhanHang,MaTK_KhachHang,MaCuaHang,PhiGiaoHang,DC_Duong,DC_TinhThanhPho) VALUES ('Phú kiểm thử','0901234567','Giao tận nơi',7,1,30000,'Đường thử','TP. Hồ Chí Minh'); SET @d6=LAST_INSERT_ID();
  INSERT INTO CHI_TIET_DON_HANG(MaDon,SoDong,SoLuong,DonGiaBanDaChot,MucGiamTrenDong,MaSanPham) VALUES (@d6,1,1,100000,0,2);
  UPDATE DON_HANG SET TrangThaiXuLy='Đã xác nhận' WHERE MaDon=@d6;
  UPDATE DON_HANG SET TrangThaiXuLy='Đang chuẩn bị' WHERE MaDon=@d6;
  CALL sp_Phu_TestLoi('UPDATE DON_HANG SET TrangThaiXuLy=''Sẵn sàng nhận'' WHERE MaDon=@d6', 'sai trình tự', 'RB19 Giao tận nơi không chuyển sẵn sàng nhận');
  UPDATE DON_HANG SET TrangThaiXuLy='Đang giao' WHERE MaDon=@d6;
  UPDATE KHACH_HANG SET MaHang=1 WHERE MaTaiKhoan=7;
  INSERT INTO DON_HANG(TenNguoiNhan,SDT,HinhThucNhanHang,MaTK_KhachHang,MaCuaHang,PhiGiaoHang,DC_Duong,DC_TinhThanhPho) VALUES ('Phú kiểm thử','0901234567','Nhận tại cửa hàng',7,1,0,'Đường thử','TP. Hồ Chí Minh'); SET @dp=LAST_INSERT_ID();
  INSERT INTO CHI_TIET_DON_HANG(MaDon,SoDong,SoLuong,DonGiaBanDaChot,MucGiamTrenDong,MaSanPham) VALUES (@dp,1,1,1000000,0,2);
  INSERT INTO THANH_TOAN(MaGiaoDich,PhuongThucThanhToan,SoTien,TrangThai,MaDon) VALUES ('PHU_TEST_A','Tiền mặt',600000,'Thành công',@dp);
  CALL sp_Phu_TestAssert((SELECT SUM(SoTien)=600000 FROM THANH_TOAN WHERE MaDon=@dp), 'RB20 Thanh toán một phần hợp lệ');
  CALL sp_Phu_TestLoi('INSERT INTO THANH_TOAN(MaGiaoDich,PhuongThucThanhToan,SoTien,TrangThai,MaDon) VALUES (''PHU_TEST_B'',''Tiền mặt'',400001,''Thành công'',@dp)', 'vượt tổng', 'RB21 Chặn thêm thanh toán vượt một đồng');
  INSERT INTO THANH_TOAN(MaGiaoDich,PhuongThucThanhToan,SoTien,TrangThai,MaDon) VALUES ('PHU_TEST_B','Tiền mặt',400000,'Đang xử lý',@dp);
  UPDATE THANH_TOAN SET TrangThai='Thành công' WHERE MaGiaoDich='PHU_TEST_B';
  CALL sp_Phu_TestAssert((SELECT SUM(SoTien)=1000000 FROM THANH_TOAN WHERE MaDon=@dp AND TrangThai="Thành công"), 'RB22 Đổi trạng thái thanh toán đến đúng tổng');
  UPDATE THANH_TOAN SET SoTien=SoTien WHERE MaGiaoDich='PHU_TEST_A';
  CALL sp_Phu_TestAssert((SELECT SoTien=600000 FROM THANH_TOAN WHERE MaGiaoDich="PHU_TEST_A"), 'RB23 Sửa giao dịch không cộng lại chính nó');
  CALL sp_Phu_TestLoi('UPDATE THANH_TOAN SET SoTien=600001 WHERE MaGiaoDich=''PHU_TEST_A''', 'vượt tổng', 'RB24 Chặn sửa tiền vượt một đồng');
  CALL sp_Phu_TestLoi('UPDATE DON_HANG SET SoTienGiamCapDon=1 WHERE MaDon=@dp', 'nhỏ hơn số tiền', 'RB25 Chặn giảm tổng dưới tiền đã thu');
  CALL sp_Phu_TestLoi('UPDATE CHI_TIET_DON_HANG SET SoLuong=1,DonGiaBanDaChot=999999 WHERE MaDon=@dp', 'nhỏ hơn số tiền', 'RB26 Sửa chi tiết không được làm vượt tiền đã thu');
  CALL sp_Phu_TestAssert((SELECT ThanhTien=1000000 FROM CHI_TIET_DON_HANG WHERE MaDon=@dp), 'RB27 Lỗi tổng tiền rollback chi tiết');
  INSERT INTO DON_HANG(TenNguoiNhan,SDT,HinhThucNhanHang,MaTK_KhachHang,MaCuaHang,PhiGiaoHang,DC_Duong,DC_TinhThanhPho) VALUES ('Phú kiểm thử','0901234567','Nhận tại cửa hàng',7,1,0,'Đường thử','TP. Hồ Chí Minh'); SET @dp2=LAST_INSERT_ID();
  INSERT INTO CHI_TIET_DON_HANG(MaDon,SoDong,SoLuong,DonGiaBanDaChot,MucGiamTrenDong,MaSanPham) VALUES (@dp2,1,1,100000,0,2);
  CALL sp_Phu_TestLoi('UPDATE THANH_TOAN SET MaDon=@dp2 WHERE MaGiaoDich=''PHU_TEST_A''', 'vượt tổng', 'RB28 Chặn chuyển giao dịch sang đơn nhỏ hơn');
  UPDATE THANH_TOAN SET TrangThai='Thất bại' WHERE MaGiaoDich='PHU_TEST_B'; UPDATE THANH_TOAN SET SoTien=700000 WHERE MaGiaoDich='PHU_TEST_A';
  CALL sp_Phu_TestAssert((SELECT SUM(SoTien)=700000 FROM THANH_TOAN WHERE MaDon=@dp AND TrangThai="Thành công"), 'RB29 Giao dịch thất bại không tính vào tổng');
  CALL sp_Phu_TestLoi('UPDATE CHI_TIET_DON_HANG SET MaDon=@d2 WHERE MaDon=@dp2', 'Đơn đã chốt', 'RB30 Chặn chuyển chi tiết vào đơn đã hoàn tất');
  ROLLBACK;
END$$
DELIMITER ;
CALL sp_Phu_TestRangBuoc();
DROP PROCEDURE IF EXISTS sp_Phu_TestRangBuoc;
DROP PROCEDURE IF EXISTS sp_Phu_TestLoi;
DROP PROCEDURE IF EXISTS sp_Phu_TestAssert;
