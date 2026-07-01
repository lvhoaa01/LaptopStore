using System.ComponentModel.DataAnnotations;

namespace QLBH_LeVanHoa1_65131052.ViewModels
{
    public class KhachHangVM
    {
        [Display(Name = "Mã Khách hàng")]
        public string? MaKH { get; set; }

        [Display(Name = "Họ và tên")]
        [Required(ErrorMessage = "Họ tên không được để trống")]
        [MaxLength(50, ErrorMessage = "Tối đa 50 ký tự")]
        public string TenKH { get; set; }

        [Display(Name = "Điện thoại")]
        [Required(ErrorMessage = "SĐT không được để trống")]
        [MaxLength(15, ErrorMessage = "Tối đa 15 ký tự")]
        public string DienThoaiKH { get; set; }

        [Display(Name = "Email")]
        [EmailAddress(ErrorMessage = "Email không đúng định dạng")]
        public string? EmailKH { get; set; }

        [Display(Name = "Địa chỉ")]
        [Required(ErrorMessage = "Địa chỉ không được để trống")]
        public string? DiaChiKH { get; set; }

        [Display(Name = "Hình ảnh")]
        public string? AnhKH { get; set; }

        [Display(Name = "Xã/Phường")]
        public int MaXa { get; set; }

        [Display(Name = "Mật khẩu")]
        // Không bắt buộc (Required) vì khi Edit có thể để trống
        public string? MatKhau { get; set; }

        [Display(Name = "Ngày sinh")]
        [DataType(DataType.Date)]
        public DateTime? NgaySinh { get; set; }

        [Display(Name = "Giới tính")]
        public bool GioiTinh { get; set; } = true; // True: Nam, False: Nữ

        [Display(Name = "Trạng thái")]
        public bool HieuLuc { get; set; } = true;

        // Các trường hiển thị thêm (cho trang Index)
        public string? TenXa { get; set; }
        public string? TenTinh { get; set; }
    }
}