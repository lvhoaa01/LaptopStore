using Microsoft.AspNetCore.Mvc;
using QLBH_LeVanHoa1_65131052.Helpers;
using QLBH_LeVanHoa1_65131052.ViewModels;

namespace QLBH_LeVanHoa1_65131052.ViewComponents
{
    public class CartWidgetViewComponent : ViewComponent
    {
        public IViewComponentResult Invoke()
        {
            var cart = HttpContext.Session.Get<List<GioHangItem>>("GioHang") ?? new List<GioHangItem>();

            // Trả về View với model là object chứa số lượng và tổng tiền
            return View(new
            {
                Count = cart.Sum(p => p.SoLuong),
                Total = cart.Sum(p => p.ThanhTien)
            });
        }
    }
}