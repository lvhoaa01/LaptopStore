using Dapper;
using Microsoft.Data.SqlClient;
using QLBH_LeVanHoa1_65131052.Models;
using System.Data;

namespace QLBH_LeVanHoa1_65131052.DAL
{
    public class NhanVienRepository
    {
        private readonly string _connectionString;
        public NhanVienRepository(IConfiguration configuration) => _connectionString = configuration.GetConnectionString("Hshop2023");

        public async Task<NhanVien> LoginAsync(string taiKhoan, string matKhau)
        {
            using var conn = new SqlConnection(_connectionString);
            var p = new DynamicParameters();
            p.Add("@TaiKhoan", taiKhoan);
            p.Add("@MatKhau", matKhau);

            // Dapper sẽ map toàn bộ cột (MaNV, HoTen, DienThoai...) vào object NhanVien
            return await conn.QuerySingleOrDefaultAsync<NhanVien>("dbo.NhanVien_Login", p, commandType: CommandType.StoredProcedure);
        }
    }
}