using System.ComponentModel.DataAnnotations;

namespace QLBH_LeVanHoa1_65131052.Models
{
    public class SanPham
    {
        [Key]
        [Display(Name = "Mã SP")]
        public string MaSP { get; set; } // Khớp với DB: MaSP (varchar)

        [Required(ErrorMessage = "*")]
        [Display(Name = "Tên sản phẩm")]
        public string TenSP { get; set; }

        [Required(ErrorMessage = "*")]
        [Display(Name = "Giá bán")]
        public decimal GiaBan { get; set; } // DB là decimal

        [Display(Name = "Giảm giá (%)")]
        public int GiamGia { get; set; }

        [Display(Name = "Trạng thái")]
        public int MaTTSP { get; set; } // 1: Đang bán, 0: Ngừng bán...

        [Display(Name = "Hình ảnh")]
        public string? AnhSP { get; set; }

        [Display(Name = "Mô tả ngắn")]
        public string? MoTaNgan { get; set; }

        // Các khóa ngoại
        [Display(Name = "Loại sản phẩm")]
        public string MaLoai { get; set; }

        [Display(Name = "Nhà cung cấp")]
        public string MaNCC { get; set; }

        [Display(Name = "Hãng sản xuất")]
        public string MaHSX { get; set; }

        [Display(Name = "Đơn vị tính")]
        public int MaDVT { get; set; }
    }
}