using System.Diagnostics;
using ClinicaDental.Entidades;
using ClinicaDental.Negocio;
using ClinicaDental.Web.Infraestructura;
using ClinicaDental.Web.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ClinicaDental.Web.Controllers;

[Authorize]
public class HomeController : BaseController
{
    private readonly CitaBLL _citas;
    private readonly ConsultaBLL _consultas;
    public HomeController(CitaBLL citas, ConsultaBLL consultas) { _citas = citas; _consultas = consultas; }

    public IActionResult Index()
    {
        if (User.IsInRole(Roles.Odontologo)) return RedirectToAction("Agenda", "Atencion");
        ViewBag.Resumen = _citas.Resumen();
        var hoy = _citas.Listar(DateTime.Today, DateTime.Today);
        return View(hoy);
    }

    [AllowAnonymous]
    [ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
    public IActionResult Error() => View(new ErrorViewModel { RequestId = Activity.Current?.Id ?? HttpContext.TraceIdentifier });
}
