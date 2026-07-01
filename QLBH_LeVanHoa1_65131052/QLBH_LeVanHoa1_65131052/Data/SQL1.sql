-- ======================================================================================
-- PHẦN 1: KHỞI TẠO & LÀM SẠCH DATABASE
-- ======================================================================================
USE master;
GO

IF DB_ID(N'QLBH_LeVanHoa_65131052') IS NOT NULL
BEGIN
    ALTER DATABASE QLBH_LeVanHoa_65131052 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QLBH_LeVanHoa_65131052;
END
GO

CREATE DATABASE QLBH_LeVanHoa_65131052;
GO

USE QLBH_LeVanHoa_65131052;
GO

PRINT N'=== 1. KHỞI TẠO DATABASE THÀNH CÔNG ===';

-- ======================================================================================
-- PHẦN 2: TẠO CẤU TRÚC BẢNG (23 BẢNG)
-- ======================================================================================

CREATE TABLE Nuoc (
    MaNuoc VARCHAR(10) PRIMARY KEY, 
    TenNuoc NVARCHAR(50) NOT NULL
);
GO

CREATE TABLE Tinh (
    MaTinh SMALLINT IDENTITY(1,1) PRIMARY KEY,
    TenTinh NVARCHAR(50) NOT NULL
);
GO

CREATE TABLE Xa (
    MaXa SMALLINT IDENTITY(1,1) PRIMARY KEY,
    TenXa NVARCHAR(50) NOT NULL,
    MaTinh SMALLINT NOT NULL,
    CONSTRAINT FK_Xa_Tinh FOREIGN KEY (MaTinh) REFERENCES Tinh(MaTinh) ON DELETE CASCADE
);
GO

CREATE TABLE PhongBan(
    MaPB VARCHAR(10) PRIMARY KEY, 
    TenPB NVARCHAR(50) NOT NULL
);
GO

CREATE TABLE TrangThaiMua(
    MaTTMua INT PRIMARY KEY, 
    TenTTMua NVARCHAR(50) NOT NULL
);
GO

CREATE TABLE TrangThaiBan(
    MaTTBan INT PRIMARY KEY, 
    TenTTBan NVARCHAR(50) NOT NULL
);
GO

CREATE TABLE TrangThaiSP(
    MaTTSP INT PRIMARY KEY, 
    TenTTSP NVARCHAR(50) NOT NULL
);
GO

CREATE TABLE PhuongThucTT(
    MaPTTT INT PRIMARY KEY, 
    TenPTTT NVARCHAR(50) NOT NULL
);
GO

CREATE TABLE DonViTinh (
    MaDVT INT IDENTITY(1,1) PRIMARY KEY,
    TenDVT NVARCHAR(50) NOT NULL
);
GO

CREATE TABLE NhomSP (
    MaNSP VARCHAR(10) PRIMARY KEY, 
    TenNSP NVARCHAR(50) NOT NULL
);
GO

CREATE TABLE HangSX (
    MaHSX VARCHAR(10) PRIMARY KEY, 
    TenHSX NVARCHAR(50) NOT NULL,
    MaNuoc VARCHAR(10) NOT NULL,
    CONSTRAINT FK_HangSX_Nuoc FOREIGN KEY (MaNuoc) REFERENCES Nuoc(MaNuoc) ON DELETE CASCADE
);
GO

CREATE TABLE LoaiSP (
    MaLoai VARCHAR(10) PRIMARY KEY, 
    TenLoai NVARCHAR(50) NOT NULL,
    MoTa NVARCHAR(MAX) NULL,
    Hinh NVARCHAR(255) NULL,
    MaNSP VARCHAR(10) NOT NULL,
    CONSTRAINT FK_LoaiSP_NhomSP FOREIGN KEY (MaNSP) REFERENCES NhomSP(MaNSP) ON DELETE CASCADE
);
GO

CREATE TABLE NhanVien (
    MaNV VARCHAR(20) PRIMARY KEY,
    TenNV NVARCHAR(50) NOT NULL,
    MatKhau VARCHAR(50) NOT NULL,
    DienThoaiNV VARCHAR(15) NULL,
    DiaChiNV NVARCHAR(255) NULL,
    EmailNV VARCHAR(100) NULL,
    MaPB VARCHAR(10) NULL,
    MaXa SMALLINT NOT NULL,
    Quyen NVARCHAR(20) DEFAULT 'Admin',
    CONSTRAINT FK_NhanVien_PhongBan FOREIGN KEY (MaPB) REFERENCES PhongBan(MaPB) ON DELETE SET NULL,
    CONSTRAINT FK_NhanVien_Xa FOREIGN KEY (MaXa) REFERENCES Xa(MaXa)
);
GO

CREATE TABLE NhaCC (
    MaNCC VARCHAR(20) PRIMARY KEY,
    TenNCC NVARCHAR(100) NOT NULL,
    DienThoaiNCC VARCHAR(15) NOT NULL,
    EmailNCC VARCHAR(100) NULL,
    DiaChiNCC NVARCHAR(255) NOT NULL,
    MaXa SMALLINT NOT NULL,
    CONSTRAINT FK_NhaCC_Xa FOREIGN KEY (MaXa) REFERENCES Xa(MaXa) ON DELETE CASCADE
);
GO

CREATE TABLE KhachHang (
    MaKH VARCHAR(20) PRIMARY KEY,
    TenKH NVARCHAR(50) NOT NULL,
    DienThoaiKH VARCHAR(15) NOT NULL,
    EmailKH NVARCHAR(255),
    DiaChiKH NVARCHAR(255) NOT NULL,
    AnhKH NVARCHAR(255) NULL,
    MaXa SMALLINT NOT NULL,
    MatKhau VARCHAR(100) NULL,
    NgaySinh DATE NULL,
    GioiTinh BIT DEFAULT 1, 
    HieuLuc BIT DEFAULT 1, 
    RandomKey VARCHAR(50) NULL,
    CONSTRAINT FK_KhachHang_Xa FOREIGN KEY (MaXa) REFERENCES Xa(MaXa) ON DELETE CASCADE
);
GO

CREATE TABLE SanPham (
    MaSP VARCHAR(20) PRIMARY KEY,
    TenSP NVARCHAR(50) NOT NULL,
    GiaBan DECIMAL(18,2) NOT NULL,
    GiamGia INT DEFAULT 0, 
    MaTTSP INT NOT NULL, 
    AnhSP NVARCHAR(255) NULL,
    MoTaNgan NVARCHAR(500) NULL,
    MaLoai VARCHAR(10) NOT NULL,
    MaNCC VARCHAR(20) NOT NULL,
    MaHSX VARCHAR(10) NOT NULL,
    MaDVT INT NOT NULL,
    CONSTRAINT FK_SanPham_LoaiSP FOREIGN KEY (MaLoai) REFERENCES LoaiSP(MaLoai) ON DELETE CASCADE,
    CONSTRAINT FK_SanPham_NhaCC FOREIGN KEY (MaNCC) REFERENCES NhaCC(MaNCC) ON DELETE CASCADE,
    CONSTRAINT FK_SanPham_HangSX FOREIGN KEY (MaHSX) REFERENCES HangSX(MaHSX) ON DELETE CASCADE,
    CONSTRAINT FK_SanPham_TrangThaiSP FOREIGN KEY (MaTTSP) REFERENCES TrangThaiSP(MaTTSP),
    CONSTRAINT FK_SanPham_DonViTinh FOREIGN KEY (MaDVT) REFERENCES DonViTinh(MaDVT)
);
GO

CREATE TABLE ThuocTinh (
    MaTT INT IDENTITY(1,1) PRIMARY KEY,
    TenTT NVARCHAR(50) NOT NULL, 
    LoaiGiaoDien NVARCHAR(20) DEFAULT 'Text'
);
GO

CREATE TABLE GiaTriThuocTinh (
    MaSP VARCHAR(20) NOT NULL,
    MaTT INT NOT NULL,
    GiaTri NVARCHAR(255) NOT NULL,
    CONSTRAINT PK_GiaTriThuocTinh PRIMARY KEY (MaSP, MaTT),
    CONSTRAINT FK_GTTT_SanPham FOREIGN KEY (MaSP) REFERENCES SanPham(MaSP) ON DELETE CASCADE,
    CONSTRAINT FK_GTTT_ThuocTinh FOREIGN KEY (MaTT) REFERENCES ThuocTinh(MaTT) ON DELETE CASCADE
);
GO

CREATE TABLE DonMuaHang (
    MaDMH VARCHAR(20) PRIMARY KEY,
    NgayMH DATE NOT NULL,
    MaNCC VARCHAR(20) NOT NULL,
    MaNV VARCHAR(20) NOT NULL,
    MaTTMua INT NOT NULL DEFAULT 0,
    CONSTRAINT FK_DonMuaHang_NhaCC FOREIGN KEY (MaNCC) REFERENCES NhaCC(MaNCC) ON DELETE CASCADE,
    CONSTRAINT FK_DonMuaHang_NhanVien FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV) ON DELETE NO ACTION,
    CONSTRAINT FK_DonMuaHang_TrangThai FOREIGN KEY (MaTTMua) REFERENCES TrangThaiMua(MaTTMua)
);
GO

CREATE TABLE DonBanHang (
    MaDBH VARCHAR(20) PRIMARY KEY,
    NgayBH DATE NOT NULL,
    MaKH VARCHAR(20) NOT NULL,
    TenNguoiNhan NVARCHAR(50) NULL,
    DiaChiGiao NVARCHAR(255) NULL,
    SoDienThoaiNhan VARCHAR(20) NULL,
    MaPTTT INT NOT NULL, 
    PhiVanChuyen DECIMAL(18,2) DEFAULT 0,
    GhiChu NVARCHAR(MAX) NULL,
    MaTTBan INT NOT NULL DEFAULT 0,
    CONSTRAINT FK_DonBanHang_KhachHang FOREIGN KEY (MaKH) REFERENCES KhachHang(MaKH) ON DELETE CASCADE,
    CONSTRAINT FK_DonBanHang_TrangThai FOREIGN KEY (MaTTBan) REFERENCES TrangThaiBan(MaTTBan),
    CONSTRAINT FK_DonBanHang_PTTT FOREIGN KEY (MaPTTT) REFERENCES PhuongThucTT(MaPTTT)
);
GO

CREATE TABLE CTMH (
    MaDMH VARCHAR(20) NOT NULL,
    MaSP VARCHAR(20) NOT NULL,
    SLM INT NOT NULL CHECK(SLM > 0),
    DGM DECIMAL(18,2) NOT NULL CHECK(DGM >= 0),
    CONSTRAINT PK_CTMH PRIMARY KEY(MaDMH, MaSP),
    CONSTRAINT FK_CTMH_DonMuaHang FOREIGN KEY (MaDMH) REFERENCES DonMuaHang(MaDMH) ON DELETE CASCADE,
    CONSTRAINT FK_CTMH_SanPham FOREIGN KEY (MaSP) REFERENCES SanPham(MaSP) 
);
GO

CREATE TABLE CTBH (
    MaDBH VARCHAR(20) NOT NULL,
    MaSP VARCHAR(20) NOT NULL,
    SLB INT NOT NULL CHECK(SLB > 0),
    DGB DECIMAL(18,2) NOT NULL CHECK(DGB >= 0),
    CONSTRAINT PK_CTBH PRIMARY KEY(MaDBH, MaSP),
    CONSTRAINT FK_CTBH_DonBanHang FOREIGN KEY (MaDBH) REFERENCES DonBanHang(MaDBH) ON DELETE CASCADE,
    CONSTRAINT FK_CTBH_SanPham FOREIGN KEY (MaSP) REFERENCES SanPham(MaSP)
);
GO

CREATE TABLE DanhGia(
    MaKH VARCHAR(20) NOT NULL,
    MaSP VARCHAR(20) NOT NULL,
    SoSao TINYINT NOT NULL CHECK (SoSao BETWEEN 1 AND 5),
    NoiDung NVARCHAR(500) NULL,
    NgayDG DATETIME DEFAULT GETDATE(),
    CONSTRAINT PK_DanhGia PRIMARY KEY (MaKH, MaSP),
    CONSTRAINT FK_DanhGia_KhachHang FOREIGN KEY (MaKH) REFERENCES KhachHang(MaKH) ON DELETE NO ACTION,
    CONSTRAINT FK_DanhGia_SanPham FOREIGN KEY (MaSP) REFERENCES SanPham(MaSP) ON DELETE CASCADE
);
GO

PRINT N'=== 2. TẠO BẢNG THÀNH CÔNG ===';

-- ======================================================================================
-- PHẦN 3: STORED PROCEDURES (FULL 100% - ĐÃ FORMAT KỸ LƯỠNG)
-- ======================================================================================

-- [NUOC]
IF OBJECT_ID('dbo.Nuoc_GetAll') IS NOT NULL DROP PROC dbo.Nuoc_GetAll;
GO
CREATE PROC dbo.Nuoc_GetAll AS SELECT * FROM Nuoc;
GO
IF OBJECT_ID('dbo.Nuoc_GetById') IS NOT NULL DROP PROC dbo.Nuoc_GetById;
GO
CREATE PROC dbo.Nuoc_GetById @MaNuoc VARCHAR(10) AS SELECT * FROM Nuoc WHERE MaNuoc=@MaNuoc;
GO
IF OBJECT_ID('dbo.Nuoc_Insert') IS NOT NULL DROP PROC dbo.Nuoc_Insert;
GO
CREATE PROC dbo.Nuoc_Insert @MaNuoc VARCHAR(10), @TenNuoc NVARCHAR(50) AS INSERT INTO Nuoc VALUES(@MaNuoc, @TenNuoc);
GO
IF OBJECT_ID('dbo.Nuoc_Update') IS NOT NULL DROP PROC dbo.Nuoc_Update;
GO
CREATE PROC dbo.Nuoc_Update @MaNuoc VARCHAR(10), @TenNuoc NVARCHAR(50) AS UPDATE Nuoc SET TenNuoc=@TenNuoc WHERE MaNuoc=@MaNuoc;
GO
IF OBJECT_ID('dbo.Nuoc_Delete') IS NOT NULL DROP PROC dbo.Nuoc_Delete;
GO
CREATE PROC dbo.Nuoc_Delete @MaNuoc VARCHAR(10) AS DELETE FROM Nuoc WHERE MaNuoc=@MaNuoc;
GO

-- [TINH]
IF OBJECT_ID('dbo.Tinh_GetAll') IS NOT NULL DROP PROC dbo.Tinh_GetAll;
GO
CREATE PROC dbo.Tinh_GetAll AS SELECT * FROM Tinh;
GO
IF OBJECT_ID('dbo.Tinh_Insert') IS NOT NULL DROP PROC dbo.Tinh_Insert;
GO
CREATE PROC dbo.Tinh_Insert @TenTinh NVARCHAR(50) AS INSERT INTO Tinh(TenTinh) VALUES (@TenTinh);
GO
IF OBJECT_ID('dbo.Tinh_Update') IS NOT NULL DROP PROC dbo.Tinh_Update;
GO
CREATE PROC dbo.Tinh_Update @MaTinh SMALLINT, @TenTinh NVARCHAR(50) AS UPDATE Tinh SET TenTinh = @TenTinh WHERE MaTinh = @MaTinh;
GO
IF OBJECT_ID('dbo.Tinh_Delete') IS NOT NULL DROP PROC dbo.Tinh_Delete;
GO
CREATE PROC dbo.Tinh_Delete @MaTinh SMALLINT AS DELETE FROM Tinh WHERE MaTinh = @MaTinh;
GO

-- [XA]
IF OBJECT_ID('dbo.Xa_GetAll') IS NOT NULL DROP PROC dbo.Xa_GetAll;
GO
CREATE PROC dbo.Xa_GetAll AS SELECT x.*, t.TenTinh FROM Xa x JOIN Tinh t ON x.MaTinh = t.MaTinh;
GO
IF OBJECT_ID('dbo.Xa_GetById') IS NOT NULL DROP PROC dbo.Xa_GetById;
GO
CREATE PROC dbo.Xa_GetById @MaXa SMALLINT AS SELECT x.*, t.TenTinh FROM Xa x JOIN Tinh t ON x.MaTinh = t.MaTinh WHERE x.MaXa = @MaXa;
GO
IF OBJECT_ID('dbo.Xa_Insert') IS NOT NULL DROP PROC dbo.Xa_Insert;
GO
CREATE PROC dbo.Xa_Insert @TenXa NVARCHAR(50), @MaTinh SMALLINT AS INSERT INTO Xa(TenXa, MaTinh) VALUES (@TenXa, @MaTinh);
GO
IF OBJECT_ID('dbo.Xa_Update') IS NOT NULL DROP PROC dbo.Xa_Update;
GO
CREATE PROC dbo.Xa_Update @MaXa SMALLINT, @TenXa NVARCHAR(50), @MaTinh SMALLINT AS UPDATE Xa SET TenXa = @TenXa, MaTinh = @MaTinh WHERE MaXa = @MaXa;
GO
IF OBJECT_ID('dbo.Xa_Delete') IS NOT NULL DROP PROC dbo.Xa_Delete;
GO
CREATE PROC dbo.Xa_Delete @MaXa SMALLINT AS DELETE FROM Xa WHERE MaXa = @MaXa;
GO

-- [PHONGBAN]
IF OBJECT_ID('dbo.PhongBan_GetAll') IS NOT NULL DROP PROC dbo.PhongBan_GetAll;
GO
CREATE PROC dbo.PhongBan_GetAll AS SELECT * FROM PhongBan;
GO
IF OBJECT_ID('dbo.PhongBan_Insert') IS NOT NULL DROP PROC dbo.PhongBan_Insert;
GO
CREATE PROC dbo.PhongBan_Insert @MaPB VARCHAR(10), @TenPB NVARCHAR(50) AS INSERT INTO PhongBan VALUES(@MaPB, @TenPB);
GO
IF OBJECT_ID('dbo.PhongBan_Update') IS NOT NULL DROP PROC dbo.PhongBan_Update;
GO
CREATE PROC dbo.PhongBan_Update @MaPB VARCHAR(10), @TenPB NVARCHAR(50) AS UPDATE PhongBan SET TenPB=@TenPB WHERE MaPB=@MaPB;
GO
IF OBJECT_ID('dbo.PhongBan_Delete') IS NOT NULL DROP PROC dbo.PhongBan_Delete;
GO
CREATE PROC dbo.PhongBan_Delete @MaPB VARCHAR(10) AS DELETE FROM PhongBan WHERE MaPB=@MaPB;
GO

-- [TRANGTHAI & PTTT]
IF OBJECT_ID('dbo.TrangThaiMua_GetAll') IS NOT NULL DROP PROC dbo.TrangThaiMua_GetAll;
GO
CREATE PROC dbo.TrangThaiMua_GetAll AS SELECT * FROM TrangThaiMua;
GO
IF OBJECT_ID('dbo.TrangThaiBan_GetAll') IS NOT NULL DROP PROC dbo.TrangThaiBan_GetAll;
GO
CREATE PROC dbo.TrangThaiBan_GetAll AS SELECT * FROM TrangThaiBan;
GO
IF OBJECT_ID('dbo.TrangThaiSP_GetAll') IS NOT NULL DROP PROC dbo.TrangThaiSP_GetAll;
GO
CREATE PROC dbo.TrangThaiSP_GetAll AS SELECT * FROM TrangThaiSP;
GO
IF OBJECT_ID('dbo.PhuongThucTT_GetAll') IS NOT NULL DROP PROC dbo.PhuongThucTT_GetAll;
GO
CREATE PROC dbo.PhuongThucTT_GetAll AS SELECT * FROM PhuongThucTT;
GO

-- [DONVITINH]
IF OBJECT_ID('dbo.DonViTinh_GetAll') IS NOT NULL DROP PROC dbo.DonViTinh_GetAll;
GO
CREATE PROC dbo.DonViTinh_GetAll AS SELECT * FROM DonViTinh;
GO
IF OBJECT_ID('dbo.DonViTinh_Insert') IS NOT NULL DROP PROC dbo.DonViTinh_Insert;
GO
CREATE PROC dbo.DonViTinh_Insert @TenDVT NVARCHAR(50) AS INSERT INTO DonViTinh VALUES(@TenDVT);
GO
IF OBJECT_ID('dbo.DonViTinh_Update') IS NOT NULL DROP PROC dbo.DonViTinh_Update;
GO
CREATE PROC dbo.DonViTinh_Update @MaDVT INT, @TenDVT NVARCHAR(50) AS UPDATE DonViTinh SET TenDVT=@TenDVT WHERE MaDVT=@MaDVT;
GO
IF OBJECT_ID('dbo.DonViTinh_Delete') IS NOT NULL DROP PROC dbo.DonViTinh_Delete;
GO
CREATE PROC dbo.DonViTinh_Delete @MaDVT INT AS DELETE FROM DonViTinh WHERE MaDVT=@MaDVT;
GO

-- [NHOMSP]
IF OBJECT_ID('dbo.NhomSP_GetAll') IS NOT NULL DROP PROC dbo.NhomSP_GetAll;
GO
CREATE PROC dbo.NhomSP_GetAll AS SELECT * FROM NhomSP;
GO
IF OBJECT_ID('dbo.NhomSP_Insert') IS NOT NULL DROP PROC dbo.NhomSP_Insert;
GO
CREATE PROC dbo.NhomSP_Insert @MaNSP VARCHAR(10), @TenNSP NVARCHAR(50) AS INSERT INTO NhomSP VALUES(@MaNSP, @TenNSP);
GO
IF OBJECT_ID('dbo.NhomSP_Update') IS NOT NULL DROP PROC dbo.NhomSP_Update;
GO
CREATE PROC dbo.NhomSP_Update @MaNSP VARCHAR(10), @TenNSP NVARCHAR(50) AS UPDATE NhomSP SET TenNSP=@TenNSP WHERE MaNSP=@MaNSP;
GO
IF OBJECT_ID('dbo.NhomSP_Delete') IS NOT NULL DROP PROC dbo.NhomSP_Delete;
GO
CREATE PROC dbo.NhomSP_Delete @MaNSP VARCHAR(10) AS DELETE FROM NhomSP WHERE MaNSP=@MaNSP;
GO

-- [HANGSX]
IF OBJECT_ID('dbo.HangSX_GetAll') IS NOT NULL DROP PROC dbo.HangSX_GetAll;
GO
CREATE PROC dbo.HangSX_GetAll AS SELECT h.*, n.TenNuoc FROM HangSX h JOIN Nuoc n ON h.MaNuoc = n.MaNuoc;
GO
IF OBJECT_ID('dbo.HangSX_Insert') IS NOT NULL DROP PROC dbo.HangSX_Insert;
GO
CREATE PROC dbo.HangSX_Insert @MaHSX VARCHAR(10), @TenHSX NVARCHAR(50), @MaNuoc VARCHAR(10) AS INSERT INTO HangSX VALUES(@MaHSX, @TenHSX, @MaNuoc);
GO
IF OBJECT_ID('dbo.HangSX_Update') IS NOT NULL DROP PROC dbo.HangSX_Update;
GO
CREATE PROC dbo.HangSX_Update @MaHSX VARCHAR(10), @TenHSX NVARCHAR(50), @MaNuoc VARCHAR(10) AS UPDATE HangSX SET TenHSX=@TenHSX, MaNuoc=@MaNuoc WHERE MaHSX=@MaHSX;
GO
IF OBJECT_ID('dbo.HangSX_Delete') IS NOT NULL DROP PROC dbo.HangSX_Delete;
GO
CREATE PROC dbo.HangSX_Delete @MaHSX VARCHAR(10) AS DELETE FROM HangSX WHERE MaHSX=@MaHSX;
GO

-- [LOAISP]
IF OBJECT_ID('dbo.LoaiSP_GetAll') IS NOT NULL DROP PROC dbo.LoaiSP_GetAll;
GO
CREATE PROC dbo.LoaiSP_GetAll AS SELECT l.*, n.TenNSP FROM LoaiSP l JOIN NhomSP n ON l.MaNSP = n.MaNSP;
GO
IF OBJECT_ID('dbo.LoaiSP_Insert') IS NOT NULL DROP PROC dbo.LoaiSP_Insert;
GO
CREATE PROC dbo.LoaiSP_Insert @MaLoai VARCHAR(10), @TenLoai NVARCHAR(50), @MoTa NVARCHAR(MAX), @Hinh NVARCHAR(255), @MaNSP VARCHAR(10) AS INSERT INTO LoaiSP VALUES (@MaLoai, @TenLoai, @MoTa, @Hinh, @MaNSP);
GO
IF OBJECT_ID('dbo.LoaiSP_Update') IS NOT NULL DROP PROC dbo.LoaiSP_Update;
GO
CREATE PROC dbo.LoaiSP_Update @MaLoai VARCHAR(10), @TenLoai NVARCHAR(50), @MoTa NVARCHAR(MAX), @Hinh NVARCHAR(255), @MaNSP VARCHAR(10) AS BEGIN IF @Hinh IS NULL OR @Hinh = '' UPDATE LoaiSP SET TenLoai=@TenLoai, MoTa=@MoTa, MaNSP=@MaNSP WHERE MaLoai=@MaLoai; ELSE UPDATE LoaiSP SET TenLoai=@TenLoai, MoTa=@MoTa, Hinh=@Hinh, MaNSP=@MaNSP WHERE MaLoai=@MaLoai; END;
GO
IF OBJECT_ID('dbo.LoaiSP_Delete') IS NOT NULL DROP PROC dbo.LoaiSP_Delete;
GO
CREATE PROC dbo.LoaiSP_Delete @MaLoai VARCHAR(10) AS DELETE FROM LoaiSP WHERE MaLoai=@MaLoai;
GO

-- [THUOCTINH]
IF OBJECT_ID('dbo.ThuocTinh_GetAll') IS NOT NULL DROP PROC dbo.ThuocTinh_GetAll;
GO
CREATE PROC dbo.ThuocTinh_GetAll AS SELECT * FROM ThuocTinh;
GO
IF OBJECT_ID('dbo.ThuocTinh_Insert') IS NOT NULL DROP PROC dbo.ThuocTinh_Insert;
GO
CREATE PROC dbo.ThuocTinh_Insert @TenTT NVARCHAR(50), @LoaiGiaoDien NVARCHAR(20) AS INSERT INTO ThuocTinh VALUES(@TenTT, @LoaiGiaoDien);
GO
IF OBJECT_ID('dbo.ThuocTinh_Update') IS NOT NULL DROP PROC dbo.ThuocTinh_Update;
GO
CREATE PROC dbo.ThuocTinh_Update @MaTT INT, @TenTT NVARCHAR(50), @LoaiGiaoDien NVARCHAR(20) AS UPDATE ThuocTinh SET TenTT=@TenTT, LoaiGiaoDien=@LoaiGiaoDien WHERE MaTT=@MaTT;
GO
IF OBJECT_ID('dbo.ThuocTinh_Delete') IS NOT NULL DROP PROC dbo.ThuocTinh_Delete;
GO
CREATE PROC dbo.ThuocTinh_Delete @MaTT INT AS DELETE FROM ThuocTinh WHERE MaTT=@MaTT;
GO

-- [NHANVIEN]
IF OBJECT_ID('dbo.NhanVien_GetAll') IS NOT NULL DROP PROC dbo.NhanVien_GetAll;
GO
CREATE PROC dbo.NhanVien_GetAll @Search NVARCHAR(50) = NULL 
AS SELECT nv.*, pb.TenPB, x.TenXa, t.TenTinh 
FROM NhanVien nv LEFT JOIN PhongBan pb ON nv.MaPB = pb.MaPB 
JOIN Xa x ON nv.MaXa = x.MaXa JOIN Tinh t ON x.MaTinh = t.MaTinh
WHERE (@Search IS NULL OR TenNV LIKE '%' + @Search + '%');
GO
IF OBJECT_ID('dbo.NhanVien_GetById') IS NOT NULL DROP PROC dbo.NhanVien_GetById;
GO
CREATE PROC dbo.NhanVien_GetById @MaNV VARCHAR(20) AS SELECT * FROM NhanVien WHERE MaNV=@MaNV;
GO
IF OBJECT_ID('dbo.NhanVien_Insert') IS NOT NULL DROP PROC dbo.NhanVien_Insert;
GO
CREATE PROC dbo.NhanVien_Insert 
    @TenNV NVARCHAR(50), @MatKhau VARCHAR(50), @DienThoaiNV VARCHAR(15), 
    @DiaChiNV NVARCHAR(255), @EmailNV VARCHAR(100), @MaPB VARCHAR(10), @MaXa SMALLINT, @Quyen NVARCHAR(20)
AS BEGIN
    DECLARE @prefix VARCHAR(8) = 'NV' + FORMAT(GETDATE(), 'yyMMdd');
    DECLARE @id INT;
    SELECT @id = ISNULL(MAX(CAST(RIGHT(MaNV, 4) AS INT)), 0) + 1 FROM NhanVien WHERE LEFT(MaNV, 8) = @prefix;
    DECLARE @MaNV VARCHAR(20) = @prefix + RIGHT('0000' + CAST(@id AS VARCHAR(4)), 4);
    INSERT INTO NhanVien VALUES(@MaNV, @TenNV, @MatKhau, @DienThoaiNV, @DiaChiNV, @EmailNV, @MaPB, @MaXa, @Quyen);
    SELECT @MaNV;
END
GO
IF OBJECT_ID('dbo.NhanVien_Update') IS NOT NULL DROP PROC dbo.NhanVien_Update;
GO
CREATE PROC dbo.NhanVien_Update 
    @MaNV VARCHAR(20), @TenNV NVARCHAR(50), @DienThoaiNV VARCHAR(15), 
    @DiaChiNV NVARCHAR(255), @EmailNV VARCHAR(100), @MaPB VARCHAR(10), 
    @MaXa SMALLINT, @Quyen NVARCHAR(20)
AS UPDATE NhanVien SET TenNV=@TenNV, DienThoaiNV=@DienThoaiNV, DiaChiNV=@DiaChiNV, EmailNV=@EmailNV, MaPB=@MaPB, MaXa=@MaXa, Quyen=@Quyen WHERE MaNV=@MaNV;
GO
IF OBJECT_ID('dbo.NhanVien_Delete') IS NOT NULL DROP PROC dbo.NhanVien_Delete;
GO
CREATE PROC dbo.NhanVien_Delete @MaNV VARCHAR(20) AS DELETE FROM NhanVien WHERE MaNV=@MaNV;
GO

-- [NHACC]
IF OBJECT_ID('dbo.NhaCC_GetAll') IS NOT NULL DROP PROC dbo.NhaCC_GetAll;
GO
CREATE PROC dbo.NhaCC_GetAll AS SELECT n.*, x.TenXa, t.TenTinh FROM NhaCC n JOIN Xa x ON n.MaXa = x.MaXa JOIN Tinh t ON x.MaTinh = t.MaTinh;
GO
IF OBJECT_ID('dbo.NhaCC_Insert') IS NOT NULL DROP PROC dbo.NhaCC_Insert;
GO
CREATE PROC dbo.NhaCC_Insert @TenNCC NVARCHAR(100), @DienThoaiNCC VARCHAR(15), @EmailNCC VARCHAR(100), @DiaChiNCC NVARCHAR(255), @MaXa SMALLINT
AS BEGIN
    DECLARE @prefix VARCHAR(8) = 'NC' + FORMAT(GETDATE(), 'yyMMdd');
    DECLARE @id INT;
    SELECT @id = ISNULL(MAX(CAST(RIGHT(MaNCC, 4) AS INT)), 0) + 1 FROM NhaCC WHERE LEFT(MaNCC, 8) = @prefix;
    DECLARE @MaNCC VARCHAR(20) = @prefix + RIGHT('0000' + CAST(@id AS VARCHAR(4)), 4);
    INSERT INTO NhaCC VALUES (@MaNCC, @TenNCC, @DienThoaiNCC, @EmailNCC, @DiaChiNCC, @MaXa);
    SELECT @MaNCC;
END
GO
IF OBJECT_ID('dbo.NhaCC_Delete') IS NOT NULL DROP PROC dbo.NhaCC_Delete;
GO
CREATE PROC dbo.NhaCC_Delete @MaNCC VARCHAR(20) AS DELETE FROM NhaCC WHERE MaNCC = @MaNCC;
GO

-- [KHACHHANG]
IF OBJECT_ID('dbo.KhachHang_GetAll') IS NOT NULL DROP PROC dbo.KhachHang_GetAll;
GO
CREATE PROC dbo.KhachHang_GetAll @Search NVARCHAR(200) = NULL
AS SELECT k.*, x.TenXa, t.TenTinh FROM KhachHang k JOIN Xa x ON k.MaXa = x.MaXa JOIN Tinh t ON x.MaTinh = t.MaTinh WHERE (@Search IS NULL OR k.TenKH LIKE '%' + @Search + '%');
GO
IF OBJECT_ID('dbo.KhachHang_Insert') IS NOT NULL DROP PROC dbo.KhachHang_Insert;
GO
CREATE PROC dbo.KhachHang_Insert 
    @TenKH NVARCHAR(50), @DienThoaiKH VARCHAR(15), @EmailKH NVARCHAR(255), 
    @DiaChiKH NVARCHAR(255), @AnhKH NVARCHAR(255), @MaXa SMALLINT,
    @MatKhau VARCHAR(100), @NgaySinh DATE, @GioiTinh BIT
AS BEGIN
    IF @MaXa IS NULL
    BEGIN
        -- Cách 1: Lấy mã xã đầu tiên tìm thấy trong bảng Xa
        SELECT TOP 1 @MaXa = MaXa FROM Xa; 
        
        -- Cách 2: Hoặc gán cứng số 1 (nếu bạn chắc chắn có MaXa = 1)
        -- SET @MaXa = 1;
    END
    -- ---------------------------------

    DECLARE @prefix VARCHAR(8) = 'KH' + FORMAT(GETDATE(), 'yyMMdd');
    DECLARE @id INT;
    SELECT @id = ISNULL(MAX(CAST(RIGHT(MaKH, 4) AS INT)), 0) + 1 FROM KhachHang WHERE LEFT(MaKH, 8) = @prefix;
    DECLARE @MaKH VARCHAR(20) = @prefix + RIGHT('0000' + CAST(@id AS VARCHAR(4)), 4);
    
    INSERT INTO KhachHang(MaKH, TenKH, DienThoaiKH, EmailKH, DiaChiKH, AnhKH, MaXa, MatKhau, NgaySinh, GioiTinh, HieuLuc) 
    VALUES (@MaKH, @TenKH, @DienThoaiKH, @EmailKH, @DiaChiKH, @AnhKH, @MaXa, @MatKhau, @NgaySinh, @GioiTinh, 1);
    
    SELECT @MaKH;
END
GO
IF OBJECT_ID('dbo.KhachHang_Delete') IS NOT NULL DROP PROC dbo.KhachHang_Delete;
GO
CREATE PROC dbo.KhachHang_Delete @MaKH VARCHAR(20) AS DELETE FROM KhachHang WHERE MaKH = @MaKH;
GO

-- [SANPHAM]
IF OBJECT_ID('dbo.SanPham_GetAll') IS NOT NULL DROP PROC dbo.SanPham_GetAll;
GO
CREATE PROC dbo.SanPham_GetAll @Search NVARCHAR(50) = NULL
AS 
SELECT 
    s.MaSP, s.TenSP, s.GiaBan, s.GiamGia, 
    tt.TenTTSP AS TrangThai,
    dvt.TenDVT,
    (ISNULL((SELECT SUM(SLM) FROM CTMH c JOIN DonMuaHang d ON c.MaDMH = d.MaDMH WHERE c.MaSP = s.MaSP AND d.MaTTMua = 3), 0) 
     - 
     ISNULL((SELECT SUM(SLB) FROM CTBH c JOIN DonBanHang d ON c.MaDBH = d.MaDBH WHERE c.MaSP = s.MaSP AND d.MaTTBan <> -1), 0)) 
    AS SoLuongTon, 
    s.AnhSP, s.MoTaNgan,
    l.TenLoai, n.TenNCC, h.TenHSX 
FROM SanPham s 
JOIN TrangThaiSP tt ON s.MaTTSP = tt.MaTTSP
JOIN DonViTinh dvt ON s.MaDVT = dvt.MaDVT
JOIN LoaiSP l ON s.MaLoai = l.MaLoai 
JOIN NhaCC n ON s.MaNCC = n.MaNCC 
JOIN HangSX h ON s.MaHSX = h.MaHSX
WHERE (@Search IS NULL OR s.TenSP LIKE '%' + @Search + '%');
GO

IF OBJECT_ID('dbo.SanPham_GetDetail') IS NOT NULL DROP PROC dbo.SanPham_GetDetail;
GO
CREATE PROC dbo.SanPham_GetDetail @MaSP VARCHAR(20)
AS
BEGIN
    SELECT * FROM SanPham WHERE MaSP = @MaSP;
    SELECT t.TenTT, g.GiaTri FROM GiaTriThuocTinh g JOIN ThuocTinh t ON g.MaTT = t.MaTT WHERE g.MaSP = @MaSP;
END
GO

IF OBJECT_ID('dbo.SanPham_Insert') IS NOT NULL DROP PROC dbo.SanPham_Insert;
GO
CREATE PROC dbo.SanPham_Insert 
    @TenSP NVARCHAR(50), @GiaBan DECIMAL(18,2), @GiamGia INT,
    @MaTTSP INT, @AnhSP NVARCHAR(255), @MoTaNgan NVARCHAR(500),
    @MaLoai VARCHAR(10), @MaNCC VARCHAR(20), @MaHSX VARCHAR(10), @MaDVT INT
AS BEGIN
    DECLARE @prefix VARCHAR(8) = 'SP' + FORMAT(GETDATE(), 'yyMMdd');
    DECLARE @id INT;
    SELECT @id = ISNULL(MAX(CAST(RIGHT(MaSP, 4) AS INT)), 0) + 1 FROM SanPham WHERE LEFT(MaSP, 8) = @prefix;
    DECLARE @MaSP VARCHAR(20) = @prefix + RIGHT('0000' + CAST(@id AS VARCHAR(4)), 4);
    
    INSERT INTO SanPham(MaSP, TenSP, GiaBan, GiamGia, MaTTSP, AnhSP, MoTaNgan, MaLoai, MaNCC, MaHSX, MaDVT)
    VALUES (@MaSP, @TenSP, @GiaBan, @GiamGia, @MaTTSP, @AnhSP, @MoTaNgan, @MaLoai, @MaNCC, @MaHSX, @MaDVT);
    SELECT @MaSP; 
END
GO

IF OBJECT_ID('dbo.SanPham_Update') IS NOT NULL DROP PROC dbo.SanPham_Update;
GO
CREATE PROC dbo.SanPham_Update 
    @MaSP VARCHAR(20), @TenSP NVARCHAR(50), @GiaBan DECIMAL(18,2), @GiamGia INT,
    @MaTTSP INT, @AnhSP NVARCHAR(255), @MoTaNgan NVARCHAR(500),
    @MaLoai VARCHAR(10), @MaNCC VARCHAR(20), @MaHSX VARCHAR(10), @MaDVT INT
AS BEGIN
    IF @AnhSP IS NULL OR @AnhSP = ''
        UPDATE SanPham SET TenSP=@TenSP, GiaBan=@GiaBan, GiamGia=@GiamGia, MaTTSP=@MaTTSP, MoTaNgan=@MoTaNgan, MaLoai=@MaLoai, MaNCC=@MaNCC, MaHSX=@MaHSX, MaDVT=@MaDVT WHERE MaSP=@MaSP;
    ELSE
        UPDATE SanPham SET TenSP=@TenSP, GiaBan=@GiaBan, GiamGia=@GiamGia, MaTTSP=@MaTTSP, AnhSP=@AnhSP, MoTaNgan=@MoTaNgan, MaLoai=@MaLoai, MaNCC=@MaNCC, MaHSX=@MaHSX, MaDVT=@MaDVT WHERE MaSP=@MaSP;
END
GO

IF OBJECT_ID('dbo.SanPham_Delete') IS NOT NULL DROP PROC dbo.SanPham_Delete;
GO
CREATE PROC dbo.SanPham_Delete @MaSP VARCHAR(20) AS DELETE FROM SanPham WHERE MaSP = @MaSP;
GO

IF OBJECT_ID('dbo.SanPham_Filter') IS NOT NULL DROP PROC dbo.SanPham_Filter;
GO
CREATE PROCEDURE dbo.SanPham_Filter
    @MaLoai VARCHAR(10) = NULL, @TuKhoa NVARCHAR(50) = NULL, @ChuoiLoc NVARCHAR(MAX) = NULL 
AS BEGIN
    SET NOCOUNT ON;
    DECLARE @BangGiaTriLoc TABLE (GiaTri NVARCHAR(255));
    IF @ChuoiLoc IS NOT NULL AND LEN(@ChuoiLoc) > 0 BEGIN
        DECLARE @Xml XML = CAST('<r>'+ REPLACE(@ChuoiLoc, ',', '</r><r>') + '</r>' AS XML);
        INSERT INTO @BangGiaTriLoc SELECT r.value('.', 'NVARCHAR(255)') FROM @Xml.nodes('//r') as records(r);
    END
    DECLARE @SoLuongTieuChi INT = (SELECT COUNT(*) FROM @BangGiaTriLoc);

    SELECT s.MaSP, s.TenSP, s.GiaBan, s.AnhSP, tt.TenTTSP, dvt.TenDVT, l.TenLoai, h.TenHSX
    FROM SanPham s JOIN LoaiSP l ON s.MaLoai = l.MaLoai JOIN HangSX h ON s.MaHSX = h.MaHSX 
    JOIN TrangThaiSP tt ON s.MaTTSP = tt.MaTTSP JOIN DonViTinh dvt ON s.MaDVT = dvt.MaDVT
    WHERE (@MaLoai IS NULL OR s.MaLoai = @MaLoai) AND (@TuKhoa IS NULL OR s.TenSP LIKE '%' + @TuKhoa + '%')
    AND (@SoLuongTieuChi = 0 OR s.MaSP IN (
        SELECT GT.MaSP FROM GiaTriThuocTinh GT JOIN @BangGiaTriLoc L ON GT.GiaTri = L.GiaTri
        WHERE GT.MaSP = s.MaSP GROUP BY GT.MaSP HAVING COUNT(DISTINCT GT.GiaTri) = @SoLuongTieuChi));
END
GO

-- [GIATRITHUOCTINH]
IF OBJECT_ID('dbo.GiaTriThuocTinh_Insert') IS NOT NULL DROP PROC dbo.GiaTriThuocTinh_Insert;
GO
CREATE PROC dbo.GiaTriThuocTinh_Insert @MaSP VARCHAR(20), @MaTT INT, @GiaTri NVARCHAR(255)
AS INSERT INTO GiaTriThuocTinh(MaSP, MaTT, GiaTri) VALUES(@MaSP, @MaTT, @GiaTri);
GO
IF OBJECT_ID('dbo.GiaTriThuocTinh_Clear') IS NOT NULL DROP PROC dbo.GiaTriThuocTinh_Clear;
GO
CREATE PROC dbo.GiaTriThuocTinh_Clear @MaSP VARCHAR(20) AS DELETE FROM GiaTriThuocTinh WHERE MaSP = @MaSP;
GO

-- [DONMUAHANG]
IF OBJECT_ID('dbo.DonMuaHang_GetAll') IS NOT NULL DROP PROC dbo.DonMuaHang_GetAll;
GO
CREATE PROC dbo.DonMuaHang_GetAll AS SELECT d.*, n.TenNCC, nv.TenNV, tt.TenTTMua FROM DonMuaHang d JOIN NhaCC n ON d.MaNCC = n.MaNCC JOIN NhanVien nv ON d.MaNV = nv.MaNV JOIN TrangThaiMua tt ON d.MaTTMua = tt.MaTTMua;
GO
IF OBJECT_ID('dbo.DonMuaHang_GetById') IS NOT NULL DROP PROC dbo.DonMuaHang_GetById;
GO
CREATE PROC dbo.DonMuaHang_GetById @MaDMH VARCHAR(20) AS SELECT d.*, n.TenNCC, nv.TenNV, tt.TenTTMua FROM DonMuaHang d JOIN NhaCC n ON d.MaNCC = n.MaNCC JOIN NhanVien nv ON d.MaNV = nv.MaNV JOIN TrangThaiMua tt ON d.MaTTMua = tt.MaTTMua WHERE MaDMH = @MaDMH;
GO
IF OBJECT_ID('dbo.DonMuaHang_Insert') IS NOT NULL DROP PROC dbo.DonMuaHang_Insert;
GO
CREATE PROC dbo.DonMuaHang_Insert @MaNCC VARCHAR(20), @MaNV VARCHAR(20)
AS BEGIN
    DECLARE @prefix VARCHAR(8) = 'MH' + FORMAT(GETDATE(), 'yyMMdd');
    DECLARE @id INT;
    SELECT @id = ISNULL(MAX(CAST(RIGHT(MaDMH, 4) AS INT)), 0) + 1 FROM DonMuaHang WHERE LEFT(MaDMH, 8) = @prefix;
    DECLARE @MaDMH VARCHAR(20) = @prefix + RIGHT('0000' + CAST(@id AS VARCHAR(4)), 4);
    INSERT INTO DonMuaHang(MaDMH, NgayMH, MaNCC, MaNV, MaTTMua) VALUES (@MaDMH, GETDATE(), @MaNCC, @MaNV, 0); 
    SELECT @MaDMH;
END
GO
IF OBJECT_ID('dbo.DonMuaHang_UpdateStatus') IS NOT NULL DROP PROC dbo.DonMuaHang_UpdateStatus;
GO
CREATE PROC dbo.DonMuaHang_UpdateStatus @MaDMH VARCHAR(20), @MaTTMua INT AS UPDATE DonMuaHang SET MaTTMua = @MaTTMua WHERE MaDMH = @MaDMH;
GO
IF OBJECT_ID('dbo.DonMuaHang_Delete') IS NOT NULL DROP PROC dbo.DonMuaHang_Delete;
GO
CREATE PROC dbo.DonMuaHang_Delete @MaDMH VARCHAR(20) AS DELETE FROM DonMuaHang WHERE MaDMH=@MaDMH;
GO

-- [DONBANHANG]
IF OBJECT_ID('dbo.DonBanHang_GetAll') IS NOT NULL DROP PROC dbo.DonBanHang_GetAll;
GO
CREATE PROC dbo.DonBanHang_GetAll AS SELECT d.*, k.TenKH, tt.TenTTBan FROM DonBanHang d JOIN KhachHang k ON d.MaKH = k.MaKH JOIN TrangThaiBan tt ON d.MaTTBan = tt.MaTTBan;
GO
IF OBJECT_ID('dbo.DonBanHang_GetById') IS NOT NULL DROP PROC dbo.DonBanHang_GetById;
GO
CREATE PROC dbo.DonBanHang_GetById @MaDBH VARCHAR(20) AS SELECT d.*, k.TenKH, tt.TenTTBan FROM DonBanHang d JOIN KhachHang k ON d.MaKH = k.MaKH JOIN TrangThaiBan tt ON d.MaTTBan = tt.MaTTBan WHERE d.MaDBH = @MaDBH;
GO
IF OBJECT_ID('dbo.DonBanHang_Insert') IS NOT NULL DROP PROC dbo.DonBanHang_Insert;
GO
CREATE PROC dbo.DonBanHang_Insert 
    @MaKH VARCHAR(20), @TenNguoiNhan NVARCHAR(50), @DiaChiGiao NVARCHAR(255), 
    @SoDienThoaiNhan VARCHAR(20), @MaPTTT INT, @PhiVanChuyen DECIMAL(18,2), @GhiChu NVARCHAR(MAX)
AS BEGIN
    DECLARE @prefix VARCHAR(8) = 'BH' + FORMAT(GETDATE(), 'yyMMdd');
    DECLARE @id INT;
    SELECT @id = ISNULL(MAX(CAST(RIGHT(MaDBH, 4) AS INT)), 0) + 1 FROM DonBanHang WHERE LEFT(MaDBH, 8) = @prefix;
    DECLARE @MaDBH VARCHAR(20) = @prefix + RIGHT('0000' + CAST(@id AS VARCHAR(4)), 4);
    INSERT INTO DonBanHang(MaDBH, NgayBH, MaKH, TenNguoiNhan, DiaChiGiao, SoDienThoaiNhan, MaPTTT, PhiVanChuyen, GhiChu, MaTTBan)
    VALUES (@MaDBH, GETDATE(), @MaKH, @TenNguoiNhan, @DiaChiGiao, @SoDienThoaiNhan, @MaPTTT, @PhiVanChuyen, @GhiChu, 0); 
    SELECT @MaDBH;
END
GO
IF OBJECT_ID('dbo.DonBanHang_UpdateStatus') IS NOT NULL DROP PROC dbo.DonBanHang_UpdateStatus;
GO
CREATE PROC dbo.DonBanHang_UpdateStatus @MaDBH VARCHAR(20), @MaTTBan INT AS UPDATE DonBanHang SET MaTTBan = @MaTTBan WHERE MaDBH = @MaDBH;
GO
IF OBJECT_ID('dbo.DonBanHang_Delete') IS NOT NULL DROP PROC dbo.DonBanHang_Delete;
GO
CREATE PROC dbo.DonBanHang_Delete @MaDBH VARCHAR(20) AS DELETE FROM DonBanHang WHERE MaDBH=@MaDBH;
GO

-- [CTMH]
IF OBJECT_ID('dbo.CTMH_GetByDonHang') IS NOT NULL DROP PROC dbo.CTMH_GetByDonHang;
GO
CREATE PROC dbo.CTMH_GetByDonHang @MaDMH VARCHAR(20) AS SELECT c.*, s.TenSP FROM CTMH c JOIN SanPham s ON c.MaSP = s.MaSP WHERE c.MaDMH = @MaDMH;
GO
IF OBJECT_ID('dbo.CTMH_Insert') IS NOT NULL DROP PROC dbo.CTMH_Insert;
GO
CREATE PROC dbo.CTMH_Insert @MaDMH VARCHAR(20), @MaSP VARCHAR(20), @SLM INT, @DGM DECIMAL(18,2) AS INSERT INTO CTMH VALUES (@MaDMH, @MaSP, @SLM, @DGM);
GO
IF OBJECT_ID('dbo.CTMH_Delete') IS NOT NULL DROP PROC dbo.CTMH_Delete;
GO
CREATE PROC dbo.CTMH_Delete @MaDMH VARCHAR(20), @MaSP VARCHAR(20) AS DELETE FROM CTMH WHERE MaDMH=@MaDMH AND MaSP=@MaSP;
GO

-- [CTBH]
IF OBJECT_ID('dbo.CTBH_GetByDonHang') IS NOT NULL DROP PROC dbo.CTBH_GetByDonHang;
GO
CREATE PROC dbo.CTBH_GetByDonHang @MaDBH VARCHAR(20) AS SELECT c.*, s.TenSP FROM CTBH c JOIN SanPham s ON c.MaSP = s.MaSP WHERE c.MaDBH = @MaDBH;
GO
IF OBJECT_ID('dbo.CTBH_Insert') IS NOT NULL DROP PROC dbo.CTBH_Insert;
GO
CREATE PROC dbo.CTBH_Insert @MaDBH VARCHAR(20), @MaSP VARCHAR(20), @SLB INT, @DGB DECIMAL(18,2) AS INSERT INTO CTBH VALUES (@MaDBH, @MaSP, @SLB, @DGB);
GO
IF OBJECT_ID('dbo.CTBH_Delete') IS NOT NULL DROP PROC dbo.CTBH_Delete;
GO
CREATE PROC dbo.CTBH_Delete @MaDBH VARCHAR(20), @MaSP VARCHAR(20) AS DELETE FROM CTBH WHERE MaDBH=@MaDBH AND MaSP=@MaSP;
GO

-- [DANHGIA]
IF OBJECT_ID('dbo.DanhGia_GetAll') IS NOT NULL DROP PROC dbo.DanhGia_GetAll;
GO
CREATE PROC dbo.DanhGia_GetAll AS SELECT y.*, s.TenSP, k.TenKH FROM DanhGia y JOIN SanPham s ON y.MaSP=s.MaSP JOIN KhachHang k ON y.MaKH=k.MaKH;
GO
IF OBJECT_ID('dbo.DanhGia_GetByProduct') IS NOT NULL DROP PROC dbo.DanhGia_GetByProduct;
GO
CREATE PROC dbo.DanhGia_GetByProduct @MaSP VARCHAR(20) AS SELECT y.*, k.TenKH, k.AnhKH FROM DanhGia y JOIN KhachHang k ON y.MaKH = k.MaKH WHERE y.MaSP = @MaSP;
GO
IF OBJECT_ID('dbo.DanhGia_Insert') IS NOT NULL DROP PROC dbo.DanhGia_Insert;
GO
CREATE PROC dbo.DanhGia_Insert @MaKH VARCHAR(20), @MaSP VARCHAR(20), @SoSao TINYINT, @NoiDung NVARCHAR(500) AS INSERT INTO DanhGia(MaKH, MaSP, SoSao, NoiDung) VALUES(@MaKH, @MaSP, @SoSao, @NoiDung);
GO
IF OBJECT_ID('dbo.DanhGia_Delete') IS NOT NULL DROP PROC dbo.DanhGia_Delete;
GO
CREATE PROC dbo.DanhGia_Delete @MaKH VARCHAR(20), @MaSP VARCHAR(20) AS DELETE FROM DanhGia WHERE MaKH = @MaKH AND MaSP = @MaSP;
GO

PRINT N'=== 3. TẠO STORED PROCEDURES THÀNH CÔNG ===';
