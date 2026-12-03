using System.ComponentModel.DataAnnotations;
using ClinicaDental.Entidades;

namespace ClinicaDental.Web.Models;

public class LoginVM
{
    [Required(ErrorMessage = "Ingrese su usuario o correo")] [Display(Name = "Usuario o correo")]
    public string Usuario { get; set; } = "";
    [Required(ErrorMessage = "Ingrese su contraseña")] [DataType(DataType.Password)] [Display(Name = "Contraseña")]
    public string Clave { get; set; } = "";
    public string? ReturnUrl { get; set; }
}

public class CambiarClaveVM
{
    [Required(ErrorMessage = "Ingrese su contraseña actual")] [DataType(DataType.Password)] [Display(Name = "Contraseña actual (o temporal)")]
    public string ClaveActual { get; set; } = "";
    [Required(ErrorMessage = "Ingrese la nueva contraseña")] [DataType(DataType.Password)] [Display(Name = "Nueva contraseña")]
    public string ClaveNueva { get; set; } = "";
    [Required(ErrorMessage = "Confirme la nueva contraseña")] [DataType(DataType.Password)] [Display(Name = "Confirmar nueva contraseña")]
    public string Confirmacion { get; set; } = "";
    public bool Obligatorio { get; set; }
}

public class OlvideClaveVM
{
    [Required(ErrorMessage = "Ingrese su correo")] [EmailAddress(ErrorMessage = "Correo no válido")] [Display(Name = "Correo registrado")]
    public string Email { get; set; } = "";
}

public class RestablecerVM
{
    public string Token { get; set; } = "";
    public string? NombreUsuario { get; set; }
    [Required(ErrorMessage = "Ingrese la nueva contraseña")] [DataType(DataType.Password)] [Display(Name = "Nueva contraseña")]
    public string ClaveNueva { get; set; } = "";
    [Required(ErrorMessage = "Confirme la nueva contraseña")] [DataType(DataType.Password)] [Display(Name = "Confirmar nueva contraseña")]
    public string Confirmacion { get; set; } = "";
}

public class UsuarioVM
{
    public Usuario Usuario { get; set; } = new();
    public List<int> Especialidades { get; set; } = new();
    public List<Rol> Roles { get; set; } = new();
    public List<Especialidad> TodasEspecialidades { get; set; } = new();
}

public class ReservarCitaVM
{
    public int? Id_Cita_Reprogramar { get; set; }
    public Cita? CitaOriginal { get; set; }
    public int Id_Paciente { get; set; }
    public string? PacienteTexto { get; set; }
    public int Id_Especialidad { get; set; }
    public int Id_Odontologo { get; set; }
    public DateTime Fecha { get; set; } = DateTime.Today;
    public string? Hora { get; set; }
    public int Id_Consultorio { get; set; }
    public string? Motivo { get; set; }
    /// <summary>Turnos de 20 min adicionales consecutivos (consulta pesada: endodoncia, cirugía...).</summary>
    public int Turnos_Adicionales { get; set; }
    public string? Motivo_Adicional { get; set; }
    public decimal SaldoPaciente { get; set; }
    public List<Especialidad> Especialidades { get; set; } = new();
}

public class AgendaVM
{
    public DateTime Desde { get; set; } = DateTime.Today;
    public DateTime Hasta { get; set; } = DateTime.Today.AddDays(7);
    public int? Id_Odontologo { get; set; }
    public string? Estado { get; set; }
    public string? Buscar { get; set; }
    public List<Cita> Citas { get; set; } = new();
    public List<Odontologo> Odontologos { get; set; } = new();
}

public class ConsultaVM
{
    public Consulta Consulta { get; set; } = new();
    public List<ConsultaTratamiento> Tratamientos { get; set; } = new();
    public List<ConsultaDiagnostico> Diagnosticos { get; set; } = new();
    public List<ConsultaTratamiento> TratamientosPrevios { get; set; } = new();
    public List<Tratamiento> Catalogo { get; set; } = new();
    public List<Especialidad> Especialidades { get; set; } = new();
    public List<Diagnostico> CatalogoDiagnosticos { get; set; } = new();
    public HistorialPaciente Historial { get; set; } = new();
}

public class CobrarVM
{
    public Prefactura Prefactura { get; set; } = new();
    public CuentaConsulta Cuenta { get; set; } = new();
    public List<Pago> PagosAnteriores { get; set; } = new();
    public List<MetodoPago> Metodos { get; set; } = new();
    public decimal Monto { get; set; }
    public int Id_Metodo_Pago { get; set; }
    public string? Observaciones { get; set; }
}

public class ErrorViewModel
{
    public string? RequestId { get; set; }
    public bool ShowRequestId => !string.IsNullOrEmpty(RequestId);
}

public class OdontogramaVM
{
    public string Id { get; set; } = "odonto";
    public bool Interactivo { get; set; }
    public bool EnConsulta { get; set; } = true;
    public List<ConsultaTratamiento> Actuales { get; set; } = new();
    public List<ConsultaTratamiento> Previos { get; set; } = new();
}
