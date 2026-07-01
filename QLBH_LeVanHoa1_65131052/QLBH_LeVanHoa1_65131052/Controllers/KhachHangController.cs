using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Mvc;
using QLBH_LeVanHoa1_65131052.DAL;
using QLBH_LeVanHoa1_65131052.ViewModels;
using System.Security.Claims;

namespace QLBH_LeVanHoa1_65131052.Controllers
{
    public class KhachHangController : Controller
    {
        private readonly KhachHangRepository _khRepo;
        private readonly NhanVienRepository _nvRepo; // Thêm repo Nhân viên

        // Inject thêm NhanVienRepository
        public KhachHangController(KhachHangRepository khRepo, NhanVienRepository nvRepo)
        {
            _khRepo = khRepo;
            _nvRepo = nvRepo;
        }

        [HttpGet]
        public IActionResult DangNhap(string? ReturnUrl)
        {
            ViewBag.ReturnUrl = ReturnUrl;
            return View();
        }

        [HttpPost]
        public async Task<IActionResult> DangNhap(LoginVM model, string? ReturnUrl)
        {
            ViewBag.ReturnUrl = ReturnUrl;
            if (ModelState.IsValid)
            {
                // === TẦNG 1: KIỂM TRA ADMIN (NHÂN VIÊN) ===
                var nhanVien = await _nvRepo.LoginAsync(model.UserName, model.Password);

                if (nhanVien != null)
                {
                    // SỬA LỖI Ở ĐÂY: Thêm ?? "" để tránh null
                    var claims = new List<Claim>
            {
                // Nếu HoTen null thì lấy chuỗi "Admin", MaNV null thì lấy chuỗi rỗng
                new Claim(ClaimTypes.Name, nhanVien.HoTen ?? "Admin"),
                new Claim(ClaimTypes.NameIdentifier, nhanVien.MaNV ?? ""),
                new Claim(ClaimTypes.Role, "Admin")
            };

                    await SignInUser(claims);
                    return Redirect("/Admin/SanPham");
                }

                // === TẦNG 2: KIỂM TRA KHÁCH HÀNG ===
                var khachHang = await _khRepo.LoginAsync(model.UserName, model.Password);

                if (khachHang != null)
                {
                    // SỬA LỖI Ở ĐÂY TƯƠNG TỰ
                    var claims = new List<Claim>
            {
                // Nếu HoTen null thì lấy chuỗi "Khách hàng"
                new Claim(ClaimTypes.Name, khachHang.HoTen ?? "Khách hàng"),
                new Claim(ClaimTypes.NameIdentifier, khachHang.MaKH ?? ""),
                new Claim(ClaimTypes.Role, "Customer")
            };

                    await SignInUser(claims);

                    if (Url.IsLocalUrl(ReturnUrl)) return Redirect(ReturnUrl);
                    return Redirect("/");
                }

                ModelState.AddModelError("loi", "Sai thông tin đăng nhập");
            }
            return View(model);
        }
        // Hàm phụ để đăng nhập cookie cho gọn code
        private async Task SignInUser(List<Claim> claims)
        {
            var claimsIdentity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);
            var claimsPrincipal = new ClaimsPrincipal(claimsIdentity);
            await HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, claimsPrincipal);
        }

        public async Task<IActionResult> DangXuat()
        {
            await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
            return Redirect("/");
        }
    }
}