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
