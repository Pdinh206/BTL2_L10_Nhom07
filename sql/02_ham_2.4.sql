-- =====================================================================
-- 2.4 HÀM: fn_TonKhoKhaDung, fn_TinhTienGiamPhieu
-- Người thực hiện: Nguyễn Đỗ Bảo Long
-- =====================================================================
SET NAMES utf8mb4;
USE cellphones_btl2;

-- =====================================================================
-- 2.4 HÀM NGHIỆP VỤ CSDL (phần của Long) – 2 Hàm
--   fn_TonKhoKhaDung      : Tính tổng tồn kho khả dụng của sản phẩm
--   fn_TinhTienGiamPhieu  : Tính số tiền giảm giá hợp lệ từ phiếu giảm giá
-- 
-- Thỏa mãn yêu cầu mục 2.4 BTL2:
--   1. Chứa câu lệnh IF và/hoặc LOOP để tính toán dữ liệu được lưu trữ.
--   2. Có sử dụng CON TRỎ (CURSOR).
--   3. Chứa câu lệnh truy vấn dữ liệu từ các bảng để kiểm tra tính toán.
--   4. Có tham số đầu vào và kiểm tra hợp lệ tham số đầu vào.
-- Database: cellphones_btl2
-- =====================================================================
-- ---------------------------------------------------------------------
-- 2.4a fn_TonKhoKhaDung
-- Mục đích: Tính tổng số lượng hàng tồn kho khả dụng (tồn thực có trừ đi
--           số lượng đã giữ cho đơn hàng chưa xuất) của một sản phẩm trên
--           tất cả các cửa hàng đang hoạt động trong hệ thống.
-- Tham số:
--   p_MaSanPham : Mã sản phẩm cần tra cứu
-- Trả về:
--   Tổng số lượng khả dụng (INT)
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_TonKhoKhaDung;
DELIMITER $$
CREATE FUNCTION fn_TonKhoKhaDung(p_MaSanPham INT)
RETURNS INT
READS SQL DATA
NOT DETERMINISTIC
BEGIN
    DECLARE v_tongKhaDung INT DEFAULT 0;
    DECLARE v_tonTungKho  INT DEFAULT 0;
    DECLARE v_tonTai      INT DEFAULT 0;
    DECLARE v_done        INT DEFAULT 0;
    DECLARE v_msg         VARCHAR(255);

    -- 1. Khai báo Con trỏ (CURSOR) duyệt tồn kho ở các cửa hàng đang hoạt động
    DECLARE cur_TonKho CURSOR FOR
        SELECT (tk.SoLuongCo - tk.SoLuongGiu)
        FROM TON_KHO tk
        JOIN CUA_HANG ch ON ch.MaCuaHang = tk.MaCuaHang
        WHERE tk.MaSanPham = p_MaSanPham
          AND ch.TrangThaiHoatDong = 'Đang hoạt động';

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    -- 2. Kiểm tra tham số đầu vào
    IF p_MaSanPham IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Mã sản phẩm không được để trống (NULL).';
    END IF;

    -- Kiểm tra sản phẩm có tồn tại trong hệ thống hay không
    SELECT COUNT(*) INTO v_tonTai
    FROM SAN_PHAM
    WHERE MaSanPham = p_MaSanPham;

    IF v_tonTai = 0 THEN
        SET v_msg = CONCAT('Sản phẩm #', p_MaSanPham, ' không tồn tại trong hệ thống.');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- 3. Mở con trỏ và duyệt từng cửa hàng bằng vòng lặp LOOP
    OPEN cur_TonKho;
    read_loop: LOOP
        FETCH cur_TonKho INTO v_tonTungKho;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        -- Chỉ cộng dồn phần khả dụng dương (tránh lỗi dữ liệu âm nếu có)
        IF v_tonTungKho > 0 THEN
            SET v_tongKhaDung = v_tongKhaDung + v_tonTungKho;
        END IF;
    END LOOP read_loop;
    CLOSE cur_TonKho;

    RETURN v_tongKhaDung;
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- 2.4b fn_TinhTienGiamPhieu
-- Mục đích: Tính toán số tiền được giảm khi áp dụng một phiếu giảm giá
--           cho một khách hàng với giá trị tiền hàng cụ thể theo RB7:
--             - Kiểm tra tham số đầu vào (Mã phiếu, Mã khách hàng, Tiền hàng)
--             - Phiếu đang hoạt động (TrangThai = 'Hoạt động')
--             - Thời điểm áp dụng nằm trong khoảng thời gian hiệu lực của phiếu
--               (Mặc định dùng NOW(); khi gọi từ trigger AP_DUNG thì dùng
--                thời điểm đặt đơn @ap_dung_thoi_diem_dat theo đúng RB7)
--             - Phiếu còn lượt sử dụng (SoLuotDaDung < SoLuotPhatHanh)
--             - Giá trị đơn đạt mức tối thiểu (p_TienHang >= GiaTriDonToiThieu)
--             - Hạng thành viên của Khách Hàng nằm trong các hạng mà phiếu
--               dành cho (duyệt bảng PHIEU_DANH_CHO_HANG bằng CURSOR)
--             - Số tiền giảm không vượt quá mức giảm tối đa của phiếu
--               và không vượt quá tiền hàng của đơn.
--           Nếu không đạt điều kiện áp dụng của phiếu, hàm trả về 0.
-- Tham số:
--   p_MaPhieu       : Mã phiếu giảm giá (VARCHAR(20))
--   p_MaTK_KhachHang: Mã tài khoản của khách hàng (INT)
--   p_TienHang      : Tiền hàng của đơn (DECIMAL(15,0))
-- Trả về:
--   Số tiền giảm hợp lệ (DECIMAL(15,0))
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_TinhTienGiamPhieu;
DELIMITER $$
CREATE FUNCTION fn_TinhTienGiamPhieu(
    p_MaPhieu        VARCHAR(20),
    p_MaTK_KhachHang INT,
    p_TienHang       DECIMAL(15,0)
)
RETURNS DECIMAL(15,0)
READS SQL DATA
NOT DETERMINISTIC
BEGIN
    -- Biến lưu thông tin phiếu
    DECLARE v_kieuGiam      VARCHAR(10);
    DECLARE v_giaTriGiam    DECIMAL(15,2);
    DECLARE v_mucGiamToiDa  DECIMAL(15,0);
    DECLARE v_donToiThieu   DECIMAL(15,0);
    DECLARE v_batDau        DATETIME;
    DECLARE v_ketThuc       DATETIME;
    DECLARE v_phatHanh      INT;
    DECLARE v_daDung        INT;
    DECLARE v_trangThai     VARCHAR(20);
    DECLARE v_thoiDiemXet   DATETIME;

    -- Biến kiểm tra hạng thành viên
    DECLARE v_maHangKH      INT DEFAULT NULL;
    DECLARE v_hangChoPhep   INT;
    DECLARE v_duocApDung    INT DEFAULT 0;
    DECLARE v_done          INT DEFAULT 0;

    -- Biến tính toán kết quả và báo lỗi
    DECLARE v_tienGiam      DECIMAL(15,0) DEFAULT 0;
    DECLARE v_msg           VARCHAR(255);

    -- Khai báo Con trỏ (CURSOR) duyệt bảng PHIEU_DANH_CHO_HANG
    DECLARE cur_Hang CURSOR FOR
        SELECT MaHang
        FROM PHIEU_DANH_CHO_HANG
        WHERE MaPhieu = p_MaPhieu;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    -- 1. Kiểm tra tính hợp lệ của tham số đầu vào
    IF p_MaPhieu IS NULL OR TRIM(p_MaPhieu) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Mã phiếu giảm giá không được để trống.';
    END IF;

    IF p_MaTK_KhachHang IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Mã khách hàng không được để trống (NULL).';
    END IF;

    IF p_TienHang IS NULL OR p_TienHang < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Tiền hàng không hợp lệ (phải >= 0).';
    END IF;

    -- 2. Lấy hạng thành viên của khách hàng
    SELECT MaHang INTO v_maHangKH
    FROM KHACH_HANG
    WHERE MaTaiKhoan = p_MaTK_KhachHang;

    IF v_maHangKH IS NULL THEN
        SET v_msg = CONCAT('Khách hàng #', p_MaTK_KhachHang, ' không tồn tại trong hệ thống.');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- 3. Lấy thông tin phiếu giảm giá
    SELECT KieuGiam, GiaTriGiam, MucGiamToiDa, GiaTriDonToiThieu,
           ThoiDiemBatDau, ThoiDiemKetThuc, SoLuotPhatHanh, SoLuotDaDung, TrangThai
    INTO v_kieuGiam, v_giaTriGiam, v_mucGiamToiDa, v_donToiThieu,
         v_batDau, v_ketThuc, v_phatHanh, v_daDung, v_trangThai
    FROM PHIEU_GIAM_GIA
    WHERE MaPhieu = p_MaPhieu;

    -- Không tìm thấy phiếu
    IF v_kieuGiam IS NULL THEN
        SET v_msg = CONCAT('Mã phiếu giảm giá "', p_MaPhieu, '" không tồn tại trong hệ thống.');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Tiền hàng bằng 0 thì số tiền giảm bằng 0
    IF p_TienHang = 0 THEN
        RETURN 0;
    END IF;

    -- 4. Sử dụng câu lệnh IF kiểm tra các điều kiện nghiệp vụ của RB7
    --    (Nếu không đạt điều kiện nào thì trả về 0)
    -- 4.1. Phiếu phải đang hoạt động
    IF v_trangThai <> 'Hoạt động' THEN
        RETURN 0;
    END IF;

    -- 4.2. Thời điểm đặt đơn (hoặc thời điểm hiện tại khi gọi trực tiếp)
    --      phải nằm trong khoảng thời gian hiệu lực của phiếu
    SET v_thoiDiemXet = COALESCE(@ap_dung_thoi_diem_dat, NOW());
    IF v_thoiDiemXet < v_batDau OR v_thoiDiemXet > v_ketThuc THEN
        RETURN 0;
    END IF;

    -- 4.3. Phiếu phải còn lượt sử dụng
    IF v_daDung >= v_phatHanh THEN
        RETURN 0;
    END IF;

    -- 4.4. Giá trị đơn phải đạt mức tối thiểu
    IF p_TienHang < v_donToiThieu THEN
        RETURN 0;
    END IF;

    -- 5. Sử dụng Con trỏ (CURSOR) duyệt bảng PHIEU_DANH_CHO_HANG
    --    xem hạng thành viên của Khách Hàng có nằm trong các hạng mà phiếu dành cho không
    OPEN cur_Hang;
    hang_loop: LOOP
        FETCH cur_Hang INTO v_hangChoPhep;
        IF v_done = 1 THEN
            LEAVE hang_loop;
        END IF;

        IF v_hangChoPhep = v_maHangKH THEN
            SET v_duocApDung = 1;
            LEAVE hang_loop;
        END IF;
    END LOOP hang_loop;
    CLOSE cur_Hang;

    -- Nếu hạng khách hàng không nằm trong các hạng mà phiếu dành cho -> trả về 0
    IF v_duocApDung = 0 THEN
        RETURN 0;
    END IF;

    -- 6. Tính số tiền giảm theo loại phiếu (Phần trăm hoặc Số tiền)
    IF v_kieuGiam = 'Phần trăm' THEN
        SET v_tienGiam = ROUND(p_TienHang * v_giaTriGiam / 100);
    ELSE
        SET v_tienGiam = v_giaTriGiam;
    END IF;

    -- Số tiền giảm không được vượt quá mức giảm tối đa của phiếu (nếu có)
    IF v_mucGiamToiDa IS NOT NULL AND v_tienGiam > v_mucGiamToiDa THEN
        SET v_tienGiam = v_mucGiamToiDa;
    END IF;

    -- Số tiền giảm không được vượt quá tiền hàng của đơn
    IF v_tienGiam > p_TienHang THEN
        SET v_tienGiam = p_TienHang;
    END IF;

    RETURN v_tienGiam;
END$$
DELIMITER ;
