using Dapper;
using Microsoft.Data.SqlClient;
using QLBH_LeVanHoa1_65131052.ViewModels;
using System.Data;

namespace QLBH_LeVanHoa1_65131052.DAL
{
    public class ThuocTinhRepository
    {
        private readonly string _connectionString;
        public ThuocTinhRepository(IConfiguration configuration) => _connectionString = configuration.GetConnectionString("Hshop2023");

        public async Task<IEnumerable<ThuocTinhVM>> GetFiltersAsync()
        {
            using var conn = new SqlConnection(_connectionString);

            // 1. Lấy dữ liệu phẳng: MaTT, TenTT, GiaTri
            var flatData = await conn.QueryAsync<dynamic>("dbo.ThuocTinh_GetFilterList", commandType: CommandType.StoredProcedure);

            // 2. Gom nhóm lại
            var result = flatData.GroupBy(x => new { x.MaTT, x.TenTT })
                .Select(g => new ThuocTinhVM
                {
                    MaTT = (int)g.Key.MaTT,
                    TenTT = g.Key.TenTT,
                    // Lấy cột GiaTri đưa vào list string
                    GiaTri = g.Select(row => (string)row.GiaTri).ToList()
                });

            return result;
        }
    }
}