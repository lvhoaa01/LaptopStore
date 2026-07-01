using Microsoft.AspNetCore.Mvc;
using QLBH_LeVanHoa1_65131052.DAL;
using QLBH_LeVanHoa1_65131052.Helpers;
using QLBH_LeVanHoa1_65131052.ViewModels;

namespace QLBH_LeVanHoa1_65131052.Controllers
{
    public class CartController : Controller
    {
        private readonly HangHoaRepository _repo;
        private readonly DonHangRepository _donHangRepo;

        public CartController(HangHoaRepository repo, DonHangRepository donHangRepo)
        {
            _repo = repo;
            _donHangRepo = donHangRepo;
        }

        // Lấy giỏ hàng từ Session
        public List<GioHangItem> Cart => HttpContext.Session.Get<List<GioHangItem>>("GioHang") ?? new List<GioHangItem>();

        public IActionResult Index()
        {
            return View(Cart);
        }

        public async Task<IActionResult> AddToCart(string id, int quantity = 1)
        {
            var myCart = Cart;
            var item = myCart.SingleOrDefault(p => p.MaHH == id);

            if (item == null) // Chưa có thì thêm mới
            {
                var hangHoa = await _repo.GetDetailAsync(id);
                if (hangHoa == null) return NotFound("Không tìm thấy sản phẩm");

                item = new GioHangItem
                {
                    MaHH = id,
                    TenHH = hangHoa.TenHH,
                    DonGia = hangHoa.DonGia,
                    Hinh = hangHoa.Hinh ?? "",
                    SoLuong = quantity
                };
                myCart.Add(item);
            }
            else // Có rồi thì tăng số lượng
            {
                item.SoLuong += quantity;
            }

            // Lưu lại vào Session
            HttpContext.Session.Set("GioHang", myCart);

            // Chuyển hướng về trang Giỏ hàng (hoặc trang cũ nếu muốn)
            return RedirectToAction("Index");
        }

        public IActionResult Remove(string id)
        {
            var myCart = Cart;
            var item = myCart.SingleOrDefault(p => p.MaHH == id);
            if (item != null)
            {
                myCart.Remove(item);
                HttpContext.Session.Set("GioHang", myCart);
            }
            return RedirectToAction("Index");
        }

        // Cập nhật số lượng (dùng cho AJAX hoặc Form)
        [HttpPost]
        public IActionResult UpdateCart(string id, int quantity)
        {
            var myCart = Cart;
            var item = myCart.SingleOrDefault(p => p.MaHH == id);
            if (item != null && quantity > 0)
            {
                item.SoLuong = quantity;
                HttpContext.Session.Set("GioHang", myCart);
            }
            return RedirectToAction("Index");
        }
        [Route("Checkout")]
        [HttpGet]
        public IActionResult Checkout()
        {
            if (Cart.Count == 0)
            {
                return RedirectToAction("Index");
            }

            // Yêu cầu đăng nhập mới được thanh toán
            // (Vì bảng DonBanHang yêu cầu MaKH not null)
            if (!User.Identity.IsAuthenticated)
            {
                return RedirectToAction("DangNhap", "KhachHang", new { ReturnUrl = "/Cart/Checkout" });
            }

            return View(new CheckoutVM()); // Mặc định form trống
        }

        [HttpPost]
        [Route("Checkout")]
        public async Task<IActionResult> Checkout(CheckoutVM model)
        {
            if (ModelState.IsValid)
            {
                // Lấy MaKH từ User đang đăng nhập (Claim)
                var maKH = User.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value;

                if (maKH == null) return RedirectToAction("DangNhap", "KhachHang");

                // Gọi Repo tạo đơn hàng
                var maDonHang = await _donHangRepo.TaoDonHang(
                    maKH,
                    model.HoTen,
                    model.DiaChi,
                    model.DienThoai,
                    model.GhiChu,
                    model.MaPTTT,
                    Cart
                );

                if (maDonHang != null)
                {
                    // Xóa giỏ hàng
                    HttpContext.Session.Remove("GioHang");

                    // Chuyển sang trang thông báo thành công
                    return RedirectToAction("Success");
                }
            }

            return View(model);
        }
        [Route("Success")] // Đặt đường dẫn ngắn là /Success cho đẹp
        public IActionResult Success()
        {
            return View();
        }
    }
}