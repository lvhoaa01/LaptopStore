USE QLBH_LeVanHoa_65131052;
GO


-- Xóa các bảng chi tiết giao dịch & tính năng con trước
DELETE FROM CTBH;        -- Chi tiết bán
DELETE FROM CTMH;        -- Chi tiết nhập
DELETE FROM YeuThich;    -- Web
DELETE FROM HoiDap;      -- Web
DELETE FROM GopY;        -- Web
DELETE FROM PhanQuyen;   -- Phân quyền

-- Xóa các bảng giao dịch chính (Đơn hàng)
DELETE FROM DonBanHang;
DELETE FROM DonMuaHang;

-- Xóa các bảng thực thể chính (Sản phẩm, Người dùng)
DELETE FROM SanPham;
DELETE FROM KhachHang;
DELETE FROM NhanVien;
DELETE FROM NhaCC;

-- Xóa các bảng danh mục con (Phụ thuộc vào danh mục cha)
DELETE FROM LoaiSP;
DELETE FROM HangSX;
DELETE FROM Xa;

-- Xóa các bảng danh mục gốc (Cha cao nhất)
DELETE FROM Tinh;
DELETE FROM Nuoc;
DELETE FROM NhomSP;
DELETE FROM PhongBan;
DELETE FROM TrangWeb;
-- DELETE FROM TrangThai


-- BƯỚC 2: RESET BỘ ĐẾM TỰ TĂNG (IDENTITY) VỀ 0
-- Cú pháp: DBCC CHECKIDENT ('TenBang', RESEED, 0);
-- Lần insert tiếp theo sẽ bắt đầu từ 1.

DBCC CHECKIDENT ('Tinh', RESEED, 0);
DBCC CHECKIDENT ('Xa', RESEED, 0);
DBCC CHECKIDENT ('YeuThich', RESEED, 0);
DBCC CHECKIDENT ('HoiDap', RESEED, 0);
DBCC CHECKIDENT ('GopY', RESEED, 0);
DBCC CHECKIDENT ('TrangWeb', RESEED, 0);
DBCC CHECKIDENT ('PhanQuyen', RESEED, 0);

PRINT N'Đã xóa sạch dữ liệu và reset bộ đếm thành công!';
GO