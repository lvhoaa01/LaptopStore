using Microsoft.AspNetCore.Mvc;
using QLBH_LeVanHoa1_65131052.Helpers;
using QLBH_LeVanHoa1_65131052.ViewModels;

namespace QLBH_LeVanHoa1_65131052.ViewComponents
{
    public class CartViewComponent : ViewComponent
    {
        public IViewComponentResult Invoke()
        {
            var cart = HttpContext.Session.Get<List<CartItem>>(MySetting.CART_KEY) ?? new List<CartItem>();
            return View("CartPanel", new CartModel
            {
                Quantity = cart.Sum(p => p.SoLuong),
                Total = cart.Sum(p => p.ThanhTien)
            });
        }
    }
}