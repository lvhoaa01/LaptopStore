using Microsoft.AspNetCore.Mvc;
using QLBH_LeVanHoa1_65131052.DAL;

namespace QLBH_LeVanHoa1_65131052.ViewComponents
{
    public class MenuLoaiViewComponent : ViewComponent
    {
        private readonly LoaiSpRepository _repo;
        public MenuLoaiViewComponent(LoaiSpRepository repo) => _repo = repo;

        public async Task<IViewComponentResult> InvokeAsync()
        {
            var data = await _repo.GetMenuLoaiAsync();
            return View(data); // Mặc định tìm Views/Shared/Components/MenuLoai/Default.cshtml
        }
    }
}