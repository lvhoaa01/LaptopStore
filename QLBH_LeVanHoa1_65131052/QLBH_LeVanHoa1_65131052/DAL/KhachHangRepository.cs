using Dapper;
using Microsoft.Data.SqlClient;
using QLBH_LeVanHoa1_65131052.Models;
using QLBH_LeVanHoa1_65131052.ViewModels;
using System.Data;

namespace QLBH_LeVanHoa1_65131052.DAL
{
    public class KhachHangRepository
    {
        private readonly string _connectionString;
        public KhachHangRepository(IConfiguration configuration) => _connectionString = configuration.GetConnectionString("Hshop2023");

        public async Task<string> RegisterAsync(RegisterVM model, string hashedPassword)
        {
            using var conn = new SqlConnection(_connectionString);
            var p = new DynamicParameters();
            p.Add("@TenKH", model.HoTen);
            p.Add("@DienThoaiKH", model.DienThoai);
            p.Add("@EmailKH", model.Email);
            p.Add("@DiaChiKH", model.DiaChi);
            p.Add("@AnhKH", model.Hinh);
            p.Add("@MaXa", 1); // Tạm fix cứng xã 1, sau này làm dropdown chọn Xã
            p.Add("@MatKhau", hashedPassword);
            p.Add("@NgaySinh", model.NgaySinh);
            p.Add("@GioiTinh", model.GioiTinh);

            // Gọi SP KhachHang_Insert
            var newId = await conn.ExecuteScalarAsync<string>("dbo.KhachHang_Insert", p, commandType: CommandType.StoredProcedure);
            return newId;
        }

        public async Task<dynamic> LoginAsync(string taiKhoan, string matKhauHash)
        {
            using var conn = new SqlConnection(_connectionString);
            var p = new DynamicParameters();
            p.Add("@TaiKhoan", taiKhoan);
            p.Add("@MatKhau", matKhauHash);

            // SP KhachHang_Login (Uda.sql)
            return await conn.QuerySingleOrDefaultAsync("dbo.KhachHang_Login", p, commandType: CommandType.StoredProcedure);
        }

        // 1. Lấy danh sách (Admin - Có tìm kiếm)
        public async Task<IEnumerable<KhachHangVM>> GetAllAdminAsync(string search = null)
        {
            using var conn = new SqlConnection(_connectionString);
            var p = new DynamicParameters();
            p.Add("@Search", search);
            return await conn.QueryAsync<KhachHangVM>("dbo.KhachHang_GetAll", p, commandType: CommandType.StoredProcedure);
        }

        // 2. Lấy chi tiết 1 khách (Để sửa)
        public async Task<KhachHangVM> GetByIdAsync(string id)
        {
            using var conn = new SqlConnection(_connectionString);
            return await conn.QuerySingleOrDefaultAsync<KhachHangVM>(
                "dbo.KhachHang_GetById", new { MaKH = id }, commandType: CommandType.StoredProcedure);
        }

        // 3. Thêm mới
        public async Task CreateAsync(KhachHangVM model)
        {
            using var conn = new SqlConnection(_connectionString);
            var p = new DynamicParameters();
            p.Add("@TenKH", model.TenKH);
            p.Add("@DienThoaiKH", model.DienThoaiKH);
            p.Add("@EmailKH", model.EmailKH);
            p.Add("@DiaChiKH", model.DiaChiKH);
            p.Add("@AnhKH", model.AnhKH);
            p.Add("@MaXa", model.MaXa);
            p.Add("@MatKhau", model.MatKhau);
            p.Add("@NgaySinh", model.NgaySinh);
            p.Add("@GioiTinh", model.GioiTinh);

            await conn.ExecuteAsync("dbo.KhachHang_Insert", p, commandType: CommandType.StoredProcedure);
        }

        // 4. Cập nhật
        public async Task UpdateAsync(KhachHangVM model)
        {
            using var conn = new SqlConnection(_connectionString);
            var p = new DynamicParameters();
            p.Add("@MaKH", model.MaKH);
            p.Add("@TenKH", model.TenKH);
            p.Add("@DienThoaiKH", model.DienThoaiKH);
            p.Add("@EmailKH", model.EmailKH);
            p.Add("@DiaChiKH", model.DiaChiKH);
            p.Add("@AnhKH", model.AnhKH); // Nếu null, SQL sẽ giữ ảnh cũ
            p.Add("@MaXa", model.MaXa);
            p.Add("@MatKhau", model.MatKhau);
            p.Add("@NgaySinh", model.NgaySinh);
            p.Add("@GioiTinh", model.GioiTinh);
            p.Add("@HieuLuc", model.HieuLuc);

            await conn.ExecuteAsync("dbo.KhachHang_Update", p, commandType: CommandType.StoredProcedure);
        }

        // 5. Xóa
        public async Task DeleteAsync(string maKH)
        {
            using var conn = new SqlConnection(_connectionString);
            await conn.ExecuteAsync("dbo.KhachHang_Delete", new { MaKH = maKH }, commandType: CommandType.StoredProcedure);
        }
    }
}