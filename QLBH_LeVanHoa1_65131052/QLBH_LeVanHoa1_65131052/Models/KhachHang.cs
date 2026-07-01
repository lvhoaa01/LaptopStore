using System.ComponentModel.DataAnnotations;

namespace QLBH_LeVanHoa1_65131052.Models // <--- Namespace mới là Models
{
    public class KhachHang
    {
        [Key]
        public string MaKH { get; set; }
        public string TenKH { get; set; }
        public string DienThoaiKH { get; set; }
        public string EmailKH { get; set; }
        public string DiaChiKH { get; set; }
        public string AnhKH { get; set; }
        public int MaXa { get; set; }
        public string MatKhau { get; set; }
        public DateTime? NgaySinh { get; set; }
        public bool GioiTinh { get; set; }
        public bool HieuLuc { get; set; }
        public string RandomKey { get; set; }
    }
}