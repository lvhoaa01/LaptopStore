using Microsoft.AspNetCore.Authentication.Cookies;
using QLBH_LeVanHoa1_65131052.DAL;
using QLBH_LeVanHoa1_65131052.Helpers;

var builder = WebApplication.CreateBuilder(args);

// 1. Add services to the container.
builder.Services.AddControllersWithViews();

// 2. Cấu hình Session (Cho Giỏ hàng)
builder.Services.AddDistributedMemoryCache();
builder.Services.AddSession(options =>
{
    options.IdleTimeout = TimeSpan.FromMinutes(30);
    options.Cookie.HttpOnly = true;
    options.Cookie.IsEssential = true;
});

// 3. Đăng ký AutoMapper
builder.Services.AddAutoMapper(typeof(AutoMapperProfile));

// 4. Đăng ký Dapper Repositories (DI)
builder.Services.AddScoped<HangHoaRepository>();
builder.Services.AddScoped<LoaiSpRepository>();
builder.Services.AddScoped<KhachHangRepository>();
builder.Services.AddScoped<NhanVienRepository>();
builder.Services.AddScoped<ThuocTinhRepository>();
builder.Services.AddScoped<DonHangRepository>();



builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
    .AddCookie(options =>
    {
        options.LoginPath = "/KhachHang/DangNhap"; // Nếu chưa đăng nhập thì tự chuyển về đây
        options.AccessDeniedPath = "/AccessDenied"; // Nếu không đủ quyền (VD: Khách vào trang Admin)
    });
var app = builder.Build();

// Configure the HTTP request pipeline.
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();

app.UseRouting();

app.UseSession(); // <--- Kích hoạt Session

app.UseAuthorization();

app.MapControllerRoute(
    name: "areas",
    pattern: "{area:exists}/{controller=Home}/{action=Index}/{id?}");

// Route mặc định cho Khách hàng
app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");
app.Run();