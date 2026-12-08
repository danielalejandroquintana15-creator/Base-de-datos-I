using System.Net.Mail;
using ClinicaDental.Datos;
using ClinicaDental.Entidades;
using Microsoft.Data.SqlClient;

namespace ClinicaDental.Negocio;

internal static class Seguro
{
    /// <summary>Ejecuta una acción y convierte los errores de SQL (THROW de los SPs) en un Resultado legible.</summary>
    public static Resultado Ejecutar(Func<Resultado> accion)
    {
        try { return accion(); }
        catch (SqlException ex) { return Resultado.Error(ErroresSql.Traducir(ex)); }
    }

    /// <summary>Mismo criterio que los CHECK de nombre/apellido del script original: solo letras (con tildes y ñ) y espacios.</summary>
    public static bool SoloLetras(string? t, int min, int max)
    {
        t = t?.Trim() ?? "";
        return t.Length >= min && t.Length <= max && System.Text.RegularExpressions.Regex.IsMatch(t, @"^[A-Za-zÁÉÍÓÚáéíóúÑñ ]+$");
    }

    public static bool EmailValido(string? email)
    {
        if (string.IsNullOrWhiteSpace(email) || email.Contains(' ')) return false;
        try { return new MailAddress(email).Address == email && email.Contains('.'); } catch { return false; }
    }
}

/* ============================ LOGIN Y CONTRASEÑAS ============================ */
public class ResultadoLogin
{
    public bool Ok { get; set; }
    public string Mensaje { get; set; } = "";
    public Usuario? Usuario { get; set; }
    public bool DebeCambiarClave { get; set; }
}

public class SeguridadBLL
{
    public const int MaxIntentos = 5;
    public const int MinutosToken = 30;
    private readonly UsuarioDAL _dal;
    private readonly IEmailService _email;

    public SeguridadBLL(UsuarioDAL dal, IEmailService email) { _dal = dal; _email = email; }

    public ResultadoLogin Login(string usuario, string clave)
    {
        if (string.IsNullOrWhiteSpace(usuario) || string.IsNullOrEmpty(clave))
            return new() { Mensaje = "Ingrese usuario y contraseña." };
        var u = _dal.ObtenerParaLogin(usuario.Trim());
        if (u == null) return new() { Mensaje = "Usuario o contraseña incorrectos." };
        if (u.Estado != "Activo") return new() { Mensaje = "El usuario está inactivo. Comuníquese con el administrador." };
        if (u.Estado_Clave == "Bloqueada")
            return new() { Mensaje = "La cuenta está bloqueada por intentos fallidos. Use \"¿Olvidó su contraseña?\" o pida al administrador que la restablezca." };

        if (!HashClave.Verificar(clave, u.Clave))
        {
            _dal.RegistrarIntentoFallido(u.Id_Usuario, MaxIntentos);
            var restantes = MaxIntentos - (u.Intentos_Fallidos + 1);
            return new()
            {
                Mensaje = restantes <= 0 ? "La cuenta fue bloqueada por demasiados intentos fallidos."
                                         : $"Usuario o contraseña incorrectos. Le quedan {restantes} intento(s)."
            };
        }
        _dal.RegistrarAcceso(u.Id_Usuario);
        return new() { Ok = true, Usuario = u, DebeCambiarClave = u.Estado_Clave is "Temporal" or "Expirada" };
    }

    public Resultado CambiarClave(int idUsuario, string actual, string nueva, string confirmacion)
        // Seguro.Ejecutar: si la base de datos falla (SP inexistente o desactualizado, etc.) se muestra el mensaje en la pantalla en vez de un error 500.
        => Seguro.Ejecutar(() =>
        {
            var u = _dal.ObtenerPorId(idUsuario);
            if (u == null) return Resultado.Error("Usuario no encontrado.");
            if (!HashClave.Verificar(actual ?? "", u.Clave)) return Resultado.Error("La contraseña actual no es correcta.");
            return EstablecerClaveDefinitiva(u, nueva, confirmacion, actual);
        });

    private Resultado EstablecerClaveDefinitiva(Usuario u, string nueva, string confirmacion, string? actual)
    {
        if (nueva != confirmacion) return Resultado.Error("La nueva contraseña y su confirmación no coinciden.");
        var errores = PoliticaClave.Validar(nueva, u.Nombre_Usuario);
        if (actual != null && nueva == actual) errores.Add("La nueva contraseña debe ser distinta a la actual.");
        if (errores.Count > 0) return Resultado.Error(string.Join(" ", errores));
        _dal.CambiarClave(u.Id_Usuario, HashClave.Generar(nueva));
        _ = EnviarSinFallar(u.Email, "Su contraseña fue cambiada", PlantillasCorreo.ClaveCambiada(u.NombreCompleto));
        return Resultado.Exito("Contraseña actualizada correctamente.");
    }

    /// <summary>Olvidé mi contraseña: genera un token de un solo uso (válido 30 min) y envía el enlace por correo.</summary>
    public async Task<Resultado> SolicitarRecuperacionAsync(string email, Func<string, string> construirUrl)
    {
        const string msgGenerico = "Si el correo está registrado, recibirá un enlace para restablecer su contraseña en unos minutos.";
        if (!Seguro.EmailValido(email?.Trim())) return Resultado.Error("Ingrese un correo válido.");
        var u = _dal.ObtenerPorEmail(email!.Trim());
        if (u == null || u.Estado != "Activo") return Resultado.Exito(msgGenerico); // no revelar si existe
        var token = PoliticaClave.GenerarToken();
        _dal.GuardarToken(u.Id_Usuario, HashClave.Sha256(token), MinutosToken);
        try
        {
            await _email.EnviarAsync(u.Email, "Recuperación de contraseña - Clínica Dental", PlantillasCorreo.Recuperacion(u.NombreCompleto, construirUrl(token), MinutosToken));
        }
        catch (Exception ex)
        {
            return Resultado.Error("No se pudo enviar el correo de recuperación: " + ex.Message);
        }
        return Resultado.Exito(msgGenerico);
    }

    public Usuario? ValidarToken(string? token)
        => string.IsNullOrWhiteSpace(token) ? null : _dal.ObtenerPorToken(HashClave.Sha256(token));

    public Resultado RestablecerConToken(string token, string nueva, string confirmacion)
    {
        return Seguro.Ejecutar(() =>
        {
            var u = ValidarToken(token);
            if (u == null) return Resultado.Error("El enlace no es válido o ya venció. Solicite uno nuevo.");
            return EstablecerClaveDefinitiva(u, nueva, confirmacion, null); // también desbloquea la cuenta
        });
    }

    private async Task EnviarSinFallar(string para, string asunto, string html)
    {
        try { await _email.EnviarAsync(para, asunto, html); } catch { /* aviso opcional */ }
    }
}

/* ============================ USUARIOS ============================ */
public class UsuarioBLL
{
    private readonly UsuarioDAL _dal;
    private readonly IEmailService _email;
    private readonly SmtpConfig _smtp;
    public UsuarioBLL(UsuarioDAL dal, IEmailService email, SmtpConfig smtp) { _dal = dal; _email = email; _smtp = smtp; }

    public List<Usuario> Listar(string? buscar = null) => _dal.Listar(buscar);
    public Usuario? Obtener(int id) => _dal.ObtenerPorId(id);
    public List<Rol> ListarRoles() => _dal.ListarRoles();

    private List<string> Validar(Usuario u, bool nuevo, List<int>? especialidades)
    {
        var e = new List<string>();
        if (!Seguro.SoloLetras(u.Nombre, 2, 50)) e.Add("El nombre debe tener entre 2 y 50 letras (sin números ni símbolos).");
        if (!Seguro.SoloLetras(u.Apellido, 2, 50)) e.Add("El apellido debe tener entre 2 y 50 letras (sin números ni símbolos).");
        if (nuevo && !System.Text.RegularExpressions.Regex.IsMatch(u.Nombre_Usuario ?? "", @"^[A-Za-z0-9._]{4,30}$"))
            e.Add("El nombre de usuario debe tener de 4 a 30 caracteres: letras, números, punto o guion bajo, sin espacios.");
        if (!Seguro.EmailValido(u.Email) || u.Email.Length > 100) e.Add("El correo electrónico no es válido.");
        var rol = _dal.ListarRoles().FirstOrDefault(r => r.Id_Rol == u.Id_Rol);
        if (rol == null) e.Add("Seleccione un rol válido.");
        else if (rol.Nombre_Rol == ClinicaDental.Entidades.Roles.Odontologo && (especialidades == null || especialidades.Count == 0))
            e.Add("Un odontólogo debe tener al menos una especialidad.");
        return e;
    }

    private string? Csv(int idRol, List<int>? esp)
    {
        var rol = _dal.ListarRoles().FirstOrDefault(r => r.Id_Rol == idRol);
        return rol?.Nombre_Rol == ClinicaDental.Entidades.Roles.Odontologo && esp != null ? string.Join(",", esp) : null;
    }

    /// <summary>Crea el usuario con una clave temporal aleatoria y se la envía por correo.</summary>
    public async Task<Resultado> CrearAsync(Usuario u, List<int>? especialidades, string urlLogin)
    {
        u.Nombre = u.Nombre?.Trim() ?? ""; u.Apellido = u.Apellido?.Trim() ?? "";
        u.Nombre_Usuario = u.Nombre_Usuario?.Trim().ToLowerInvariant() ?? ""; u.Email = u.Email?.Trim() ?? "";
        var errores = Validar(u, true, especialidades);
        if (errores.Count > 0) return Resultado.Error(string.Join(" ", errores));

        var temporal = PoliticaClave.GenerarTemporal();
        u.Clave = HashClave.Generar(temporal);
        var r = Seguro.Ejecutar(() => Resultado.Exito("", _dal.Insertar(u, Csv(u.Id_Rol, especialidades))));
        if (!r.Ok) return r;
        return await EnviarTemporal(u, temporal, urlLogin, true, r.Id);
    }

    public Resultado Actualizar(Usuario u, List<int>? especialidades)
    {
        u.Email = u.Email?.Trim() ?? "";
        var errores = Validar(u, false, especialidades);
        if (errores.Count > 0) return Resultado.Error(string.Join(" ", errores));
        return Seguro.Ejecutar(() => { _dal.Actualizar(u, Csv(u.Id_Rol, especialidades)); return Resultado.Exito("Usuario actualizado."); });
    }

    /// <summary>El administrador restablece la clave: nueva temporal por correo (también desbloquea).</summary>
    public async Task<Resultado> RestablecerClaveAsync(int idUsuario, string urlLogin)
    {
        var u = _dal.ObtenerPorId(idUsuario);
        if (u == null) return Resultado.Error("Usuario no encontrado.");
        var temporal = PoliticaClave.GenerarTemporal();
        _dal.EstablecerClaveTemporal(idUsuario, HashClave.Generar(temporal));
        return await EnviarTemporal(u, temporal, urlLogin, false, idUsuario);
    }

    private async Task<Resultado> EnviarTemporal(Usuario u, string temporal, string urlLogin, bool nuevo, int id)
    {
        try
        {
            await _email.EnviarAsync(u.Email, nuevo ? "Su cuenta en Clínica Dental Sonríe" : "Nueva contraseña temporal - Clínica Dental",
                PlantillasCorreo.ClaveTemporal(u.NombreCompleto, u.Nombre_Usuario, temporal, urlLogin, nuevo));
            return Resultado.Exito($"{(nuevo ? "Usuario creado" : "Contraseña restablecida")}. Se envió la contraseña temporal a {u.Email}.", id);
        }
        catch (Exception ex)
        {
            var msg = $"{(nuevo ? "Usuario creado" : "Contraseña restablecida")}, pero NO se pudo enviar el correo ({ex.Message}).";
            if (_smtp.MostrarClaveSiFallaCorreo) msg += $" Clave temporal (entréguela al usuario): {temporal}";
            return new Resultado { Ok = true, Mensaje = msg, Id = id };
        }
    }
}

/* ============================ CATÁLOGOS (Administrador) ============================ */
public class CatalogoBLL
{
    private readonly CatalogoDAL _dal;
    private readonly HorarioDAL _horarios;
    public CatalogoBLL(CatalogoDAL dal, HorarioDAL horarios) { _dal = dal; _horarios = horarios; }

    public List<Especialidad> Especialidades(bool soloActivas = false) => _dal.ListarEspecialidades(soloActivas);
    public Especialidad? Especialidad(int id) => _dal.ObtenerEspecialidad(id);
    public Resultado GuardarEspecialidad(Especialidad e)
    {
        if (string.IsNullOrWhiteSpace(e.Nombre)) return Resultado.Error("El nombre es obligatorio.");
        if (e.Costo_Consulta < 0) return Resultado.Error("El costo de la consulta no puede ser negativo.");
        return Seguro.Ejecutar(() => Resultado.Exito("Especialidad guardada.", _dal.GuardarEspecialidad(e)));
    }

    public List<Tratamiento> Tratamientos(int? idEspecialidad = null, bool soloActivos = false) => _dal.ListarTratamientos(idEspecialidad, soloActivos);
    public Tratamiento? Tratamiento(int id) => _dal.ObtenerTratamiento(id);
    public Resultado GuardarTratamiento(Tratamiento t)
    {
        t.Nombre = t.Nombre?.Trim() ?? "";
        if (t.Nombre.Length < 3) return Resultado.Error("El nombre del tratamiento debe tener al menos 3 caracteres.");
        // mismo rango que CK_Tratamiento_Costo del script original
        if (t.Costo < 0 || t.Costo > 100000) return Resultado.Error("El costo del tratamiento es obligatorio y debe estar entre Bs 0 y Bs 100,000.");
        if (t.Id_Especialidad <= 0) return Resultado.Error("Seleccione la especialidad.");
        if (t.Turnos_Sugeridos > 6) return Resultado.Error("Los turnos adicionales sugeridos van de 0 a 6.");
        return Seguro.Ejecutar(() => Resultado.Exito("Tratamiento guardado.", _dal.GuardarTratamiento(t)));
    }

    public List<Consultorio> Consultorios(bool soloDisponibles = false) => _dal.ListarConsultorios(soloDisponibles);
    public Consultorio? Consultorio(int id) => _dal.ObtenerConsultorio(id);
    public Resultado GuardarConsultorio(Consultorio c)
    {
        if (string.IsNullOrWhiteSpace(c.Nombre)) return Resultado.Error("El nombre es obligatorio.");
        return Seguro.Ejecutar(() => Resultado.Exito("Consultorio guardado.", _dal.GuardarConsultorio(c)));
    }
    public List<Consultorio> ConsultoriosDisponibles(DateTime fecha, TimeSpan hora, int duracion, int? excluirCita = null)
        => _dal.ConsultoriosDisponibles(fecha, hora, duracion, excluirCita);

    public List<MetodoPago> MetodosPago(bool soloActivos = false) => _dal.ListarMetodosPago(soloActivos);
    public MetodoPago? MetodoPago(int id) => _dal.ObtenerMetodoPago(id);
    public Resultado GuardarMetodoPago(MetodoPago m)
    {
        if (string.IsNullOrWhiteSpace(m.Nombre)) return Resultado.Error("El nombre es obligatorio.");
        return Seguro.Ejecutar(() => Resultado.Exito("Método de pago guardado.", _dal.GuardarMetodoPago(m)));
    }

    public List<Diagnostico> Diagnosticos() => _dal.ListarDiagnosticos();
    public Resultado GuardarDiagnostico(Diagnostico d)
    {
        if (string.IsNullOrWhiteSpace(d.Nombre)) return Resultado.Error("El nombre es obligatorio.");
        return Seguro.Ejecutar(() => Resultado.Exito("Diagnóstico guardado.", _dal.GuardarDiagnostico(d)));
    }

    public List<Odontologo> Odontologos(int? idEspecialidad = null) => _dal.ListarOdontologos(idEspecialidad);

    public List<HorarioOdontologo> Horarios(int? idUsuario = null) => _horarios.Listar(idUsuario);
    public HorarioOdontologo? Horario(int id) => _horarios.Obtener(id);
    public Resultado GuardarHorario(HorarioOdontologo h)
    {
        if (h.Id_Usuario <= 0) return Resultado.Error("Seleccione el odontólogo.");
        if (h.Dia_Semana is < 1 or > 7) return Resultado.Error("Día no válido.");
        if (h.Hora_Fin <= h.Hora_Inicio) return Resultado.Error("La hora de fin debe ser mayor a la de inicio.");
        if (h.Hora_Inicio < new TimeSpan(7, 0, 0) || h.Hora_Fin > new TimeSpan(21, 0, 0)) return Resultado.Error("La clínica atiende de 07:00 a 21:00.");
        if (h.Duracion_Turno is < 10 or > 240) return Resultado.Error("La duración del turno debe estar entre 10 y 240 minutos.");
        if ((h.Hora_Fin - h.Hora_Inicio).TotalMinutes < h.Duracion_Turno) return Resultado.Error("El rango horario es menor que la duración de un turno.");
        return Seguro.Ejecutar(() => Resultado.Exito("Horario guardado.", _horarios.Guardar(h)));
    }
    public Resultado EliminarHorario(int id) => Seguro.Ejecutar(() => { _horarios.Eliminar(id); return Resultado.Exito("Horario eliminado."); });
}

/* ============================ PACIENTES ============================ */
public class PacienteBLL
{
    private readonly PacienteDAL _dal;
    public PacienteBLL(PacienteDAL dal) => _dal = dal;
    public List<Paciente> Listar(string? buscar = null) => _dal.Listar(buscar);
    public Paciente? Obtener(int id) => _dal.Obtener(id);
    public HistorialPaciente Historial(int id) => _dal.Historial(id);

    public Resultado Guardar(Paciente p)
    {
        var e = new List<string>();
        p.CI_NIT = p.CI_NIT?.Trim() ?? "";
        if (!System.Text.RegularExpressions.Regex.IsMatch(p.CI_NIT, @"^[0-9][0-9A-Za-z-]{4,14}$"))
            e.Add("El CI/NIT debe tener de 5 a 15 caracteres, empezar con número y solo admite letras, números y guion (ej. 1234567-1A).");
        if (!Seguro.SoloLetras(p.Nombre, 2, 50)) e.Add("El nombre debe tener entre 2 y 50 letras (sin números ni símbolos).");
        if (!Seguro.SoloLetras(p.Apellido, 2, 50)) e.Add("El apellido debe tener entre 2 y 50 letras (sin números ni símbolos).");
        if (!string.IsNullOrWhiteSpace(p.Email) && !Seguro.EmailValido(p.Email.Trim())) e.Add("El correo no es válido.");
        if (!string.IsNullOrWhiteSpace(p.Telefono))
        {
            p.Telefono = p.Telefono.Trim();
            if (!System.Text.RegularExpressions.Regex.IsMatch(p.Telefono, @"^\+?[0-9]{7,15}$") || p.Telefono.Length > 15)
                e.Add("El teléfono debe tener de 7 a 15 dígitos, sin espacios ni guiones (puede empezar con +).");
        }
        else p.Telefono = null;
        if ((p.Antecedentes?.Length ?? 0) > 500 || (p.Observaciones?.Length ?? 0) > 500) e.Add("Antecedentes y observaciones admiten hasta 500 caracteres.");
        if ((p.Alergias?.Length ?? 0) > 300 || (p.Medicamentos?.Length ?? 0) > 300) e.Add("Alergias y medicamentos admiten hasta 300 caracteres.");
        if (p.Fecha_Nacimiento > DateTime.Today) e.Add("La fecha de nacimiento no puede ser futura.");
        if (p.Sexo is not (null or "" or "M" or "F")) e.Add("Sexo no válido.");
        if (e.Count > 0) return Resultado.Error(string.Join(" ", e));
        if (string.IsNullOrWhiteSpace(p.Sexo)) p.Sexo = null;
        if (string.IsNullOrWhiteSpace(p.Email)) p.Email = null; else p.Email = p.Email.Trim();
        return Seguro.Ejecutar(() =>
        {
            if (p.Id_Paciente == 0) return Resultado.Exito("Paciente registrado y su historial clínico fue creado.", _dal.Insertar(p));
            _dal.Actualizar(p); return Resultado.Exito("Paciente actualizado.", p.Id_Paciente);
        });
    }
}

/* ============================ CITAS (Secretaría) ============================ */
public class CitaBLL
{
    private readonly CitaDAL _dal;
    public CitaBLL(CitaDAL dal) => _dal = dal;

    public const int MaxTurnosAdicionales = 6;

    public List<TurnoDisponible> TurnosLibres(int idOdontologo, DateTime fecha, int? excluirCita = null, int turnosAdicionales = 0)
    {
        if (fecha.Date < DateTime.Today) return new();
        turnosAdicionales = Math.Clamp(turnosAdicionales, 0, MaxTurnosAdicionales);
        var turnos = _dal.HorariosDisponibles(idOdontologo, fecha, excluirCita, turnosAdicionales).Where(t => t.Consultorios_Libres > 0).ToList();
        if (fecha.Date == DateTime.Today) turnos = turnos.Where(t => t.Hora > DateTime.Now.TimeOfDay).ToList();
        return turnos;
    }

    public Resultado Reservar(Cita c, int turnosAdicionales = 0, string? motivoAdicional = null)
    {
        if (turnosAdicionales is < 0 or > MaxTurnosAdicionales) return Resultado.Error($"Los turnos adicionales van de 0 a {MaxTurnosAdicionales}.");
        if (turnosAdicionales > 0 && (motivoAdicional ?? "").Trim().Length < 5)
            return Resultado.Error("Indique el motivo de los turnos adicionales (mínimo 5 caracteres), ej. 'Tiempo adicional por endodoncia'.");
        if (c.Id_Paciente <= 0) return Resultado.Error("Seleccione un paciente.");
        if (c.Id_Especialidad <= 0) return Resultado.Error("Seleccione la especialidad.");
        if (c.Id_Odontologo <= 0) return Resultado.Error("Seleccione el odontólogo.");
        if (c.Id_Consultorio <= 0) return Resultado.Error("Seleccione el consultorio.");
        if ((c.Motivo ?? "").Trim().Length < 5) return Resultado.Error("Escriba el motivo de la cita (mínimo 5 caracteres).");
        c.Motivo = c.Motivo!.Trim();
        if (c.Fecha.Date < DateTime.Today || (c.Fecha.Date == DateTime.Today && c.Hora <= DateTime.Now.TimeOfDay))
            return Resultado.Error("No se puede reservar en una fecha u hora pasada.");
        return Seguro.Ejecutar(() => Resultado.Exito(
            turnosAdicionales > 0 ? $"Cita reservada correctamente con {turnosAdicionales} turno(s) adicional(es)." : "Cita reservada correctamente.",
            _dal.Insertar(c, turnosAdicionales, motivoAdicional?.Trim())));
    }

    /// <summary>Agrega turnos adicionales consecutivos a una cita (secretaria u odontólogo).</summary>
    public Resultado AgregarTurnos(int idCita, int cantidad, string? motivo, int idUsuario)
    {
        if (cantidad is < 1 or > MaxTurnosAdicionales) return Resultado.Error($"Puede agregar de 1 a {MaxTurnosAdicionales} turnos adicionales.");
        if ((motivo ?? "").Trim().Length < 5) return Resultado.Error("Indique el motivo del turno adicional (mínimo 5 caracteres).");
        return Seguro.Ejecutar(() =>
        {
            _dal.AgregarTurnoAdicional(idCita, cantidad, motivo!.Trim(), idUsuario);
            return Resultado.Exito($"Se agregó {cantidad} turno(s) adicional(es) a la cita #{idCita}.", idCita);
        });
    }

    public List<Cita> Listar(DateTime? desde, DateTime? hasta, int? idOdontologo = null, string? estado = null, string? buscar = null, int? idPaciente = null)
        => _dal.Listar(desde, hasta, idOdontologo, estado, buscar, idPaciente);
    public Cita? Obtener(int id) => _dal.Obtener(id);

    public Resultado Cancelar(int id, string? motivo)
    {
        if (string.IsNullOrWhiteSpace(motivo)) return Resultado.Error("Indique el motivo de cancelación.");
        var c = _dal.Obtener(id);
        var msg = c is { EsTurnoAdicional: true } ? $"Turno adicional de la cita #{c.Id_Cita_Principal} cancelado."
                : c is { Turnos_Adicionales: > 0 } ? $"Cita cancelada junto con sus {c.Turnos_Adicionales} turno(s) adicional(es)." : "Cita cancelada.";
        return Seguro.Ejecutar(() => { _dal.Cancelar(id, motivo.Trim()); return Resultado.Exito(msg); });
    }

    public Resultado MarcarNoAsistio(int id) => Seguro.Ejecutar(() => { _dal.MarcarNoAsistio(id); return Resultado.Exito("Cita marcada como No asistió."); });

    public Resultado Reprogramar(int id, int idOdontologo, int idConsultorio, DateTime fecha, TimeSpan hora, int idUsuario)
    {
        if (fecha.Date < DateTime.Today || (fecha.Date == DateTime.Today && hora <= DateTime.Now.TimeOfDay))
            return Resultado.Error("No se puede reprogramar a una fecha u hora pasada.");
        return Seguro.Ejecutar(() => Resultado.Exito("Cita reprogramada.", _dal.Reprogramar(id, idOdontologo, idConsultorio, fecha, hora, idUsuario)));
    }

    public ResumenInicio Resumen() => _dal.Resumen(DateTime.Today);
}

/* ============================ CONSULTA (Odontólogo) ============================ */
public static class Fdi
{
    public static readonly int[] SuperiorPermanente = { 18, 17, 16, 15, 14, 13, 12, 11, 21, 22, 23, 24, 25, 26, 27, 28 };
    public static readonly int[] InferiorPermanente = { 48, 47, 46, 45, 44, 43, 42, 41, 31, 32, 33, 34, 35, 36, 37, 38 };
    public static readonly int[] SuperiorTemporal = { 55, 54, 53, 52, 51, 61, 62, 63, 64, 65 };
    public static readonly int[] InferiorTemporal = { 85, 84, 83, 82, 81, 71, 72, 73, 74, 75 };

    public static bool EsValida(int pieza)
    {
        int c = pieza / 10, d = pieza % 10;
        return (c is >= 1 and <= 4 && d is >= 1 and <= 8) || (c is >= 5 and <= 8 && d is >= 1 and <= 5);
    }

    public static string Nombre(int pieza)
    {
        int c = pieza / 10, d = pieza % 10;
        string[] perm = { "", "Incisivo central", "Incisivo lateral", "Canino", "1er premolar", "2do premolar", "1er molar", "2do molar", "3er molar" };
        string[] temp = { "", "Incisivo central", "Incisivo lateral", "Canino", "1er molar", "2do molar" };
        string[] cuad = { "", "sup. derecho", "sup. izquierdo", "inf. izquierdo", "inf. derecho" };
        if (!EsValida(pieza)) return "";
        return c <= 4 ? $"{perm[d]} {cuad[c]}" : $"{temp[d]} temporal {cuad[c - 4]}";
    }
}

public class ConsultaBLL
{
    private readonly ConsultaDAL _dal;
    private readonly CitaDAL _citas;
    public ConsultaBLL(ConsultaDAL dal, CitaDAL citas) { _dal = dal; _citas = citas; }

    public Resultado Iniciar(int idCita, int idOdontologo)
        => Seguro.Ejecutar(() => Resultado.Exito("", _dal.Iniciar(idCita, idOdontologo)));

    public Consulta? Obtener(int id) => _dal.Obtener(id);
    public List<ConsultaTratamiento> Tratamientos(int id) => _dal.ListarTratamientos(id);
    public List<ConsultaDiagnostico> Diagnosticos(int id) => _dal.ListarDiagnosticos(id);

    public Prefactura Prefactura(int idConsulta)
        => new() { Consulta = _dal.Obtener(idConsulta) ?? new Consulta(), Detalle = _dal.ListarTratamientos(idConsulta) };

    public Resultado AgregarTratamiento(ConsultaTratamiento t)
    {
        if (t.Pieza_Dental.HasValue && !Fdi.EsValida(t.Pieza_Dental.Value)) return Resultado.Error("Pieza dental no válida (notación FDI).");
        if (t.Cantidad is < 1 or > 100) return Resultado.Error("La cantidad debe estar entre 1 y 100.");
        if (!string.IsNullOrWhiteSpace(t.Cara))
        {
            t.Cara = new string(t.Cara.ToUpperInvariant().Where(char.IsLetter).Distinct().ToArray());
            if (t.Cara.Any(ch => !"OMDVLP".Contains(ch))) return Resultado.Error("Cara no válida (use O, M, D, V, L o P).");
        }
        else t.Cara = null;
        if (t.Estado is not ("Recomendado" or "En curso" or "Realizado")) t.Estado = "Realizado";
        return Seguro.Ejecutar(() => Resultado.Exito("Tratamiento agregado.", _dal.AgregarTratamiento(t)));
    }

    public Resultado EliminarTratamiento(int id) => Seguro.Ejecutar(() => { _dal.EliminarTratamiento(id); return Resultado.Exito("Tratamiento quitado."); });

    public Resultado AgregarDiagnostico(ConsultaDiagnostico d)
    {
        if (d.Pieza_Dental.HasValue && !Fdi.EsValida(d.Pieza_Dental.Value)) return Resultado.Error("Pieza dental no válida.");
        return Seguro.Ejecutar(() => Resultado.Exito("Diagnóstico agregado.", _dal.AgregarDiagnostico(d)));
    }
    public Resultado EliminarDiagnostico(int idConsulta, int idDiagnostico) => Seguro.Ejecutar(() => { _dal.EliminarDiagnostico(idConsulta, idDiagnostico); return Resultado.Exito("Diagnóstico quitado."); });
    public Resultado GuardarDiagnosticoGeneral(int id, string? texto) => Seguro.Ejecutar(() => { _dal.GuardarDiagnosticoGeneral(id, texto); return Resultado.Exito("Guardado."); });

    public Resultado Finalizar(int id, string? diagnosticoGeneral)
    {
        var c = _dal.Obtener(id);
        if (c == null) return Resultado.Error("Consulta no encontrada.");
        if ((diagnosticoGeneral ?? c.Diagnostico_General ?? "").Trim().Length < 5)
            return Resultado.Error("Escriba el diagnóstico general (mínimo 5 caracteres) antes de finalizar la consulta.");
        if ((diagnosticoGeneral ?? "").Length > 500) return Resultado.Error("El diagnóstico general admite hasta 500 caracteres.");
        return Seguro.Ejecutar(() => { _dal.Finalizar(id, diagnosticoGeneral); return Resultado.Exito("Consulta finalizada. La cita pasó a Secretaría para el cobro."); });
    }

    public List<Cita> AgendaDelDia(int idOdontologo, DateTime fecha) => _citas.Listar(fecha, fecha, idOdontologo);
    public Cita? Cita(int idCita) => _citas.Obtener(idCita);
}

/* ============================ COBROS ============================ */
public class CobroBLL
{
    private readonly PagoDAL _dal;
    private readonly PacienteDAL _pacientes;
    public CobroBLL(PagoDAL dal, PacienteDAL pacientes) { _dal = dal; _pacientes = pacientes; }
    public List<CobroPendiente> Pendientes(string? buscar = null, int? idPaciente = null) => _dal.ListarPendientes(buscar, idPaciente);
    public Pago? Pago(int id) => _dal.Obtener(id);
    public List<Pago> Pagos(DateTime? desde, DateTime? hasta) => _dal.Listar(desde, hasta);
    public List<Pago> PagosDeConsulta(int idConsulta) => _dal.Listar(null, null, idConsulta).OrderBy(p => p.Fecha_Pago).ThenBy(p => p.Id_Pago).ToList();
    public CuentaConsulta? Cuenta(int idConsulta) => _dal.Cuenta(idConsulta);

    public EstadoCuenta EstadoCuenta(int idPaciente)
    {
        var ec = _dal.EstadoCuenta(idPaciente);
        ec.Paciente = _pacientes.Obtener(idPaciente) ?? new Paciente();
        return ec;
    }

    /// <summary>Anula un pago (no se borra: queda Anulado con motivo, usuario y fecha). El saldo de la consulta se recalcula.</summary>
    public Resultado Anular(int idPago, string? motivo, int idUsuario)
    {
        motivo = motivo?.Trim() ?? "";
        if (motivo.Length < 5) return Resultado.Error("Escriba el motivo de la anulación (mínimo 5 caracteres).");
        if (motivo.Length > 300) return Resultado.Error("El motivo de la anulación admite hasta 300 caracteres.");
        var pago = _dal.Obtener(idPago);
        if (pago == null) return Resultado.Error("El pago no existe.");
        if (pago.Anulado) return Resultado.Error("Este pago ya fue anulado.");
        return Seguro.Ejecutar(() =>
        {
            _dal.Anular(idPago, motivo, idUsuario);
            var c = _dal.Cuenta(pago.Id_Consulta);
            var msg = $"Pago N° {idPago:D6} anulado. " + (c == null ? "" :
                c.Saldo > 0 ? $"Saldo pendiente de la consulta: Bs {c.Saldo:N2} ({c.Estado_Cuenta})." : "La consulta sigue pagada por completo.");
            return Resultado.Exito(msg, idPago);
        });
    }

    /// <summary>Registra un pago total o parcial (abono). No puede superar el saldo pendiente.</summary>
    public Resultado Cobrar(int idConsulta, int idMetodo, int idUsuario, decimal monto, string? obs)
    {
        if (idMetodo <= 0) return Resultado.Error("Seleccione el método de pago.");
        if (monto <= 0) return Resultado.Error("El monto a pagar debe ser mayor a cero.");
        if (decimal.Round(monto, 2) != monto) return Resultado.Error("El monto admite como máximo 2 decimales.");
        var cuenta = _dal.Cuenta(idConsulta);
        if (cuenta == null) return Resultado.Error("Consulta no encontrada.");
        if (cuenta.Saldo <= 0) return Resultado.Error("Esta consulta ya está pagada por completo.");
        if (monto > cuenta.Saldo) return Resultado.Error($"El monto (Bs {monto:N2}) supera el saldo pendiente (Bs {cuenta.Saldo:N2}).");
        if ((obs?.Length ?? 0) > 300) return Resultado.Error("Las observaciones admiten hasta 300 caracteres.");
        return Seguro.Ejecutar(() =>
        {
            var id = _dal.Registrar(idConsulta, idMetodo, idUsuario, monto, string.IsNullOrWhiteSpace(obs) ? null : obs.Trim());
            var resta = cuenta.Saldo - monto;
            return Resultado.Exito(resta > 0 ? $"Pago parcial registrado. Saldo pendiente: Bs {resta:N2}." : "Pago registrado. La consulta quedó pagada por completo.", id);
        });
    }
}
