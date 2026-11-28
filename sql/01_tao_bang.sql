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
