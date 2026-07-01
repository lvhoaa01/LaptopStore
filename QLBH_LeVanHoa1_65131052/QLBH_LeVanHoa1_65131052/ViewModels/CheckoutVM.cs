using System.ComponentModel.DataAnnotations;

namespace QLBH_LeVanHoa1_65131052.ViewModels
{
    public class CheckoutVM
    {
        public bool GiongKhachHang { get; set; } = true;

        [Display(Name = "Họ tên người nhận")]
        [Required(ErrorMessage = "Vui lòng nhập họ tên người nhận")]
        public string HoTen { get; set; }

        [Display(Name = "Địa chỉ nhận hàng")]
        [Required(ErrorMessage = "Vui lòng nhập địa chỉ")]
        public string DiaChi { get; set; }

        [Display(Name = "Điện thoại")]
        [Required(ErrorMessage = "Vui lòng nhập số điện thoại")]
        [MaxLength(15, ErrorMessage = "Tối đa 15 kí tự")]
        public string DienThoai { get; set; }

        [Display(Name = "Ghi chú")]
        public string? GhiChu { get; set; }
        [Display(Name = "Phương thức thanh toán")]
        public int MaPTTT { get; set; } = 1;
    }
}