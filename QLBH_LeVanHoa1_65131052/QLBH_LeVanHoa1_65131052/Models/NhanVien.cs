using System.ComponentModel.DataAnnotations;

namespace QLBH_LeVanHoa1_65131052.Models
{
    public class NhanVien
    {
        [Key]
        public string MaNV { get; set; }
        public string HoTen { get; set; }
        public string Email { get; set; }
        public string MatKhau { get; set; }
        public string DienThoai { get; set; }

        // Các thuộc tính quản trị (Nếu DB có)
        public bool HieuLuc { get; set; } // Trạng thái hoạt động
        public int VaiTro { get; set; }   // Nếu có phân quyền Admin/SuperAdmin
    }
}