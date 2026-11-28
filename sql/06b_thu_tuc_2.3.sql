-- =====================================================================
-- 2.3 THỦ TỤC TRUY VẤN: sp_TimSanPhamConHang, sp_ThongKeDoanhThuCuaHang
-- Người thực hiện: Nguyễn Quốc Thắng
-- =====================================================================
SET NAMES utf8mb4;
USE cellphones_btl2;

-- Mục 2.3 – Hai thủ tục truy vấn của Thắng
DROP PROCEDURE IF EXISTS sp_TimSanPhamConHang;
DROP PROCEDURE IF EXISTS sp_ThongKeDoanhThuCuaHang;
DELIMITER $$

CREATE PROCEDURE sp_TimSanPhamConHang(
    IN p_TuKhoa VARCHAR(150),
    IN p_ThuongHieu VARCHAR(50),
    IN p_MaCuaHang INT,
    IN p_GiaTu DECIMAL(15,0),
    IN p_GiaDen DECIMAL(15,0)
)
READS SQL DATA
BEGIN
    IF p_GiaTu < 0 OR p_GiaDen < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khoảng giá phải không âm';
    END IF;
    IF p_GiaTu > p_GiaDen THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Giá từ không được lớn hơn giá đến';
    END IF;

    WITH TonKhaDung AS (
        SELECT tk.MaSanPham, SUM(tk.SoLuongCo - tk.SoLuongGiu) AS TonKhaDung
        FROM TON_KHO AS tk
        WHERE p_MaCuaHang IS NULL OR tk.MaCuaHang = p_MaCuaHang
        GROUP BY tk.MaSanPham
    ),
    DanhGiaDaDuyet AS (
        SELECT MaSanPham, ROUND(AVG(SoSao), 2) AS DiemTrungBinh, COUNT(*) AS SoDanhGia
        FROM DANH_GIA
        WHERE TrangThaiHienThi = 'Đã duyệt'
        GROUP BY MaSanPham
    )
    SELECT sp.MaSanPham, sp.MaSKU, sp.TenHienThi, sp.ThuongHieu,
           sp.DongMay, sp.Mau, sp.DungLuong, sp.CauHinh, sp.TinhTrang,
           sp.GiaNiemYet, sp.GiaBan, sp.ThoiGianBaoHanh, sp.MoTa,
           sp.TrangThaiKinhDoanh, dm.MaDanhMuc, dm.Ten AS TenDanhMuc,
           COALESCE(tk.TonKhaDung, 0) AS TonKhaDung,
           dg.DiemTrungBinh, COALESCE(dg.SoDanhGia, 0) AS SoDanhGia
    FROM SAN_PHAM AS sp
    INNER JOIN DANH_MUC AS dm ON dm.MaDanhMuc = sp.MaDanhMuc
    LEFT JOIN TonKhaDung AS tk ON tk.MaSanPham = sp.MaSanPham
    LEFT JOIN DanhGiaDaDuyet AS dg ON dg.MaSanPham = sp.MaSanPham
    WHERE (NULLIF(TRIM(p_TuKhoa), '') IS NULL
           OR LOCATE(TRIM(p_TuKhoa), sp.TenHienThi) > 0
           OR LOCATE(TRIM(p_TuKhoa), sp.MaSKU) > 0)
      AND (NULLIF(TRIM(p_ThuongHieu), '') IS NULL OR sp.ThuongHieu = TRIM(p_ThuongHieu))
      AND (p_GiaTu IS NULL OR sp.GiaBan >= p_GiaTu)
      AND (p_GiaDen IS NULL OR sp.GiaBan <= p_GiaDen)
      AND (p_MaCuaHang IS NULL OR tk.TonKhaDung > 0)
    ORDER BY sp.GiaBan ASC, sp.MaSanPham ASC;
END$$

CREATE PROCEDURE sp_ThongKeDoanhThuCuaHang(
    IN p_TuNgay DATE,
    IN p_DenNgay DATE,
    IN p_TinhThanh VARCHAR(50),
    IN p_DoanhThuToiThieu DECIMAL(20,0)
)
READS SQL DATA
BEGIN
    IF p_TuNgay IS NULL OR p_DenNgay IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cần nhập đủ từ ngày và đến ngày';
    END IF;
    IF p_TuNgay > p_DenNgay THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Từ ngày không được sau đến ngày';
    END IF;
    IF p_DoanhThuToiThieu < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Doanh thu tối thiểu phải không âm';
    END IF;

    SELECT ch.MaCuaHang, ch.Ten AS TenCuaHang, ch.DC_TinhThanhPho AS TinhThanh,
           COUNT(DISTINCT dh.MaDon) AS SoDon,
           SUM(ct.SoLuong) AS SoMay,
           SUM(ct.ThanhTien) AS DoanhThu,
           ROUND(SUM(ct.ThanhTien) / COUNT(DISTINCT dh.MaDon), 2) AS GiaTriDonTrungBinh
    FROM CUA_HANG AS ch
    INNER JOIN DON_HANG AS dh ON dh.MaCuaHang = ch.MaCuaHang
    INNER JOIN CHI_TIET_DON_HANG AS ct ON ct.MaDon = dh.MaDon
    WHERE dh.TrangThaiXuLy = 'Hoàn tất'
      AND dh.ThoiDiemDat >= p_TuNgay
      AND dh.ThoiDiemDat <= TIMESTAMP(p_DenNgay, '23:59:59')
      AND (NULLIF(TRIM(p_TinhThanh), '') IS NULL OR ch.DC_TinhThanhPho = TRIM(p_TinhThanh))
    GROUP BY ch.MaCuaHang, ch.Ten, ch.DC_TinhThanhPho
    HAVING SUM(ct.ThanhTien) >= COALESCE(p_DoanhThuToiThieu, 0)
    ORDER BY DoanhThu DESC, ch.MaCuaHang ASC;
END$$

DELIMITER ;
