namespace QLBH_LeVanHoa1_65131052.ViewModels
{
    public class GioHangItem
    {
        public string MaHH { get; set; }
        public string Hinh { get; set; }
        public string TenHH { get; set; }
        public double DonGia { get; set; }
        public int SoLuong { get; set; }
        public double ThanhTien => SoLuong * DonGia;
    }
}