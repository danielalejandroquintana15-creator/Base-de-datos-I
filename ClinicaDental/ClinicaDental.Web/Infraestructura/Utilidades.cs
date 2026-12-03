using System.Security.Claims;
using ClinicaDental.Entidades;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;

namespace ClinicaDental.Web.Infraestructura;

public static class Claims
{
    public const string DebeCambiarClave = "DebeCambiarClave";
    public const string NombreCompleto = "NombreCompleto";

    public static int IdUsuario(this ClaimsPrincipal u) => int.TryParse(u.FindFirstValue(ClaimTypes.NameIdentifier), out var id) ? id : 0;
    public static string NombreVisible(this ClaimsPrincipal u) => u.FindFirstValue(NombreCompleto) ?? u.Identity?.Name ?? "";
    public static string Rol(this ClaimsPrincipal u) => u.FindFirstValue(ClaimTypes.Role) ?? "";
}

/// <summary>Si el usuario ingresó con una clave Temporal/Expirada, solo puede usar el controlador Cuenta hasta cambiarla.</summary>
public class ForzarCambioClaveFilter : IActionFilter
{
    public void OnActionExecuting(ActionExecutingContext ctx)
    {
        var user = ctx.HttpContext.User;
        if (user.Identity?.IsAuthenticated != true) return;
        if (user.FindFirst(Claims.DebeCambiarClave)?.Value != "1") return;
        var controlador = ctx.RouteData.Values["controller"]?.ToString();
        if (string.Equals(controlador, "Cuenta", StringComparison.OrdinalIgnoreCase)) return;
        ctx.Result = new RedirectToActionResult("CambiarClave", "Cuenta", null);
    }
    public void OnActionExecuted(ActionExecutedContext ctx) { }
}

public abstract class BaseController : Controller
{
    protected void Ok(string msg) => TempData["Ok"] = msg;
    protected void Error(string msg) => TempData["Error"] = msg;
    protected void Mostrar(Resultado r) { if (r.Ok) Ok(r.Mensaje); else Error(r.Mensaje); }
    protected int IdUsuario => User.IdUsuario();
    protected string UrlLogin => Url.Action("Login", "Cuenta", null, Request.Scheme) ?? "/";
}

public static class Formatos
{
    public static string Bs(this decimal v) => "Bs " + v.ToString("N2");
    public static string Hm(this TimeSpan t) => t.ToString(@"hh\:mm");
    public static string Hm(this TimeSpan? t) => t?.ToString(@"hh\:mm") ?? "";
    public static string Fecha(this DateTime d) => d.ToString("dd/MM/yyyy");
    public static string Fecha(this DateTime? d) => d?.ToString("dd/MM/yyyy") ?? "";
    public static string ClaseEstado(string? estado) => estado switch
    {
        "Pendiente" => "bg-warning text-dark",
        "Finalizada" => "bg-success",
        "Cancelada" => "bg-secondary",
        "No asistió" => "bg-danger",
        "En curso" => "bg-info text-dark",
        "Pagado" => "bg-success",
        "Activo" or "Disponible" or "Activa" => "bg-success",
        "Inactivo" or "Inactiva" => "bg-secondary",
        "Temporal" => "bg-info text-dark",
        "Bloqueada" or "Mantenimiento" => "bg-danger",
        _ => "bg-light text-dark"
    };
}
