using Microsoft.AspNetCore.Mvc;
using QLBH_LeVanHoa1_65131052.DAL;

namespace QLBH_LeVanHoa1_65131052.Controllers
{
    public class HangHoaController : Controller
    {
        private readonly HangHoaRepository _repo;

        public HangHoaController(HangHoaRepository repo)
        {
            _repo = repo;
        }

        public async Task<IActionResult> Index(string? query, int? loai, double? maxPrice, string? sort, List<string>? thuoctinh) 
        {
            var data = await _repo.FilterAsync(query, loai, maxPrice, sort, thuoctinh);

            // Lưu lại mã loại để View có thể highlight menu (nếu cần)
            //ViewBag.Loai = loai;

            return View(data);
        }

        public async Task<IActionResult> Search(string query = "")
        {
            var data = await _repo.GetAllAsync(query);
            return View(data); // View Search.cshtml
        }

        public async Task<IActionResult> Detail(string id)
        {
            if (string.IsNullOrEmpty(id)) return RedirectToAction("Index");
            var data = await _repo.GetDetailAsync(id);
            if (data == null) return NotFound();
            return View(data);
        }
    }
}