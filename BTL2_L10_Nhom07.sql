-- =====================================================================
-- BTL2 - HỆ CƠ SỞ DỮ LIỆU (CO2013) - Lớp L10 - Nhóm 07
-- Đề tài: Hệ thống quản lý bán lẻ trực tuyến CellphoneS
-- File GHÉP: chạy 1 lần là có đủ CSDL cellphones_btl2 (MySQL 8.0 trở lên).
--   mysql -u root -p --default-character-set=utf8mb4 < BTL2_L10_Nhom07.sql
-- Thứ tự: tạo bảng -> hàm 2.4 -> trigger 1.1 -> trigger 2.2.1 -> trigger 2.2.2
--         -> thủ tục 2.1 -> thủ tục 2.3 -> dữ liệu mẫu 1.2
-- =====================================================================


-- #####################################################################
-- FILE: 01_tao_bang.sql
-- #####################################################################
-- =====================================================================
-- 1.1 TẠO BẢNG (22 bảng) - CSDL cellphones_btl2, MySQL 8.0
-- Người thực hiện: Đinh Hữu Phúc
-- =====================================================================
SET NAMES utf8mb4;
DROP DATABASE IF EXISTS cellphones_btl2;
CREATE DATABASE cellphones_btl2
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_as_ci;   
USE cellphones_btl2;

-- Bảng Hạng thành viên
CREATE TABLE HANG_THANH_VIEN (
  MaHang          INT            NOT NULL AUTO_INCREMENT,
  TenHang         VARCHAR(30)    NOT NULL,
  NguongChiTieu   DECIMAL(15,0)  NOT NULL,
  TyLeGiam        DECIMAL(5,2)   NOT NULL DEFAULT 0,
  MucGiamToiDa    DECIMAL(15,0),  
  MoTa            VARCHAR(255),
  CONSTRAINT PK_HANG_THANH_VIEN PRIMARY KEY (MaHang),
  CONSTRAINT UQ_HANG_Ten        UNIQUE (TenHang),
  CONSTRAINT UQ_HANG_Nguong     UNIQUE (NguongChiTieu),
  CONSTRAINT CK_HANG_Nguong     CHECK (NguongChiTieu >= 0),
  CONSTRAINT CK_HANG_TyLe       CHECK (TyLeGiam BETWEEN 0 AND 100),
  CONSTRAINT CK_HANG_MucToiDa   CHECK (MucGiamToiDa >= 0)
) ENGINE = InnoDB;

-- Bảng Tài khoản
CREATE TABLE TAI_KHOAN (
  MaTaiKhoan          INT           NOT NULL AUTO_INCREMENT,
  ThuDienTu           VARCHAR(100)  NOT NULL,
  SoDienThoai         VARCHAR(15)   NOT NULL,
  MatKhau             CHAR(64)      NOT NULL,
  TrangThaiHoatDong   VARCHAR(20)   NOT NULL DEFAULT 'Hoạt động',
  ThoiGianTao         DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT PK_TAI_KHOAN     PRIMARY KEY (MaTaiKhoan),
  CONSTRAINT UQ_TK_Email      UNIQUE (ThuDienTu),
  CONSTRAINT UQ_TK_SDT        UNIQUE (SoDienThoai),
  CONSTRAINT CK_TK_TrangThai  CHECK (TrangThaiHoatDong IN ('Chưa xác thực', 'Hoạt động', 'Tạm khóa', 'Bị khóa', 'Đã đóng')),
  CONSTRAINT CK_TK_Email      CHECK (ThuDienTu LIKE '_%@_%._%'),
  CONSTRAINT CK_TK_SDT        CHECK (SoDienThoai REGEXP '^0[0-9]{9,10}$')
) ENGINE = InnoDB;

-- Bảng Cửa hàng
CREATE TABLE CUA_HANG (
  MaCuaHang           INT           NOT NULL AUTO_INCREMENT,
  Ten                 VARCHAR(100)  NOT NULL,
  DC_SoNha            VARCHAR(20)   NOT NULL,
  DC_Duong            VARCHAR(100)  NOT NULL,
  DC_PhuongXa         VARCHAR(100)  NOT NULL,
  DC_TinhThanhPho     VARCHAR(50)   NOT NULL,
  SoDienThoai         VARCHAR(15)   NOT NULL,
  GioMoCua            VARCHAR(30)   NOT NULL,
  TrangThaiHoatDong   VARCHAR(20)   NOT NULL DEFAULT 'Đang hoạt động',
  CONSTRAINT PK_CUA_HANG     PRIMARY KEY (MaCuaHang),
  CONSTRAINT CK_CH_TrangThai CHECK (TrangThaiHoatDong IN ('Đang hoạt động', 'Tạm đóng'))
) ENGINE = InnoDB;

-- Bảng Nhân viên
CREATE TABLE NHAN_VIEN (
  MaTaiKhoan      INT           NOT NULL,
  MaNhanVien      VARCHAR(10)   NOT NULL,
  Ho              VARCHAR(50)   NOT NULL,
  Ten             VARCHAR(30)   NOT NULL,
  ChucVu          VARCHAR(50)   NOT NULL,
  VaiTroTruyCap   VARCHAR(30)   NOT NULL,
  NgayLamViec     DATE          NOT NULL,
  MaCuaHang       INT           NOT NULL,
  CONSTRAINT PK_NHAN_VIEN    PRIMARY KEY (MaTaiKhoan),
  CONSTRAINT UQ_NV_Ma        UNIQUE (MaNhanVien),
  CONSTRAINT FK_NV_TaiKhoan  FOREIGN KEY (MaTaiKhoan) REFERENCES TAI_KHOAN (MaTaiKhoan),
  CONSTRAINT FK_NV_CuaHang   FOREIGN KEY (MaCuaHang)  REFERENCES CUA_HANG (MaCuaHang),
  CONSTRAINT CK_NV_VaiTro    CHECK (VaiTroTruyCap IN ('Quản trị viên', 'Quản lý kho',
                                                      'Chăm sóc khách hàng', 'Bán hàng'))
) ENGINE = InnoDB;

-- Bảng Khách hàng
CREATE TABLE KHACH_HANG (
  MaTaiKhoan      INT            NOT NULL,
  MaKhachHang     VARCHAR(10)    NOT NULL,
  Ho              VARCHAR(50)    NOT NULL,
  Ten             VARCHAR(30)    NOT NULL,
  NgaySinh        DATE,
  GioiTinh        VARCHAR(5),
  MaHang          INT            NOT NULL DEFAULT 1,
  TongChiTieu     DECIMAL(15,0)  NOT NULL DEFAULT 0,
  CONSTRAINT PK_KHACH_HANG   PRIMARY KEY (MaTaiKhoan),
  CONSTRAINT UQ_KH_Ma        UNIQUE (MaKhachHang),
  CONSTRAINT FK_KH_TaiKhoan  FOREIGN KEY (MaTaiKhoan) REFERENCES TAI_KHOAN (MaTaiKhoan),
  CONSTRAINT FK_KH_Hang      FOREIGN KEY (MaHang)     REFERENCES HANG_THANH_VIEN (MaHang),
  CONSTRAINT CK_KH_GioiTinh  CHECK (GioiTinh IN ('Nam', 'Nữ', 'Khác')),
  CONSTRAINT CK_KH_ChiTieu   CHECK (TongChiTieu >= 0)
) ENGINE = InnoDB;

-- Bảng Địa chỉ nhận hàng
CREATE TABLE DIA_CHI_NHAN_HANG (
  MaTaiKhoan  INT           NOT NULL,
  DiaChi      VARCHAR(255)  NOT NULL,
  CONSTRAINT PK_DIA_CHI_NHAN_HANG PRIMARY KEY (MaTaiKhoan, DiaChi),
  CONSTRAINT FK_DC_KhachHang      FOREIGN KEY (MaTaiKhoan) REFERENCES KHACH_HANG (MaTaiKhoan)
) ENGINE = InnoDB;

-- Bảng Danh mục
CREATE TABLE DANH_MUC (
  MaDanhMuc       INT           NOT NULL AUTO_INCREMENT,
  Ten             VARCHAR(100)  NOT NULL,
  DuongDan        VARCHAR(100)  NOT NULL,
  MoTa            VARCHAR(255),
  ThuTu           INT           NOT NULL DEFAULT 0,
  TrangThai       VARCHAR(20)   NOT NULL DEFAULT 'Hiển thị',
  MaDanhMucCha    INT,
  CONSTRAINT PK_DANH_MUC     PRIMARY KEY (MaDanhMuc),
  CONSTRAINT UQ_DM_DuongDan  UNIQUE (DuongDan),
  CONSTRAINT FK_DM_Cha       FOREIGN KEY (MaDanhMucCha) REFERENCES DANH_MUC (MaDanhMuc),
  CONSTRAINT CK_DM_TrangThai CHECK (TrangThai IN ('Hiển thị', 'Ẩn')),
  CONSTRAINT CK_DM_ThuTu     CHECK (ThuTu >= 0)
) ENGINE = InnoDB;

-- Bảng Sản phẩm
CREATE TABLE SAN_PHAM (
  MaSanPham           INT            NOT NULL AUTO_INCREMENT,
  MaSKU               VARCHAR(30)    NOT NULL,
  TenHienThi          VARCHAR(150)   NOT NULL,
  ThuongHieu          VARCHAR(50)    NOT NULL,
  DongMay             VARCHAR(100)   NOT NULL,
  Mau                 VARCHAR(50)    NOT NULL,
  DungLuong           VARCHAR(30)    NOT NULL,
  CauHinh             VARCHAR(50)    NOT NULL,
  TinhTrang           VARCHAR(5)     NOT NULL DEFAULT 'Mới',
  GiaNiemYet          DECIMAL(15,0)  NOT NULL,
  GiaBan              DECIMAL(15,0)  NOT NULL,
  ThoiGianBaoHanh     INT            NOT NULL DEFAULT 12,   -- số tháng
  MoTa                TEXT,
  TrangThaiKinhDoanh  VARCHAR(20)    NOT NULL DEFAULT 'Đang kinh doanh',
  MaDanhMuc           INT            NOT NULL,
  CONSTRAINT PK_SAN_PHAM      PRIMARY KEY (MaSanPham),
  CONSTRAINT UQ_SP_SKU        UNIQUE (MaSKU),
  CONSTRAINT UQ_SP_PhienBan   UNIQUE (ThuongHieu, DongMay, Mau, DungLuong, CauHinh, TinhTrang),
  CONSTRAINT FK_SP_DanhMuc    FOREIGN KEY (MaDanhMuc) REFERENCES DANH_MUC (MaDanhMuc),
  CONSTRAINT CK_SP_TinhTrang  CHECK (TinhTrang IN ('Mới', 'Cũ')),
  CONSTRAINT CK_SP_GiaNiemYet CHECK (GiaNiemYet > 0),
  CONSTRAINT CK_SP_GiaBan     CHECK (GiaBan > 0 AND GiaBan <= GiaNiemYet),
  CONSTRAINT CK_SP_BaoHanh    CHECK (ThoiGianBaoHanh >= 0),
  CONSTRAINT CK_SP_TrangThai  CHECK (TrangThaiKinhDoanh IN ('Đang kinh doanh', 'Ngừng kinh doanh'))
) ENGINE = InnoDB;

-- Bảng Ảnh sản phẩm
CREATE TABLE ANH_SAN_PHAM (
  MaSanPham   INT           NOT NULL,
  DiaChiAnh   VARCHAR(255)  NOT NULL,
  CONSTRAINT PK_ANH_SAN_PHAM PRIMARY KEY (MaSanPham, DiaChiAnh),
  CONSTRAINT FK_ANH_SanPham  FOREIGN KEY (MaSanPham) REFERENCES SAN_PHAM (MaSanPham)
) ENGINE = InnoDB;

-- Bảng Tồn kho
CREATE TABLE TON_KHO (
  MaCuaHang         INT       NOT NULL,
  MaSanPham         INT       NOT NULL,
  SoLuongCo         INT       NOT NULL DEFAULT 0,
  SoLuongGiu        INT       NOT NULL DEFAULT 0,
  MucTonToiThieu    INT       NOT NULL DEFAULT 0,
  ThoiDiemCapNhat   DATETIME  NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT PK_TON_KHO      PRIMARY KEY (MaCuaHang, MaSanPham),
  CONSTRAINT FK_TKHO_CuaHang    FOREIGN KEY (MaCuaHang) REFERENCES CUA_HANG (MaCuaHang),
  CONSTRAINT FK_TKHO_SanPham    FOREIGN KEY (MaSanPham) REFERENCES SAN_PHAM (MaSanPham),
  CONSTRAINT CK_TKHO_SoLuongCo  CHECK (SoLuongCo >= 0),   
  CONSTRAINT CK_TKHO_SoLuongGiu CHECK (SoLuongGiu >= 0 AND SoLuongGiu <= SoLuongCo),   
  CONSTRAINT CK_TKHO_TonToiThieu CHECK (MucTonToiThieu >= 0)
) ENGINE = InnoDB;

-- Bảng Giỏ hàng
CREATE TABLE GIO_HANG (
  MaGio             INT          NOT NULL AUTO_INCREMENT,
  ThoiDiemTao       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ThoiDiemCapNhat   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  TrangThai         VARCHAR(20)  NOT NULL DEFAULT 'Hoạt động',
  MaTK_KhachHang    INT          NOT NULL,
  CONSTRAINT PK_GIO_HANG      PRIMARY KEY (MaGio),
  CONSTRAINT FK_GH_KhachHang  FOREIGN KEY (MaTK_KhachHang) REFERENCES KHACH_HANG (MaTaiKhoan),
  CONSTRAINT CK_GH_TrangThai  CHECK (TrangThai IN ('Hoạt động', 'Đã đặt hàng', 'Đã hủy')),
  CONSTRAINT CK_GH_ThoiDiem   CHECK (ThoiDiemCapNhat >= ThoiDiemTao)
) ENGINE = InnoDB;

-- Bảng Mục giỏ hàng
CREATE TABLE MUC_GIO_HANG (
  MaGio           INT            NOT NULL,
  SoDong          INT            NOT NULL,
  SoLuong         INT            NOT NULL,
  DonGiaLucThem   DECIMAL(15,0)  NOT NULL,
  ThoiDiemThem    DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  MaSanPham       INT            NOT NULL,
  CONSTRAINT PK_MUC_GIO_HANG   PRIMARY KEY (MaGio, SoDong),
  CONSTRAINT UQ_MGH_SanPham    UNIQUE (MaGio, MaSanPham),   
  CONSTRAINT FK_MGH_GioHang    FOREIGN KEY (MaGio)     REFERENCES GIO_HANG (MaGio),
  CONSTRAINT FK_MGH_SanPham    FOREIGN KEY (MaSanPham) REFERENCES SAN_PHAM (MaSanPham),
  CONSTRAINT CK_MGH_SoLuong    CHECK (SoLuong > 0),  
  CONSTRAINT CK_MGH_DonGia     CHECK (DonGiaLucThem > 0)
) ENGINE = InnoDB;

-- Bảng Phiếu giảm giá
CREATE TABLE PHIEU_GIAM_GIA (
  MaPhieu             VARCHAR(20)    NOT NULL,
  TenChuongTrinh      VARCHAR(150)   NOT NULL,
  KieuGiam            VARCHAR(10)    NOT NULL,
  GiaTriGiam          DECIMAL(15,2)  NOT NULL,
  MucGiamToiDa        DECIMAL(15,0),
  GiaTriDonToiThieu   DECIMAL(15,0)  NOT NULL DEFAULT 0,
  ThoiDiemBatDau      DATETIME       NOT NULL,
  ThoiDiemKetThuc     DATETIME       NOT NULL,
  SoLuotPhatHanh      INT            NOT NULL,
  SoLuotDaDung        INT            NOT NULL DEFAULT 0,
  TrangThai           VARCHAR(20)    NOT NULL DEFAULT 'Hoạt động',
  CONSTRAINT PK_PHIEU_GIAM_GIA PRIMARY KEY (MaPhieu),
  CONSTRAINT CK_PGG_Kieu       CHECK (KieuGiam IN ('Phần trăm', 'Số tiền')),
  CONSTRAINT CK_PGG_GiaTri     CHECK (GiaTriGiam > 0 AND (KieuGiam <> 'Phần trăm' OR GiaTriGiam <= 100)),
  CONSTRAINT CK_PGG_MucToiDa   CHECK (MucGiamToiDa IS NULL OR MucGiamToiDa > 0),
  CONSTRAINT CK_PGG_DonToiThieu CHECK (GiaTriDonToiThieu >= 0),
  CONSTRAINT CK_PGG_ThoiGian   CHECK (ThoiDiemKetThuc > ThoiDiemBatDau),
  CONSTRAINT CK_PGG_SoLuot     CHECK (SoLuotPhatHanh > 0 AND SoLuotDaDung >= 0
                                      AND SoLuotDaDung <= SoLuotPhatHanh),
  CONSTRAINT CK_PGG_TrangThai  CHECK (TrangThai IN ('Hoạt động', 'Tạm dừng'))
) ENGINE = InnoDB;

-- Bảng Phiếu dành cho hạng
CREATE TABLE PHIEU_DANH_CHO_HANG (
  MaPhieu   VARCHAR(20)  NOT NULL,
  MaHang    INT          NOT NULL,
  CONSTRAINT PK_PHIEU_DANH_CHO_HANG PRIMARY KEY (MaPhieu, MaHang),
  CONSTRAINT FK_PDCH_Phieu  FOREIGN KEY (MaPhieu) REFERENCES PHIEU_GIAM_GIA (MaPhieu),
  CONSTRAINT FK_PDCH_Hang   FOREIGN KEY (MaHang)  REFERENCES HANG_THANH_VIEN (MaHang)
) ENGINE = InnoDB;

-- Bảng Đơn hàng
CREATE TABLE DON_HANG (
  MaDon                 INT            NOT NULL AUTO_INCREMENT,
  ThoiDiemDat           DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  TrangThaiXuLy         VARCHAR(20)    NOT NULL DEFAULT 'Mới tạo',
  TenNguoiNhan          VARCHAR(100)   NOT NULL,
  SDT                   VARCHAR(15)    NOT NULL,
  HinhThucNhanHang      VARCHAR(20)    NOT NULL,
  DC_SoNha              VARCHAR(20),
  DC_Duong              VARCHAR(100),
  DC_PhuongXa           VARCHAR(100),
  DC_TinhThanhPho       VARCHAR(50),
  TienHang              DECIMAL(15,0)  NOT NULL DEFAULT 0,
  SoTienGiamThanhVien   DECIMAL(15,0)  NOT NULL DEFAULT 0,
  SoTienGiamCapDon      DECIMAL(15,0)  NOT NULL DEFAULT 0,
  PhiGiaoHang           DECIMAL(15,0)  NOT NULL DEFAULT 0,
  TongPhaiTra           DECIMAL(15,0)  NOT NULL DEFAULT 0,
  YeuCauXuatHoaDon      BOOLEAN        NOT NULL DEFAULT FALSE,
  GhiChu                VARCHAR(255),
  MaTK_KhachHang        INT            NOT NULL,
  MaCuaHang             INT            NOT NULL,
  MaTK_NVPhuTrach       INT,
  CONSTRAINT PK_DON_HANG       PRIMARY KEY (MaDon),
  CONSTRAINT FK_DH_KhachHang   FOREIGN KEY (MaTK_KhachHang)  REFERENCES KHACH_HANG (MaTaiKhoan),
  CONSTRAINT FK_DH_CuaHang     FOREIGN KEY (MaCuaHang)       REFERENCES CUA_HANG (MaCuaHang),
  CONSTRAINT FK_DH_NhanVien    FOREIGN KEY (MaTK_NVPhuTrach) REFERENCES NHAN_VIEN (MaTaiKhoan),
  CONSTRAINT CK_DH_TrangThai   CHECK (TrangThaiXuLy IN ('Mới tạo', 'Đã xác nhận', 'Đang chuẩn bị',
                                      'Đang giao', 'Sẵn sàng nhận', 'Hoàn tất', 'Đã hủy')),   -- RB4
  CONSTRAINT CK_DH_HinhThuc    CHECK (HinhThucNhanHang IN ('Giao tận nơi', 'Nhận tại cửa hàng')),
  CONSTRAINT CK_DH_DiaChi      CHECK (HinhThucNhanHang <> 'Giao tận nơi'
                                      OR (DC_Duong IS NOT NULL AND DC_TinhThanhPho IS NOT NULL)),
  CONSTRAINT CK_DH_PhiGiao     CHECK (PhiGiaoHang >= 0
                                      AND (HinhThucNhanHang = 'Giao tận nơi' OR PhiGiaoHang = 0)),
  CONSTRAINT CK_DH_TienHang    CHECK (TienHang >= 0),
  CONSTRAINT CK_DH_Giam        CHECK (SoTienGiamThanhVien >= 0 AND SoTienGiamCapDon >= 0),
  CONSTRAINT CK_DH_TongPhaiTra CHECK (TongPhaiTra >= 0)   -- RB3
) ENGINE = InnoDB;

-- Bảng Áp dụng phiếu
CREATE TABLE AP_DUNG (
  MaDon     INT          NOT NULL,
  MaPhieu   VARCHAR(20)  NOT NULL,
  CONSTRAINT PK_AP_DUNG     PRIMARY KEY (MaDon),
  CONSTRAINT FK_AD_DonHang  FOREIGN KEY (MaDon)   REFERENCES DON_HANG (MaDon),
  CONSTRAINT FK_AD_Phieu    FOREIGN KEY (MaPhieu) REFERENCES PHIEU_GIAM_GIA (MaPhieu)
) ENGINE = InnoDB;

-- Bảng Chi tiết đơn hàng
CREATE TABLE CHI_TIET_DON_HANG (
  MaDon             INT            NOT NULL,
  SoDong            INT            NOT NULL,
  SoLuong           INT            NOT NULL,
  DonGiaBanDaChot   DECIMAL(15,0)  NOT NULL,
  MucGiamTrenDong   DECIMAL(15,0)  NOT NULL DEFAULT 0,
  ThanhTien         DECIMAL(15,0)  NOT NULL DEFAULT 0,
  MaSanPham         INT            NOT NULL,
  CONSTRAINT PK_CHI_TIET_DON_HANG PRIMARY KEY (MaDon, SoDong),
  CONSTRAINT FK_CTDH_DonHang  FOREIGN KEY (MaDon)     REFERENCES DON_HANG (MaDon),
  CONSTRAINT FK_CTDH_SanPham  FOREIGN KEY (MaSanPham) REFERENCES SAN_PHAM (MaSanPham),
  CONSTRAINT CK_CTDH_SoLuong  CHECK (SoLuong > 0),   -- RB1
  CONSTRAINT CK_CTDH_DonGia   CHECK (DonGiaBanDaChot > 0),
  CONSTRAINT CK_CTDH_GiamDong CHECK (MucGiamTrenDong >= 0
                                     AND MucGiamTrenDong <= SoLuong * DonGiaBanDaChot),
  CONSTRAINT CK_CTDH_ThanhTien CHECK (ThanhTien >= 0)
) ENGINE = InnoDB;

-- Bảng Thanh toán
CREATE TABLE THANH_TOAN (
  MaGiaoDich            VARCHAR(20)    NOT NULL,
  PhuongThucThanhToan   VARCHAR(20)    NOT NULL,
  SoTien                DECIMAL(15,0)  NOT NULL,
  ThoiDiemTao           DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ThoiDiemHoanTat       DATETIME,
  TrangThai             VARCHAR(20)    NOT NULL DEFAULT 'Đang xử lý',
  MaThamChieuCong       VARCHAR(50),
  MaDon                 INT            NOT NULL,
  CONSTRAINT PK_THANH_TOAN     PRIMARY KEY (MaGiaoDich),
  CONSTRAINT UQ_TT_ThamChieu   UNIQUE (MaThamChieuCong),   -- RB6
  CONSTRAINT FK_TT_DonHang     FOREIGN KEY (MaDon) REFERENCES DON_HANG (MaDon),
  CONSTRAINT CK_TT_PhuongThuc  CHECK (PhuongThucThanhToan IN ('Tiền mặt', 'Chuyển khoản',
                                      'Thẻ', 'Ví điện tử', 'Trả góp')),
  CONSTRAINT CK_TT_SoTien      CHECK (SoTien > 0),
  CONSTRAINT CK_TT_TrangThai   CHECK (TrangThai IN ('Đang xử lý', 'Thành công', 'Thất bại')),
  CONSTRAINT CK_TT_ThamChieu   CHECK (TrangThai <> 'Thành công'
                                      OR PhuongThucThanhToan = 'Tiền mặt'
                                      OR MaThamChieuCong IS NOT NULL),   -- RB6
  CONSTRAINT CK_TT_ThoiDiem    CHECK (ThoiDiemHoanTat IS NULL OR ThoiDiemHoanTat >= ThoiDiemTao)
) ENGINE = InnoDB;

-- Bảng Giao vận
CREATE TABLE GIAO_VAN (
  MaVanDon          VARCHAR(30)   NOT NULL,
  DonViVanChuyen    VARCHAR(50)   NOT NULL,
  LoaiDichVu        VARCHAR(30)   NOT NULL,
  GiaoDuKien        DATETIME      NOT NULL,
  GiaoThucTe        DATETIME,
  TrangThai         VARCHAR(20)   NOT NULL DEFAULT 'Chờ lấy hàng',
  GhiChuGiaoNhan    VARCHAR(255),
  MaDon             INT           NOT NULL,
  CONSTRAINT PK_GIAO_VAN      PRIMARY KEY (MaVanDon),
  CONSTRAINT UQ_GV_MaDon      UNIQUE (MaDon),
  CONSTRAINT FK_GV_DonHang    FOREIGN KEY (MaDon) REFERENCES DON_HANG (MaDon),
  CONSTRAINT CK_GV_TrangThai  CHECK (TrangThai IN ('Chờ lấy hàng', 'Đang giao', 'Đã giao', 'Giao thất bại')),
  CONSTRAINT CK_GV_ThucTe     CHECK ((GiaoThucTe IS NULL) = (TrangThai <> 'Đã giao'))      -- RB5
) ENGINE = InnoDB;

-- Bảng Bảo hành
CREATE TABLE BAO_HANH (
  MaBaoHanh         INT           NOT NULL AUTO_INCREMENT,
  SerialIMEI        VARCHAR(30)   NOT NULL,
  LoaiBaoHanh       VARCHAR(20)   NOT NULL DEFAULT 'Chính hãng',
  NgayBatDau        DATE          NOT NULL,
  NgayHetHan        DATE          NOT NULL,
  TrangThai         VARCHAR(20)   NOT NULL DEFAULT 'Chưa yêu cầu',
  GhiChuXuLy        VARCHAR(255),
  MaDon             INT           NOT NULL,
  SoDong            INT           NOT NULL,
  MaTK_NVTiepNhan   INT,
  CONSTRAINT PK_BAO_HANH      PRIMARY KEY (MaBaoHanh),
  CONSTRAINT UQ_BH_IMEI       UNIQUE (SerialIMEI),   -- RB12
  CONSTRAINT FK_BH_ChiTiet    FOREIGN KEY (MaDon, SoDong) REFERENCES CHI_TIET_DON_HANG (MaDon, SoDong),
  CONSTRAINT FK_BH_NhanVien   FOREIGN KEY (MaTK_NVTiepNhan) REFERENCES NHAN_VIEN (MaTaiKhoan),
  CONSTRAINT CK_BH_Loai       CHECK (LoaiBaoHanh IN ('Chính hãng', 'Cửa hàng')),
  CONSTRAINT CK_BH_TrangThai  CHECK (TrangThai IN ('Chưa yêu cầu', 'Đã tiếp nhận', 'Đang xử lý',
                                     'Đã trả máy', 'Từ chối')),
  CONSTRAINT CK_BH_Ngay       CHECK (NgayHetHan > NgayBatDau)   -- RB12
) ENGINE = InnoDB;

-- Bảng Đánh giá
CREATE TABLE DANH_GIA (
  MaDanhGia         INT           NOT NULL AUTO_INCREMENT,
  SoSao             TINYINT       NOT NULL,
  NoiDung           TEXT,
  ThoiDiemGui       DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ThoiDiemDuyet     DATETIME,
  TrangThaiHienThi  VARCHAR(20)   NOT NULL DEFAULT 'Chờ duyệt',
  MaTK_KhachHang    INT           NOT NULL,
  MaSanPham         INT           NOT NULL,
  MaTK_NVDuyet      INT,
  CONSTRAINT PK_DANH_GIA      PRIMARY KEY (MaDanhGia),
  CONSTRAINT UQ_DG_KH_SP      UNIQUE (MaTK_KhachHang, MaSanPham),   -- RB8
  CONSTRAINT FK_DG_KhachHang  FOREIGN KEY (MaTK_KhachHang) REFERENCES KHACH_HANG (MaTaiKhoan),
  CONSTRAINT FK_DG_SanPham    FOREIGN KEY (MaSanPham)      REFERENCES SAN_PHAM (MaSanPham),
  CONSTRAINT FK_DG_NhanVien   FOREIGN KEY (MaTK_NVDuyet)   REFERENCES NHAN_VIEN (MaTaiKhoan),
  CONSTRAINT CK_DG_SoSao      CHECK (SoSao BETWEEN 1 AND 5),   -- RB8
  CONSTRAINT CK_DG_TrangThai  CHECK (TrangThaiHienThi IN ('Chờ duyệt', 'Đã duyệt', 'Đã ẩn')),
  CONSTRAINT CK_DG_Duyet      CHECK ((TrangThaiHienThi = 'Chờ duyệt') = (ThoiDiemDuyet IS NULL)),
  CONSTRAINT CK_DG_ThoiDiem   CHECK (ThoiDiemDuyet IS NULL OR ThoiDiemDuyet >= ThoiDiemGui)
) ENGINE = InnoDB;

-- Bảng Hình minh họa
CREATE TABLE HINH_MINH_HOA (
  MaDanhGia     INT           NOT NULL,
  DuongDanHinh  VARCHAR(255)  NOT NULL,
  CONSTRAINT PK_HINH_MINH_HOA PRIMARY KEY (MaDanhGia, DuongDanHinh),
  CONSTRAINT FK_HMH_DanhGia   FOREIGN KEY (MaDanhGia) REFERENCES DANH_GIA (MaDanhGia)
) ENGINE = InnoDB;
DELIMITER ;


-- #####################################################################
-- FILE: 02_ham_2.4.sql
-- #####################################################################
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
DELIMITER ;


-- #####################################################################
-- FILE: 03a_trigger_1.1_don_hang.sql
-- #####################################################################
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
DELIMITER ;


-- #####################################################################
-- FILE: 03b_trigger_1.1_giao_van_gio_hang.sql
-- #####################################################################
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
DELIMITER ;


-- #####################################################################
-- FILE: 03c_trigger_1.1_phieu_danh_gia.sql
-- #####################################################################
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
DELIMITER ;


-- #####################################################################
-- FILE: 04_trigger_2.2.1_bao_hanh.sql
-- #####################################################################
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
DELIMITER ;


-- #####################################################################
-- FILE: 05_trigger_2.2.2_dan_xuat.sql
-- #####################################################################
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
DELIMITER ;


-- #####################################################################
-- FILE: 06_thu_tuc_2.1.sql
-- #####################################################################
-- =====================================================================
-- 2.1 THỦ TỤC THÊM / SỬA / XÓA TRÊN BẢNG SAN_PHAM
-- Người thực hiện: Hồ Lê Ngọc Quang
-- =====================================================================
SET NAMES utf8mb4;
USE cellphones_btl2;

-- =====================================================================
-- 2.1 THỦ TỤC THÊM / SỬA / XÓA TRÊN BẢNG SAN_PHAM          (Quang)
--   sp_KiemTraSanPham : kiểm tra dữ liệu, dùng chung cho thêm và sửa
--   sp_ThemSanPham    : thêm sản phẩm mới
--   sp_SuaSanPham     : sửa thông tin sản phẩm
--   sp_XoaSanPham     : xóa sản phẩm nhập nhầm (chưa phát sinh giao dịch)
-- Chạy trên database cellphones_btl2 (schema.sql của Phúc).
-- Mọi lỗi báo bằng SIGNAL SQLSTATE '45000' kèm câu tiếng Việt nói rõ sai gì.
-- Giá hiển thị trong câu lỗi theo dạng 25.000.000.
-- Tham số chuỗi khai báo rộng hơn cột để thủ tục tự báo "quá dài" bằng câu
-- dễ hiểu, thay vì MySQL báo lỗi Data too long chung chung.
-- =====================================================================
-- ---------------------------------------------------------------------
-- sp_KiemTraSanPham
-- p_MaSanPham = NULL khi thêm mới; khi sửa là mã sản phẩm đang sửa
-- (để không tự báo trùng với chính nó).
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_KiemTraSanPham;
DELIMITER $$
CREATE PROCEDURE sp_KiemTraSanPham(
    IN p_MaSanPham       INT,
    IN p_MaSKU           VARCHAR(255),
    IN p_TenHienThi      VARCHAR(255),
    IN p_ThuongHieu      VARCHAR(255),
    IN p_DongMay         VARCHAR(255),
    IN p_Mau             VARCHAR(255),
    IN p_DungLuong       VARCHAR(255),
    IN p_CauHinh         VARCHAR(255),
    IN p_GiaNiemYet      DECIMAL(15,0),
    IN p_GiaBan          DECIMAL(15,0),
    IN p_ThoiGianBaoHanh INT,
    IN p_TinhTrang       VARCHAR(255),
    IN p_MaDanhMuc       INT
)
BEGIN
    DECLARE v_msg       VARCHAR(255);
    DECLARE v_trung     INT;
    DECLARE v_trangThai VARCHAR(20);
    DECLARE v_tenDM     VARCHAR(100);

    -- Tên sản phẩm
    IF p_TenHienThi IS NULL OR TRIM(p_TenHienThi) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tên sản phẩm không được để trống';
    END IF;
    IF CHAR_LENGTH(TRIM(p_TenHienThi)) > 150 THEN
        SET v_msg = CONCAT('Tên sản phẩm dài ', CHAR_LENGTH(TRIM(p_TenHienThi)), ' ký tự, tối đa 150 ký tự');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Mã SKU: bắt buộc, tối đa 30 ký tự, đúng định dạng, chưa có ở sản phẩm khác
    IF p_MaSKU IS NULL OR TRIM(p_MaSKU) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Mã SKU không được để trống';
    END IF;
    IF CHAR_LENGTH(TRIM(p_MaSKU)) > 30 THEN
        SET v_msg = CONCAT('Mã SKU dài ', CHAR_LENGTH(TRIM(p_MaSKU)), ' ký tự, tối đa 30 ký tự');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF NOT REGEXP_LIKE(TRIM(p_MaSKU), '^[A-Z0-9-]+$', 'c') THEN
        SET v_msg = CONCAT('Mã SKU "', TRIM(p_MaSKU), '" chỉ được gồm chữ in hoa, chữ số và dấu gạch ngang');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    SELECT MaSanPham INTO v_trung
    FROM SAN_PHAM
    WHERE MaSKU = TRIM(p_MaSKU)
      AND (p_MaSanPham IS NULL OR MaSanPham <> p_MaSanPham)
    LIMIT 1;
    IF v_trung IS NOT NULL THEN
        SET v_msg = CONCAT('Mã SKU "', TRIM(p_MaSKU), '" đã được dùng cho sản phẩm #', v_trung);
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Các thuộc tính xác định phiên bản máy: bắt buộc và không quá độ dài cột
    IF p_ThuongHieu IS NULL OR TRIM(p_ThuongHieu) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Thương hiệu không được để trống';
    END IF;
    IF CHAR_LENGTH(TRIM(p_ThuongHieu)) > 50 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Thương hiệu tối đa 50 ký tự';
    END IF;
    IF p_DongMay IS NULL OR TRIM(p_DongMay) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dòng máy không được để trống';
    END IF;
    IF CHAR_LENGTH(TRIM(p_DongMay)) > 100 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dòng máy tối đa 100 ký tự';
    END IF;
    IF p_Mau IS NULL OR TRIM(p_Mau) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Màu không được để trống';
    END IF;
    IF CHAR_LENGTH(TRIM(p_Mau)) > 50 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Màu tối đa 50 ký tự';
    END IF;
    IF p_DungLuong IS NULL OR TRIM(p_DungLuong) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dung lượng không được để trống (phụ kiện ghi "Không áp dụng")';
    END IF;
    IF CHAR_LENGTH(TRIM(p_DungLuong)) > 30 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dung lượng tối đa 30 ký tự';
    END IF;
    IF p_CauHinh IS NULL OR TRIM(p_CauHinh) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cấu hình không được để trống (ví dụ "8GB RAM")';
    END IF;
    IF CHAR_LENGTH(TRIM(p_CauHinh)) > 50 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cấu hình tối đa 50 ký tự';
    END IF;

    -- Danh mục phải tồn tại và đang hiển thị
    IF p_MaDanhMuc IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Phải chọn danh mục cho sản phẩm';
    END IF;
    SELECT TrangThai, Ten INTO v_trangThai, v_tenDM FROM DANH_MUC WHERE MaDanhMuc = p_MaDanhMuc;
    IF v_trangThai IS NULL THEN
        SET v_msg = CONCAT('Danh mục #', p_MaDanhMuc, ' không tồn tại');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF v_trangThai = 'Ẩn' THEN
        SET v_msg = CONCAT('Danh mục "', LEFT(v_tenDM, 40), '" đang bị ẩn, không đưa sản phẩm vào được');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Giá: niêm yết > 0, 0 < giá bán <= niêm yết
    IF p_GiaNiemYet IS NULL OR p_GiaNiemYet <= 0 THEN
        SET v_msg = CONCAT('Giá niêm yết phải lớn hơn 0 (đang nhập ', IFNULL(FORMAT(p_GiaNiemYet, 0, 'de_DE'), 'trống'), ')');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF p_GiaBan IS NULL OR p_GiaBan <= 0 THEN
        SET v_msg = CONCAT('Giá bán phải lớn hơn 0 (đang nhập ', IFNULL(FORMAT(p_GiaBan, 0, 'de_DE'), 'trống'), ')');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF p_GiaBan > p_GiaNiemYet THEN
        SET v_msg = CONCAT('Giá bán ', FORMAT(p_GiaBan, 0, 'de_DE'),
                           ' không được lớn hơn giá niêm yết ', FORMAT(p_GiaNiemYet, 0, 'de_DE'));
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Bảo hành (tháng) không âm
    IF p_ThoiGianBaoHanh IS NULL OR p_ThoiGianBaoHanh < 0 THEN
        SET v_msg = CONCAT('Thời gian bảo hành không được âm (đang nhập ', IFNULL(p_ThoiGianBaoHanh, 'trống'), ' tháng)');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Tình trạng máy: Mới hoặc Cũ
    IF p_TinhTrang IS NULL OR p_TinhTrang NOT IN ('Mới', 'Cũ') THEN
        SET v_msg = CONCAT('Tình trạng "', LEFT(IFNULL(p_TinhTrang, ''), 30), '" không hợp lệ, chỉ nhận: Mới, Cũ');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- Không trùng phiên bản (RB15): cùng thương hiệu, dòng máy, màu, dung lượng, cấu hình, tình trạng
    SET v_trung = NULL;
    SELECT MaSanPham INTO v_trung
    FROM SAN_PHAM
    WHERE ThuongHieu = TRIM(p_ThuongHieu)
      AND DongMay    = TRIM(p_DongMay)
      AND Mau        = TRIM(p_Mau)
      AND DungLuong  = TRIM(p_DungLuong)
      AND CauHinh    = TRIM(p_CauHinh)
      AND TinhTrang  = p_TinhTrang
      AND (p_MaSanPham IS NULL OR MaSanPham <> p_MaSanPham)
    LIMIT 1;
    IF v_trung IS NOT NULL THEN
        SET v_msg = CONCAT('Phiên bản này đã có ở sản phẩm #', v_trung,
                           ' (cùng thương hiệu, dòng máy, màu, dung lượng, cấu hình, tình trạng)');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- sp_ThemSanPham: kiểm tra rồi thêm, trả về mã sản phẩm vừa tạo.
-- Sản phẩm mới luôn ở trạng thái 'Đang kinh doanh'.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_ThemSanPham;
DELIMITER $$
CREATE PROCEDURE sp_ThemSanPham(
    IN p_MaSKU           VARCHAR(255),
    IN p_TenHienThi      VARCHAR(255),
    IN p_ThuongHieu      VARCHAR(255),
    IN p_DongMay         VARCHAR(255),
    IN p_Mau             VARCHAR(255),
    IN p_DungLuong       VARCHAR(255),
    IN p_CauHinh         VARCHAR(255),
    IN p_TinhTrang       VARCHAR(255),
    IN p_GiaNiemYet      DECIMAL(15,0),
    IN p_GiaBan          DECIMAL(15,0),
    IN p_ThoiGianBaoHanh INT,
    IN p_MoTa            TEXT,
    IN p_MaDanhMuc       INT
)
BEGIN
    CALL sp_KiemTraSanPham(NULL, p_MaSKU, p_TenHienThi, p_ThuongHieu, p_DongMay, p_Mau,
                           p_DungLuong, p_CauHinh, p_GiaNiemYet, p_GiaBan,
                           p_ThoiGianBaoHanh, p_TinhTrang, p_MaDanhMuc);

    INSERT INTO SAN_PHAM (MaSKU, TenHienThi, ThuongHieu, DongMay, Mau, DungLuong, CauHinh, TinhTrang,
                          GiaNiemYet, GiaBan, ThoiGianBaoHanh, MoTa, TrangThaiKinhDoanh, MaDanhMuc)
    VALUES (TRIM(p_MaSKU), TRIM(p_TenHienThi), TRIM(p_ThuongHieu), TRIM(p_DongMay), TRIM(p_Mau),
            TRIM(p_DungLuong), TRIM(p_CauHinh), IF(p_TinhTrang = 'Cũ', 'Cũ', 'Mới'), p_GiaNiemYet, p_GiaBan, p_ThoiGianBaoHanh,
            p_MoTa, 'Đang kinh doanh', p_MaDanhMuc);

    SELECT LAST_INSERT_ID() AS MaSanPham,
           CONCAT('Đã thêm sản phẩm "', TRIM(p_TenHienThi), '"') AS ThongBao;
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- sp_SuaSanPham: sản phẩm phải tồn tại, kiểm tra như khi thêm,
-- và cho phép đổi trạng thái kinh doanh (dùng khi muốn ngừng bán
-- một sản phẩm đã có giao dịch thay vì xóa).
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_SuaSanPham;
DELIMITER $$
CREATE PROCEDURE sp_SuaSanPham(
    IN p_MaSanPham          INT,
    IN p_MaSKU              VARCHAR(255),
    IN p_TenHienThi         VARCHAR(255),
    IN p_ThuongHieu         VARCHAR(255),
    IN p_DongMay            VARCHAR(255),
    IN p_Mau                VARCHAR(255),
    IN p_DungLuong          VARCHAR(255),
    IN p_CauHinh            VARCHAR(255),
    IN p_TinhTrang          VARCHAR(255),
    IN p_GiaNiemYet         DECIMAL(15,0),
    IN p_GiaBan             DECIMAL(15,0),
    IN p_ThoiGianBaoHanh    INT,
    IN p_MoTa               TEXT,
    IN p_TrangThaiKinhDoanh VARCHAR(255),
    IN p_MaDanhMuc          INT
)
BEGIN
    DECLARE v_msg VARCHAR(255);

    IF p_MaSanPham IS NULL OR NOT EXISTS (SELECT 1 FROM SAN_PHAM WHERE MaSanPham = p_MaSanPham) THEN
        SET v_msg = CONCAT('Không tìm thấy sản phẩm #', IFNULL(p_MaSanPham, '(trống)'), ' để sửa');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    IF p_TrangThaiKinhDoanh IS NULL OR p_TrangThaiKinhDoanh NOT IN ('Đang kinh doanh', 'Ngừng kinh doanh') THEN
        SET v_msg = CONCAT('Trạng thái kinh doanh "', LEFT(IFNULL(p_TrangThaiKinhDoanh, ''), 30),
                           '" không hợp lệ, chỉ nhận: Đang kinh doanh, Ngừng kinh doanh');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    CALL sp_KiemTraSanPham(p_MaSanPham, p_MaSKU, p_TenHienThi, p_ThuongHieu, p_DongMay, p_Mau,
                           p_DungLuong, p_CauHinh, p_GiaNiemYet, p_GiaBan,
                           p_ThoiGianBaoHanh, p_TinhTrang, p_MaDanhMuc);

    UPDATE SAN_PHAM
    SET MaSKU              = TRIM(p_MaSKU),
        TenHienThi         = TRIM(p_TenHienThi),
        ThuongHieu         = TRIM(p_ThuongHieu),
        DongMay            = TRIM(p_DongMay),
        Mau                = TRIM(p_Mau),
        DungLuong          = TRIM(p_DungLuong),
        CauHinh            = TRIM(p_CauHinh),
        TinhTrang          = IF(p_TinhTrang = 'Cũ', 'Cũ', 'Mới'),
        GiaNiemYet         = p_GiaNiemYet,
        GiaBan             = p_GiaBan,
        ThoiGianBaoHanh    = p_ThoiGianBaoHanh,
        MoTa               = p_MoTa,
        TrangThaiKinhDoanh = IF(p_TrangThaiKinhDoanh = 'Ngừng kinh doanh', 'Ngừng kinh doanh', 'Đang kinh doanh'),
        MaDanhMuc          = p_MaDanhMuc
    WHERE MaSanPham = p_MaSanPham;

    SELECT p_MaSanPham AS MaSanPham,
           CONCAT('Đã cập nhật sản phẩm "', TRIM(p_TenHienThi), '"') AS ThongBao;
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- sp_XoaSanPham
-- Mục đích: gỡ sản phẩm nhập nhầm (sai SKU, tạo trùng...) khi nó CHƯA
-- phát sinh giao dịch nào. Được xóa khi: chưa nằm trong đơn hàng nào,
-- không nằm trong giỏ hàng nào, chưa có đánh giá và không còn máy tồn kho.
-- Sản phẩm đã bán thì phải giữ lại để đơn hàng, bảo hành, doanh thu cũ
-- còn tra cứu được -> báo lỗi và gợi ý chuyển sang 'Ngừng kinh doanh'.
-- Khi xóa được: xóa luôn ảnh và các dòng tồn kho bằng 0 của sản phẩm.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_XoaSanPham;
DELIMITER $$
CREATE PROCEDURE sp_XoaSanPham(IN p_MaSanPham INT)
BEGIN
    DECLARE v_msg  VARCHAR(255);
    DECLARE v_ten  VARCHAR(150);
    DECLARE v_dem  INT;

    SELECT TenHienThi INTO v_ten FROM SAN_PHAM WHERE MaSanPham = p_MaSanPham;
    IF v_ten IS NULL THEN
        SET v_msg = CONCAT('Không tìm thấy sản phẩm #', IFNULL(p_MaSanPham, '(trống)'), ' để xóa');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    SELECT COUNT(DISTINCT MaDon) INTO v_dem FROM CHI_TIET_DON_HANG WHERE MaSanPham = p_MaSanPham;
    IF v_dem > 0 THEN
        SET v_msg = CONCAT('Sản phẩm #', p_MaSanPham, ' đã có trong ', v_dem,
                           ' đơn hàng nên không xóa được. Hãy chuyển sang Ngừng kinh doanh');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    SELECT COUNT(*) INTO v_dem FROM MUC_GIO_HANG WHERE MaSanPham = p_MaSanPham;
    IF v_dem > 0 THEN
        SET v_msg = CONCAT('Sản phẩm #', p_MaSanPham, ' đang nằm trong ', v_dem,
                           ' giỏ hàng của khách nên không xóa được');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    SELECT COUNT(*) INTO v_dem FROM DANH_GIA WHERE MaSanPham = p_MaSanPham;
    IF v_dem > 0 THEN
        SET v_msg = CONCAT('Sản phẩm #', p_MaSanPham, ' đã có ', v_dem,
                           ' đánh giá của khách nên không xóa được. Hãy chuyển sang Ngừng kinh doanh');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    SELECT IFNULL(SUM(SoLuongCo), 0) INTO v_dem FROM TON_KHO WHERE MaSanPham = p_MaSanPham;
    IF v_dem > 0 THEN
        SET v_msg = CONCAT('Sản phẩm #', p_MaSanPham, ' còn ', v_dem,
                           ' máy trong kho các cửa hàng nên không xóa được');
        SET v_msg = LEFT(v_msg, 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    DELETE FROM TON_KHO      WHERE MaSanPham = p_MaSanPham;
    DELETE FROM ANH_SAN_PHAM WHERE MaSanPham = p_MaSanPham;
    DELETE FROM SAN_PHAM     WHERE MaSanPham = p_MaSanPham;

    SELECT p_MaSanPham AS MaSanPham,
           CONCAT('Đã xóa sản phẩm "', v_ten, '"') AS ThongBao;
END$$
DELIMITER ;
DELIMITER ;


-- #####################################################################
-- FILE: 06b_thu_tuc_2.3.sql
-- #####################################################################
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
DELIMITER ;


-- #####################################################################
-- FILE: 07_du_lieu_mau.sql
-- #####################################################################
-- =====================================================================
-- 1.2 DỮ LIỆU MẪU
-- Người thực hiện: Đinh Hữu Phúc
-- Nạp SAU khi đã cài hàm, trigger và thủ tục: trigger 2.2.2 tự tính ThanhTien, TienHang,
-- SoTienGiamThanhVien, TongPhaiTra, TongChiTieu, hạng; trigger 1.1 tự giữ/trừ tồn kho.
-- Đơn hàng chèn theo đúng quy trình: tạo đơn 'Mới tạo' -> chi tiết -> phiếu -> thanh toán
-- -> chuyển trạng thái từng bước tới 'Hoàn tất' hoặc 'Đã hủy'.
-- =====================================================================
SET NAMES utf8mb4;
USE cellphones_btl2;

-- Hạng thành viên (S-NULL, S-NEW, S-MEM, S-VIP theo chính sách Smember của CellphoneS; S-CLASS do nhóm tự đặt)
INSERT INTO HANG_THANH_VIEN (MaHang, TenHang, NguongChiTieu, TyLeGiam, MucGiamToiDa, MoTa) VALUES
(1, 'S-NULL',         0, 0.00, NULL, 'Chi tiêu dưới 3 triệu, chưa có ưu đãi'),
(2, 'S-NEW',    3000000, 0.00, NULL, 'Chi tiêu từ 3 triệu, ưu đãi phụ kiện, không giảm thêm khi mua máy'),
(3, 'S-MEM',   15000000, 0.50, NULL, 'Chi tiêu từ 15 triệu, giảm thêm 0,5% khi mua máy'),
(4, 'S-CLASS', 30000000, 0.80, NULL, 'Hạng do nhóm tự đặt: chi tiêu từ 30 triệu, giảm thêm 0,8%'),
(5, 'S-VIP',   50000000, 1.00, NULL, 'Chi tiêu từ 50 triệu, giảm thêm 1% khi mua máy');

-- Cửa hàng (địa chỉ, hotline theo cellphones.com.vn ngày 18/11/2026; trạng thái 'Tạm đóng' là giả lập)
INSERT INTO CUA_HANG (MaCuaHang, Ten, DC_SoNha, DC_Duong, DC_PhuongXa, DC_TinhThanhPho, SoDienThoai, GioMoCua, TrangThaiHoatDong) VALUES
(1, 'CellphoneS 55B Trần Quang Khải', '55B', 'Trần Quang Khải',   'Phường Tân Định, Quận 1',          'TP. Hồ Chí Minh', '02871083355', '08:00 - 22:00', 'Đang hoạt động'),
(2, 'CellphoneS 134 Nguyễn Thái Học', '134', 'Nguyễn Thái Học',   'Phường Phạm Ngũ Lão, Quận 1',      'TP. Hồ Chí Minh', '02871000132', '08:00 - 22:00', 'Đang hoạt động'),
(3, 'CellphoneS 133 Thái Hà',         '133', 'Thái Hà',           'Phường Trung Liệt, Quận Đống Đa',  'Hà Nội',          '02471003133', '08:00 - 22:00', 'Đang hoạt động'),
(4, 'CellphoneS 48 Trần Duy Hưng',    '48',  'Trần Duy Hưng',     'Phường Trung Hòa, Quận Cầu Giấy',  'Hà Nội',          '02471000048', '08:00 - 22:00', 'Đang hoạt động'),
(5, 'CellphoneS 369 Nguyễn Văn Linh', '369', 'Nguyễn Văn Linh',   'Phường Thạc Gián, Quận Thanh Khê', 'Đà Nẵng',         '02471010369', '08:00 - 22:00', 'Đang hoạt động'),
(6, 'CellphoneS 272 đường 30 Tháng 4','272', 'Đường 30 Tháng 4',  'Phường Hưng Lợi, Quận Ninh Kiều',  'Cần Thơ',         '02871009272', '08:00 - 22:00', 'Tạm đóng');

-- Tài khoản
INSERT INTO TAI_KHOAN (MaTaiKhoan, ThuDienTu, SoDienThoai, MatKhau, TrangThaiHoatDong, ThoiGianTao) VALUES
( 1, 'an.nguyen@gmail.com',      '0901234561', SHA2('Cps@123456', 256), 'Hoạt động', '2024-12-01 09:00:00'),
( 2, 'binh.tran@gmail.com',      '0912345672', SHA2('Cps@123456', 256), 'Hoạt động', '2025-01-05 20:15:00'),
( 3, 'chi.le@gmail.com',         '0987654323', SHA2('Cps@123456', 256), 'Hoạt động', '2025-02-20 08:30:00'),
( 4, 'dung.pham@gmail.com',      '0934567894', SHA2('Cps@123456', 256), 'Hoạt động', '2025-06-10 13:45:00'),
( 5, 'mai.hoang@gmail.com',      '0978123455', SHA2('Cps@123456', 256), 'Hoạt động', '2025-08-15 19:00:00'),
( 6, 'khang.vo@gmail.com',       '0868123456', SHA2('Cps@123456', 256), 'Hoạt động', '2026-01-12 10:10:00'),
( 7, 'linh.dang@gmail.com',      '0399123457', SHA2('Cps@123456', 256), 'Hoạt động', '2026-05-03 16:20:00'),
( 8, 'tuan.bui@gmail.com',       '0707123458', SHA2('Cps@123456', 256), 'Bị khóa',   '2026-07-20 11:00:00'),
( 9, 'minh.le@nv.cps.vn',        '0281111009', SHA2('Cps@123456', 256), 'Hoạt động', '2023-03-01 08:00:00'),
(10, 'ha.pham@nv.cps.vn',        '0281111010', SHA2('Cps@123456', 256), 'Hoạt động', '2023-06-15 08:00:00'),
(11, 'bao.vo@nv.cps.vn',         '0281111011', SHA2('Cps@123456', 256), 'Hoạt động', '2024-01-10 08:00:00'),
(12, 'lan.do@nv.cps.vn',         '0241111012', SHA2('Cps@123456', 256), 'Hoạt động', '2024-02-20 08:00:00'),
(13, 'trung.bui@nv.cps.vn',      '0241111013', SHA2('Cps@123456', 256), 'Hoạt động', '2024-05-05 08:00:00'),
(14, 'huy.hoang@nv.cps.vn',      '0236111014', SHA2('Cps@123456', 256), 'Hoạt động', '2024-09-09 08:00:00');

-- Nhân viên
INSERT INTO NHAN_VIEN (MaTaiKhoan, MaNhanVien, Ho, Ten, ChucVu, VaiTroTruyCap, NgayLamViec, MaCuaHang) VALUES
( 9, 'NV001', 'Lê Hoàng',  'Minh',  'Quản lý cửa hàng',        'Quản trị viên',       '2023-03-01', 1),
(10, 'NV002', 'Phạm Thu',  'Hà',    'Nhân viên kho',           'Quản lý kho',         '2023-06-15', 1),
(11, 'NV003', 'Võ Quốc',   'Bảo',   'Nhân viên chăm sóc KH',   'Chăm sóc khách hàng', '2024-01-10', 2),
(12, 'NV004', 'Đỗ Ngọc',   'Lan',   'Nhân viên kho',           'Quản lý kho',         '2024-02-20', 3),
(13, 'NV005', 'Bùi Đức',   'Trung', 'Nhân viên chăm sóc KH',   'Chăm sóc khách hàng', '2024-05-05', 4),
(14, 'NV006', 'Hoàng Gia', 'Huy',   'Nhân viên bán hàng',      'Bán hàng',            '2024-09-09', 5);

-- Khách hàng
INSERT INTO KHACH_HANG (MaTaiKhoan, MaKhachHang, Ho, Ten, NgaySinh, GioiTinh, MaHang, TongChiTieu) VALUES
(1, 'KH001', 'Nguyễn Văn',  'An',    '1995-04-12', 'Nam', 1, 0),
(2, 'KH002', 'Trần Thanh',  'Bình',  '1998-09-23', 'Nam', 1, 0),
(3, 'KH003', 'Lê Minh',     'Chi',   '2002-01-30', 'Nữ',  1, 0),
(4, 'KH004', 'Phạm Quốc',   'Dũng',  '1990-07-07', 'Nam', 1, 0),
(5, 'KH005', 'Hoàng Thị',   'Mai',   '2000-11-18', 'Nữ',  1, 0),
(6, 'KH006', 'Võ Minh',     'Khang', '2004-03-05', 'Nam', 1, 0),
(7, 'KH007', 'Đặng Thùy',   'Linh',  '2003-12-25', 'Nữ',  1, 0),
(8, 'KH008', 'Bùi Anh',     'Tuấn',  '1999-06-14', 'Nam', 1, 0);

-- Địa chỉ nhận hàng
INSERT INTO DIA_CHI_NHAN_HANG (MaTaiKhoan, DiaChi) VALUES
(1, '12 Nguyễn Huệ, Phường Sài Gòn, TP. Hồ Chí Minh'),
(1, '45 Lê Lợi, Phường Bến Thành, TP. Hồ Chí Minh'),
(2, '88 Láng Hạ, Phường Láng, Hà Nội'),
(2, '25 Phan Xích Long, Phường Cầu Kiệu, TP. Hồ Chí Minh'),
(3, '21 Sư Vạn Hạnh, Phường Hòa Hưng, TP. Hồ Chí Minh'),
(4, '77 Nguyễn Văn Linh, Phường Hải Châu, Đà Nẵng'),
(5, '10 Bạch Đằng, Phường Hải Châu, Đà Nẵng'),
(5, '200 Võ Văn Tần, Phường Bàn Cờ, TP. Hồ Chí Minh'),
(6, '150 Cách Mạng Tháng Tám, Phường Bàn Cờ, TP. Hồ Chí Minh');

-- Danh mục
INSERT INTO DANH_MUC (MaDanhMuc, Ten, DuongDan, MoTa, ThuTu, TrangThai, MaDanhMucCha) VALUES
( 1, 'Điện thoại',     'dien-thoai',           'Điện thoại di động các hãng',   1, 'Hiển thị', NULL),
( 2, 'Laptop',         'laptop',               'Máy tính xách tay',             2, 'Hiển thị', NULL),
( 3, 'Máy tính bảng',  'may-tinh-bang',        'Tablet các hãng',               3, 'Hiển thị', NULL),
( 4, 'Phụ kiện',       'phu-kien',             'Phụ kiện điện thoại, máy tính', 4, 'Hiển thị', NULL),
( 5, 'iPhone',         'dien-thoai/iphone',    'Điện thoại Apple iPhone',       1, 'Hiển thị', 1),
( 6, 'Samsung',        'dien-thoai/samsung',   'Điện thoại Samsung Galaxy',     2, 'Hiển thị', 1),
( 7, 'Xiaomi',         'dien-thoai/xiaomi',    'Điện thoại Xiaomi, Redmi',      3, 'Hiển thị', 1),
( 8, 'OPPO',           'dien-thoai/oppo',      'Điện thoại OPPO',               4, 'Hiển thị', 1),
( 9, 'MacBook',        'laptop/macbook',       'Laptop Apple MacBook',          1, 'Hiển thị', 2),
(10, 'iPad',           'may-tinh-bang/ipad',   'Máy tính bảng Apple iPad',      1, 'Hiển thị', 3),
(11, 'Tai nghe',       'phu-kien/tai-nghe',    'Tai nghe không dây, có dây',    1, 'Hiển thị', 4),
(12, 'Sạc - Cáp',      'phu-kien/sac-cap',     'Củ sạc, cáp sạc',               2, 'Hiển thị', 4),
(13, 'Ốp lưng',        'phu-kien/op-lung',     'Ốp lưng, bao da',               3, 'Hiển thị', 4);

-- Sản phẩm (tên, phiên bản, giá niêm yết, giá bán theo cellphones.com.vn ngày 18/11/2026)
INSERT INTO SAN_PHAM (MaSanPham, MaSKU, TenHienThi, ThuongHieu, DongMay, Mau, DungLuong, CauHinh, TinhTrang,
                      GiaNiemYet, GiaBan, ThoiGianBaoHanh, MoTa, TrangThaiKinhDoanh, MaDanhMuc) VALUES
( 1, 'IP16PM-256-SA',     'iPhone 16 Pro Max 256GB Titan Sa Mạc',          'Apple',   'iPhone 16 Pro Max',     'Titan Sa Mạc',   '256GB', '8GB RAM',         'Mới', 34990000, 30990000, 12,
     'Chip A18 Pro, màn hình 6.9 inch Super Retina XDR 120Hz, camera 48MP, nút Camera Control', 'Đang kinh doanh', 5),
( 2, 'IP15-128-DEN',      'iPhone 15 128GB Đen',                           'Apple',   'iPhone 15',             'Đen',            '128GB', '6GB RAM',         'Mới', 22990000, 21490000, 12,
     'Chip A16 Bionic, màn hình 6.1 inch Dynamic Island, camera 48MP, cổng USB-C', 'Đang kinh doanh', 5),
( 3, 'IP13-128-XANH-CU',  'iPhone 13 128GB Xanh dương (Cũ đẹp)',           'Apple',   'iPhone 13',             'Xanh dương',     '128GB', '4GB RAM',         'Cũ',  15990000,  9890000,  6,
     'Máy cũ đẹp, bảo hành tại CellphoneS, đổi mới trong 30 ngày', 'Đang kinh doanh', 5),
( 4, 'SS-S25U-256-XAM',   'Samsung Galaxy S25 Ultra 12GB 256GB Xám Titan', 'Samsung', 'Galaxy S25 Ultra',      'Xám Titan',      '256GB', '12GB RAM',        'Mới', 33380000, 25990000, 12,
     'Snapdragon 8 Elite for Galaxy, màn hình 6.9 inch QHD+, camera 200MP, bút S Pen', 'Đang kinh doanh', 6),
( 5, 'SS-A56-128-DEN',    'Samsung Galaxy A56 5G 8GB 128GB Đen',           'Samsung', 'Galaxy A56 5G',         'Đen',            '128GB', '8GB RAM',         'Mới',  9990000,  8990000, 12,
     'Exynos 1580, màn hình 6.7 inch Super AMOLED 120Hz, pin 5000mAh, sạc 45W', 'Đang kinh doanh', 6),
( 6, 'XM-RN14-128-DEN',   'Xiaomi Redmi Note 14 6GB 128GB Đen',            'Xiaomi',  'Redmi Note 14',         'Đen',            '128GB', '6GB RAM',         'Mới',  4900000,  4690000, 18,
     'Helio G99-Ultra, màn hình 6.67 inch AMOLED 120Hz, camera 108MP, pin 5500mAh', 'Đang kinh doanh', 7),
( 7, 'OP-RENO13F-256-TIM','OPPO Reno13 F 8GB 256GB Tím',                   'OPPO',    'Reno13 F',              'Tím',            '256GB', '8GB RAM',         'Mới',  8990000,  8530000, 24,
     'Màn hình 6.67 inch AMOLED 120Hz, chống nước IP69, pin 5800mAh, sạc 45W', 'Đang kinh doanh', 8),
( 8, 'MBA-M3-13-256-BAC', 'MacBook Air M3 13 inch 16GB 256GB Bạc',         'Apple',   'MacBook Air M3 13 inch','Bạc',            '256GB', '16GB RAM',        'Mới', 27990000, 24190000, 12,
     'Chip Apple M3 8 nhân CPU 8 nhân GPU, màn hình Liquid Retina 13.6 inch, sạc 30W', 'Đang kinh doanh', 9),
( 9, 'IPADAIR-M2-11-128', 'iPad Air M2 11 inch WiFi 128GB Xám',            'Apple',   'iPad Air M2 11 inch',   'Xám',            '128GB', '8GB RAM, WiFi',   'Mới', 16990000, 14490000, 12,
     'Chip M2, màn hình Liquid Retina 11 inch, hỗ trợ Apple Pencil Pro', 'Đang kinh doanh', 10),
(10, 'APP2-USBC',         'Tai nghe Apple AirPods Pro 2 2023 USB-C',        'Apple',   'AirPods Pro 2',         'Trắng',          'Không áp dụng', 'Cổng USB-C', 'Mới',  6190000,  4990000, 12,
     'Chip H2, chống ồn chủ động, âm thanh thích ứng, hộp sạc MagSafe USB-C', 'Đang kinh doanh', 11),
(11, 'ANKER-A2633-TRANG', 'Củ sạc Anker PowerPort III Nano 20W A2633',      'Anker',   'PowerPort III Nano 20W A2633', 'Trắng',   'Không áp dụng', '20W USB-C',  'Mới',   370000,   210000, 18,
     'Sạc nhanh Power Delivery 20W, nhỏ gọn, tương thích iPhone và Android', 'Đang kinh doanh', 12),
(12, 'SS-S24FE-128-XANH', 'Samsung Galaxy S24 FE 5G 8GB 128GB Xanh dương', 'Samsung', 'Galaxy S24 FE',         'Xanh dương',     '128GB', '8GB RAM',         'Mới', 16690000, 11490000, 12,
     'Exynos 2400e, màn hình 6.7 inch Dynamic AMOLED 2X, camera 50MP', 'Ngừng kinh doanh', 6),
(13, 'OP-IP16PM-CLEAR',   'Ốp lưng iPhone 16 Pro Max Apple With MagSafe Clear', 'Apple', 'Clear Case iPhone 16 Pro Max', 'Trong suốt', 'Không áp dụng', 'MagSafe',   'Mới',  1429000,  1150000,  6,
     'Ốp lưng trong suốt chính hãng Apple, hỗ trợ sạc MagSafe', 'Đang kinh doanh', 13);

-- Ảnh sản phẩm
INSERT INTO ANH_SAN_PHAM (MaSanPham, DiaChiAnh) VALUES
( 1, 'images/sanpham/ip16pm-256-sa-1.jpg'),
( 1, 'images/sanpham/ip16pm-256-sa-2.jpg'),
( 2, 'images/sanpham/ip15-128-den-1.jpg'),
( 3, 'images/sanpham/ip13-128-xanh-cu-1.jpg'),
( 4, 'images/sanpham/ss-s25u-256-xam-1.jpg'),
( 4, 'images/sanpham/ss-s25u-256-xam-2.jpg'),
( 5, 'images/sanpham/ss-a56-128-den-1.jpg'),
( 6, 'images/sanpham/xm-rn14-128-den-1.jpg'),
( 7, 'images/sanpham/op-reno13f-256-tim-1.jpg'),
( 8, 'images/sanpham/mba-m3-13-256-bac-1.jpg'),
( 9, 'images/sanpham/ipadair-m2-11-128-1.jpg'),
(10, 'images/sanpham/airpods-pro-2-usbc-1.jpg'),
(11, 'images/sanpham/anker-nano-20w-1.jpg'),
(12, 'images/sanpham/ss-s24fe-128-xanh-1.jpg'),
(13, 'images/sanpham/op-ip16pm-clear-1.jpg');

-- Tồn kho
INSERT INTO TON_KHO (MaCuaHang, MaSanPham, SoLuongCo, SoLuongGiu, MucTonToiThieu) VALUES
(1,  1, 15, 0, 3), (1,  2, 20, 0, 5), (1,  3,  5, 0, 1), (1,  4, 10, 0, 3), (1,  5, 25, 0, 5),
(1,  7, 12, 0, 3), (1,  8,  8, 0, 2), (1,  9,  6, 0, 2), (1, 10, 30, 0, 5), (1, 11, 50, 0, 10),
(1, 13, 10, 0, 2),
(2,  1,  8, 0, 2), (2,  2, 10, 0, 3), (2,  4,  6, 0, 2), (2,  5, 15, 0, 3), (2,  6, 20, 0, 5),
(2,  9,  4, 0, 1), (2, 10, 15, 0, 3), (2, 11, 40, 0, 10),
(3,  1, 10, 0, 2), (3,  2, 12, 0, 3), (3,  4,  8, 0, 2), (3,  8,  5, 0, 1), (3,  9,  4, 0, 1),
(3, 10, 20, 0, 5), (3, 11, 30, 0, 10), (3, 12,  3, 0, 0),
(4,  2,  8, 0, 2), (4,  5, 10, 0, 3), (4,  6, 15, 0, 3), (4,  7,  6, 0, 2), (4, 10, 10, 0, 3),
(5,  1,  0, 0, 2), (5,  2,  6, 0, 2), (5,  4,  5, 0, 1), (5,  5,  8, 0, 2), (5,  7,  5, 0, 1),
(5, 11, 20, 0, 5),
(6,  2,  5, 0, 1), (6,  6, 10, 0, 2);

-- Phiếu giảm giá
INSERT INTO PHIEU_GIAM_GIA (MaPhieu, TenChuongTrinh, KieuGiam, GiaTriGiam, MucGiamToiDa, GiaTriDonToiThieu,
                            ThoiDiemBatDau, ThoiDiemKetThuc, SoLuotPhatHanh, SoLuotDaDung, TrangThai) VALUES
('CPS-NEW300',   'Chào thành viên mới - giảm 300.000đ',      'Số tiền',    300000,    NULL,  3000000, '2025-01-01 00:00:00', '2026-12-31 23:59:59', 2000, 310, 'Hoạt động'),
('CPS-GIAM500K', 'Giảm 500.000đ cho đơn từ 10 triệu',        'Số tiền',    500000,    NULL, 10000000, '2025-01-01 00:00:00', '2026-12-31 23:59:59', 1000, 120, 'Hoạt động'),
('CPS-SMEM5',    'Smember từ S-MEM giảm 5%',                 'Phần trăm',       5, 1000000,  5000000, '2025-06-01 00:00:00', '2026-12-31 23:59:59',  500,  45, 'Hoạt động'),
('CPS-TET2025',  'Tết Ất Tỵ 2025 - giảm 1.000.000đ',         'Số tiền',   1000000,    NULL, 20000000, '2025-01-15 00:00:00', '2025-02-28 23:59:59',  200, 198, 'Hoạt động'),
('CPS-VIP10',    'Đặc quyền S-VIP giảm 10%',                 'Phần trăm',      10, 3000000, 20000000, '2026-01-01 00:00:00', '2026-12-31 23:59:59',  100,   5, 'Hoạt động'),
('CPS-BF2026',   'Black Friday 2026 giảm 8%',                'Phần trăm',       8, 2000000, 10000000, '2026-11-20 00:00:00', '2026-11-30 23:59:59',  300,   0, 'Hoạt động'),
('CPS-HSSV',     'Ưu đãi học sinh sinh viên giảm 3%',        'Phần trăm',       3,  500000,  3000000, '2025-08-01 00:00:00', '2026-12-31 23:59:59',  800,  60, 'Tạm dừng');

-- Phiếu dành cho hạng
INSERT INTO PHIEU_DANH_CHO_HANG (MaPhieu, MaHang) VALUES
('CPS-NEW300', 1), ('CPS-NEW300', 2),
('CPS-GIAM500K', 1), ('CPS-GIAM500K', 2), ('CPS-GIAM500K', 3), ('CPS-GIAM500K', 4), ('CPS-GIAM500K', 5),
('CPS-SMEM5', 3), ('CPS-SMEM5', 4), ('CPS-SMEM5', 5),
('CPS-TET2025', 1), ('CPS-TET2025', 2), ('CPS-TET2025', 3), ('CPS-TET2025', 4), ('CPS-TET2025', 5),
('CPS-VIP10', 5),
('CPS-BF2026', 1), ('CPS-BF2026', 2), ('CPS-BF2026', 3), ('CPS-BF2026', 4), ('CPS-BF2026', 5),
('CPS-HSSV', 1), ('CPS-HSSV', 2), ('CPS-HSSV', 3);

-- Giỏ hàng
INSERT INTO GIO_HANG (MaGio, ThoiDiemTao, ThoiDiemCapNhat, TrangThai, MaTK_KhachHang) VALUES
(1, '2026-03-07 09:00:00', '2026-03-08 10:00:00', 'Đã đặt hàng', 1),
(2, '2026-11-10 20:00:00', '2026-11-12 21:00:00', 'Hoạt động',   1),
(3, '2026-11-01 19:30:00', '2026-11-01 19:30:00', 'Hoạt động',   2),
(4, '2025-12-01 10:00:00', '2025-12-15 08:00:00', 'Đã hủy',      3),
(5, '2026-11-16 21:00:00', '2026-11-16 21:30:00', 'Đã đặt hàng', 6),
(6, '2026-11-16 22:00:00', '2026-11-16 22:00:00', 'Hoạt động',   7),
(7, '2026-08-01 15:00:00', '2026-08-01 15:00:00', 'Hoạt động',   8);

-- Mục giỏ hàng
INSERT INTO MUC_GIO_HANG (MaGio, SoDong, SoLuong, DonGiaLucThem, ThoiDiemThem, MaSanPham) VALUES
(1, 1, 1, 30990000, '2026-03-07 09:00:00',  1),
(2, 1, 1,  4590000, '2026-11-10 20:00:00',  6),
(2, 2, 2,   290000, '2026-11-12 21:00:00', 11),
(3, 1, 1, 28990000, '2026-11-01 19:30:00',  4),
(4, 1, 1,  8990000, '2025-12-01 10:00:00',  7),
(5, 1, 2,  9490000, '2026-11-16 21:00:00',  5),
(6, 1, 1,  5690000, '2026-11-16 22:00:00', 10),
(7, 1, 1, 14990000, '2026-08-01 15:00:00',  9);

-- Đơn hàng 1
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (1, '2025-02-10 10:15:00', 'Nguyễn Văn An', '0901234561', 'Nhận tại cửa hàng', 0, 1, 1);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES
(1, 1, 1, 19490000, 0, 2);
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (1, 'CPS-NEW300');
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 10 WHERE MaDon = 1;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang chuẩn bị'  WHERE MaDon = 1;
UPDATE DON_HANG SET TrangThaiXuLy = 'Sẵn sàng nhận'  WHERE MaDon = 1;
SET @TongDon = (SELECT TongPhaiTra FROM DON_HANG WHERE MaDon = 1);
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, ThoiDiemTao, ThoiDiemHoanTat, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD0001', 'Thẻ', @TongDon, '2025-02-10 10:20:00', '2025-02-10 10:21:00', 'Thành công', 'VNPAY-250210-000101', 1);
UPDATE DON_HANG SET TrangThaiXuLy = 'Hoàn tất' WHERE MaDon = 1;

-- Đơn hàng 2
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, DC_SoNha, DC_Duong, DC_PhuongXa, DC_TinhThanhPho,
                      PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (2, '2025-02-20 14:00:00', 'Trần Thanh Bình', '0912345672', 'Giao tận nơi', '88', 'Láng Hạ', 'Phường Láng', 'Hà Nội',
        30000, 2, 3);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES
(2, 1, 1, 12490000, 0, 12),
(2, 2, 1,   290000, 0, 11);
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 12 WHERE MaDon = 2;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang chuẩn bị' WHERE MaDon = 2;
INSERT INTO GIAO_VAN (MaVanDon, DonViVanChuyen, LoaiDichVu, GiaoDuKien, GiaoThucTe, TrangThai, GhiChuGiaoNhan, MaDon) VALUES
('GHN-250220-0001', 'Giao Hàng Nhanh', 'Tiêu chuẩn', '2025-02-23 18:00:00', NULL, 'Đang giao', 'Gọi trước khi giao', 2);
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang giao' WHERE MaDon = 2;
UPDATE GIAO_VAN SET TrangThai = 'Đã giao', GiaoThucTe = '2025-02-23 15:30:00' WHERE MaVanDon = 'GHN-250220-0001';
SET @TongDon = (SELECT TongPhaiTra FROM DON_HANG WHERE MaDon = 2);
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, ThoiDiemTao, ThoiDiemHoanTat, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD0002', 'Tiền mặt', @TongDon, '2025-02-23 15:30:00', '2025-02-23 15:31:00', 'Thành công', NULL, 2);
UPDATE DON_HANG SET TrangThaiXuLy = 'Hoàn tất' WHERE MaDon = 2;

-- Đơn hàng 3
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (3, '2025-03-05 09:30:00', 'Lê Minh Chi', '0987654323', 'Nhận tại cửa hàng', 0, 3, 2);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES
(3, 1, 1, 5690000, 0, 10);
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (3, 'CPS-NEW300');
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 11 WHERE MaDon = 3;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang chuẩn bị' WHERE MaDon = 3;
UPDATE DON_HANG SET TrangThaiXuLy = 'Sẵn sàng nhận' WHERE MaDon = 3;
SET @TongDon = (SELECT TongPhaiTra FROM DON_HANG WHERE MaDon = 3);
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, ThoiDiemTao, ThoiDiemHoanTat, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD0003', 'Ví điện tử', @TongDon, '2025-03-05 09:35:00', '2025-03-05 09:35:30', 'Thành công', 'MOMO-250305-778812', 3);
UPDATE DON_HANG SET TrangThaiXuLy = 'Hoàn tất' WHERE MaDon = 3;

-- Đơn hàng 4
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, DC_SoNha, DC_Duong, DC_PhuongXa, DC_TinhThanhPho,
                      PhiGiaoHang, YeuCauXuatHoaDon, GhiChu, MaTK_KhachHang, MaCuaHang)
VALUES (4, '2025-09-12 19:45:00', 'Nguyễn Văn An', '0901234561', 'Giao tận nơi', '12', 'Nguyễn Huệ', 'Phường Sài Gòn', 'TP. Hồ Chí Minh',
        0, TRUE, 'Xuất hóa đơn công ty', 1, 1);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES
(4, 1, 1, 25490000, 0, 8),
(4, 2, 2,   290000, 0, 11);
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (4, 'CPS-SMEM5');
SET @TongDon = (SELECT TongPhaiTra FROM DON_HANG WHERE MaDon = 4);
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, ThoiDiemTao, ThoiDiemHoanTat, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD0004', 'Thẻ', @TongDon, '2025-09-12 19:50:00', NULL, 'Thất bại', NULL, 4);
SET @TongDon = (SELECT TongPhaiTra FROM DON_HANG WHERE MaDon = 4);
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, ThoiDiemTao, ThoiDiemHoanTat, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD0005', 'Chuyển khoản', @TongDon, '2025-09-12 19:55:00', '2025-09-12 19:56:00', 'Thành công', 'VCB-250912-554310', 4);
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 10 WHERE MaDon = 4;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang chuẩn bị' WHERE MaDon = 4;
INSERT INTO GIAO_VAN (MaVanDon, DonViVanChuyen, LoaiDichVu, GiaoDuKien, GiaoThucTe, TrangThai, GhiChuGiaoNhan, MaDon) VALUES
('GHTK-250912-0014', 'Giao Hàng Tiết Kiệm', 'Hỏa tốc', '2025-09-13 12:00:00', NULL, 'Đang giao', NULL, 4);
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang giao' WHERE MaDon = 4;
UPDATE GIAO_VAN SET TrangThai = 'Đã giao', GiaoThucTe = '2025-09-13 10:40:00' WHERE MaVanDon = 'GHTK-250912-0014';
UPDATE DON_HANG SET TrangThaiXuLy = 'Hoàn tất' WHERE MaDon = 4;

-- Đơn hàng 5
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, DC_SoNha, DC_Duong, DC_PhuongXa, DC_TinhThanhPho,
                      PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (5, '2025-10-03 11:20:00', 'Hoàng Thị Mai', '0978123455', 'Giao tận nơi', '10', 'Bạch Đằng', 'Phường Hải Châu', 'Đà Nẵng',
        30000, 5, 5);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES
(5, 1, 1, 27990000, 0, 4);
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (5, 'CPS-GIAM500K');
SET @TongDon = (SELECT TongPhaiTra FROM DON_HANG WHERE MaDon = 5);
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, ThoiDiemTao, ThoiDiemHoanTat, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD0006', 'Trả góp', @TongDon, '2025-10-03 11:40:00', '2025-10-03 15:00:00', 'Thành công', 'HDSAISON-251003-0921', 5);
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 14 WHERE MaDon = 5;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang chuẩn bị' WHERE MaDon = 5;
INSERT INTO GIAO_VAN (MaVanDon, DonViVanChuyen, LoaiDichVu, GiaoDuKien, GiaoThucTe, TrangThai, GhiChuGiaoNhan, MaDon) VALUES
('VTP-251003-0221', 'Viettel Post', 'Tiêu chuẩn', '2025-10-05 18:00:00', NULL, 'Đang giao', 'Giao giờ hành chính', 5);
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang giao' WHERE MaDon = 5;
UPDATE GIAO_VAN SET TrangThai = 'Đã giao', GiaoThucTe = '2025-10-05 09:15:00' WHERE MaVanDon = 'VTP-251003-0221';
UPDATE DON_HANG SET TrangThaiXuLy = 'Hoàn tất' WHERE MaDon = 5;

-- Đơn hàng 6
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (6, '2025-12-20 16:00:00', 'Trần Thanh Bình', '0912345672', 'Nhận tại cửa hàng', 0, 2, 4);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES
(6, 1, 1, 8990000, 0,  7),
(6, 2, 1, 5690000, 0, 10);
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (6, 'CPS-GIAM500K');
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 13 WHERE MaDon = 6;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang chuẩn bị' WHERE MaDon = 6;
UPDATE DON_HANG SET TrangThaiXuLy = 'Sẵn sàng nhận' WHERE MaDon = 6;
SET @TongDon = (SELECT TongPhaiTra FROM DON_HANG WHERE MaDon = 6);
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, ThoiDiemTao, ThoiDiemHoanTat, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD0007', 'Tiền mặt', @TongDon, '2025-12-20 18:10:00', '2025-12-20 18:10:00', 'Thành công', NULL, 6);
UPDATE DON_HANG SET TrangThaiXuLy = 'Hoàn tất' WHERE MaDon = 6;

-- Đơn hàng 7
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (7, '2026-03-08 10:00:00', 'Nguyễn Văn An', '0901234561', 'Nhận tại cửa hàng', 0, 1, 1);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES
(7, 1, 1, 30990000, 0, 1);
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (7, 'CPS-SMEM5');
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 10 WHERE MaDon = 7;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang chuẩn bị' WHERE MaDon = 7;
UPDATE DON_HANG SET TrangThaiXuLy = 'Sẵn sàng nhận' WHERE MaDon = 7;
SET @TongDon = (SELECT TongPhaiTra FROM DON_HANG WHERE MaDon = 7);
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, ThoiDiemTao, ThoiDiemHoanTat, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD0008', 'Thẻ', @TongDon, '2026-03-08 10:05:00', '2026-03-08 10:06:00', 'Thành công', 'VNPAY-260308-004417', 7);
UPDATE DON_HANG SET TrangThaiXuLy = 'Hoàn tất' WHERE MaDon = 7;

-- Đơn hàng 8
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, DC_SoNha, DC_Duong, DC_PhuongXa, DC_TinhThanhPho,
                      PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (8, '2026-06-15 13:30:00', 'Trần Thanh Bình', '0912345672', 'Giao tận nơi', '25', 'Phan Xích Long', 'Phường Cầu Kiệu', 'TP. Hồ Chí Minh',
        20000, 2, 2);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES
(8, 1, 1, 14990000, 0,  9),
(8, 2, 2,   290000, 0, 11);
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (8, 'CPS-SMEM5');
SET @TongDon = (SELECT TongPhaiTra FROM DON_HANG WHERE MaDon = 8);
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, ThoiDiemTao, ThoiDiemHoanTat, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD0009', 'Ví điện tử', @TongDon, '2026-06-15 13:32:00', '2026-06-15 13:32:40', 'Thành công', 'ZALOPAY-260615-339201', 8);
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 11 WHERE MaDon = 8;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang chuẩn bị' WHERE MaDon = 8;
INSERT INTO GIAO_VAN (MaVanDon, DonViVanChuyen, LoaiDichVu, GiaoDuKien, GiaoThucTe, TrangThai, GhiChuGiaoNhan, MaDon) VALUES
('GHN-260615-0087', 'Giao Hàng Nhanh', 'Tiêu chuẩn', '2026-06-17 18:00:00', NULL, 'Đang giao', NULL, 8);
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang giao' WHERE MaDon = 8;
UPDATE GIAO_VAN SET TrangThai = 'Đã giao', GiaoThucTe = '2026-06-17 11:00:00' WHERE MaVanDon = 'GHN-260615-0087';
UPDATE DON_HANG SET TrangThaiXuLy = 'Hoàn tất' WHERE MaDon = 8;

-- Đơn hàng 9
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, DC_SoNha, DC_Duong, DC_PhuongXa, DC_TinhThanhPho,
                      PhiGiaoHang, GhiChu, MaTK_KhachHang, MaCuaHang)
VALUES (9, '2026-08-22 20:10:00', 'Phạm Quốc Dũng', '0934567894', 'Giao tận nơi', '77', 'Nguyễn Văn Linh', 'Phường Hải Châu', 'Đà Nẵng',
        30000, 'Khách hủy vì đổi ý', 4, 5);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES
(9, 1, 1, 19490000, 0, 2);
SET @TongDon = (SELECT TongPhaiTra FROM DON_HANG WHERE MaDon = 9);
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, ThoiDiemTao, ThoiDiemHoanTat, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD0010', 'Ví điện tử', @TongDon, '2026-08-22 20:12:00', NULL, 'Thất bại', NULL, 9);
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 14 WHERE MaDon = 9;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã hủy' WHERE MaDon = 9;

-- Đơn hàng 10
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, DC_SoNha, DC_Duong, DC_PhuongXa, DC_TinhThanhPho,
                      PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (10, '2026-10-05 15:45:00', 'Hoàng Thị Mai', '0978123455', 'Giao tận nơi', '200', 'Võ Văn Tần', 'Phường Bàn Cờ', 'TP. Hồ Chí Minh',
        0, 5, 1);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES
(10, 1, 1, 10990000, 0,  3),
(10, 2, 1,   290000, 0, 11);
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (10, 'CPS-GIAM500K');
SET @TongDon = (SELECT TongPhaiTra FROM DON_HANG WHERE MaDon = 10);
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, ThoiDiemTao, ThoiDiemHoanTat, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD0011', 'Chuyển khoản', @TongDon, '2026-10-05 15:50:00', NULL, 'Thất bại', NULL, 10);
SET @TongDon = (SELECT TongPhaiTra FROM DON_HANG WHERE MaDon = 10);
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, ThoiDiemTao, ThoiDiemHoanTat, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD0012', 'Chuyển khoản', @TongDon, '2026-10-05 16:05:00', '2026-10-05 16:06:00', 'Thành công', 'TCB-261005-118827', 10);
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 10 WHERE MaDon = 10;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang chuẩn bị' WHERE MaDon = 10;
INSERT INTO GIAO_VAN (MaVanDon, DonViVanChuyen, LoaiDichVu, GiaoDuKien, GiaoThucTe, TrangThai, GhiChuGiaoNhan, MaDon) VALUES
('GHTK-261005-0310', 'Giao Hàng Tiết Kiệm', 'Tiêu chuẩn', '2026-10-07 18:00:00', NULL, 'Đang giao', NULL, 10);
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang giao' WHERE MaDon = 10;
UPDATE GIAO_VAN SET TrangThai = 'Đã giao', GiaoThucTe = '2026-10-07 14:20:00' WHERE MaVanDon = 'GHTK-261005-0310';
UPDATE DON_HANG SET TrangThaiXuLy = 'Hoàn tất' WHERE MaDon = 10;

-- Đơn hàng 11
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (11, '2026-11-14 09:00:00', 'Trần Thanh Bình', '0912345672', 'Nhận tại cửa hàng', 0, 2, 3);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES
(11, 1, 1, 25490000, 0, 8);
SET @TongDon = (SELECT TongPhaiTra FROM DON_HANG WHERE MaDon = 11);
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, ThoiDiemTao, ThoiDiemHoanTat, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD0013', 'Chuyển khoản', @TongDon, '2026-11-14 09:05:00', '2026-11-14 09:06:00', 'Thành công', 'MBB-261114-660021', 11);
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 12 WHERE MaDon = 11;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang chuẩn bị' WHERE MaDon = 11;

-- Đơn hàng 12
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, DC_SoNha, DC_Duong, DC_PhuongXa, DC_TinhThanhPho,
                      PhiGiaoHang, GhiChu, MaTK_KhachHang, MaCuaHang)
VALUES (12, '2026-11-16 21:30:00', 'Võ Minh Khang', '0868123456', 'Giao tận nơi', '150', 'Cách Mạng Tháng Tám', 'Phường Bàn Cờ', 'TP. Hồ Chí Minh',
        30000, 'Mua 2 máy tặng bố mẹ', 6, 2);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES
(12, 1, 2, 9490000, 200000, 5);
INSERT INTO AP_DUNG (MaDon, MaPhieu) VALUES (12, 'CPS-NEW300');
UPDATE DON_HANG SET TrangThaiXuLy = 'Đã xác nhận', MaTK_NVPhuTrach = 11 WHERE MaDon = 12;
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang chuẩn bị' WHERE MaDon = 12;
INSERT INTO GIAO_VAN (MaVanDon, DonViVanChuyen, LoaiDichVu, GiaoDuKien, GiaoThucTe, TrangThai, GhiChuGiaoNhan, MaDon) VALUES
('GHN-261117-0005', 'Giao Hàng Nhanh', 'Hỏa tốc', '2026-11-18 18:00:00', NULL, 'Đang giao', 'Thu tiền khi giao (COD)', 12);
UPDATE DON_HANG SET TrangThaiXuLy = 'Đang giao' WHERE MaDon = 12;
SET @TongDon = (SELECT TongPhaiTra FROM DON_HANG WHERE MaDon = 12);
INSERT INTO THANH_TOAN (MaGiaoDich, PhuongThucThanhToan, SoTien, ThoiDiemTao, ThoiDiemHoanTat, TrangThai, MaThamChieuCong, MaDon)
VALUES ('GD0014', 'Tiền mặt', @TongDon, '2026-11-17 08:00:00', NULL, 'Đang xử lý', NULL, 12);

-- Đơn hàng 13
INSERT INTO DON_HANG (MaDon, ThoiDiemDat, TenNguoiNhan, SDT, HinhThucNhanHang, PhiGiaoHang, MaTK_KhachHang, MaCuaHang)
VALUES (13, '2026-11-17 08:20:00', 'Đặng Thùy Linh', '0399123457', 'Nhận tại cửa hàng', 0, 7, 4);
INSERT INTO CHI_TIET_DON_HANG (MaDon, SoDong, SoLuong, DonGiaBanDaChot, MucGiamTrenDong, MaSanPham) VALUES
(13, 1, 1, 5690000, 0, 10);

-- Bảo hành
INSERT INTO BAO_HANH (MaBaoHanh, SerialIMEI, LoaiBaoHanh, NgayBatDau, NgayHetHan, TrangThai, GhiChuXuLy, MaDon, SoDong, MaTK_NVTiepNhan) VALUES
( 1, '356781110000011', 'Chính hãng', '2025-02-10', '2026-02-10', 'Chưa yêu cầu', NULL, 1, 1, NULL),
( 2, '352134220000022', 'Chính hãng', '2025-02-23', '2026-02-23', 'Từ chối',
     'Khách gửi yêu cầu ngày 15/05/2026, máy đã hết hạn bảo hành', 2, 1, 13),
( 3, 'H6KQ3LXW0P1A',    'Chính hãng', '2025-03-05', '2026-03-05', 'Đã trả máy',
     'Tiếp nhận 10/11/2025: tai nghe trái rè, đã đổi mới', 3, 1, 11),
( 4, 'C02GK3M4Q6L5',    'Chính hãng', '2025-09-13', '2026-09-13', 'Chưa yêu cầu', NULL, 4, 1, NULL),
( 5, '354987330000055', 'Chính hãng', '2025-10-05', '2026-10-05', 'Chưa yêu cầu', NULL, 5, 1, NULL),
( 6, '861234440000066', 'Chính hãng', '2025-12-20', '2027-12-20', 'Chưa yêu cầu', NULL, 6, 1, NULL),
( 7, 'H6KR9TYU2Q7B',    'Chính hãng', '2025-12-20', '2026-12-20', 'Chưa yêu cầu', NULL, 6, 2, NULL),
( 8, '356781550000088', 'Chính hãng', '2026-03-08', '2027-03-08', 'Đã tiếp nhận',
     'Tiếp nhận 12/11/2026: lỗi Face ID không nhận diện', 7, 1, 11),
( 9, 'DMPXK2L9Q0R3',    'Chính hãng', '2026-06-17', '2027-06-17', 'Đang xử lý',
     'Màn hình có điểm chết, đã gửi trung tâm bảo hành Apple', 8, 1, 11),
(10, '353311660000100', 'Cửa hàng',   '2026-10-07', '2027-04-07', 'Chưa yêu cầu', NULL, 10, 1, NULL);

-- Đánh giá
INSERT INTO DANH_GIA (MaDanhGia, SoSao, NoiDung, ThoiDiemGui, ThoiDiemDuyet, TrangThaiHienThi, MaTK_KhachHang, MaSanPham, MaTK_NVDuyet) VALUES
(1, 5, 'Máy đẹp, pin trâu, nhân viên tư vấn nhiệt tình.',              '2025-02-20 20:00:00', '2025-02-21 09:00:00', 'Đã duyệt', 1,  2, 11),
(2, 5, 'MacBook mỏng nhẹ, chạy êm, giao hỏa tốc rất nhanh.',           '2025-09-20 21:15:00', '2025-09-21 08:30:00', 'Đã duyệt', 1,  8, 11),
(3, 4, 'Camera đẹp nhưng máy hơi nặng.',                                 '2026-11-15 19:00:00', NULL,                  'Chờ duyệt', 1,  1, NULL),
(4, 4, 'Máy đẹp, màu tím sang, sạc nhanh.',                             '2026-01-05 10:00:00', '2026-01-06 09:00:00', 'Đã duyệt', 2,  7, 13),
(5, 2, 'Nội dung có ngôn từ không phù hợp (đã ẩn).',                     '2025-03-01 22:00:00', '2025-03-02 08:00:00', 'Đã ẩn',    2, 12, 13),
(6, 5, 'Chống ồn rất tốt, đeo lâu không đau tai.',                       '2025-03-15 18:30:00', '2025-03-16 09:00:00', 'Đã duyệt', 3, 10, 11),
(7, 5, 'Màn hình to, S Pen tiện, chụp đêm đẹp.',                         '2025-10-20 20:00:00', '2025-10-21 10:00:00', 'Đã duyệt', 5,  4, 13),
(8, 4, 'Máy cũ nhưng còn rất mới, pin 88%.',                             '2026-10-15 12:00:00', NULL,                  'Chờ duyệt', 5,  3, NULL),
(9, 3, 'Âm thanh ổn, giá hơi cao so với mặt bằng.',                      '2026-01-05 10:05:00', '2026-01-06 09:05:00', 'Đã duyệt', 2, 10, 13);

-- Hình minh họa
INSERT INTO HINH_MINH_HOA (MaDanhGia, DuongDanHinh) VALUES
(1, 'images/danhgia/dg1-1.jpg'),
(1, 'images/danhgia/dg1-2.jpg'),
(2, 'images/danhgia/dg2-1.jpg'),
(4, 'images/danhgia/dg4-1.jpg'),
(6, 'images/danhgia/dg6-1.jpg'),
(7, 'images/danhgia/dg7-1.jpg');
DELIMITER ;
