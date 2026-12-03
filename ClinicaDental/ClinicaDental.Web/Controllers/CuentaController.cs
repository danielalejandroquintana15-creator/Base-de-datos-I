using System.Security.Claims;
using ClinicaDental.Negocio;
using ClinicaDental.Web.Infraestructura;
using ClinicaDental.Web.Models;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ClinicaDental.Web.Controllers;

/// <summary>Login, cambio obligatorio de clave temporal y recuperación por correo.</summary>
public class CuentaController : BaseController
{
    private readonly SeguridadBLL _seg;
    public CuentaController(SeguridadBLL seg) => _seg = seg;

    [AllowAnonymous]
    public IActionResult Login(string? returnUrl = null)
    {
        if (User.Identity?.IsAuthenticated == true) return RedirectToAction("Index", "Home");
        return View(new LoginVM { ReturnUrl = returnUrl });
    }

    [HttpPost, AllowAnonymous]
    public async Task<IActionResult> Login(LoginVM vm)
    {
        if (!ModelState.IsValid) return View(vm);
        var r = _seg.Login(vm.Usuario, vm.Clave);
        if (!r.Ok || r.Usuario == null)
        {
            ModelState.AddModelError("", r.Mensaje);
            return View(vm);
        }
        await IniciarSesion(r.Usuario, r.DebeCambiarClave);
        if (r.DebeCambiarClave) return RedirectToAction(nameof(CambiarClave));
        if (!string.IsNullOrEmpty(vm.ReturnUrl) && Url.IsLocalUrl(vm.ReturnUrl)) return Redirect(vm.ReturnUrl);
        return RedirectToAction("Index", "Home");
    }

    private async Task IniciarSesion(ClinicaDental.Entidades.Usuario u, bool debeCambiar)
    {
        var claims = new List<Claim>
        {
            new(ClaimTypes.NameIdentifier, u.Id_Usuario.ToString()),
            new(ClaimTypes.Name, u.Nombre_Usuario),
            new(ClaimTypes.Email, u.Email),
            new(ClaimTypes.Role, u.Nombre_Rol),
            new(Claims.NombreCompleto, u.NombreCompleto),
            new(Claims.DebeCambiarClave, debeCambiar ? "1" : "0")
        };
        var identidad = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);
        await HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, new ClaimsPrincipal(identidad));
    }

    [Authorize]
    public IActionResult CambiarClave()
        => View(new CambiarClaveVM { Obligatorio = User.FindFirst(Claims.DebeCambiarClave)?.Value == "1" });

    [HttpPost, Authorize]
    public async Task<IActionResult> CambiarClave(CambiarClaveVM vm)
    {
        vm.Obligatorio = User.FindFirst(Claims.DebeCambiarClave)?.Value == "1";
        if (!ModelState.IsValid) return View(vm);
        var r = _seg.CambiarClave(IdUsuario, vm.ClaveActual, vm.ClaveNueva, vm.Confirmacion);
        if (!r.Ok) { ModelState.AddModelError("", r.Mensaje); return View(vm); }

        // volver a firmar la cookie sin la marca de "debe cambiar clave"
        var u = HttpContext.RequestServices.GetRequiredService<ClinicaDental.Datos.UsuarioDAL>().ObtenerPorId(IdUsuario)!;
        await IniciarSesion(u, false);
        Ok(r.Mensaje);
        return RedirectToAction("Index", "Home");
    }

    [AllowAnonymous]
    public IActionResult OlvideClave() => View(new OlvideClaveVM());

    [HttpPost, AllowAnonymous]
    public async Task<IActionResult> OlvideClave(OlvideClaveVM vm)
    {
        if (!ModelState.IsValid) return View(vm);
        var r = await _seg.SolicitarRecuperacionAsync(vm.Email,
            token => Url.Action(nameof(Restablecer), "Cuenta", new { token }, Request.Scheme)!);
        if (!r.Ok) { ModelState.AddModelError("", r.Mensaje); return View(vm); }
        ViewBag.Enviado = r.Mensaje;
        return View(vm);
    }

    [AllowAnonymous]
    public IActionResult Restablecer(string token)
    {
        var u = _seg.ValidarToken(token);
        if (u == null) { Error("El enlace no es válido o ya venció. Solicite uno nuevo."); return RedirectToAction(nameof(OlvideClave)); }
        return View(new RestablecerVM { Token = token, NombreUsuario = u.Nombre_Usuario });
    }

    [HttpPost, AllowAnonymous]
    public IActionResult Restablecer(RestablecerVM vm)
    {
        if (!ModelState.IsValid) return View(vm);
        var r = _seg.RestablecerConToken(vm.Token, vm.ClaveNueva, vm.Confirmacion);
        if (!r.Ok) { ModelState.AddModelError("", r.Mensaje); return View(vm); }
        Ok("Contraseña restablecida. Ya puede ingresar con su nueva contraseña.");
        return RedirectToAction(nameof(Login));
    }

    public async Task<IActionResult> Salir()
    {
        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        return RedirectToAction(nameof(Login));
    }

    [AllowAnonymous]
    public IActionResult AccesoDenegado() => View();
}
