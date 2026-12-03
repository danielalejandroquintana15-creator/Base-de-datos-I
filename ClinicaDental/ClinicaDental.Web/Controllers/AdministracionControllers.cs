using ClinicaDental.Entidades;
using ClinicaDental.Negocio;
using ClinicaDental.Web.Infraestructura;
using ClinicaDental.Web.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ClinicaDental.Web.Controllers;

/* ======================= USUARIOS ======================= */
[Authorize(Roles = Roles.Administrador)]
public class UsuariosController : BaseController
{
    private readonly UsuarioBLL _bll;
    private readonly CatalogoBLL _cat;
    public UsuariosController(UsuarioBLL bll, CatalogoBLL cat) { _bll = bll; _cat = cat; }

    public IActionResult Index(string? buscar) { ViewBag.Buscar = buscar; return View(_bll.Listar(buscar)); }

    private UsuarioVM Vm(Usuario u, List<int>? esp = null) => new()
    {
        Usuario = u, Especialidades = esp ?? u.IdsEspecialidades,
        Roles = _bll.ListarRoles(), TodasEspecialidades = _cat.Especialidades(true)
    };

    public IActionResult Crear() => View("Formulario", Vm(new Usuario()));

    [HttpPost]
    public async Task<IActionResult> Crear(UsuarioVM vm)
    {
        var r = await _bll.CrearAsync(vm.Usuario, vm.Especialidades, UrlLogin);
        if (!r.Ok) { Error(r.Mensaje); return View("Formulario", Vm(vm.Usuario, vm.Especialidades)); }
        Ok(r.Mensaje);
        return RedirectToAction(nameof(Index));
    }

    public IActionResult Editar(int id)
    {
        var u = _bll.Obtener(id);
        return u == null ? NotFound() : View("Formulario", Vm(u));
    }

    [HttpPost]
    public IActionResult Editar(UsuarioVM vm)
    {
        var r = _bll.Actualizar(vm.Usuario, vm.Especialidades);
        if (!r.Ok) { Error(r.Mensaje); var u = _bll.Obtener(vm.Usuario.Id_Usuario) ?? vm.Usuario; vm.Usuario.Nombre_Usuario = u.Nombre_Usuario; return View("Formulario", Vm(vm.Usuario, vm.Especialidades)); }
        Ok(r.Mensaje);
        return RedirectToAction(nameof(Index));
    }

    [HttpPost]
    public async Task<IActionResult> RestablecerClave(int id)
    {
        Mostrar(await _bll.RestablecerClaveAsync(id, UrlLogin));
        return RedirectToAction(nameof(Index));
    }
}

/* ======================= ESPECIALIDADES ======================= */
[Authorize(Roles = Roles.Administrador)]
public class EspecialidadesController : BaseController
{
    private readonly CatalogoBLL _cat;
    public EspecialidadesController(CatalogoBLL cat) => _cat = cat;
    public IActionResult Index() => View(_cat.Especialidades());
    public IActionResult Formulario(int id = 0) => View(id == 0 ? new Especialidad { Costo_Consulta = 100 } : _cat.Especialidad(id));
    [HttpPost]
    public IActionResult Formulario(Especialidad e)
    {
        var r = _cat.GuardarEspecialidad(e);
        if (!r.Ok) { Error(r.Mensaje); return View(e); }
        Ok(r.Mensaje); return RedirectToAction(nameof(Index));
    }
}

/* ======================= TRATAMIENTOS ======================= */
[Authorize(Roles = Roles.Administrador)]
public class TratamientosController : BaseController
{
    private readonly CatalogoBLL _cat;
    public TratamientosController(CatalogoBLL cat) => _cat = cat;
    public IActionResult Index(int? idEspecialidad)
    {
        ViewBag.Especialidades = _cat.Especialidades();
        ViewBag.IdEspecialidad = idEspecialidad;
        return View(_cat.Tratamientos(idEspecialidad));
    }
    public IActionResult Formulario(int id = 0)
    {
        ViewBag.Especialidades = _cat.Especialidades();
        return View(id == 0 ? new Tratamiento() : _cat.Tratamiento(id));
    }
    [HttpPost]
    public IActionResult Formulario(Tratamiento t)
    {
        // el precio es obligatorio: si viene vacío o no es un número, no se toma como 0
        var r = ModelState.TryGetValue(nameof(Tratamiento.Costo), out var ec) && ec.Errors.Count > 0
            ? Resultado.Error("Ingrese el precio del tratamiento (número entre 0 y 100,000).")
            : _cat.GuardarTratamiento(t);
        if (!r.Ok) { Error(r.Mensaje); ViewBag.Especialidades = _cat.Especialidades(); return View(t); }
        Ok(r.Mensaje); return RedirectToAction(nameof(Index));
    }
}

/* ======================= CONSULTORIOS ======================= */
[Authorize(Roles = Roles.Administrador)]
public class ConsultoriosController : BaseController
{
    private readonly CatalogoBLL _cat;
    public ConsultoriosController(CatalogoBLL cat) => _cat = cat;
    public IActionResult Index() => View(_cat.Consultorios());
    public IActionResult Formulario(int id = 0) => View(id == 0 ? new Consultorio() : _cat.Consultorio(id));
    [HttpPost]
    public IActionResult Formulario(Consultorio c)
    {
        var r = _cat.GuardarConsultorio(c);
        if (!r.Ok) { Error(r.Mensaje); return View(c); }
        Ok(r.Mensaje); return RedirectToAction(nameof(Index));
    }
}

/* ======================= MÉTODOS DE PAGO ======================= */
[Authorize(Roles = Roles.Administrador)]
public class MetodosPagoController : BaseController
{
    private readonly CatalogoBLL _cat;
    public MetodosPagoController(CatalogoBLL cat) => _cat = cat;
    public IActionResult Index() => View(_cat.MetodosPago());
    public IActionResult Formulario(int id = 0) => View(id == 0 ? new MetodoPago() : _cat.MetodoPago(id));
    [HttpPost]
    public IActionResult Formulario(MetodoPago m)
    {
        var r = _cat.GuardarMetodoPago(m);
        if (!r.Ok) { Error(r.Mensaje); return View(m); }
        Ok(r.Mensaje); return RedirectToAction(nameof(Index));
    }
}

/* ======================= DIAGNÓSTICOS ======================= */
[Authorize(Roles = Roles.Administrador)]
public class DiagnosticosController : BaseController
{
    private readonly CatalogoBLL _cat;
    public DiagnosticosController(CatalogoBLL cat) => _cat = cat;
    public IActionResult Index() => View(_cat.Diagnosticos());
    public IActionResult Formulario(int id = 0) => View(id == 0 ? new Diagnostico() : _cat.Diagnosticos().FirstOrDefault(d => d.Id_Diagnostico == id));
    [HttpPost]
    public IActionResult Formulario(Diagnostico d)
    {
        var r = _cat.GuardarDiagnostico(d);
        if (!r.Ok) { Error(r.Mensaje); return View(d); }
        Ok(r.Mensaje); return RedirectToAction(nameof(Index));
    }
}

/* ======================= HORARIOS DE ODONTÓLOGOS ======================= */
[Authorize(Roles = Roles.Administrador)]
public class HorariosController : BaseController
{
    private readonly CatalogoBLL _cat;
    public HorariosController(CatalogoBLL cat) => _cat = cat;
    public IActionResult Index(int? idOdontologo)
    {
        ViewBag.Odontologos = _cat.Odontologos();
        ViewBag.IdOdontologo = idOdontologo;
        return View(_cat.Horarios(idOdontologo));
    }
    public IActionResult Formulario(int id = 0, int? idOdontologo = null)
    {
        ViewBag.Odontologos = _cat.Odontologos();
        return View(id == 0 ? new HorarioOdontologo { Id_Usuario = idOdontologo ?? 0 } : _cat.Horario(id));
    }
    [HttpPost]
    public IActionResult Formulario(HorarioOdontologo h, List<byte>? dias)
    {
        // Al crear se pueden marcar varios días a la vez (mismo horario de lunes a viernes, por ejemplo)
        var lista = h.Id_Horario == 0 && dias != null && dias.Count > 0 ? dias : new List<byte> { h.Dia_Semana };
        var errores = new List<string>();
        foreach (var d in lista)
        {
            h.Dia_Semana = d;
            var r = _cat.GuardarHorario(h);
            if (!r.Ok) errores.Add($"{h.DiaTexto}: {r.Mensaje}");
        }
        if (errores.Count > 0 && errores.Count == lista.Count)
        {
            Error(string.Join(" ", errores)); ViewBag.Odontologos = _cat.Odontologos(); return View(h);
        }
        if (errores.Count > 0) Error("Algunos días no se guardaron: " + string.Join(" ", errores));
        else Ok("Horario guardado.");
        return RedirectToAction(nameof(Index), new { idOdontologo = h.Id_Usuario });
    }
    [HttpPost]
    public IActionResult Eliminar(int id, int? idOdontologo)
    {
        Mostrar(_cat.EliminarHorario(id));
        return RedirectToAction(nameof(Index), new { idOdontologo });
    }
}
