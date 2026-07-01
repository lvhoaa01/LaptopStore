using Microsoft.AspNetCore.Mvc;
using QLBH_LeVanHoa1_65131052.DAL;

namespace QLBH_LeVanHoa1_65131052.ViewComponents
{
    public class MenuThuocTinhViewComponent : ViewComponent
    {
        private readonly ThuocTinhRepository _repo;

        public MenuThuocTinhViewComponent(ThuocTinhRepository repo)
        {
            _repo = repo;
        }

        public async Task<IViewComponentResult> InvokeAsync()
        {
            var data = await _repo.GetFiltersAsync();
            return View(data);
        }
    }
}