using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using QLBH_LeVanHoa1_65131052.DAL;
using QLBH_LeVanHoa1_65131052.Helpers;
using QLBH_LeVanHoa1_65131052.Models;

namespace QLBH_LeVanHoa1_65131052.Areas.Admin.Controllers
{
    [Area("Admin")]
    //[Route("Admin/[controller]/[action]")]
    public class SanPhamController : Controller
    {
        private readonly HangHoaRepository _repo;

        public SanPhamController(HangHoaRepository repo)
        {
            _repo = repo;
        }

        // Helper: Load danh sách cho Dropdown
        private async Task LoadViewBags()
        {
            ViewBag.LoaiSP = new SelectList(await _repo.GetDropdownDataAsync("dbo.LoaiSP_GetAll"), "MaLoai", "TenLoai");
            ViewBag.NhaCC = new SelectList(await _repo.GetDropdownDataAsync("dbo.NhaCC_GetAll"), "MaNCC", "TenNCC");
            ViewBag.HangSX = new SelectList(await _repo.GetDropdownDataAsync("dbo.HangSX_GetAll"), "MaHSX", "TenHSX");
            ViewBag.DonViTinh = new SelectList(await _repo.GetDropdownDataAsync("dbo.DonViTinh_GetAll"), "MaDVT", "TenDVT");
            ViewBag.TrangThai = new SelectList(await _repo.GetDropdownDataAsync("dbo.TrangThaiSP_GetAll"), "MaTTSP", "TenTTSP");
        }

        // 1. INDEX: Tìm kiếm + Danh sách
        public async Task<IActionResult> Index(string search = "")
        {
            var data = await _repo.GetAllAsync(search);
            ViewBag.Search = search;
            return View(data);
        }

        // 2. DETAIL: Xem chi tiết
        public async Task<IActionResult> Detail(string id)
        {
            var item = await _repo.GetDetailAsync(id);
            if (item == null) return NotFound();
            return View(item);
        }

        // 3. CREATE: Thêm mới
        [HttpGet]
        public async Task<IActionResult> Create()
        {
            await LoadViewBags();
            return View();
        }

        [HttpPost]
        public async Task<IActionResult> Create(SanPham model, IFormFile? Hinh)
        {
            // FIX LỖI: Bỏ qua kiểm tra MaSP vì Stored Procedure sẽ tự sinh
            ModelState.Remove("MaSP");

            if (ModelState.IsValid)
            {
                // Upload hình nếu có
                if (Hinh != null)
                {
                    model.AnhSP = MyUtil.UploadHinh(Hinh, "HangHoa");
                }

                await _repo.CreateAsync(model);
                TempData["Message"] = "Thêm sản phẩm thành công!";
                return RedirectToAction("Index");
            }

            // Nếu lỗi validation, load lại dropdown để không bị lỗi View
            await LoadViewBags();
            return View(model);
        }

        // 4. EDIT: Chỉnh sửa
        [HttpGet]
        public async Task<IActionResult> Edit(string id)
        {
            var item = await _repo.GetByIdForEditAsync(id);
            if (item == null) return NotFound();

            await LoadViewBags();
            return View(item);
        }

        [HttpPost]
        public async Task<IActionResult> Edit(SanPham model, IFormFile? Hinh)
        {
            if (ModelState.IsValid)
            {
                if (Hinh != null)
                {
                    // Upload ảnh mới
                    string newImage = MyUtil.UploadHinh(Hinh, "HangHoa");

                    // Chỉ cập nhật nếu upload thành công (có tên file trả về)
                    if (!string.IsNullOrEmpty(newImage))
                    {
                        model.AnhSP = newImage;
                    }
                }

                // Nếu Hinh == null (không chọn ảnh mới), model.AnhSP đã có giá trị từ input hidden, giữ nguyên ảnh cũ.

                await _repo.UpdateAsync(model);
                TempData["Message"] = "Cập nhật thành công!";
                return RedirectToAction("Index");
            }

            await LoadViewBags();
            return View(model);
        }

        // 5. DELETE: Xóa (Dùng POST cho an toàn)
        [HttpPost]
        public async Task<IActionResult> DeletePost(string id)
        {
            await _repo.DeleteAsync(id);
            TempData["Message"] = "Đã xóa sản phẩm!";
            return RedirectToAction("Index");
        }
    }
}