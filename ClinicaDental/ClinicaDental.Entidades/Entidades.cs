namespace ClinicaDental.Entidades;

/// <summary>Nombres de roles tal como están en la tabla Rol.</summary>
public static class Roles
{
    public const string Administrador = "Administrador";
    public const string Secretaria = "Secretaria";
    public const string Odontologo = "Odontologo";
}

public static class EstadosCita
{
    public const string Pendiente = "Pendiente";
    public const string Finalizada = "Finalizada";
    public const string Cancelada = "Cancelada";
    public const string NoAsistio = "No asistió";
    public static readonly string[] Todos = { Pendiente, Finalizada, Cancelada, NoAsistio };
}

public class Rol
{
    public int Id_Rol { get; set; }
    public string Nombre_Rol { get; set; } = "";
}

public class Usuario
{
    public int Id_Usuario { get; set; }
    public int Id_Rol { get; set; }
    public string Nombre_Rol { get; set; } = "";
    public string Nombre { get; set; } = "";
    public string Apellido { get; set; } = "";
    public string Nombre_Usuario { get; set; } = "";
    public string Email { get; set; } = "";
    public string Clave { get; set; } = "";          // hash
    public string Estado_Clave { get; set; } = "Temporal";
    public string Estado { get; set; } = "Activo";
    public int Intentos_Fallidos { get; set; }
    public DateTime? Ultimo_Acceso { get; set; }
    public DateTime Fecha_Creacion { get; set; }
    public string? Especialidades { get; set; }      // texto "Endodoncia, Periodoncia"
    public List<int> IdsEspecialidades { get; set; } = new();
    public string NombreCompleto => $"{Nombre} {Apellido}";
}

public class Especialidad
{
    public int Id_Especialidad { get; set; }
    public string Nombre { get; set; } = "";
    public string? Descripcion { get; set; }
    public decimal Costo_Consulta { get; set; }
    public string Estado { get; set; } = "Activo";
    public int Odontologos { get; set; }
}

public class Tratamiento
{
    public int Id_Tratamiento { get; set; }
    public int Id_Especialidad { get; set; }
    public string Especialidad { get; set; } = "";
    public string Nombre { get; set; } = "";
    public string? Descripcion { get; set; }
    public decimal Costo { get; set; }
    public bool Requiere_Pieza { get; set; } = true;
    public string Estado { get; set; } = "Activo";
    /// <summary>Turnos de 20 min ADICIONALES que se sugieren al reservar (ej. endodoncia = 2).</summary>
    public byte Turnos_Sugeridos { get; set; }
}

public class Consultorio
{
    public int Id_Consultorio { get; set; }
    public string Nombre { get; set; } = "";
    public string? Descripcion { get; set; }
    public string Estado { get; set; } = "Disponible";
}

public class MetodoPago
{
    public int Id_Metodo_Pago { get; set; }
    public string Nombre { get; set; } = "";
    public string? Descripcion { get; set; }
    public string Estado { get; set; } = "Activo";
}

public class Diagnostico
{
    public int Id_Diagnostico { get; set; }
    public string Nombre { get; set; } = "";
    public string? Descripcion { get; set; }
}

public class HorarioOdontologo
{
    public int Id_Horario { get; set; }
    public int Id_Usuario { get; set; }
    public string Odontologo { get; set; } = "";
    public byte Dia_Semana { get; set; } = 1;
    public TimeSpan Hora_Inicio { get; set; } = new(8, 0, 0);
    public TimeSpan Hora_Fin { get; set; } = new(12, 0, 0);
    public int Duracion_Turno { get; set; } = 20;
    public static readonly string[] Dias = { "", "Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo" };
    public string DiaTexto => Dia_Semana is >= 1 and <= 7 ? Dias[Dia_Semana] : "";
}

public class Odontologo
{
    public int Id_Usuario { get; set; }
    public string NombreCompleto { get; set; } = "";
    public string? Especialidades { get; set; }
}

public class Paciente
{
    public int Id_Paciente { get; set; }
    public string CI_NIT { get; set; } = "";
    public string Nombre { get; set; } = "";
    public string Apellido { get; set; } = "";
    public DateTime? Fecha_Nacimiento { get; set; }
    public string? Sexo { get; set; }
    public string? Telefono { get; set; }
    public string? Email { get; set; }
    public string? Direccion { get; set; }
    public DateTime Fecha_Registro { get; set; }
    // Historial clínico (1:1)
    public int? Id_Historial { get; set; }
    public string? Antecedentes { get; set; }
    public string? Alergias { get; set; }
    public string? Medicamentos { get; set; }
    public string? Observaciones { get; set; }
    /// <summary>Suma de saldos pendientes de sus consultas finalizadas.</summary>
    public decimal Saldo_Pendiente { get; set; }
    public string NombreCompleto => $"{Nombre} {Apellido}";
    public int? Edad => Fecha_Nacimiento is null ? null
        : DateTime.Today.Year - Fecha_Nacimiento.Value.Year - (DateTime.Today.DayOfYear < Fecha_Nacimiento.Value.DayOfYear ? 1 : 0);
}

public class Cita
{
    public int Id_Cita { get; set; }
    public int Id_Paciente { get; set; }
    public string CI_NIT { get; set; } = "";
    public string Paciente { get; set; } = "";
    public string? Telefono { get; set; }
    public int Id_Odontologo { get; set; }
    public string Odontologo { get; set; } = "";
    public int Id_Usuario_Registro { get; set; }
    public string Registrado_Por { get; set; } = "";
    public int Id_Consultorio { get; set; }
    public string Consultorio { get; set; } = "";
    public int Id_Especialidad { get; set; }
    public string Especialidad { get; set; } = "";
    public int? Id_Cita_Origen { get; set; }
    /// <summary>Si tiene valor, esta fila es un TURNO ADICIONAL de la cita indicada (no es una cita aparte).</summary>
    public int? Id_Cita_Principal { get; set; }
    public bool EsTurnoAdicional => Id_Cita_Principal.HasValue;
    public int Turnos_Adicionales { get; set; }
    public TimeSpan Hora_Fin_Total { get; set; }
    public DateTime Fecha { get; set; }
    public TimeSpan Hora { get; set; }
    public int Duracion_Min { get; set; }
    public string? Motivo { get; set; }
    public string Estado { get; set; } = EstadosCita.Pendiente;
    public string? Motivo_Cancelacion { get; set; }
    public decimal Costo_Consulta { get; set; }
    public int? Id_Consulta { get; set; }
    public string? Estado_Consulta { get; set; }
    /// <summary>Estado de cuenta de la consulta: Pendiente / Parcial / Pagado.</summary>
    public string? Estado_Pago { get; set; }
    public decimal? Saldo { get; set; }
}

public class TurnoDisponible
{
    public TimeSpan Hora { get; set; }
    public int Duracion_Min { get; set; }
    public int Consultorios_Libres { get; set; }
    public string Texto => Hora.ToString(@"hh\:mm");
}

public class Consulta
{
    public int Id_Consulta { get; set; }
    public int? Id_Cita { get; set; }
    public int Id_Historial { get; set; }
    public int Id_Odontologo { get; set; }
    public string Odontologo { get; set; } = "";
    public DateTime Fecha { get; set; }
    public TimeSpan Hora { get; set; }
    public string? Diagnostico_General { get; set; }
    public string Estado { get; set; } = "En curso";
    public DateTime? Fecha_Finalizacion { get; set; }
    public int Id_Paciente { get; set; }
    public string Paciente { get; set; } = "";
    public string CI_NIT { get; set; } = "";
    public DateTime? Fecha_Nacimiento { get; set; }
    public string? Sexo { get; set; }
    public string? Antecedentes { get; set; }
    public string? Alergias { get; set; }
    public string? Medicamentos { get; set; }
    public string? Observaciones_Historial { get; set; }
    public string? Motivo { get; set; }
    public int? Id_Especialidad { get; set; }
    public string? Especialidad { get; set; }
    public decimal Costo_Consulta { get; set; }
    public string? Estado_Cita { get; set; }
}

public class ConsultaTratamiento
{
    public int Id_Consulta_Tratamiento { get; set; }
    public int Id_Consulta { get; set; }
    public int Id_Tratamiento { get; set; }
    public string Tratamiento { get; set; } = "";
    public string Especialidad { get; set; } = "";
    public byte? Pieza_Dental { get; set; }
    public string? Cara { get; set; }
    public string Estado { get; set; } = "Realizado";
    public int Cantidad { get; set; } = 1;
    public decimal Costo_Unitario { get; set; }
    public decimal Subtotal { get; set; }
    public string? Observaciones { get; set; }
    public DateTime Fecha_Registro { get; set; }
}

public class ConsultaDiagnostico
{
    public int Id_Consulta { get; set; }
    public int Id_Diagnostico { get; set; }
    public string Diagnostico { get; set; } = "";
    public byte? Pieza_Dental { get; set; }
    public string? Observaciones { get; set; }
}

public class ConsultaResumen
{
    public int Id_Consulta { get; set; }
    public DateTime Fecha { get; set; }
    public TimeSpan Hora { get; set; }
    public string Estado { get; set; } = "";
    public string? Diagnostico_General { get; set; }
    public string Odontologo { get; set; } = "";
    public string? Especialidad { get; set; }
    public string? Motivo { get; set; }
    public decimal Total_Tratamientos { get; set; }
}

public class HistorialPaciente
{
    public Paciente Paciente { get; set; } = new();
    public List<ConsultaResumen> Consultas { get; set; } = new();
    public List<ConsultaTratamiento> Tratamientos { get; set; } = new();
    public List<ConsultaDiagnostico> Diagnosticos { get; set; } = new();
}

public class CobroPendiente
{
    public int Id_Consulta { get; set; }
    public int Id_Cita { get; set; }
    public DateTime Fecha { get; set; }
    public TimeSpan Hora { get; set; }
    public int Id_Paciente { get; set; }
    public string CI_NIT { get; set; } = "";
    public string Paciente { get; set; } = "";
    public string Odontologo { get; set; } = "";
    public string Especialidad { get; set; } = "";
    public decimal Costo_Consulta { get; set; }
    public decimal Total_Tratamientos { get; set; }
    public decimal Total { get; set; }
    public decimal Pagado { get; set; }
    public decimal Saldo { get; set; }
    public string Estado_Cuenta { get; set; } = "Pendiente";
    public int Num_Pagos { get; set; }
}

/// <summary>Cuenta de una consulta: total (consulta + tratamientos), pagado, saldo y estado Pendiente/Parcial/Pagado.</summary>
public class CuentaConsulta
{
    public int Id_Consulta { get; set; }
    public int Id_Cita { get; set; }
    public int Id_Paciente { get; set; }
    public DateTime Fecha { get; set; }
    public TimeSpan Hora { get; set; }
    public string Estado_Consulta { get; set; } = "";
    public string? Odontologo { get; set; }
    public string? Especialidad { get; set; }
    public string? Motivo { get; set; }
    public decimal Monto_Consulta { get; set; }
    public decimal Monto_Tratamientos { get; set; }
    public decimal Total { get; set; }
    public decimal Pagado { get; set; }
    public decimal Saldo { get; set; }
    public string Estado_Cuenta { get; set; } = "Pendiente";
    public int Num_Pagos { get; set; }
    public int Num_Anulados { get; set; }
}

public class EstadoCuenta
{
    public Paciente Paciente { get; set; } = new();
    public List<CuentaConsulta> Consultas { get; set; } = new();
    public List<Pago> Pagos { get; set; } = new();
    public decimal Total => Consultas.Sum(c => c.Total);
    public decimal Pagado => Consultas.Sum(c => c.Pagado);
    public decimal Saldo_Pendiente => Consultas.Sum(c => c.Saldo > 0 ? c.Saldo : 0);
}

/// <summary>Prefactura: costo de la consulta + cada tratamiento realizado.</summary>
public class Prefactura
{
    public Consulta Consulta { get; set; } = new();
    public List<ConsultaTratamiento> Detalle { get; set; } = new();
    public decimal Costo_Consulta => Consulta.Costo_Consulta;
    public decimal Total_Tratamientos => Detalle.Sum(d => d.Subtotal);
    public decimal Total => Costo_Consulta + Total_Tratamientos;
}

public class Pago
{
    public int Id_Pago { get; set; }
    public int Id_Consulta { get; set; }
    public DateTime Fecha_Pago { get; set; }
    /// <summary>Monto de ESTE pago (abono).</summary>
    public decimal Total { get; set; }
    public decimal Saldo_Anterior { get; set; }
    public decimal Saldo_Restante { get; set; }
    // Anulación (iteración 3): el pago no se borra, queda Estado = "Anulado" con motivo, quién y cuándo
    public string? Motivo_Anulacion { get; set; }
    public DateTime? Fecha_Anulacion { get; set; }
    public string Anulado_Por { get; set; } = "";
    public bool Anulado => Estado == "Anulado";
    // Cuenta de la consulta (en este momento)
    public decimal Monto_Consulta { get; set; }
    public decimal Monto_Tratamientos { get; set; }
    public decimal Total_Consulta { get; set; }
    public decimal Pagado_Consulta { get; set; }
    public decimal Saldo_Actual_Consulta { get; set; }
    public string Estado_Cuenta { get; set; } = "";
    public int Id_Paciente { get; set; }
    public int Id_Cita { get; set; }
    public string Estado { get; set; } = "";
    public string? Observaciones { get; set; }
    public string Metodo_Pago { get; set; } = "";
    public string Cobrado_Por { get; set; } = "";
    public string Paciente { get; set; } = "";
    public string CI_NIT { get; set; } = "";
    public string Odontologo { get; set; } = "";
    public string? Especialidad { get; set; }
    public DateTime? Fecha_Cita { get; set; }
    public TimeSpan? Hora_Cita { get; set; }
}

public class ResumenInicio
{
    public int Citas_Hoy { get; set; }
    public int Pendientes_Hoy { get; set; }
    public int Finalizadas_Hoy { get; set; }
    public int Por_Cobrar { get; set; }
    public decimal Saldo_Por_Cobrar { get; set; }
    public decimal Cobrado_Hoy { get; set; }
    public int Total_Pacientes { get; set; }
}

/// <summary>Resultado simple de una operación de negocio.</summary>
public class Resultado
{
    public bool Ok { get; set; }
    public string Mensaje { get; set; } = "";
    public int Id { get; set; }
    public static Resultado Exito(string msg = "", int id = 0) => new() { Ok = true, Mensaje = msg, Id = id };
    public static Resultado Error(string msg) => new() { Ok = false, Mensaje = msg };
}
