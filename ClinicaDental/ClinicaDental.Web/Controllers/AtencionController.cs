using ClinicaDental.Entidades;
using ClinicaDental.Negocio;
using ClinicaDental.Web.Infraestructura;
using ClinicaDental.Web.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ClinicaDental.Web.Controllers;

/// <summary>Panel del odontólogo: agenda, consulta con odontograma interactivo y prefactura en vivo.</summary>
[Authorize(Roles = Roles.Odontologo)]
public class AtencionController : BaseController
{
    private readonly ConsultaBLL _bll;
    private readonly CatalogoBLL _cat;
    private readonly PacienteBLL _pac;
    public AtencionController(ConsultaBLL bll, CatalogoBLL cat, PacienteBLL pac) { _bll = bll; _cat = cat; _pac = pac; }

    public IActionResult Agenda(DateTime? fecha)
    {
        var f = fecha ?? DateTime.Today;
        ViewBag.Fecha = f;
        return View(_bll.AgendaDelDia(IdUsuario, f));
    }

    /// <summary>El odontólogo pide más tiempo: agrega turnos adicionales consecutivos a su cita.</summary>
    [HttpPost]
    public IActionResult AgregarTurno(int idCita, int cantidad, string? motivo, int? idConsulta, [FromServices] CitaBLL citas)
    {
        var c = _bll.Cita(idCita);
        if (c == null) return NotFound();
        if (c.Id_Odontologo != IdUsuario) return Forbid();
        Mostrar(citas.AgregarTurnos(idCita, cantidad, motivo, IdUsuario));
        return idConsulta.HasValue ? RedirectToAction(nameof(Consulta), new { id = idConsulta }) : RedirectToAction(nameof(Agenda), new { fecha = c.Fecha.ToString("yyyy-MM-dd") });
    }

    [HttpPost]
    public IActionResult Iniciar(int idCita)
    {
        var r = _bll.Iniciar(idCita, IdUsuario);
        if (!r.Ok) { Error(r.Mensaje); return RedirectToAction(nameof(Agenda)); }
        return RedirectToAction(nameof(Consulta), new { id = r.Id });
    }

    public IActionResult Consulta(int id)
    {
        var c = _bll.Obtener(id);
        if (c == null) return NotFound();
        if (c.Id_Odontologo != IdUsuario) return Forbid();
        var historial = _pac.Historial(c.Id_Paciente);
        var vm = new ConsultaVM
        {
            Consulta = c,
            Tratamientos = _bll.Tratamientos(id),
            Diagnosticos = _bll.Diagnosticos(id),
            TratamientosPrevios = historial.Tratamientos.Where(t => t.Id_Consulta != id).ToList(),
            Catalogo = _cat.Tratamientos(null, true),
            Especialidades = _cat.Especialidades(true),
            CatalogoDiagnosticos = _cat.Diagnosticos(),
            Historial = historial
        };
        return View(vm);
    }

    // ---------------- AJAX ----------------
    private object Estado(int idConsulta)
    {
        var pf = _bll.Prefactura(idConsulta);
        return new
        {
            items = pf.Detalle.Select(t => new
            {
                id = t.Id_Consulta_Tratamiento, tratamiento = t.Tratamiento, pieza = t.Pieza_Dental, cara = t.Cara,
                cantidad = t.Cantidad, unitario = t.Costo_Unitario, subtotal = t.Subtotal, estado = t.Estado, obs = t.Observaciones,
                exodoncia = t.Tratamiento.StartsWith("Exodoncia", StringComparison.OrdinalIgnoreCase)
            }),
            diagnosticos = _bll.Diagnosticos(idConsulta).Select(d => new { id = d.Id_Diagnostico, nombre = d.Diagnostico, pieza = d.Pieza_Dental, obs = d.Observaciones }),
            costoConsulta = pf.Costo_Consulta,
            totalTratamientos = pf.Total_Tratamientos,
            total = pf.Total
        };
    }

    private bool EsMia(int idConsulta) => _bll.Obtener(idConsulta)?.Id_Odontologo == IdUsuario;

    [HttpPost]
    public IActionResult AgregarTratamiento([FromBody] ConsultaTratamiento t)
    {
        if (!EsMia(t.Id_Consulta)) return Forbid();
        var r = _bll.AgregarTratamiento(t);
        return Json(new { ok = r.Ok, mensaje = r.Mensaje, estado = Estado(t.Id_Consulta) });
    }

    [HttpPost]
    public IActionResult EliminarTratamiento(int id, int idConsulta)
    {
        if (!EsMia(idConsulta)) return Forbid();
        var r = _bll.EliminarTratamiento(id);
        return Json(new { ok = r.Ok, mensaje = r.Mensaje, estado = Estado(idConsulta) });
    }

    [HttpPost]
    public IActionResult AgregarDiagnostico([FromBody] ConsultaDiagnostico d)
    {
        if (!EsMia(d.Id_Consulta)) return Forbid();
        var r = _bll.AgregarDiagnostico(d);
        return Json(new { ok = r.Ok, mensaje = r.Mensaje, estado = Estado(d.Id_Consulta) });
    }

    [HttpPost]
    public IActionResult EliminarDiagnostico(int idDiagnostico, int idConsulta)
    {
        if (!EsMia(idConsulta)) return Forbid();
        var r = _bll.EliminarDiagnostico(idConsulta, idDiagnostico);
        return Json(new { ok = r.Ok, mensaje = r.Mensaje, estado = Estado(idConsulta) });
    }

    [HttpPost]
    public IActionResult GuardarDiagnosticoGeneral(int idConsulta, string? texto)
    {
        if (!EsMia(idConsulta)) return Forbid();
        var r = _bll.GuardarDiagnosticoGeneral(idConsulta, texto);
        return Json(new { ok = r.Ok, mensaje = r.Mensaje });
    }

    [HttpPost]
    public IActionResult Finalizar(int id, string? diagnosticoGeneral)
    {
        if (!EsMia(id)) return Forbid();
        var r = _bll.Finalizar(id, diagnosticoGeneral);
        Mostrar(r);
        return r.Ok ? RedirectToAction(nameof(Agenda)) : RedirectToAction(nameof(Consulta), new { id });
    }
}
