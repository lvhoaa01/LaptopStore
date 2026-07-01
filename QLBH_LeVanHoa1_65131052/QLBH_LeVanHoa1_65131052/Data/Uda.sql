USE QLBH_LeVanHoa_65131052;
GO

ALTER PROC dbo.KhachHang_Update 
    @MaKH VARCHAR(20), 
    @TenKH NVARCHAR(50), 
    @DienThoaiKH VARCHAR(15), 
    @EmailKH NVARCHAR(255), 
    @DiaChiKH NVARCHAR(255), 
    @AnhKH NVARCHAR(255), 
    @MaXa SMALLINT,
    @MatKhau VARCHAR(100),
    @NgaySinh DATE,      -- Chú ý: SQL phải là Date
    @GioiTinh BIT,       -- Chú ý: SQL phải là Bit
    @HieuLuc BIT
AS 
BEGIN
    IF @AnhKH IS NULL OR @AnhKH = '' OR @AnhKH = '#'
    BEGIN
        UPDATE KhachHang 
        SET TenKH = @TenKH, 
            DienThoaiKH = @DienThoaiKH, 
            EmailKH = @EmailKH, 
            DiaChiKH = @DiaChiKH, 
            MaXa = @MaXa, 
            MatKhau = @MatKhau,
            NgaySinh = @NgaySinh,
            GioiTinh = @GioiTinh,
            HieuLuc = @HieuLuc
        WHERE MaKH = @MaKH;
    END
    ELSE
    BEGIN
        UPDATE KhachHang 
        SET TenKH = @TenKH, 
            DienThoaiKH = @DienThoaiKH, 
            EmailKH = @EmailKH, 
            DiaChiKH = @DiaChiKH, 
            AnhKH = @AnhKH, 
            MaXa = @MaXa, 
            MatKhau = @MatKhau,
            NgaySinh = @NgaySinh,
            GioiTinh = @GioiTinh,
            HieuLuc = @HieuLuc
        WHERE MaKH = @MaKH;
    END
END
GO
-- Lấy Data cho MenuLoaiVM
IF OBJECT_ID('dbo.LoaiSP_GetMenu') IS NOT NULL DROP PROC dbo.LoaiSP_GetMenu;
GO
CREATE PROC dbo.LoaiSP_GetMenu
AS
BEGIN
    SET NOCOUNT ON;
    SELECT l.MaLoai, l.TenLoai, COUNT(sp.MaSP) AS SoLuong
    FROM LoaiSP l
    LEFT JOIN SanPham sp ON l.MaLoai = sp.MaLoai
    GROUP BY l.MaLoai, l.TenLoai
    ORDER BY l.TenLoai ASC;
END
GO
--Sửa hàm update của Sản phẩm
ALTER PROC dbo.SanPham_Update 
    @MaSP VARCHAR(20), @TenSP NVARCHAR(50), @GiaBan DECIMAL(18,2), 
    @GiamGia INT, @MaTTSP INT, @AnhSP NVARCHAR(255), 
    @MoTaNgan NVARCHAR(500), @MaLoai VARCHAR(10), 
    @MaNCC VARCHAR(20), @MaHSX VARCHAR(10), @MaDVT INT
AS BEGIN
    UPDATE SanPham 
    SET TenSP=@TenSP, GiaBan=@GiaBan, GiamGia=@GiamGia, MaTTSP=@MaTTSP, 
        AnhSP=@AnhSP, MoTaNgan=@MoTaNgan, MaLoai=@MaLoai, 
        MaNCC=@MaNCC, MaHSX=@MaHSX, MaDVT=@MaDVT 
    WHERE MaSP=@MaSP;
END
GO
IF OBJECT_ID('dbo.KhachHang_GetById') IS NOT NULL DROP PROC dbo.KhachHang_GetById;
GO
CREATE PROC KhachHang_GetById
    @MaKH VARCHAR(20)
AS
BEGIN
    SELECT * FROM KhachHang WHERE MaKH = @MaKH;
END
GO
IF OBJECT_ID('dbo.KhachHang_Login') IS NOT NULL DROP PROC dbo.KhachHang_Login;
GO
CREATE PROC dbo.KhachHang_Login
    @TaiKhoan NVARCHAR(50), -- Người dùng nhập Email hoặc SĐT vào đây
    @MatKhau VARCHAR(100)
AS
BEGIN
    -- Tìm khách hàng có (Email = Input HOẶC Điện thoại = Input) VÀ Mật khẩu đúng
    SELECT * FROM KhachHang 
    WHERE (DienThoaiKH = @TaiKhoan OR EmailKH = @TaiKhoan) 
      AND MatKhau = @MatKhau
      AND HieuLuc = 1; -- Chỉ lấy tài khoản đang hoạt động
END
GO


IF OBJECT_ID('dbo.NhanVien_Login') IS NOT NULL DROP PROC dbo.NhanVien_Login;
GO
CREATE PROC dbo.NhanVien_Login
    @Email VARCHAR(100),
    @MatKhau VARCHAR(50)
AS
BEGIN
    -- Trả về thông tin NV nếu đúng Email & Mật khẩu
    SELECT MaNV, TenNV, Quyen, EmailNV 
    FROM NhanVien 
    WHERE EmailNV = @Email AND MatKhau = @MatKhau;
END
GO

ALTER PROC dbo.SanPham_GetDetail
    @MaSP VARCHAR(20)
AS
BEGIN
    SELECT 
        sp.*,
        
        -- Lấy tên hiển thị
        l.TenLoai, 
        ncc.TenNCC, -- <--- Lưu ý chỗ này
        hsx.TenHSX, 
        dvt.TenDVT, 
        tt.TenTTSP
    FROM SanPham sp
    LEFT JOIN LoaiSP l ON sp.MaLoai = l.MaLoai
    
    -- SỬA LỖI Ở DÒNG DƯỚI ĐÂY: Đổi NhaCungCap thành NhaCC
    LEFT JOIN NhaCC ncc ON sp.MaNCC = ncc.MaNCC 
    
    LEFT JOIN HangSX hsx ON sp.MaHSX = hsx.MaHSX
    LEFT JOIN DonViTinh dvt ON sp.MaDVT = dvt.MaDVT
    LEFT JOIN TrangThaiSP tt ON sp.MaTTSP = tt.MaTTSP
    WHERE sp.MaSP = @MaSP;
END
GO
CREATE OR ALTER PROC dbo.NhanVien_Login
    @TaiKhoan VARCHAR(50),
    @MatKhau VARCHAR(50)
AS
BEGIN
    -- Kiểm tra Mã NV, Điện thoại hoặc Email
    SELECT *
    FROM NhanVien
    WHERE (MaNV = @TaiKhoan OR DienThoaiNV = @TaiKhoan OR EmailNV = @TaiKhoan) 
      AND MatKhau = @MatKhau;
END
GO
-- Lấy danh sách Thuộc tính kèm theo các Giá trị của nó
CREATE OR ALTER PROC dbo.ThuocTinh_GetFilterList
AS
BEGIN
    SELECT DISTINCT 
        t.MaTT, 
        t.TenTT, 
        gt.GiaTri -- Lấy trực tiếp giá trị text
    FROM ThuocTinh t
    JOIN GiaTriThuocTinh gt ON t.MaTT = gt.MaTT
    ORDER BY t.TenTT, gt.GiaTri;
END
GO