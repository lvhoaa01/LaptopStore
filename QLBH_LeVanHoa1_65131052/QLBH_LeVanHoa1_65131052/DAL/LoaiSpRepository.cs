using Dapper;
using Microsoft.Data.SqlClient;
using QLBH_LeVanHoa1_65131052.ViewModels;
using System.Data;

namespace QLBH_LeVanHoa1_65131052.DAL
{
    public class LoaiSpRepository
    {
        private readonly string _connectionString;
        public LoaiSpRepository(IConfiguration configuration) => _connectionString = configuration.GetConnectionString("Hshop2023");

        public async Task<IEnumerable<MenuLoaiVM>> GetMenuLoaiAsync()
        {
            using var conn = new SqlConnection(_connectionString);
            // SP này đã có trong Uda.sql
            return await conn.QueryAsync<MenuLoaiVM>("dbo.LoaiSP_GetMenu", commandType: CommandType.StoredProcedure);
        }
    }
}