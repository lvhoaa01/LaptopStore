namespace QLBH_LeVanHoa1_65131052.ViewModels
{
    public class CartItem
    {
        public string MaHh { get; set; }
        public string Hinh { get; set; }
        public string TenHH { get; set; }
        public double DonGia { get; set; }
        public int SoLuong { get; set; }
        public double ThanhTien => SoLuong * DonGia;
    }

    public class CartModel
    {
        public int Quantity { get; set; }
        public double Total { get; set; }
    }
}