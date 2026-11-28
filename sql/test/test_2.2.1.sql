-- Test trigger bảo hành. Câu [SAI] báo lỗi là đúng. ROLLBACK ở cuối nên dữ liệu không đổi

USE cellphones_btl2;
START TRANSACTION;

-- [ĐÚNG] T1. Thêm bảo hành củ sạc, ngày hết hạn tự tính
INSERT INTO BAO_HANH (SerialIMEI, LoaiBaoHanh, NgayBatDau, NgayHetHan, MaDon, SoDong)
VALUES ('ANK20W-TEST-0001', 'Chính hãng', '2026-06-17', '2000-01-01', 8, 2);
SELECT MaBaoHanh, SerialIMEI, NgayBatDau, NgayHetHan FROM BAO_HANH WHERE SerialIMEI = 'ANK20W-TEST-0001';

-- [ĐÚNG] T2. Thêm củ sạc thứ 2
INSERT INTO BAO_HANH (SerialIMEI, LoaiBaoHanh, NgayBatDau, NgayHetHan, MaDon, SoDong)
VALUES ('ANK20W-TEST-0002', 'Chính hãng', '2026-06-17', '2026-06-18', 8, 2);

-- [SAI] T3. Củ sạc thứ 3: vượt số lượng
INSERT INTO BAO_HANH (SerialIMEI, LoaiBaoHanh, NgayBatDau, NgayHetHan, MaDon, SoDong)
VALUES ('ANK20W-TEST-0003', 'Chính hãng', '2026-06-17', '2026-06-18', 8, 2);

-- [SAI] T4. Đơn chưa hoàn tất
INSERT INTO BAO_HANH (SerialIMEI, LoaiBaoHanh, NgayBatDau, NgayHetHan, MaDon, SoDong)
VALUES ('C02TEST00011', 'Chính hãng', '2026-11-17', '2026-11-18', 11, 1);

-- [SAI] T5. Đơn đã hủy
INSERT INTO BAO_HANH (SerialIMEI, LoaiBaoHanh, NgayBatDau, NgayHetHan, MaDon, SoDong)
VALUES ('356700000000099', 'Chính hãng', '2026-08-25', '2026-08-26', 9, 1);

-- [SAI] T6. Ngày bắt đầu trước ngày đặt đơn
INSERT INTO BAO_HANH (SerialIMEI, LoaiBaoHanh, NgayBatDau, NgayHetHan, MaDon, SoDong)
VALUES ('ANK20W-TEST-0004', 'Chính hãng', '2025-01-01', '2025-01-02', 4, 2);

-- [SAI] T7. Chuyển hồ sơ sang dòng của đơn khác
UPDATE BAO_HANH SET MaDon = 12, SoDong = 1 WHERE MaBaoHanh = 6;

-- [SAI] T8. Chuyển hồ sơ sang dòng khác trong cùng đơn
UPDATE BAO_HANH SET SoDong = 1 WHERE MaBaoHanh = 7;

-- [SAI] T9. Tiếp nhận máy đã hết hạn
UPDATE BAO_HANH SET TrangThai = 'Đã tiếp nhận', MaTK_NVTiepNhan = 11,
                    GhiChuXuLy = 'Màn hình sọc xanh' WHERE MaBaoHanh = 1;

-- [ĐÚNG] T10. Tiếp nhận máy còn hạn
UPDATE BAO_HANH SET TrangThai = 'Đã tiếp nhận', MaTK_NVTiepNhan = 13,
                    GhiChuXuLy = 'Loa ngoài rè' WHERE MaBaoHanh = 6;

-- [ĐÚNG] T11. Sửa tay ngày hết hạn: trigger tính lại
UPDATE BAO_HANH SET NgayHetHan = '2030-01-01' WHERE MaBaoHanh = 5;

-- [SAI] T12. Giảm số lượng củ sạc đơn 8 (đã có 2 bảo hành ở T1, T2) xuống 1
UPDATE CHI_TIET_DON_HANG SET SoLuong = 1 WHERE MaDon = 8 AND SoDong = 2;

-- [SAI] T13. Đổi sản phẩm của dòng đã có bảo hành (đơn 6, dòng 1)
UPDATE CHI_TIET_DON_HANG SET MaSanPham = 5 WHERE MaDon = 6 AND SoDong = 1;

-- [ĐÚNG] T14. Sửa số lượng dòng chưa có bảo hành (đơn 13, mới tạo)
UPDATE CHI_TIET_DON_HANG SET SoLuong = 2 WHERE MaDon = 13 AND SoDong = 1;

-- Kết quả sau các câu đúng
SELECT MaBaoHanh, SerialIMEI, MaDon, SoDong, NgayBatDau, NgayHetHan, TrangThai, MaTK_NVTiepNhan
  FROM BAO_HANH
 WHERE MaBaoHanh IN (1, 5, 6, 7) OR SerialIMEI LIKE 'ANK20W-TEST-%'
 ORDER BY MaBaoHanh;

ROLLBACK;
