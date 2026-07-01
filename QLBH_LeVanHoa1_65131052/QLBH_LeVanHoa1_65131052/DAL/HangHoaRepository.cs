using Dapper;
using Microsoft.Data.SqlClient;
using QLBH_LeVanHoa1_65131052.Models;
using QLBH_LeVanHoa1_65131052.ViewModels;
using System.Data;

namespace QLBH_LeVanHoa1_65131052.DAL
{
    public class HangHoaRepository
    {
        private readonly string _connectionString;

        public HangHoaRepository(IConfiguration configuration)
        {
            _connectionString = configuration.GetConnectionString("Hshop2023");
        }

        // Lấy danh sách (Search + Filter)
        // DAL/HangHoaRepository.cs
        public async Task<IEnumerable<HangHoaVM>> GetAllAsync(string search = null)
        {
            using var conn = new SqlConnection(_connectionString);
            var p = new DynamicParameters();
            p.Add("@Search", search); // Truyền từ khóa tìm kiếm xuống SP

            var data = await conn.QueryAsync("dbo.SanPham_GetAll", p, commandType: CommandType.StoredProcedure);

            return data.Select(x => new HangHoaVM
            {
                MaHh = x.MaSP,
                TenHH = x.TenSP,
                DonGia = (double)x.GiaBan,
                Hinh = x.AnhSP,
                MoTaNgan = x.MoTaNgan,
                TenLoai = x.TenLoai
            });
        }

        // Lấy danh sách theo Loại (Dùng cho trang Shop/Filter)
        public async Task<IEnumerable<HangHoaVM>> GetByLoaiAsync(string maLoai)
        {
            using var conn = new SqlConnection(_connectionString);
            // Dùng SP SanPham_Filter đã có trong SQL1.sql
            var p = new DynamicParameters();
            p.Add("@MaLoai", maLoai);

            var data = await conn.QueryAsync("dbo.SanPham_Filter", p, commandType: CommandType.StoredProcedure);
            return data.Select(x => new HangHoaVM
            {
                MaHh = x.MaSP,
                TenHH = x.TenSP,
                DonGia = (double)x.GiaBan,
                Hinh = x.AnhSP,
                MoTaNgan = "", // SP Filter có thể ko trả về mô tả, tùy chỉnh SP nếu cần
                TenLoai = x.TenLoai
            });
        }

        // Lấy chi tiết
        public async Task<ChiTietHangHoaVM> GetDetailAsync(string id)
        {
            using var conn = new SqlConnection(_connectionString);
            var p = new DynamicParameters();
            p.Add("@MaSP", id);

            // SP GetDetail trả về 2 bảng (Info & ThuocTinh). Ta lấy bảng 1.
            var multi = await conn.QueryMultipleAsync("dbo.SanPham_GetDetail", p, commandType: CommandType.StoredProcedure);
            var item = await multi.ReadFirstOrDefaultAsync<dynamic>();

            if (item == null) return null;

            return new ChiTietHangHoaVM
            {
                MaHh = item.MaSP,
                TenHH = item.TenSP,
                DonGia = (double)item.GiaBan,
                Hinh = item.AnhSP,
                MoTaNgan = item.MoTaNgan,
                ChiTiet = item.MoTaNgan, // Tạm dùng mô tả ngắn nếu chưa có cột ChiTiet
                SoLuongTon = 10, // Logic tồn kho tính sau
                TenLoai = item.MaLoai,
                DiemDanhGia = 5,
                TenNCC = item.TenNCC,   // Khớp với cột SQL
                TenHSX = item.TenHSX,
                TenDVT = item.TenDVT,
                TenTTSP = item.TenTTSP
            };
        }

        public async Task<string> CreateAsync(SanPham model)
        {
            using var conn = new SqlConnection(_connectionString);
            var p = new DynamicParameters();
            // KHÔNG TRUYỀN @MaSP vì SP tự sinh
            p.Add("@TenSP", model.TenSP);
            p.Add("@GiaBan", model.GiaBan);
            p.Add("@GiamGia", model.GiamGia);
            p.Add("@MaTTSP", model.MaTTSP);
            p.Add("@AnhSP", model.AnhSP);
            p.Add("@MoTaNgan", model.MoTaNgan);
            p.Add("@MaLoai", model.MaLoai);
            p.Add("@MaNCC", model.MaNCC);
            p.Add("@MaHSX", model.MaHSX);
            p.Add("@MaDVT", model.MaDVT);

            // SP SanPham_Insert trả về Mã SP vừa tạo
            return await conn.ExecuteScalarAsync<string>("dbo.SanPham_Insert", p, commandType: CommandType.StoredProcedure);
        }

        // 2. Cập nhật
        public async Task UpdateAsync(SanPham model)
        {
            using var conn = new SqlConnection(_connectionString);
            var p = new DynamicParameters();
            p.Add("@MaSP", model.MaSP); // Update thì bắt buộc cần MaSP
            p.Add("@TenSP", model.TenSP);
            p.Add("@GiaBan", model.GiaBan);
            p.Add("@GiamGia", model.GiamGia);
            p.Add("@MaTTSP", model.MaTTSP);
            p.Add("@AnhSP", model.AnhSP);
            p.Add("@MoTaNgan", model.MoTaNgan);
            p.Add("@MaLoai", model.MaLoai);
            p.Add("@MaNCC", model.MaNCC);
            p.Add("@MaHSX", model.MaHSX);
            p.Add("@MaDVT", model.MaDVT);

            await conn.ExecuteAsync("dbo.SanPham_Update", p, commandType: CommandType.StoredProcedure);
        }

        public async Task DeleteAsync(string id)
        {
            using var conn = new SqlConnection(_connectionString);
            await conn.ExecuteAsync("dbo.SanPham_Delete", new { MaSP = id }, commandType: CommandType.StoredProcedure);
        }

        // 4. Hàm lấy dữ liệu Edit
        public async Task<SanPham> GetByIdForEditAsync(string id)
        {
            using var conn = new SqlConnection(_connectionString);
            var multi = await conn.QueryMultipleAsync("dbo.SanPham_GetDetail", new { MaSP = id }, commandType: CommandType.StoredProcedure);
            return await multi.ReadFirstOrDefaultAsync<SanPham>();
        }

        // 5. Hàm Dropdown
        public async Task<IEnumerable<dynamic>> GetDropdownDataAsync(string spName)
        {
            using var conn = new SqlConnection(_connectionString);
            return await conn.QueryAsync(spName, commandType: CommandType.StoredProcedure);
        }

        public async Task<IEnumerable<HangHoaVM>> FilterAsync(string? query, int? loai, double? maxPrice, string? sort, List<string>? thuoctinh)
        {
            using var conn = new SqlConnection(_connectionString);

            // SỬA 1: Xóa p.NgayTao ra khỏi SELECT
            // Lưu ý: Phải SELECT đủ các cột (GiaBan, TenSP) để dùng cho ORDER BY bên dưới
            var sql = @"SELECT DISTINCT p.MaSP, p.TenSP, p.GiaBan, p.AnhSP, p.MoTaNgan
                FROM SanPham p 
                LEFT JOIN GiaTriThuocTinh gt ON p.MaSP = gt.MaSP
                WHERE 1=1";

            var p = new DynamicParameters();

            // 1. TÌM KIẾM
            if (!string.IsNullOrEmpty(query))
            {
                sql += " AND p.TenSP LIKE @Query";
                p.Add("@Query", $"%{query}%");
            }

            // 2. LỌC LOẠI
            if (loai.HasValue)
            {
                sql += " AND p.MaLoai = @Loai";
                p.Add("@Loai", loai);
            }

            // 3. LỌC GIÁ
            if (maxPrice.HasValue && maxPrice > 0)
            {
                sql += " AND p.GiaBan <= @MaxPrice";
                p.Add("@MaxPrice", maxPrice);
            }

            // 4. LỌC THUỘC TÍNH
            if (thuoctinh != null && thuoctinh.Count > 0)
            {
                sql += " AND gt.GiaTri IN @ListGiaTri";
                p.Add("@ListGiaTri", thuoctinh);
            }

            // 5. SẮP XẾP (SỬA 2: Đổi mặc định sang TenSP thay vì NgayTao)
            if (!string.IsNullOrEmpty(sort))
            {
                switch (sort)
                {
                    // Các cột GiaBan, TenSP đã có trong SELECT nên ORDER BY thoải mái
                    case "price_asc": sql += " ORDER BY p.GiaBan ASC"; break;
                    case "price_desc": sql += " ORDER BY p.GiaBan DESC"; break;
                    case "name_az": sql += " ORDER BY p.TenSP ASC"; break;
                    default: sql += " ORDER BY p.TenSP ASC"; break; // Mặc định A-Z
                }
            }
            else
            {
                // Mặc định nếu không chọn gì thì sắp xếp theo Tên
                sql += " ORDER BY p.TenSP ASC";
            }

            var result = await conn.QueryAsync<dynamic>(sql, p);

            return result.Select(x => new HangHoaVM
            {
                MaHh = x.MaSP,
                TenHH = x.TenSP,
                DonGia = (double)x.GiaBan,
                Hinh = x.AnhSP,
                MoTaNgan = x.MoTaNgan
            });
        }
    }
}