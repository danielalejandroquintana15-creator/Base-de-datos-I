using ClinicaDental.Entidades;
using ClinicaDental.Negocio;
using ClinicaDental.Web.Infraestructura;
using ClinicaDental.Web.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ClinicaDental.Web.Controllers;

/* ======================= PACIENTES ======================= */
[Authorize(Roles = Roles.Administrador + "," + Roles.Secretaria + "," + Roles.Odontologo)]
public class PacientesController : BaseController
{
    private readonly PacienteBLL _bll;
    private readonly CitaBLL _citas;
    private readonly CobroBLL _cobros;
    public PacientesController(PacienteBLL bll, CitaBLL citas, CobroBLL cobros) { _bll = bll; _citas = citas; _cobros = cobros; }

    public IActionResult Index(string? buscar) { ViewBag.Buscar = buscar; return View(_bll.Listar(buscar)); }

    [Authorize(Roles = Roles.Administrador + "," + Roles.Secretaria)]
    public IActionResult Formulario(int id = 0) => View(id == 0 ? new Paciente() : _bll.Obtener(id));

    [HttpPost, Authorize(Roles = Roles.Administrador + "," + Roles.Secretaria)]
    public IActionResult Formulario(Paciente p, bool reservar = false)
    {
        var r = _bll.Guardar(p);
        if (!r.Ok) { Error(r.Mensaje); return View(p); }
        Ok(r.Mensaje);
        return reservar ? RedirectToAction("Reservar", "Citas", new { idPaciente = r.Id }) : RedirectToAction(nameof(Index));
    }

    /// <summary>Historial clínico: consultas, diagnósticos, tratamientos por pieza y odontograma histórico.</summary>
    public IActionResult Historial(int id)
    {
        var h = _bll.Historial(id);
        if (h.Paciente.Id_Paciente == 0) return NotFound();
        ViewBag.Citas = _citas.Listar(null, null, idPaciente: id);
        return View(h);
    }

    /// <summary>Estado de cuenta: cada consulta con total/pagado/saldo, cada pago y el saldo pendiente total.</summary>
    [Authorize(Roles = Roles.Administrador + "," + Roles.Secretaria)]
    public IActionResult EstadoCuenta(int id)
    {
        var ec = _cobros.EstadoCuenta(id);
        if (ec.Paciente.Id_Paciente == 0) return NotFound();
        return View(ec);
    }

    /// <summary>Búsqueda para el autocompletado al reservar (incluye el saldo pendiente para avisar de deudas).</summary>
    [HttpGet]
    public IActionResult Buscar(string q)
        => Json(_bll.Listar(q).Take(15).Select(p => new { id = p.Id_Paciente, texto = $"{p.NombreCompleto} - CI {p.CI_NIT}", telefono = p.Telefono, saldo = p.Saldo_Pendiente }));
}

/* ======================= CITAS ======================= */
[Authorize(Roles = Roles.Administrador + "," + Roles.Secretaria)]
public class CitasController : BaseController
{
    private readonly CitaBLL _bll;
    private readonly CatalogoBLL _cat;
    private readonly PacienteBLL _pac;
    public CitasController(CitaBLL bll, CatalogoBLL cat, PacienteBLL pac) { _bll = bll; _cat = cat; _pac = pac; }

    /// <summary>Agenda con filtros.</summary>
    public IActionResult Index(AgendaVM f)
    {
        if (f.Hasta < f.Desde) f.Hasta = f.Desde;
        f.Citas = _bll.Listar(f.Desde, f.Hasta, f.Id_Odontologo, f.Estado, f.Buscar);
        f.Odontologos = _cat.Odontologos();
        return View(f);
    }

    public IActionResult Reservar(int? idPaciente)
    {
        var vm = new ReservarCitaVM { Especialidades = _cat.Especialidades(true) };
        if (idPaciente.HasValue && _pac.Obtener(idPaciente.Value) is { } p)
        { vm.Id_Paciente = p.Id_Paciente; vm.PacienteTexto = $"{p.NombreCompleto} - CI {p.CI_NIT}"; vm.SaldoPaciente = p.Saldo_Pendiente; }
        return View(vm);
    }

    [HttpPost]
    public IActionResult Reservar(ReservarCitaVM vm)
    {
        TimeSpan.TryParse(vm.Hora, out var hora);
        var r = _bll.Reservar(new Cita
        {
            Id_Paciente = vm.Id_Paciente, Id_Especialidad = vm.Id_Especialidad, Id_Odontologo = vm.Id_Odontologo,
            Id_Consultorio = vm.Id_Consultorio, Fecha = vm.Fecha, Hora = hora, Motivo = vm.Motivo, Id_Usuario_Registro = IdUsuario
        }, vm.Turnos_Adicionales, vm.Motivo_Adicional);
        if (!r.Ok)
        {
            Error(r.Mensaje);
            vm.Especialidades = _cat.Especialidades(true);
            if (_pac.Obtener(vm.Id_Paciente) is { } p) vm.SaldoPaciente = p.Saldo_Pendiente;
            return View(vm);
        }
        Ok(r.Mensaje);
        return RedirectToAction(nameof(Index), new { Desde = vm.Fecha.ToString("yyyy-MM-dd"), Hasta = vm.Fecha.ToString("yyyy-MM-dd") });
    }

    public IActionResult Reprogramar(int id)
    {
        var c = _bll.Obtener(id);
        if (c == null) return NotFound();
        if (c.Estado != EstadosCita.Pendiente) { Error("Solo se pueden reprogramar citas pendientes."); return RedirectToAction(nameof(Index)); }
        if (c.EsTurnoAdicional) { Error($"Es un turno adicional: reprograme la cita original #{c.Id_Cita_Principal}."); return RedirectToAction(nameof(Index)); }
        return View("Reservar", new ReservarCitaVM
        {
            Id_Cita_Reprogramar = id, CitaOriginal = c, Id_Paciente = c.Id_Paciente, PacienteTexto = $"{c.Paciente} - CI {c.CI_NIT}",
            Id_Especialidad = c.Id_Especialidad, Id_Odontologo = c.Id_Odontologo, Fecha = c.Fecha, Motivo = c.Motivo,
            Turnos_Adicionales = c.Turnos_Adicionales,
            Especialidades = _cat.Especialidades(true)
        });
    }

    [HttpPost]
    public IActionResult Reprogramar(ReservarCitaVM vm)
    {
        TimeSpan.TryParse(vm.Hora, out var hora);
        var r = _bll.Reprogramar(vm.Id_Cita_Reprogramar ?? 0, vm.Id_Odontologo, vm.Id_Consultorio, vm.Fecha, hora, IdUsuario);
        if (!r.Ok)
        {
            Error(r.Mensaje);
            vm.CitaOriginal = _bll.Obtener(vm.Id_Cita_Reprogramar ?? 0);
            vm.Especialidades = _cat.Especialidades(true);
            return View("Reservar", vm);
        }
        Ok(r.Mensaje);
        return RedirectToAction(nameof(Index), new { Desde = vm.Fecha.ToString("yyyy-MM-dd"), Hasta = vm.Fecha.ToString("yyyy-MM-dd") });
    }

    [HttpPost]
    public IActionResult Cancelar(int id, string? motivo, string? volver)
    {
        Mostrar(_bll.Cancelar(id, motivo));
        return Volver(volver);
    }

    /// <summary>Agrega turnos adicionales consecutivos (consulta pesada) a una cita existente.</summary>
    [HttpPost]
    public IActionResult AgregarTurno(int id, int cantidad, string? motivo, string? volver)
    {
        Mostrar(_bll.AgregarTurnos(id, cantidad, motivo, IdUsuario));
        return Volver(volver);
    }

    [HttpPost]
    public IActionResult NoAsistio(int id, string? volver)
    {
        Mostrar(_bll.MarcarNoAsistio(id));
        return Volver(volver);
    }

    private IActionResult Volver(string? volver) => !string.IsNullOrEmpty(volver) && Url.IsLocalUrl(volver) ? Redirect(volver) : RedirectToAction(nameof(Index));

    // ------------- Endpoints JSON usados por la pantalla de reserva -------------
    [HttpGet]
    public IActionResult Odontologos(int idEspecialidad)
        => Json(_cat.Odontologos(idEspecialidad).Select(o => new { id = o.Id_Usuario, nombre = o.NombreCompleto }));

    [HttpGet]
    public IActionResult Turnos(int idOdontologo, DateTime fecha, int? excluir, int adicionales = 0)
        => Json(_bll.TurnosLibres(idOdontologo, fecha, excluir, adicionales).Select(t => new { hora = t.Texto, duracion = t.Duracion_Min, libres = t.Consultorios_Libres }));

    /// <summary>Tratamientos de la especialidad con sus turnos adicionales sugeridos (endodoncia, cirugía...).</summary>
    [HttpGet]
    public IActionResult TratamientosSugeridos(int idEspecialidad)
        => Json(_cat.Tratamientos(idEspecialidad, true).Select(t => new { id = t.Id_Tratamiento, nombre = t.Nombre, turnos = (int)t.Turnos_Sugeridos }));

    [HttpGet]
    public IActionResult Consultorios(DateTime fecha, string hora, int duracion = 20, int? excluir = null)
    {
        if (!TimeSpan.TryParse(hora, out var h)) return Json(Array.Empty<object>());
        return Json(_cat.ConsultoriosDisponibles(fecha, h, duracion, excluir).Select(c => new { id = c.Id_Consultorio, nombre = c.Nombre }));
    }
}

/* ======================= COBROS ======================= */
[Authorize(Roles = Roles.Administrador + "," + Roles.Secretaria)]
public class CobrosController : BaseController
{
    private readonly CobroBLL _bll;
    private readonly ConsultaBLL _consultas;
    private readonly CatalogoBLL _cat;
    public CobrosController(CobroBLL bll, ConsultaBLL consultas, CatalogoBLL cat) { _bll = bll; _consultas = consultas; _cat = cat; }

    /// <summary>Consultas finalizadas con saldo pendiente (sin pagos o con pago parcial).</summary>
    public IActionResult Index(string? buscar) { ViewBag.Buscar = buscar; return View(_bll.Pendientes(buscar)); }

    private CobrarVM ArmarCobro(int id) => new()
    {
        Prefactura = _consultas.Prefactura(id),
        Cuenta = _bll.Cuenta(id) ?? new CuentaConsulta(),
        PagosAnteriores = _bll.PagosDeConsulta(id),
        Metodos = _cat.MetodosPago(true)
    };

    public IActionResult Cobrar(int id)
    {
        var vm = ArmarCobro(id);
        if (vm.Prefactura.Consulta.Id_Consulta == 0) return NotFound();
        vm.Monto = vm.Cuenta.Saldo;
        return View(vm);
    }

    [HttpPost]
    public IActionResult Cobrar(int id, CobrarVM vm)
    {
        var r = _bll.Cobrar(id, vm.Id_Metodo_Pago, IdUsuario, vm.Monto, vm.Observaciones);
        if (!r.Ok)
        {
            Error(r.Mensaje);
            var v = ArmarCobro(id);
            v.Id_Metodo_Pago = vm.Id_Metodo_Pago; v.Observaciones = vm.Observaciones; v.Monto = vm.Monto;
            return View(v);
        }
        Ok(r.Mensaje);
        return RedirectToAction(nameof(Recibo), new { id = r.Id });
    }

    /// <summary>Anular un pago (solo Administrador y Secretaria; el odontólogo no entra a este controlador). No se borra: queda 'Anulado'.</summary>
    [HttpPost, ValidateAntiForgeryToken]
    public IActionResult Anular(int id, string? motivo, string? volver)
    {
        var r = _bll.Anular(id, motivo, IdUsuario);
        if (r.Ok) Ok(r.Mensaje); else Error(r.Mensaje);
        var p = _bll.Pago(id);
        if (p != null && volver == "estadoCuenta") return RedirectToAction("EstadoCuenta", "Pacientes", new { id = p.Id_Paciente });
        if (p != null && volver == "cobrar") return RedirectToAction(nameof(Cobrar), new { id = p.Id_Consulta });
        if (volver == "pagos") return RedirectToAction(nameof(Pagos));
        return RedirectToAction(nameof(Recibo), new { id });
    }

    /// <summary>Recibo imprimible.</summary>
    public IActionResult Recibo(int id)
    {
        var p = _bll.Pago(id);
        if (p == null) return NotFound();
        ViewBag.Detalle = _consultas.Tratamientos(p.Id_Consulta);
        return View(p);
    }

    public IActionResult Pagos(DateTime? desde, DateTime? hasta)
    {
        desde ??= DateTime.Today.AddDays(-30); hasta ??= DateTime.Today;
        ViewBag.Desde = desde; ViewBag.Hasta = hasta;
        return View(_bll.Pagos(desde, hasta));
    }
}
