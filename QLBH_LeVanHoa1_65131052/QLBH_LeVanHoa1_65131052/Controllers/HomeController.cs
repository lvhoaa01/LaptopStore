using Microsoft.AspNetCore.Mvc;
using QLBH_LeVanHoa1_65131052.DAL;
using QLBH_LeVanHoa1_65131052.ViewModels;

namespace QLBH_LeVanHoa1_65131052.Controllers
{
    public class HomeController : Controller
    {
        private readonly HangHoaRepository _repo;

        public HomeController(HangHoaRepository repo)
        {
            _repo = repo;
        }

        public async Task<IActionResult> Index()
        {
            // Lấy toàn bộ sản phẩm (hoặc viết SP riêng lấy Top 8 sp nổi bật)
            var data = await _repo.GetAllAsync();

            // Lấy 6 sản phẩm đầu tiên để hiển thị demo
            return View(data.Take(6).ToList());
        }

        public IActionResult Privacy()
        {
            return View();
        }

        [ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
        public IActionResult Error()
        {
            return View(); // Đã có file ErrorViewModel rồi
        }
    }
}