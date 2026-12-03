using ClinicaDental.Entidades;

namespace ClinicaDental.Datos;

public class UsuarioDAL
{
    private readonly Conexion _cn;
    public UsuarioDAL(Conexion cn) => _cn = cn;

    public List<Rol> ListarRoles() => _cn.Listar<Rol>("sp_Rol_Listar");
    public Usuario? ObtenerParaLogin(string usuario) => _cn.Obtener<Usuario>("sp_Usuario_ObtenerParaLogin", new { Usuario = usuario });
    public Usuario? ObtenerPorEmail(string email) => _cn.Obtener<Usuario>("sp_Usuario_ObtenerPorEmail", new { Email = email });
    public Usuario? ObtenerPorToken(string token) => _cn.Obtener<Usuario>("sp_Usuario_ObtenerPorToken", new { Token = token });
    public List<Usuario> Listar(string? buscar = null, int? idRol = null) => _cn.Listar<Usuario>("sp_Usuario_Listar", new { Buscar = buscar, Id_Rol = idRol });

    public Usuario? ObtenerPorId(int id)
    {
        Usuario? u = null;
        _cn.LeerVarios("sp_Usuario_ObtenerPorId", new { Id_Usuario = id }, dr =>
        {
            u = Conexion.Mapear<Usuario>(dr).FirstOrDefault();
            if (u != null && dr.NextResult())
                while (dr.Read()) u.IdsEspecialidades.Add(dr.GetInt32(0));
        });
        return u;
    }

    public int Insertar(Usuario u, string? especialidadesCsv) => _cn.EscalarEntero("sp_Usuario_Insertar", new
    {
        u.Id_Rol, u.Nombre, u.Apellido, u.Nombre_Usuario, u.Email, u.Clave, Especialidades = especialidadesCsv
    });

    public void Actualizar(Usuario u, string? especialidadesCsv) => _cn.Ejecutar("sp_Usuario_Actualizar", new
    {
        u.Id_Usuario, u.Id_Rol, u.Nombre, u.Apellido, u.Email, u.Estado, Especialidades = especialidadesCsv
    });

    public void RegistrarIntentoFallido(int id, int max) => _cn.Ejecutar("sp_Usuario_RegistrarIntentoFallido", new { Id_Usuario = id, MaxIntentos = max });
    public void RegistrarAcceso(int id) => _cn.Ejecutar("sp_Usuario_RegistrarAcceso", new { Id_Usuario = id });
    public void CambiarClave(int id, string hash) => _cn.Ejecutar("sp_Usuario_CambiarClave", new { Id_Usuario = id, Clave = hash });
    public void EstablecerClaveTemporal(int id, string hash) => _cn.Ejecutar("sp_Usuario_EstablecerClaveTemporal", new { Id_Usuario = id, Clave = hash });
    public void GuardarToken(int id, string token, int minutos) => _cn.Ejecutar("sp_Usuario_GuardarToken", new { Id_Usuario = id, Token = token, Minutos = minutos });
}

public class CatalogoDAL
{
    private readonly Conexion _cn;
    public CatalogoDAL(Conexion cn) => _cn = cn;

    // Especialidades
    public List<Especialidad> ListarEspecialidades(bool soloActivas = false) => _cn.Listar<Especialidad>("sp_Especialidad_Listar", new { SoloActivas = soloActivas });
    public Especialidad? ObtenerEspecialidad(int id) => _cn.Obtener<Especialidad>("sp_Especialidad_ObtenerPorId", new { Id_Especialidad = id });
    public int GuardarEspecialidad(Especialidad e) => _cn.EscalarEntero("sp_Especialidad_Guardar", new { e.Id_Especialidad, e.Nombre, e.Descripcion, e.Costo_Consulta, e.Estado });

    // Tratamientos
    public List<Tratamiento> ListarTratamientos(int? idEspecialidad = null, bool soloActivos = false) => _cn.Listar<Tratamiento>("sp_Tratamiento_Listar", new { Id_Especialidad = idEspecialidad, SoloActivos = soloActivos });
    public Tratamiento? ObtenerTratamiento(int id) => _cn.Obtener<Tratamiento>("sp_Tratamiento_ObtenerPorId", new { Id_Tratamiento = id });
    public int GuardarTratamiento(Tratamiento t) => _cn.EscalarEntero("sp_Tratamiento_Guardar", new { t.Id_Tratamiento, t.Id_Especialidad, t.Nombre, t.Descripcion, t.Costo, t.Requiere_Pieza, t.Estado, t.Turnos_Sugeridos });

    // Consultorios
    public List<Consultorio> ListarConsultorios(bool soloDisponibles = false) => _cn.Listar<Consultorio>("sp_Consultorio_Listar", new { SoloDisponibles = soloDisponibles });
    public Consultorio? ObtenerConsultorio(int id) => _cn.Obtener<Consultorio>("sp_Consultorio_ObtenerPorId", new { Id_Consultorio = id });
    public int GuardarConsultorio(Consultorio c) => _cn.EscalarEntero("sp_Consultorio_Guardar", new { c.Id_Consultorio, c.Nombre, c.Descripcion, c.Estado });
    public List<Consultorio> ConsultoriosDisponibles(DateTime fecha, TimeSpan hora, int duracion, int? excluirCita = null)
        => _cn.Listar<Consultorio>("sp_Consultorio_Disponibles", new { Fecha = fecha.Date, Hora = hora, Duracion_Min = duracion, Id_Cita_Excluir = excluirCita });

    // Métodos de pago
    public List<MetodoPago> ListarMetodosPago(bool soloActivos = false) => _cn.Listar<MetodoPago>("sp_MetodoPago_Listar", new { SoloActivos = soloActivos });
    public MetodoPago? ObtenerMetodoPago(int id) => _cn.Obtener<MetodoPago>("sp_MetodoPago_ObtenerPorId", new { Id_Metodo_Pago = id });
    public int GuardarMetodoPago(MetodoPago m) => _cn.EscalarEntero("sp_MetodoPago_Guardar", new { m.Id_Metodo_Pago, m.Nombre, m.Descripcion, m.Estado });

    // Diagnósticos
    public List<Diagnostico> ListarDiagnosticos() => _cn.Listar<Diagnostico>("sp_Diagnostico_Listar");
    public int GuardarDiagnostico(Diagnostico d) => _cn.EscalarEntero("sp_Diagnostico_Guardar", new { d.Id_Diagnostico, d.Nombre, d.Descripcion });

    // Odontólogos
    public List<Odontologo> ListarOdontologos(int? idEspecialidad = null) => _cn.Listar<Odontologo>("sp_Odontologo_Listar", new { Id_Especialidad = idEspecialidad });
}

public class HorarioDAL
{
    private readonly Conexion _cn;
    public HorarioDAL(Conexion cn) => _cn = cn;
    public List<HorarioOdontologo> Listar(int? idUsuario = null) => _cn.Listar<HorarioOdontologo>("sp_Horario_Listar", new { Id_Usuario = idUsuario });
    public HorarioOdontologo? Obtener(int id) => _cn.Obtener<HorarioOdontologo>("sp_Horario_ObtenerPorId", new { Id_Horario = id });
    public int Guardar(HorarioOdontologo h) => _cn.EscalarEntero("sp_Horario_Guardar", new { h.Id_Horario, h.Id_Usuario, h.Dia_Semana, h.Hora_Inicio, h.Hora_Fin, h.Duracion_Turno });
    public void Eliminar(int id) => _cn.Ejecutar("sp_Horario_Eliminar", new { Id_Horario = id });
}

public class PacienteDAL
{
    private readonly Conexion _cn;
    public PacienteDAL(Conexion cn) => _cn = cn;
    public List<Paciente> Listar(string? buscar = null) => _cn.Listar<Paciente>("sp_Paciente_Listar", new { Buscar = buscar });
    public Paciente? Obtener(int id) => _cn.Obtener<Paciente>("sp_Paciente_ObtenerPorId", new { Id_Paciente = id });

    private static object Parametros(Paciente p, bool conId) => conId
        ? new { p.Id_Paciente, p.CI_NIT, p.Nombre, p.Apellido, p.Fecha_Nacimiento, p.Sexo, p.Telefono, p.Email, p.Direccion, p.Antecedentes, p.Alergias, p.Medicamentos, p.Observaciones }
        : new { p.CI_NIT, p.Nombre, p.Apellido, p.Fecha_Nacimiento, p.Sexo, p.Telefono, p.Email, p.Direccion, p.Antecedentes, p.Alergias, p.Medicamentos, p.Observaciones };

    public int Insertar(Paciente p) => _cn.EscalarEntero("sp_Paciente_Insertar", Parametros(p, false));
    public void Actualizar(Paciente p) => _cn.Ejecutar("sp_Paciente_Actualizar", Parametros(p, true));

    public HistorialPaciente Historial(int idPaciente)
    {
        var h = new HistorialPaciente { Paciente = Obtener(idPaciente) ?? new Paciente() };
        _cn.LeerVarios("sp_Paciente_Historial", new { Id_Paciente = idPaciente }, dr =>
        {
            h.Consultas = Conexion.Mapear<ConsultaResumen>(dr);
            dr.NextResult(); h.Tratamientos = Conexion.Mapear<ConsultaTratamiento>(dr);
            dr.NextResult(); h.Diagnosticos = Conexion.Mapear<ConsultaDiagnostico>(dr);
        });
        return h;
    }
}

public class CitaDAL
{
    private readonly Conexion _cn;
    public CitaDAL(Conexion cn) => _cn = cn;

    public List<TurnoDisponible> HorariosDisponibles(int idOdontologo, DateTime fecha, int? excluirCita = null, int turnosAdicionales = 0)
        => _cn.Listar<TurnoDisponible>("sp_Cita_HorariosDisponibles", new { Id_Odontologo = idOdontologo, Fecha = fecha.Date, Id_Cita_Excluir = excluirCita, Turnos_Adicionales = turnosAdicionales });

    public int Insertar(Cita c, int turnosAdicionales = 0, string? motivoAdicional = null) => _cn.EscalarEntero("sp_Cita_Insertar", new
    {
        c.Id_Paciente, c.Id_Odontologo, c.Id_Usuario_Registro, c.Id_Consultorio, c.Id_Especialidad,
        Fecha = c.Fecha.Date, c.Hora, c.Motivo, c.Id_Cita_Origen,
        Turnos_Adicionales = turnosAdicionales, Motivo_Adicional = motivoAdicional
    });

    /// <summary>Agrega turnos adicionales consecutivos a una cita existente.</summary>
    public int AgregarTurnoAdicional(int idCita, int cantidad, string motivo, int idUsuario)
        => _cn.EscalarEntero("sp_Cita_AgregarTurnoAdicional", new { Id_Cita = idCita, Cantidad = cantidad, Motivo = motivo, Id_Usuario_Registro = idUsuario });

    public List<Cita> Listar(DateTime? desde, DateTime? hasta, int? idOdontologo = null, string? estado = null, string? buscar = null, int? idPaciente = null)
        => _cn.Listar<Cita>("sp_Cita_Listar", new { Desde = desde?.Date, Hasta = hasta?.Date, Id_Odontologo = idOdontologo, Estado = estado, Buscar = buscar, Id_Paciente = idPaciente });

    public Cita? Obtener(int id) => _cn.Obtener<Cita>("sp_Cita_ObtenerPorId", new { Id_Cita = id });
    public void Cancelar(int id, string motivo) => _cn.Ejecutar("sp_Cita_Cancelar", new { Id_Cita = id, Motivo_Cancelacion = motivo });
    public void MarcarNoAsistio(int id) => _cn.Ejecutar("sp_Cita_MarcarNoAsistio", new { Id_Cita = id });
    public int Reprogramar(int id, int idOdontologo, int idConsultorio, DateTime fecha, TimeSpan hora, int idUsuario)
        => _cn.EscalarEntero("sp_Cita_Reprogramar", new { Id_Cita = id, Id_Odontologo = idOdontologo, Id_Consultorio = idConsultorio, Fecha = fecha.Date, Hora = hora, Id_Usuario_Registro = idUsuario });
    public ResumenInicio Resumen(DateTime fecha) => _cn.Obtener<ResumenInicio>("sp_Dashboard_Resumen", new { Fecha = fecha.Date }) ?? new();
}

public class ConsultaDAL
{
    private readonly Conexion _cn;
    public ConsultaDAL(Conexion cn) => _cn = cn;

    public int Iniciar(int idCita, int idOdontologo) => _cn.EscalarEntero("sp_Consulta_Iniciar", new { Id_Cita = idCita, Id_Odontologo = idOdontologo });
    public Consulta? Obtener(int id) => _cn.Obtener<Consulta>("sp_Consulta_ObtenerPorId", new { Id_Consulta = id });
    public void GuardarDiagnosticoGeneral(int id, string? texto) => _cn.Ejecutar("sp_Consulta_GuardarDiagnosticoGeneral", new { Id_Consulta = id, Diagnostico_General = texto });
    public void Finalizar(int id, string? diagnostico) => _cn.Ejecutar("sp_Consulta_Finalizar", new { Id_Consulta = id, Diagnostico_General = diagnostico });

    public int AgregarTratamiento(ConsultaTratamiento t) => _cn.EscalarEntero("sp_ConsultaTratamiento_Agregar", new
    {
        t.Id_Consulta, t.Id_Tratamiento, Pieza_Dental = t.Pieza_Dental, t.Cara, t.Cantidad, t.Estado, t.Observaciones
    });
    public void EliminarTratamiento(int id) => _cn.Ejecutar("sp_ConsultaTratamiento_Eliminar", new { Id_Consulta_Tratamiento = id });
    public List<ConsultaTratamiento> ListarTratamientos(int idConsulta) => _cn.Listar<ConsultaTratamiento>("sp_ConsultaTratamiento_Listar", new { Id_Consulta = idConsulta });

    public int AgregarDiagnostico(ConsultaDiagnostico d) => _cn.EscalarEntero("sp_ConsultaDiagnostico_Agregar", new { d.Id_Consulta, d.Id_Diagnostico, d.Pieza_Dental, d.Observaciones });
    public void EliminarDiagnostico(int idConsulta, int idDiagnostico) => _cn.Ejecutar("sp_ConsultaDiagnostico_Eliminar", new { Id_Consulta = idConsulta, Id_Diagnostico = idDiagnostico });
    public List<ConsultaDiagnostico> ListarDiagnosticos(int idConsulta) => _cn.Listar<ConsultaDiagnostico>("sp_ConsultaDiagnostico_Listar", new { Id_Consulta = idConsulta });
}

public class PagoDAL
{
    private readonly Conexion _cn;
    public PagoDAL(Conexion cn) => _cn = cn;
    public List<CobroPendiente> ListarPendientes(string? buscar = null, int? idPaciente = null) => _cn.Listar<CobroPendiente>("sp_Cobro_ListarPendientes", new { Buscar = buscar, Id_Paciente = idPaciente });
    public int Registrar(int idConsulta, int idMetodo, int idUsuario, decimal monto, string? obs) => _cn.EscalarEntero("sp_Pago_Registrar", new { Id_Consulta = idConsulta, Id_Metodo_Pago = idMetodo, Id_Usuario_Cobro = idUsuario, Monto = monto, Observaciones = obs });
    public void Anular(int idPago, string motivo, int idUsuario) => _cn.Ejecutar("sp_Pago_Anular", new { Id_Pago = idPago, Motivo = motivo, Id_Usuario_Anula = idUsuario });
    public Pago? Obtener(int id) => _cn.Obtener<Pago>("sp_Pago_ObtenerPorId", new { Id_Pago = id });
    public List<Pago> Listar(DateTime? desde, DateTime? hasta, int? idConsulta = null) => _cn.Listar<Pago>("sp_Pago_Listar", new { Desde = desde?.Date, Hasta = hasta?.Date, Id_Consulta = idConsulta });
    public CuentaConsulta? Cuenta(int idConsulta) => _cn.Obtener<CuentaConsulta>("sp_Cuenta_Consulta", new { Id_Consulta = idConsulta });

    public EstadoCuenta EstadoCuenta(int idPaciente)
    {
        var ec = new EstadoCuenta();
        _cn.LeerVarios("sp_Paciente_EstadoCuenta", new { Id_Paciente = idPaciente }, dr =>
        {
            ec.Consultas = Conexion.Mapear<CuentaConsulta>(dr);
            dr.NextResult(); ec.Pagos = Conexion.Mapear<Pago>(dr);
        });
        return ec;
    }
}
