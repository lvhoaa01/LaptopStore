namespace QLBH_LeVanHoa1_65131052.Helpers
{
    public class MyUtil
    {
        public static string UploadHinh(IFormFile Hinh, string folder)
        {
            try
            {
                // 1. Xác định đường dẫn thư mục chứa ảnh
                var folderPath = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot", "Hinh", folder);

                // 2. Kiểm tra nếu thư mục chưa có thì tạo mới (Quan trọng!)
                if (!Directory.Exists(folderPath))
                {
                    Directory.CreateDirectory(folderPath);
                }

                // 3. Tạo đường dẫn file đầy đủ
                // Có thể thêm Guid để tránh trùng tên: var fileName = Guid.NewGuid() + Path.GetExtension(Hinh.FileName);
                // Nhưng ở đây giữ nguyên tên file gốc theo yêu cầu của bạn
                var fullPath = Path.Combine(folderPath, Hinh.FileName);

                // 4. Lưu file (Dùng FileMode.Create để GHI ĐÈ nếu file đã có)
                using (var myfile = new FileStream(fullPath, FileMode.Create))
                {
                    Hinh.CopyTo(myfile);
                }

                return Hinh.FileName;
            }
            catch (Exception ex)
            {
                // Ghi log lỗi nếu cần: Console.WriteLine(ex.Message);
                return string.Empty;
            }
        }
    }
}