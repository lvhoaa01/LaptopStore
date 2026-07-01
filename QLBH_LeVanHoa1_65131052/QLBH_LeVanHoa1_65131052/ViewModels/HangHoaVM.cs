namespace QLBH_LeVanHoa1_65131052.ViewModels
{
    public class HangHoaVM
    {
        public string MaHh { get; set; } // Sửa int -> string
        public string TenHH { get; set; }
        public string Hinh { get; set; }
        public double DonGia { get; set; } // View bạn dùng double, giữ nguyên
        public string MoTaNgan { get; set; }
        public string TenLoai { get; set; }
    }

    public class ChiTietHangHoaVM
    {
        public string MaHh { get; set; }
        public string TenHH { get; set; }
        public string Hinh { get; set; }
        public double DonGia { get; set; }
        public string MoTaNgan { get; set; }
        public string TenLoai { get; set; }
        public string ChiTiet { get; set; }
        public int DiemDanhGia { get; set; }
        public int SoLuongTon { get; set; }
        public string TenNCC { get; set; }
        public string TenHSX { get; set; }
        public string TenDVT { get; set; }
        public string TenTTSP { get; set; }
    }
}