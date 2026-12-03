using System.Globalization;
using ClinicaDental.Datos;
using ClinicaDental.Negocio;
using ClinicaDental.Web.Infraestructura;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Localization;

var builder = WebApplication.CreateBuilder(args);

// ---------- Capa de datos (ADO.NET + procedimientos almacenados) ----------
var cadena = builder.Configuration.GetConnectionString("ClinicaDB")
             ?? throw new InvalidOperationException("Falta la cadena de conexión 'ClinicaDB' en appsettings.json");
builder.Services.AddSingleton(new Conexion(cadena));
builder.Services.AddScoped<UsuarioDAL>();
builder.Services.AddScoped<CatalogoDAL>();
builder.Services.AddScoped<HorarioDAL>();
builder.Services.AddScoped<PacienteDAL>();
builder.Services.AddScoped<CitaDAL>();
builder.Services.AddScoped<ConsultaDAL>();
builder.Services.AddScoped<PagoDAL>();

// ---------- Capa de negocio ----------
var smtp = builder.Configuration.GetSection("Smtp").Get<SmtpConfig>() ?? new SmtpConfig();
builder.Services.AddSingleton(smtp);
builder.Services.AddSingleton<IEmailService, SmtpEmailService>();
builder.Services.AddScoped<SeguridadBLL>();
builder.Services.AddScoped<UsuarioBLL>();
builder.Services.AddScoped<CatalogoBLL>();
builder.Services.AddScoped<PacienteBLL>();
builder.Services.AddScoped<CitaBLL>();
builder.Services.AddScoped<ConsultaBLL>();
builder.Services.AddScoped<CobroBLL>();

// ---------- Presentación (MVC) + autenticación por cookies con roles ----------
builder.Services.AddControllersWithViews(o =>
{
    o.Filters.Add<ForzarCambioClaveFilter>();   // obliga a cambiar la clave temporal
    o.Filters.Add(new Microsoft.AspNetCore.Mvc.AutoValidateAntiforgeryTokenAttribute());
});
builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
    .AddCookie(o =>
    {
        o.LoginPath = "/Cuenta/Login";
        o.LogoutPath = "/Cuenta/Salir";
        o.AccessDeniedPath = "/Cuenta/AccesoDenegado";
        o.ExpireTimeSpan = TimeSpan.FromHours(8);
        o.SlidingExpiration = true;
        o.Cookie.Name = "ClinicaDental.Auth";
        o.Cookie.HttpOnly = true;
    });
builder.Services.AddAuthorization();
builder.Services.AddAntiforgery(o => o.HeaderName = "RequestVerificationToken");

var app = builder.Build();

// Cultura español (Bolivia) pero con punto decimal para que los montos se lean/guarden igual en formularios.
var cultura = (CultureInfo)CultureInfo.GetCultureInfo("es-BO").Clone();
cultura.NumberFormat.NumberDecimalSeparator = ".";
cultura.NumberFormat.NumberGroupSeparator = ",";
cultura.NumberFormat.CurrencyDecimalSeparator = ".";
cultura.NumberFormat.CurrencyGroupSeparator = ",";
cultura.NumberFormat.CurrencySymbol = "Bs";
cultura.DateTimeFormat.ShortDatePattern = "dd/MM/yyyy";
app.UseRequestLocalization(new RequestLocalizationOptions
{
    DefaultRequestCulture = new RequestCulture(cultura),
    SupportedCultures = new[] { cultura },
    SupportedUICultures = new[] { cultura },
    RequestCultureProviders = new List<IRequestCultureProvider>()
});

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();
app.UseRouting();
app.UseAuthentication();
app.UseAuthorization();

app.MapControllerRoute(name: "default", pattern: "{controller=Home}/{action=Index}/{id?}");

app.Run();
