namespace QLBH_LeVanHoa1_65131052.ViewModels
{
    public class ThuocTinhVM
    {
        public int MaTT { get; set; } // Khớp với int trong SQL
        public string TenTT { get; set; }
        public List<string> GiaTri { get; set; } = new List<string>(); // Danh sách các giá trị text (Đỏ, Xanh,...)
    }
}