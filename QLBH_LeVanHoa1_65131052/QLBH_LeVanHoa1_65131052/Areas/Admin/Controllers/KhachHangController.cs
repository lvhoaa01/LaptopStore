using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using QLBH_LeVanHoa1_65131052.DAL;
using QLBH_LeVanHoa1_65131052.ViewModels;

namespace QLBH_LeVanHoa1_65131052.Areas.Admin.Controllers
{
    [Area("Admin")]
    [Authorize(Roles = "Admin")]
    public class KhachHangController : Controller
    {
        private readonly KhachHangRepository _repo;

        public KhachHangController(KhachHangRepository repo)
        {
            _repo = repo;
        }

        // 1. DANH SÁCH
        public async Task<IActionResult> Index(string search = "")
        {
            var data = await _repo.GetAllAdminAsync(search);
            ViewBag.Search = search;
            return View(data);
        }

        // 2. THÊM MỚI
        [HttpGet]
        public IActionResult Create()
        {
            return View();
        }

        [HttpPost]
        public async Task<IActionResult> Create(KhachHangVM model, IFormFile? HinhAnh)
        {
            if (ModelState.IsValid)
            {
                if (HinhAnh != null)
                {
                    var fileName = DateTime.Now.Ticks + Path.GetExtension(HinhAnh.FileName);
                    var filePath = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot/Hinh/KhachHang", fileName);
                    using (var stream = new FileStream(filePath, FileMode.Create))
                    {
                        await HinhAnh.CopyToAsync(stream);
                    }
                    model.AnhKH = fileName;
                }

                if (model.MaXa == 0) model.MaXa = 1; // Mặc định xã 1 nếu chưa chọn

                await _repo.CreateAsync(model);
                return RedirectToAction("Index");
            }
            return View(model);
        }

        // 3. CẬP NHẬT
        [HttpGet]
        public async Task<IActionResult> Edit(string id)
        {
            var item = await _repo.GetByIdAsync(id);
            if (item == null) return NotFound();
            return View(item);
        }

        [HttpPost]
        public async Task<IActionResult> Edit(KhachHangVM model, IFormFile? HinhAnh)
        {
            if (ModelState.IsValid)
            {
                // Xử lý ảnh: Nếu có ảnh mới -> upload, Nếu không -> gán null (để SQL giữ ảnh cũ)
                if (HinhAnh != null)
                {
                    var fileName = DateTime.Now.Ticks + Path.GetExtension(HinhAnh.FileName);
                    var filePath = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot/Hinh/KhachHang", fileName);
                    using (var stream = new FileStream(filePath, FileMode.Create))
                    {
                        await HinhAnh.CopyToAsync(stream);
                    }
                    model.AnhKH = fileName;
                }
                else
                {
                    model.AnhKH = null;
                }

                // Xử lý mật khẩu: Nếu trống -> Lấy lại mật khẩu cũ
                if (string.IsNullOrEmpty(model.MatKhau))
                {
                    var oldItem = await _repo.GetByIdAsync(model.MaKH);
                    model.MatKhau = oldItem.MatKhau;
                }

                if (model.MaXa == 0) model.MaXa = 1;

                await _repo.UpdateAsync(model);
                return RedirectToAction("Index");
            }
            return View(model);
        }

        // 4. XÓA
        public async Task<IActionResult> Delete(string id)
        {
            await _repo.DeleteAsync(id);
            return RedirectToAction("Index");
        }
    }
}