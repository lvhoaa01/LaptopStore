using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using QLBH_LeVanHoa1_65131052.DAL;

namespace QLBH_LeVanHoa1_65131052.Areas.Admin.Controllers
{
    [Area("Admin")]
    [Authorize(Roles = "Admin")] // Chỉ Admin mới vào được
    public class DonHangController : Controller
    {
        private readonly DonHangRepository _repo;

        public DonHangController(DonHangRepository repo)
        {
            _repo = repo;
        }

        public async Task<IActionResult> Index()
        {
            var orders = await _repo.GetAllOrdersAsync();
            return View(orders);
        }

        public async Task<IActionResult> Detail(string id)
        {
            var order = await _repo.GetOrderByIdAsync(id);
            var items = await _repo.GetOrderDetailsAsync(id);

            ViewBag.Order = order;
            return View(items);
        }

        [HttpPost]
        public async Task<IActionResult> UpdateStatus(string id, int trangThai)
        {
            await _repo.UpdateStatusAsync(id, trangThai);
            return RedirectToAction("Detail", new { id = id });
        }
    }
}