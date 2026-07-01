USE QLBH_LeVanHoa_65131052;
GO

-- ======================================================================================
-- BƯỚC 1: LÀM SẠCH DỮ LIỆU CŨ (CLEAN UP)
-- ======================================================================================
PRINT N'1. Đang dọn dẹp dữ liệu cũ...';

-- Tắt kiểm tra khóa ngoại để xóa nhanh và không bị lỗi ràng buộc
EXEC sp_MSforeachtable "ALTER TABLE ? NOCHECK CONSTRAINT all";

DELETE FROM DanhGia;
DELETE FROM CTBH;
DELETE FROM CTMH;
DELETE FROM DonBanHang;
DELETE FROM DonMuaHang;
DELETE FROM GiaTriThuocTinh;
DELETE FROM SanPham;
DELETE FROM KhachHang;
DELETE FROM NhaCC;
DELETE FROM NhanVien;
DELETE FROM ThuocTinh;
DELETE FROM DonViTinh;
DELETE FROM LoaiSP;
DELETE FROM HangSX;
DELETE FROM NhomSP;
DELETE FROM TrangThaiMua;
DELETE FROM TrangThaiBan;
DELETE FROM TrangThaiSP;
DELETE FROM PhuongThucTT;
DELETE FROM PhongBan;
DELETE FROM Xa;
DELETE FROM Tinh;
DELETE FROM Nuoc;

-- Reset bộ đếm tự tăng về 0 cho các bảng có IDENTITY
DBCC CHECKIDENT ('Tinh', RESEED, 0);
DBCC CHECKIDENT ('Xa', RESEED, 0);
DBCC CHECKIDENT ('ThuocTinh', RESEED, 0);
DBCC CHECKIDENT ('DonViTinh', RESEED, 0);

-- Bật lại kiểm tra khóa ngoại
EXEC sp_MSforeachtable "ALTER TABLE ? WITH CHECK CHECK CONSTRAINT all";
GO

PRINT N'2. Bắt đầu nạp dữ liệu mẫu (Theo quy tắc ID ngày 16/12/2025)...';

-- ======================================================================================
-- BƯỚC 2: MASTER DATA (DỮ LIỆU NỀN)
-- ======================================================================================

-- 1. NUOC
INSERT INTO Nuoc(MaNuoc, TenNuoc) VALUES 
('VN', N'Việt Nam'), ('US', N'Hoa Kỳ'), ('TW', N'Đài Loan'), ('CN', N'Trung Quốc'), ('KR', N'Hàn Quốc');

-- 2. TINH (Ép ID 1->5 để khớp với bảng Xa)
SET IDENTITY_INSERT Tinh ON;
INSERT INTO Tinh(MaTinh, TenTinh) VALUES 
(1, N'Hà Nội'), (2, N'Hồ Chí Minh'), (3, N'Đà Nẵng'), (4, N'Cần Thơ'), (5, N'Hải Phòng');
SET IDENTITY_INSERT Tinh OFF;

-- 3. XA (Ép ID 1->5 và tham chiếu MaTinh chính xác)
SET IDENTITY_INSERT Xa ON;
INSERT INTO Xa(MaXa, TenXa, MaTinh) VALUES 
(1, N'Phường Dịch Vọng', 1),   -- 1
(2, N'Phường Đa Kao', 2),      -- 2
(3, N'Phường Hải Châu 1', 3),  -- 3
(4, N'Phường Ninh Kiều', 4),   -- 4
(5, N'Phường Lê Chân', 5);     -- 5
SET IDENTITY_INSERT Xa OFF;

-- 4. PHONGBAN
INSERT INTO PhongBan(MaPB, TenPB) VALUES 
('ADMIN', N'Ban Quản Trị'), ('SALE', N'Kinh Doanh'), ('KHO', N'Kho Vận'), ('CSKH', N'Chăm Sóc KH'), ('KT', N'Kế Toán');

-- 5. TRANG THÁI & PTTT
INSERT INTO TrangThaiMua VALUES (0, N'Mới tạo'), (1, N'Đã đặt'), (2, N'Đang về'), (3, N'Đã nhập kho'), (-1, N'Hủy');
INSERT INTO TrangThaiBan VALUES (0, N'Mới đặt'), (1, N'Đã xác nhận'), (2, N'Đang giao'), (3, N'Hoàn tất'), (-1, N'Hủy');
INSERT INTO TrangThaiSP VALUES (1, N'Còn hàng'), (0, N'Hết hàng'), (2, N'Ngừng kinh doanh'), (3, N'Sắp về'), (4, N'Hàng trưng bày');
INSERT INTO PhuongThucTT VALUES (1, N'Tiền mặt (COD)'), (2, N'Chuyển khoản'), (3, N'VNPAY'), (4, N'Momo'), (5, N'Thẻ tín dụng');

-- 6. DON VI TINH (Ép ID 1->5)
SET IDENTITY_INSERT DonViTinh ON;
INSERT INTO DonViTinh(MaDVT, TenDVT) VALUES (1, N'Cái'), (2, N'Chiếc'), (3, N'Bộ'), (4, N'Hộp'), (5, N'Thùng');
SET IDENTITY_INSERT DonViTinh OFF;

-- 7. DANH MỤC
INSERT INTO NhomSP VALUES ('LAP', N'Laptop'), ('PC', N'Máy bàn'), ('LK', N'Linh kiện'), ('MH', N'Màn hình'), ('GEAR', N'Phụ kiện');
INSERT INTO HangSX VALUES ('DELL', N'Dell', 'US'), ('ASUS', N'Asus', 'TW'), ('APP', N'Apple', 'US'), ('MSI', N'MSI', 'TW'), ('HP', N'HP', 'US');
INSERT INTO LoaiSP VALUES 
('L_GAME', N'Gaming', N'Mạnh', '#', 'LAP'),
('L_OFFICE', N'Văn phòng', N'Nhẹ', '#', 'LAP'),
('L_MAC', N'MacBook', N'Sang', '#', 'LAP'),
('L_WORK', N'Workstation', N'Đồ họa', '#', 'LAP'),
('L_THIN', N'Ultrabook', N'Mỏng', '#', 'LAP');

-- 8. THUOCTINH (Ép ID 1->5)
SET IDENTITY_INSERT ThuocTinh ON;
INSERT INTO ThuocTinh(MaTT, TenTT, LoaiGiaoDien) VALUES 
(1, N'CPU', 'Text'),       
(2, N'RAM', 'SelectBox'),  
(3, N'VGA', 'Text'),       
(4, N'Màn hình', 'Text'),  
(5, N'Ổ cứng', 'SelectBox'); 
SET IDENTITY_INSERT ThuocTinh OFF;

-- ======================================================================================
-- BƯỚC 3: CON NGƯỜI (NHÂN VIÊN, KHÁCH, NHÀ CC)
-- Quy tắc ID: Prefix + 251216 + 000x
-- ======================================================================================

-- 9. NHANVIEN (NV...) - Tham chiếu MaXa 1->5
INSERT INTO NhanVien (MaNV, TenNV, MatKhau, DienThoaiNV, DiaChiNV, EmailNV, MaPB, MaXa, Quyen) VALUES 
('NV2512160001', N'Nguyễn Admin', '123456', '0901', N'Số 1', 'ad@shop.com', 'ADMIN', 1, 'Admin'),
('NV2512160002', N'Trần Sale', '123456', '0902', N'Số 2', 'sale@shop.com', 'SALE', 2, 'Staff'),
('NV2512160003', N'Lê Kho', '123456', '0903', N'Số 3', 'kho@shop.com', 'KHO', 3, 'Staff'),
('NV2512160004', N'Phạm CSKH', '123456', '0904', N'Số 4', 'cskh@shop.com', 'CSKH', 4, 'Staff'),
('NV2512160005', N'Hoàng Kế Toán', '123456', '0905', N'Số 5', 'kt@shop.com', 'KT', 5, 'Staff');

-- 10. NHACC (NC...)
INSERT INTO NhaCC(MaNCC, TenNCC, DienThoaiNCC, EmailNCC, DiaChiNCC, MaXa) VALUES 
('NC2512160001', N'FPT Trading', '0241', 'fpt@vn.com', N'Cầu Giấy', 1),
('NC2512160002', N'Digiworld', '0282', 'dgw@vn.com', N'Q3', 2),
('NC2512160003', N'Viễn Sơn', '0233', 'vs@vn.com', N'Hải Châu', 3),
('NC2512160004', N'Vĩnh Xuân SPC', '0294', 'spc@vn.com', N'Ninh Kiều', 4),
('NC2512160005', N'Synnex FPT', '0225', 'syn@vn.com', N'Lê Chân', 5);

-- 11. KHACHHANG (KH...)
INSERT INTO KhachHang (MaKH, TenKH, DienThoaiKH, EmailKH, DiaChiKH, MaXa, MatKhau) VALUES 
('KH2512160001', N'Nguyễn Văn A', '0981', 'a@gmail.com', N'Nhà 1', 1, 'pass'),
('KH2512160002', N'Trần Thị B', '0982', 'b@gmail.com', N'Nhà 2', 2, 'pass'),
('KH2512160003', N'Lê Văn C', '0983', 'c@gmail.com', N'Nhà 3', 3, 'pass'),
('KH2512160004', N'Phạm Thị D', '0984', 'd@gmail.com', N'Nhà 4', 4, 'pass'),
('KH2512160005', N'Hoàng Văn E', '0985', 'e@gmail.com', N'Nhà 5', 5, 'pass');

-- ======================================================================================
-- BƯỚC 4: SẢN PHẨM & EAV (SP...)
-- ======================================================================================

-- 12. SANPHAM (SP...)
INSERT INTO SanPham (MaSP, TenSP, GiaBan, GiamGia, MaTTSP, AnhSP, MoTaNgan, MaLoai, MaNCC, MaHSX, MaDVT) VALUES 
('SP2512160001', N'Asus ROG Strix G16', 35000000, 0, 1, 'rog.jpg', N'Gaming khủng', 'L_GAME', 'NC2512160001', 'ASUS', 1), -- Cái
('SP2512160002', N'Dell XPS 13 Plus', 45000000, 0, 3, 'xps.jpg', N'Doanh nhân', 'L_OFFICE', 'NC2512160002', 'DELL', 2), -- Chiếc
('SP2512160003', N'MacBook Pro M3', 50000000, 0, 1, 'mac.jpg', N'Đồ họa đỉnh', 'L_MAC', 'NC2512160001', 'APP', 3), -- Bộ
('SP2512160004', N'MSI Raider GE78', 60000000, 0, 0, 'msi.jpg', N'Quái vật', 'L_GAME', 'NC2512160003', 'MSI', 2),
('SP2512160005', N'HP Spectre x360', 32000000, 0, 1, 'hp.jpg', N'Xoay gập', 'L_THIN', 'NC2512160005', 'HP', 1);

-- 13. GIA TRI THUOC TINH (Mapping SP với ThuocTinh 1->5)
INSERT INTO GiaTriThuocTinh(MaSP, MaTT, GiaTri) VALUES 
-- Asus (SP...001)
('SP2512160001', 1, N'Core i7-13650HX'), 
('SP2512160001', 2, N'16GB'), 
('SP2512160001', 3, N'RTX 4050'),
('SP2512160001', 4, N'16 inch 165Hz'),
-- Dell (SP...002)
('SP2512160002', 1, N'Core i7-1360P'), 
('SP2512160002', 2, N'32GB'), 
('SP2512160002', 4, N'13.4 OLED'),
-- Mac (SP...003)
('SP2512160003', 1, N'Apple M3 Pro'), 
('SP2512160003', 2, N'18GB'), 
('SP2512160003', 4, N'14.2 Retina'),
-- MSI (SP...004)
('SP2512160004', 1, N'Core i9-13980HX'), 
('SP2512160004', 3, N'RTX 4090'),
-- HP (SP...005)
('SP2512160005', 1, N'Core i5-1240P'), 
('SP2512160005', 5, N'512GB SSD');

-- ======================================================================================
-- BƯỚC 5: GIAO DỊCH (MH..., BH...)
-- ======================================================================================

-- 14. DON MUA HANG (MH...)
INSERT INTO DonMuaHang(MaDMH, NgayMH, MaNCC, MaNV, MaTTMua) VALUES 
('MH2512160001', GETDATE(), 'NC2512160001', 'NV2512160003', 3), -- Đã nhập
('MH2512160002', GETDATE(), 'NC2512160002', 'NV2512160003', 3), -- Đã nhập
('MH2512160003', GETDATE(), 'NC2512160003', 'NV2512160003', 2), -- Đang về
('MH2512160004', GETDATE(), 'NC2512160004', 'NV2512160003', 1), -- Đã đặt
('MH2512160005', GETDATE(), 'NC2512160005', 'NV2512160003', 0); -- Nháp

-- 15. CTMH (Chi tiết mua)
INSERT INTO CTMH(MaDMH, MaSP, SLM, DGM) VALUES 
('MH2512160001', 'SP2512160001', 10, 30000000), -- Nhập 10 Asus
('MH2512160001', 'SP2512160003', 5, 45000000),  -- Nhập 5 Mac
('MH2512160002', 'SP2512160002', 8, 40000000),  -- Nhập 8 Dell
('MH2512160003', 'SP2512160004', 2, 55000000),  -- Nhập 2 MSI
('MH2512160004', 'SP2512160005', 20, 28000000); -- Nhập 20 HP

-- 16. DON BAN HANG (BH...)
INSERT INTO DonBanHang(MaDBH, NgayBH, MaKH, TenNguoiNhan, DiaChiGiao, SoDienThoaiNhan, MaPTTT, PhiVanChuyen, GhiChu, MaTTBan) VALUES 
('BH2512160001', GETDATE(), 'KH2512160001', N'A', N'HN', '0981', 1, 30000, N'Giao nhanh', 3), -- Hoàn tất
('BH2512160002', GETDATE(), 'KH2512160002', N'B', N'HCM', '0982', 2, 0, N'Giao giờ HC', 2),    -- Đang giao
('BH2512160003', GETDATE(), 'KH2512160003', N'C', N'ĐN', '0983', 3, 50000, N'Gọi trước', 1), -- Đã xác nhận
('BH2512160004', GETDATE(), 'KH2512160004', N'D', N'CT', '0984', 1, 20000, N'', 0), -- Mới đặt
('BH2512160005', GETDATE(), 'KH2512160005', N'E', N'HP', '0985', 1, 0, N'Bom hàng', -1); -- Hủy

-- 17. CTBH (Chi tiết bán)
INSERT INTO CTBH(MaDBH, MaSP, SLB, DGB) VALUES 
('BH2512160001', 'SP2512160001', 1, 35000000), -- Bán 1 Asus
('BH2512160002', 'SP2512160002', 1, 45000000), -- Bán 1 Dell
('BH2512160003', 'SP2512160003', 1, 50000000), -- Bán 1 Mac
('BH2512160004', 'SP2512160005', 2, 32000000), -- Bán 2 HP
('BH2512160005', 'SP2512160004', 1, 60000000); -- Bán 1 MSI

-- 18. DANH GIA (5 dòng)
INSERT INTO DanhGia(MaKH, MaSP, SoSao, NoiDung) VALUES 
('KH2512160001', 'SP2512160001', 5, N'Máy Asus rất mát, chạy êm'),
('KH2512160002', 'SP2512160002', 4, N'Dell đẹp nhưng hơi nóng'),
('KH2512160003', 'SP2512160003', 5, N'MacBook đỉnh cao'),
('KH2512160004', 'SP2512160005', 3, N'HP bản lề hơi yếu'),
('KH2512160001', 'SP2512160003', 5, N'Mua thêm cái Mac nữa cho vợ');

PRINT N'=== NẠP DỮ LIỆU THÀNH CÔNG HOÀN TOÀN ===';
PRINT N'Tất cả 5 dòng/bảng đã được insert với mã định dạng chuẩn ngày 16/12/2025.';
GO