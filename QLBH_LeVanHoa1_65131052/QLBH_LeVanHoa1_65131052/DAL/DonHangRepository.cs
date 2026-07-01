using Dapper;
using Microsoft.Data.SqlClient;
using QLBH_LeVanHoa1_65131052.ViewModels;
using System.Data;

namespace QLBH_LeVanHoa1_65131052.DAL
{
    public class DonHangRepository
    {
        private readonly string _connectionString;

        public DonHangRepository(IConfiguration configuration)
        {
            _connectionString = configuration.GetConnectionString("Hshop2023");
        }

        public async Task<string> TaoDonHang(
            string maKH,
            string hoTen,
            string diaChi,
            string sdt,
            string ghiChu,
            int maPTTT,
            List<GioHangItem> gioHang)
        {
            using var conn = new SqlConnection(_connectionString);
            conn.Open();
            using var transaction = conn.BeginTransaction();

            try
            {
                // 1. Tạo Đơn Bán Hàng (Gọi SP dbo.DonBanHang_Insert)
                var p = new DynamicParameters();
                p.Add("@MaKH", maKH);
                p.Add("@TenNguoiNhan", hoTen);
                p.Add("@DiaChiGiao", diaChi);
                p.Add("@SoDienThoaiNhan", sdt);
                p.Add("@MaPTTT", maPTTT); // Mặc định 1: Tiền mặt (hoặc bạn lấy từ form)
                p.Add("@PhiVanChuyen", 0); // Mặc định freeship
                p.Add("@GhiChu", ghiChu);

                // SP trả về Mã Đơn Hàng vừa tạo (SELECT @MaDBH)
                var maDBH = await conn.ExecuteScalarAsync<string>(
                    "dbo.DonBanHang_Insert", p, transaction, commandType: CommandType.StoredProcedure);

                // 2. Tạo Chi Tiết Bán Hàng (Gọi SP dbo.CTBH_Insert)
                foreach (var item in gioHang)
                {
                    var pChiTiet = new DynamicParameters();
                    pChiTiet.Add("@MaDBH", maDBH);
                    pChiTiet.Add("@MaSP", item.MaHH);
                    pChiTiet.Add("@SLB", item.SoLuong);
                    pChiTiet.Add("@DGB", item.DonGia);

                    await conn.ExecuteAsync("dbo.CTBH_Insert", pChiTiet, transaction, commandType: CommandType.StoredProcedure);
                }

                transaction.Commit();
                return maDBH; // Trả về mã đơn hàng thành công
            }
            catch
            {
                transaction.Rollback();
                return null; // Lỗi
            }
        }

        // 1. Lấy danh sách tất cả đơn hàng (Cho trang Index)
        public async Task<IEnumerable<dynamic>> GetAllOrdersAsync()
        {
            using var conn = new SqlConnection(_connectionString);
            // Gọi SP DonBanHang_GetAll đã có trong SQL của bạn
            return await conn.QueryAsync<dynamic>("dbo.DonBanHang_GetAll", commandType: CommandType.StoredProcedure);
        }

        // 2. Lấy chi tiết đơn hàng (Cho trang Detail)
        public async Task<dynamic> GetOrderByIdAsync(string maDBH)
        {
            using var conn = new SqlConnection(_connectionString);

            // Lấy thông tin chung
            var order = await conn.QuerySingleOrDefaultAsync<dynamic>(
                "dbo.DonBanHang_GetById", new { MaDBH = maDBH }, commandType: CommandType.StoredProcedure);

            return order;
        }

        // 3. Lấy danh sách sản phẩm trong đơn (CTBH)
        public async Task<IEnumerable<dynamic>> GetOrderDetailsAsync(string maDBH)
        {
            using var conn = new SqlConnection(_connectionString);
            // Gọi SP CTBH_GetByDonHang
            return await conn.QueryAsync<dynamic>("dbo.CTBH_GetByDonHang", new { MaDBH = maDBH }, commandType: CommandType.StoredProcedure);
        }

        // 4. Cập nhật trạng thái đơn hàng (Duyệt, Giao, Hủy)
        public async Task UpdateStatusAsync(string maDBH, int maTT)
        {
            using var conn = new SqlConnection(_connectionString);
            await conn.ExecuteAsync("dbo.DonBanHang_UpdateStatus",
                new { MaDBH = maDBH, MaTTBan = maTT }, commandType: CommandType.StoredProcedure);
        }
    }
}