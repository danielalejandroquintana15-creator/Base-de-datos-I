/* =====================================================================
   02_ProcedimientosAlmacenados.sql  -  Todos los procedimientos almacenados
   La aplicación web SOLO accede a la base de datos mediante estos SPs.
   Se pueden ejecutar varias veces (CREATE OR ALTER, requiere SQL Server 2016 SP1+).
   ===================================================================== */
USE ClinicaDB;
GO

/* =========================== ROLES =========================== */
CREATE OR ALTER PROCEDURE sp_Rol_Listar
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id_Rol, Nombre_Rol FROM Rol ORDER BY Id_Rol;
END
GO

/* =========================== USUARIOS =========================== */
CREATE OR ALTER VIEW vw_Usuario
AS
    SELECT u.Id_Usuario, u.Id_Rol, r.Nombre_Rol, u.Nombre, u.Apellido, u.Nombre_Usuario, u.Email,
           u.Clave, u.Estado_Clave, u.Estado, u.Intentos_Fallidos, u.Token_Recuperacion, u.Token_Expiracion,
           u.Fecha_Creacion, u.Ultimo_Acceso,
           Especialidades = STUFF((SELECT ', ' + e.Nombre
                                   FROM Odontologo_Especialidad oe
                                   JOIN Especialidad e ON e.Id_Especialidad = oe.Id_Especialidad
                                   WHERE oe.Id_Usuario = u.Id_Usuario
                                   ORDER BY e.Nombre
                                   FOR XML PATH(''), TYPE).value('.','NVARCHAR(500)'), 1, 2, '')
    FROM Usuario u
    JOIN Rol r ON r.Id_Rol = u.Id_Rol;
GO

-- Login: busca por nombre de usuario o por correo
CREATE OR ALTER PROCEDURE sp_Usuario_ObtenerParaLogin
    @Usuario NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_Usuario WHERE Nombre_Usuario = @Usuario OR Email = @Usuario;
END
GO

CREATE OR ALTER PROCEDURE sp_Usuario_RegistrarIntentoFallido
    @Id_Usuario  INT,
    @MaxIntentos INT = 5
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Usuario
       SET Intentos_Fallidos = Intentos_Fallidos + 1,
           Estado_Clave = CASE WHEN Intentos_Fallidos + 1 >= @MaxIntentos THEN 'Bloqueada' ELSE Estado_Clave END
     WHERE Id_Usuario = @Id_Usuario;
    SELECT Intentos_Fallidos, Estado_Clave FROM Usuario WHERE Id_Usuario = @Id_Usuario;
END
GO

CREATE OR ALTER PROCEDURE sp_Usuario_RegistrarAcceso
    @Id_Usuario INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Usuario SET Intentos_Fallidos = 0, Ultimo_Acceso = SYSDATETIME() WHERE Id_Usuario = @Id_Usuario;
END
GO

CREATE OR ALTER PROCEDURE sp_Usuario_Listar
    @Buscar NVARCHAR(100) = NULL,
    @Id_Rol INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_Usuario
    WHERE (@Id_Rol IS NULL OR Id_Rol = @Id_Rol)
      AND (@Buscar IS NULL OR @Buscar = ''
           OR Nombre LIKE '%' + @Buscar + '%' OR Apellido LIKE '%' + @Buscar + '%'
           OR Nombre_Usuario LIKE '%' + @Buscar + '%' OR Email LIKE '%' + @Buscar + '%')
    ORDER BY Nombre_Rol, Apellido, Nombre;
END
GO

CREATE OR ALTER PROCEDURE sp_Usuario_ObtenerPorId
    @Id_Usuario INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_Usuario WHERE Id_Usuario = @Id_Usuario;
    SELECT Id_Especialidad FROM Odontologo_Especialidad WHERE Id_Usuario = @Id_Usuario;
END
GO

CREATE OR ALTER PROCEDURE sp_Usuario_ObtenerPorEmail
    @Email NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_Usuario WHERE Email = @Email;
END
GO

CREATE OR ALTER PROCEDURE sp_Usuario_ObtenerPorToken
    @Token NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_Usuario
    WHERE Token_Recuperacion = @Token AND Token_Expiracion > SYSDATETIME();
END
GO

-- Asigna especialidades a un odontólogo. @Especialidades = lista separada por comas, ej. '1,3,4'
CREATE OR ALTER PROCEDURE sp_Usuario_AsignarEspecialidades
    @Id_Usuario     INT,
    @Especialidades NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Odontologo_Especialidad WHERE Id_Usuario = @Id_Usuario;
    INSERT INTO Odontologo_Especialidad (Id_Usuario, Id_Especialidad)
    SELECT DISTINCT @Id_Usuario, CAST(value AS INT)
    FROM STRING_SPLIT(ISNULL(@Especialidades, ''), ',')
    WHERE LTRIM(RTRIM(value)) <> '';
END
GO

CREATE OR ALTER PROCEDURE sp_Usuario_Insertar
    @Id_Rol         INT,
    @Nombre         NVARCHAR(50),
    @Apellido       NVARCHAR(50),
    @Nombre_Usuario NVARCHAR(30),
    @Email          NVARCHAR(100),
    @Clave          NVARCHAR(256),     -- hash de la clave temporal
    @Especialidades NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM Usuario WHERE Nombre_Usuario = @Nombre_Usuario)
        THROW 50001, 'El nombre de usuario ya existe.', 1;
    IF EXISTS (SELECT 1 FROM Usuario WHERE Email = @Email)
        THROW 50002, 'Ya existe un usuario registrado con ese correo.', 1;

    BEGIN TRAN;
        INSERT INTO Usuario (Id_Rol, Nombre, Apellido, Nombre_Usuario, Email, Clave, Estado_Clave, Estado)
        VALUES (@Id_Rol, @Nombre, @Apellido, @Nombre_Usuario, @Email, @Clave, 'Temporal', 'Activo');
        DECLARE @Id INT = SCOPE_IDENTITY();
        IF @Especialidades IS NOT NULL
            EXEC sp_Usuario_AsignarEspecialidades @Id, @Especialidades;
    COMMIT;
    SELECT @Id AS Id_Usuario;
END
GO

CREATE OR ALTER PROCEDURE sp_Usuario_Actualizar
    @Id_Usuario     INT,
    @Id_Rol         INT,
    @Nombre         NVARCHAR(50),
    @Apellido       NVARCHAR(50),
    @Email          NVARCHAR(100),
    @Estado         NVARCHAR(10),
    @Especialidades NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM Usuario WHERE Email = @Email AND Id_Usuario <> @Id_Usuario)
        THROW 50002, 'Ya existe otro usuario registrado con ese correo.', 1;
    BEGIN TRAN;
        UPDATE Usuario
           SET Id_Rol = @Id_Rol, Nombre = @Nombre, Apellido = @Apellido, Email = @Email, Estado = @Estado
         WHERE Id_Usuario = @Id_Usuario;
        EXEC sp_Usuario_AsignarEspecialidades @Id_Usuario, @Especialidades;
    COMMIT;
END
GO

-- Clave definitiva elegida por el usuario
CREATE OR ALTER PROCEDURE sp_Usuario_CambiarClave
    @Id_Usuario INT,
    @Clave      NVARCHAR(256)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Usuario
       SET Clave = @Clave, Estado_Clave = 'Activa', Intentos_Fallidos = 0,
           Token_Recuperacion = NULL, Token_Expiracion = NULL
     WHERE Id_Usuario = @Id_Usuario;
END
GO

-- Clave temporal (alta, reseteo por el administrador). Desbloquea al usuario.
CREATE OR ALTER PROCEDURE sp_Usuario_EstablecerClaveTemporal
    @Id_Usuario INT,
    @Clave      NVARCHAR(256)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Usuario
       SET Clave = @Clave, Estado_Clave = 'Temporal', Intentos_Fallidos = 0,
           Token_Recuperacion = NULL, Token_Expiracion = NULL
     WHERE Id_Usuario = @Id_Usuario;
END
GO

CREATE OR ALTER PROCEDURE sp_Usuario_GuardarToken
    @Id_Usuario INT,
    @Token      NVARCHAR(100),
    @Minutos    INT = 30
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Usuario
       SET Token_Recuperacion = @Token, Token_Expiracion = DATEADD(MINUTE, @Minutos, SYSDATETIME())
     WHERE Id_Usuario = @Id_Usuario;
END
GO

/* =========================== ESPECIALIDADES =========================== */
CREATE OR ALTER PROCEDURE sp_Especialidad_Listar
    @SoloActivas BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.Id_Especialidad, e.Nombre, e.Descripcion, e.Costo_Consulta, e.Estado,
           Odontologos = (SELECT COUNT(*) FROM Odontologo_Especialidad oe
                          JOIN Usuario u ON u.Id_Usuario = oe.Id_Usuario AND u.Estado = 'Activo'
                          WHERE oe.Id_Especialidad = e.Id_Especialidad)
    FROM Especialidad e
    WHERE @SoloActivas = 0 OR e.Estado = 'Activo'
    ORDER BY e.Nombre;
END
GO

CREATE OR ALTER PROCEDURE sp_Especialidad_ObtenerPorId
    @Id_Especialidad INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id_Especialidad, Nombre, Descripcion, Costo_Consulta, Estado, Odontologos = 0
    FROM Especialidad WHERE Id_Especialidad = @Id_Especialidad;
END
GO

CREATE OR ALTER PROCEDURE sp_Especialidad_Guardar   -- inserta si @Id_Especialidad = 0, si no actualiza
    @Id_Especialidad INT,
    @Nombre          NVARCHAR(60),
    @Descripcion     NVARCHAR(250),
    @Costo_Consulta  DECIMAL(10,2),
    @Estado          NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Especialidad WHERE Nombre = @Nombre AND Id_Especialidad <> @Id_Especialidad)
        THROW 50010, 'Ya existe una especialidad con ese nombre.', 1;
    IF @Id_Especialidad = 0
    BEGIN
        INSERT INTO Especialidad (Nombre, Descripcion, Costo_Consulta, Estado)
        VALUES (@Nombre, @Descripcion, @Costo_Consulta, @Estado);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
    END
    ELSE
    BEGIN
        UPDATE Especialidad SET Nombre = @Nombre, Descripcion = @Descripcion,
               Costo_Consulta = @Costo_Consulta, Estado = @Estado
        WHERE Id_Especialidad = @Id_Especialidad;
        SELECT @Id_Especialidad AS Id;
    END
END
GO

/* =========================== TRATAMIENTOS =========================== */
CREATE OR ALTER PROCEDURE sp_Tratamiento_Listar
    @Id_Especialidad INT = NULL,
    @SoloActivos     BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.Id_Tratamiento, t.Id_Especialidad, e.Nombre AS Especialidad, t.Nombre, t.Descripcion,
           t.Costo, t.Requiere_Pieza, t.Estado, t.Turnos_Sugeridos
    FROM Tratamiento t
    JOIN Especialidad e ON e.Id_Especialidad = t.Id_Especialidad
    WHERE (@Id_Especialidad IS NULL OR t.Id_Especialidad = @Id_Especialidad)
      AND (@SoloActivos = 0 OR t.Estado = 'Activo')
    ORDER BY e.Nombre, t.Nombre;
END
GO

CREATE OR ALTER PROCEDURE sp_Tratamiento_ObtenerPorId
    @Id_Tratamiento INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.Id_Tratamiento, t.Id_Especialidad, e.Nombre AS Especialidad, t.Nombre, t.Descripcion,
           t.Costo, t.Requiere_Pieza, t.Estado, t.Turnos_Sugeridos
    FROM Tratamiento t JOIN Especialidad e ON e.Id_Especialidad = t.Id_Especialidad
    WHERE t.Id_Tratamiento = @Id_Tratamiento;
END
GO

CREATE OR ALTER PROCEDURE sp_Tratamiento_Guardar
    @Id_Tratamiento  INT,
    @Id_Especialidad INT,
    @Nombre          NVARCHAR(100),
    @Descripcion     NVARCHAR(500),
    @Costo           DECIMAL(10,2),
    @Requiere_Pieza  BIT,
    @Estado          NVARCHAR(10),
    @Turnos_Sugeridos TINYINT = 0
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Tratamiento WHERE Nombre = @Nombre AND Id_Tratamiento <> @Id_Tratamiento)
        THROW 50020, 'Ya existe un tratamiento con ese nombre.', 1;
    IF @Costo IS NULL OR @Costo < 0 OR @Costo > 100000
        THROW 50021, N'El costo del tratamiento debe estar entre Bs 0 y Bs 100,000.', 1;
    IF @Id_Tratamiento = 0
    BEGIN
        INSERT INTO Tratamiento (Id_Especialidad, Nombre, Descripcion, Costo, Requiere_Pieza, Estado, Turnos_Sugeridos)
        VALUES (@Id_Especialidad, @Nombre, @Descripcion, @Costo, @Requiere_Pieza, @Estado, @Turnos_Sugeridos);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
    END
    ELSE
    BEGIN
        UPDATE Tratamiento SET Id_Especialidad = @Id_Especialidad, Nombre = @Nombre, Descripcion = @Descripcion,
               Costo = @Costo, Requiere_Pieza = @Requiere_Pieza, Estado = @Estado, Turnos_Sugeridos = @Turnos_Sugeridos
        WHERE Id_Tratamiento = @Id_Tratamiento;   -- las consultas anteriores conservan su Costo_unitario
        SELECT @Id_Tratamiento AS Id;
    END
END
GO

/* =========================== CONSULTORIOS =========================== */
CREATE OR ALTER PROCEDURE sp_Consultorio_Listar
    @SoloDisponibles BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id_Consultorio, Nombre, Descripcion, Estado FROM Consultorio
    WHERE @SoloDisponibles = 0 OR Estado = 'Disponible'
    ORDER BY Nombre;
END
GO

CREATE OR ALTER PROCEDURE sp_Consultorio_ObtenerPorId
    @Id_Consultorio INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id_Consultorio, Nombre, Descripcion, Estado FROM Consultorio WHERE Id_Consultorio = @Id_Consultorio;
END
GO

CREATE OR ALTER PROCEDURE sp_Consultorio_Guardar
    @Id_Consultorio INT,
    @Nombre         NVARCHAR(50),
    @Descripcion    NVARCHAR(200),
    @Estado         NVARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Consultorio WHERE Nombre = @Nombre AND Id_Consultorio <> @Id_Consultorio)
        THROW 50030, 'Ya existe un consultorio con ese nombre.', 1;
    IF @Id_Consultorio = 0
    BEGIN
        INSERT INTO Consultorio (Nombre, Descripcion, Estado) VALUES (@Nombre, @Descripcion, @Estado);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
    END
    ELSE
    BEGIN
        UPDATE Consultorio SET Nombre = @Nombre, Descripcion = @Descripcion, Estado = @Estado
        WHERE Id_Consultorio = @Id_Consultorio;
        SELECT @Id_Consultorio AS Id;
    END
END
GO

-- Consultorios libres en una fecha/hora (para una duración dada)
CREATE OR ALTER PROCEDURE sp_Consultorio_Disponibles
    @Fecha        DATE,
    @Hora         TIME(0),
    @Duracion_Min INT = 20,
    @Id_Cita_Excluir INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Fin TIME(0) = DATEADD(MINUTE, @Duracion_Min, @Hora);
    SELECT co.Id_Consultorio, co.Nombre, co.Descripcion, co.Estado
    FROM Consultorio co
    WHERE co.Estado = 'Disponible'
      AND NOT EXISTS (SELECT 1 FROM Cita c
                      WHERE c.Id_Consultorio = co.Id_Consultorio AND c.Fecha = @Fecha
                        AND c.Estado <> 'Cancelada'
                        AND (@Id_Cita_Excluir IS NULL OR (c.Id_Cita <> @Id_Cita_Excluir AND ISNULL(c.Id_Cita_Principal, 0) <> @Id_Cita_Excluir))
                        AND c.Hora < @Fin AND DATEADD(MINUTE, c.Duracion_Min, c.Hora) > @Hora)
    ORDER BY co.Nombre;
END
GO

/* =========================== METODOS DE PAGO =========================== */
CREATE OR ALTER PROCEDURE sp_MetodoPago_Listar
    @SoloActivos BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id_Metodo_Pago, Nombre, Descripcion, Estado FROM Metodo_Pago
    WHERE @SoloActivos = 0 OR Estado = 'Activo'
    ORDER BY Id_Metodo_Pago;
END
GO

CREATE OR ALTER PROCEDURE sp_MetodoPago_ObtenerPorId
    @Id_Metodo_Pago INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id_Metodo_Pago, Nombre, Descripcion, Estado FROM Metodo_Pago WHERE Id_Metodo_Pago = @Id_Metodo_Pago;
END
GO

CREATE OR ALTER PROCEDURE sp_MetodoPago_Guardar
    @Id_Metodo_Pago INT,
    @Nombre         NVARCHAR(50),
    @Descripcion    NVARCHAR(200),
    @Estado         NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Metodo_Pago WHERE Nombre = @Nombre AND Id_Metodo_Pago <> @Id_Metodo_Pago)
        THROW 50040, N'Ya existe un método de pago con ese nombre.', 1;
    IF @Id_Metodo_Pago = 0
    BEGIN
        INSERT INTO Metodo_Pago (Nombre, Descripcion, Estado) VALUES (@Nombre, @Descripcion, @Estado);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
    END
    ELSE
    BEGIN
        UPDATE Metodo_Pago SET Nombre = @Nombre, Descripcion = @Descripcion, Estado = @Estado
        WHERE Id_Metodo_Pago = @Id_Metodo_Pago;
        SELECT @Id_Metodo_Pago AS Id;
    END
END
GO

/* =========================== DIAGNOSTICOS (catálogo) =========================== */
CREATE OR ALTER PROCEDURE sp_Diagnostico_Listar
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id_Diagnostico, Nombre, Descripcion FROM Diagnostico ORDER BY Nombre;
END
GO

CREATE OR ALTER PROCEDURE sp_Diagnostico_Guardar
    @Id_Diagnostico INT,
    @Nombre         NVARCHAR(100),
    @Descripcion    NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Diagnostico WHERE Nombre = @Nombre AND Id_Diagnostico <> @Id_Diagnostico)
        THROW 50050, N'Ya existe un diagnóstico con ese nombre.', 1;
    IF @Id_Diagnostico = 0
    BEGIN
        INSERT INTO Diagnostico (Nombre, Descripcion) VALUES (@Nombre, @Descripcion);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
    END
    ELSE
    BEGIN
        UPDATE Diagnostico SET Nombre = @Nombre, Descripcion = @Descripcion WHERE Id_Diagnostico = @Id_Diagnostico;
        SELECT @Id_Diagnostico AS Id;
    END
END
GO

/* =========================== HORARIOS DE ODONTÓLOGOS =========================== */
CREATE OR ALTER PROCEDURE sp_Horario_Listar
    @Id_Usuario INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT h.Id_Horario, h.Id_Usuario, u.Nombre + ' ' + u.Apellido AS Odontologo,
           h.Dia_Semana, h.Hora_Inicio, h.Hora_Fin, h.Duracion_Turno
    FROM Horario_Doctor h
    JOIN Usuario u ON u.Id_Usuario = h.Id_Usuario
    WHERE @Id_Usuario IS NULL OR h.Id_Usuario = @Id_Usuario
    ORDER BY u.Apellido, u.Nombre, h.Dia_Semana, h.Hora_Inicio;
END
GO

CREATE OR ALTER PROCEDURE sp_Horario_ObtenerPorId
    @Id_Horario INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT h.Id_Horario, h.Id_Usuario, u.Nombre + ' ' + u.Apellido AS Odontologo,
           h.Dia_Semana, h.Hora_Inicio, h.Hora_Fin, h.Duracion_Turno
    FROM Horario_Doctor h JOIN Usuario u ON u.Id_Usuario = h.Id_Usuario
    WHERE h.Id_Horario = @Id_Horario;
END
GO

CREATE OR ALTER PROCEDURE sp_Horario_Guardar
    @Id_Horario     INT,
    @Id_Usuario     INT,
    @Dia_Semana     TINYINT,
    @Hora_Inicio    TIME(0),
    @Hora_Fin       TIME(0),
    @Duracion_Turno INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Usuario u JOIN Rol r ON r.Id_Rol = u.Id_Rol
                   WHERE u.Id_Usuario = @Id_Usuario AND r.Nombre_Rol = 'Odontologo')
        THROW 50060, N'El usuario seleccionado no es odontólogo.', 1;
    IF EXISTS (SELECT 1 FROM Horario_Doctor
               WHERE Id_Usuario = @Id_Usuario AND Dia_Semana = @Dia_Semana AND Id_Horario <> @Id_Horario
                 AND Hora_Inicio < @Hora_Fin AND Hora_Fin > @Hora_Inicio)
        THROW 50061, N'El horario se cruza con otro turno del mismo odontólogo ese día.', 1;
    IF @Id_Horario = 0
    BEGIN
        INSERT INTO Horario_Doctor (Id_Usuario, Dia_Semana, Hora_Inicio, Hora_Fin, Duracion_Turno)
        VALUES (@Id_Usuario, @Dia_Semana, @Hora_Inicio, @Hora_Fin, @Duracion_Turno);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
    END
    ELSE
    BEGIN
        UPDATE Horario_Doctor SET Id_Usuario = @Id_Usuario, Dia_Semana = @Dia_Semana,
               Hora_Inicio = @Hora_Inicio, Hora_Fin = @Hora_Fin, Duracion_Turno = @Duracion_Turno
        WHERE Id_Horario = @Id_Horario;
        SELECT @Id_Horario AS Id;
    END
END
GO

CREATE OR ALTER PROCEDURE sp_Horario_Eliminar
    @Id_Horario INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Horario_Doctor WHERE Id_Horario = @Id_Horario;
END
GO

/* =========================== ODONTÓLOGOS =========================== */
CREATE OR ALTER PROCEDURE sp_Odontologo_Listar
    @Id_Especialidad INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.Id_Usuario, u.Nombre + ' ' + u.Apellido AS NombreCompleto, v.Especialidades
    FROM Usuario u
    JOIN Rol r ON r.Id_Rol = u.Id_Rol AND r.Nombre_Rol = 'Odontologo'
    JOIN vw_Usuario v ON v.Id_Usuario = u.Id_Usuario
    WHERE u.Estado = 'Activo'
      AND (@Id_Especialidad IS NULL
           OR EXISTS (SELECT 1 FROM Odontologo_Especialidad oe
                      WHERE oe.Id_Usuario = u.Id_Usuario AND oe.Id_Especialidad = @Id_Especialidad))
    ORDER BY u.Apellido, u.Nombre;
END
GO

/* =========================== PACIENTES =========================== */
CREATE OR ALTER PROCEDURE sp_Paciente_Listar
    @Buscar NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 300 p.Id_Paciente, p.CI_NIT, p.Nombre, p.Apellido, p.Fecha_Nacimiento, p.Sexo, p.Telefono,
           p.Email, p.Direccion, p.Fecha_Registro, h.Id_Historial,
           h.Antecedentes, h.Alergias, h.Medicamentos, h.Observaciones,
           Saldo_Pendiente = ISNULL((SELECT SUM(cc.Saldo) FROM vw_Cuenta_Consulta cc
                                     WHERE cc.Id_Paciente = p.Id_Paciente AND cc.Estado_Consulta = N'Finalizada' AND cc.Saldo > 0), 0)
    FROM Paciente p
    LEFT JOIN Historial_Clinico h ON h.Id_Paciente = p.Id_Paciente
    WHERE @Buscar IS NULL OR @Buscar = ''
       OR p.CI_NIT LIKE '%' + @Buscar + '%' OR p.Nombre LIKE '%' + @Buscar + '%'
       OR p.Apellido LIKE '%' + @Buscar + '%' OR (p.Nombre + ' ' + p.Apellido) LIKE '%' + @Buscar + '%'
       OR p.Telefono LIKE '%' + @Buscar + '%'
    ORDER BY p.Apellido, p.Nombre;
END
GO

CREATE OR ALTER PROCEDURE sp_Paciente_ObtenerPorId
    @Id_Paciente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.Id_Paciente, p.CI_NIT, p.Nombre, p.Apellido, p.Fecha_Nacimiento, p.Sexo, p.Telefono,
           p.Email, p.Direccion, p.Fecha_Registro, h.Id_Historial,
           h.Antecedentes, h.Alergias, h.Medicamentos, h.Observaciones,
           Saldo_Pendiente = ISNULL((SELECT SUM(cc.Saldo) FROM vw_Cuenta_Consulta cc
                                     WHERE cc.Id_Paciente = p.Id_Paciente AND cc.Estado_Consulta = N'Finalizada' AND cc.Saldo > 0), 0)
    FROM Paciente p
    LEFT JOIN Historial_Clinico h ON h.Id_Paciente = p.Id_Paciente
    WHERE p.Id_Paciente = @Id_Paciente;
END
GO

-- Registra paciente y abre su historial clínico (1:1) en la misma transacción
CREATE OR ALTER PROCEDURE sp_Paciente_Insertar
    @CI_NIT           NVARCHAR(15),
    @Nombre           NVARCHAR(50),
    @Apellido         NVARCHAR(50),
    @Fecha_Nacimiento DATE,
    @Sexo             CHAR(1),
    @Telefono         NVARCHAR(15),
    @Email            NVARCHAR(100),
    @Direccion        NVARCHAR(200),
    @Antecedentes     NVARCHAR(500),
    @Alergias         NVARCHAR(300),
    @Medicamentos     NVARCHAR(300),
    @Observaciones    NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM Paciente WHERE CI_NIT = @CI_NIT)
        THROW 50070, 'Ya existe un paciente registrado con ese CI/NIT.', 1;
    BEGIN TRAN;
        INSERT INTO Paciente (CI_NIT, Nombre, Apellido, Fecha_Nacimiento, Sexo, Telefono, Email, Direccion)
        VALUES (@CI_NIT, @Nombre, @Apellido, @Fecha_Nacimiento, @Sexo, @Telefono, @Email, @Direccion);
        DECLARE @Id INT = SCOPE_IDENTITY();
        INSERT INTO Historial_Clinico (Id_Paciente, Antecedentes, Alergias, Medicamentos, Observaciones)
        VALUES (@Id, @Antecedentes, @Alergias, @Medicamentos, @Observaciones);
    COMMIT;
    SELECT @Id AS Id_Paciente;
END
GO

CREATE OR ALTER PROCEDURE sp_Paciente_Actualizar
    @Id_Paciente      INT,
    @CI_NIT           NVARCHAR(15),
    @Nombre           NVARCHAR(50),
    @Apellido         NVARCHAR(50),
    @Fecha_Nacimiento DATE,
    @Sexo             CHAR(1),
    @Telefono         NVARCHAR(15),
    @Email            NVARCHAR(100),
    @Direccion        NVARCHAR(200),
    @Antecedentes     NVARCHAR(500),
    @Alergias         NVARCHAR(300),
    @Medicamentos     NVARCHAR(300),
    @Observaciones    NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM Paciente WHERE CI_NIT = @CI_NIT AND Id_Paciente <> @Id_Paciente)
        THROW 50070, 'Ya existe otro paciente registrado con ese CI/NIT.', 1;
    BEGIN TRAN;
        UPDATE Paciente SET CI_NIT = @CI_NIT, Nombre = @Nombre, Apellido = @Apellido,
               Fecha_Nacimiento = @Fecha_Nacimiento, Sexo = @Sexo, Telefono = @Telefono,
               Email = @Email, Direccion = @Direccion
        WHERE Id_Paciente = @Id_Paciente;
        IF EXISTS (SELECT 1 FROM Historial_Clinico WHERE Id_Paciente = @Id_Paciente)
            UPDATE Historial_Clinico SET Antecedentes = @Antecedentes, Alergias = @Alergias,
                   Medicamentos = @Medicamentos, Observaciones = @Observaciones
            WHERE Id_Paciente = @Id_Paciente;
        ELSE
            INSERT INTO Historial_Clinico (Id_Paciente, Antecedentes, Alergias, Medicamentos, Observaciones)
            VALUES (@Id_Paciente, @Antecedentes, @Alergias, @Medicamentos, @Observaciones);
    COMMIT;
END
GO

/* =========================== CUENTA DE CADA CONSULTA (pagos parciales) =========================== */
-- NUEVO (iteración 2): total de la consulta (costo de la cita + tratamientos), lo pagado (suma de abonos),
-- saldo pendiente y estado de cuenta: Pendiente (sin pagos) / Parcial (pagó una parte) / Pagado.
CREATE OR ALTER VIEW vw_Cuenta_Consulta
AS
    SELECT cs.Id_Consulta, cs.Id_Cita, c.Id_Paciente, c.Fecha, c.Hora, cs.Estado AS Estado_Consulta,
           c.Costo_Consulta                                  AS Monto_Consulta,
           ISNULL(t.Monto, 0)                                AS Monto_Tratamientos,
           c.Costo_Consulta + ISNULL(t.Monto, 0)             AS Total,
           ISNULL(pg.Pagado, 0)                              AS Pagado,
           c.Costo_Consulta + ISNULL(t.Monto, 0) - ISNULL(pg.Pagado, 0) AS Saldo,
           ISNULL(pg.Num_Pagos, 0)                           AS Num_Pagos,
           ISNULL(pg.Num_Anulados, 0)                        AS Num_Anulados,   -- iteración 3: pagos anulados (no suman)
           CASE WHEN c.Costo_Consulta + ISNULL(t.Monto, 0) - ISNULL(pg.Pagado, 0) <= 0 THEN N'Pagado'
                WHEN ISNULL(pg.Pagado, 0) = 0 THEN N'Pendiente'
                ELSE N'Parcial' END                          AS Estado_Cuenta
    FROM Consulta cs
    JOIN Cita c ON c.Id_Cita = cs.Id_Cita
    OUTER APPLY (SELECT SUM(ct.Subtotal) AS Monto FROM Consulta_Tratamiento ct WHERE ct.Id_Consulta = cs.Id_Consulta) t
    -- iteración 3: SOLO cuentan los pagos en estado 'Pagado'; los 'Anulado' se excluyen, así el saldo y el estado se recalculan solos
    OUTER APPLY (SELECT SUM(CASE WHEN p.Estado = N'Pagado' THEN p.Total ELSE 0 END) AS Pagado,
                        SUM(CASE WHEN p.Estado = N'Pagado' THEN 1 ELSE 0 END) AS Num_Pagos,
                        SUM(CASE WHEN p.Estado = N'Anulado' THEN 1 ELSE 0 END) AS Num_Anulados
                 FROM Pago p WHERE p.Id_Consulta = cs.Id_Consulta) pg;
GO

/* =========================== CITAS =========================== */
CREATE OR ALTER VIEW vw_Cita
AS
    SELECT c.Id_Cita, c.Id_Paciente, p.CI_NIT, p.Nombre + ' ' + p.Apellido AS Paciente, p.Telefono,
           c.Id_Usuario_Atiende AS Id_Odontologo, o.Nombre + ' ' + o.Apellido AS Odontologo,
           c.Id_Usuario_Agenda AS Id_Usuario_Registro, ur.Nombre_Usuario AS Registrado_Por,
           c.Id_Consultorio, co.Nombre AS Consultorio,
           c.Id_Especialidad, e.Nombre AS Especialidad,
           c.Id_Cita_Origen, c.Id_Cita_Principal, c.Fecha, c.Hora, c.Duracion_Min, c.Motivo, c.Estado, c.Motivo_Cancelacion,
           c.Costo_Consulta, c.Fecha_Registro,
           Turnos_Adicionales = (SELECT COUNT(*) FROM Cita a WHERE a.Id_Cita_Principal = c.Id_Cita AND a.Estado <> N'Cancelada'),
           Hora_Fin_Total = ISNULL((SELECT MAX(DATEADD(MINUTE, a.Duracion_Min, a.Hora)) FROM Cita a
                                    WHERE a.Id_Cita_Principal = c.Id_Cita AND a.Estado <> N'Cancelada'),
                                   DATEADD(MINUTE, c.Duracion_Min, c.Hora)),
           cs.Id_Consulta, cs.Estado AS Estado_Consulta,
           cc.Estado_Cuenta AS Estado_Pago, cc.Saldo
    FROM Cita c
    JOIN Paciente p     ON p.Id_Paciente = c.Id_Paciente
    JOIN Usuario o      ON o.Id_Usuario = c.Id_Usuario_Atiende
    JOIN Usuario ur     ON ur.Id_Usuario = c.Id_Usuario_Agenda
    JOIN Consultorio co ON co.Id_Consultorio = c.Id_Consultorio
    JOIN Especialidad e ON e.Id_Especialidad = c.Id_Especialidad
    LEFT JOIN Consulta cs ON cs.Id_Cita = c.Id_Cita
    LEFT JOIN vw_Cuenta_Consulta cc ON cc.Id_Consulta = cs.Id_Consulta;
GO

-- Turnos libres de un odontólogo en una fecha:
-- horario del día de la semana - citas activas del odontólogo; además indica cuántos consultorios están libres.
-- @Turnos_Adicionales (NUEVO): solo devuelve horas donde también están libres los N turnos consecutivos siguientes.
CREATE OR ALTER PROCEDURE sp_Cita_HorariosDisponibles
    @Id_Odontologo INT,
    @Fecha         DATE,
    @Id_Cita_Excluir INT = NULL,
    @Turnos_Adicionales INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    -- 1 = lunes ... 7 = domingo, independiente de SET DATEFIRST
    DECLARE @Dia TINYINT = ((DATEPART(WEEKDAY, @Fecha) + @@DATEFIRST - 2) % 7) + 1;
    DECLARE @N INT = ISNULL(@Turnos_Adicionales, 0) + 1;   -- turnos que ocupa la reserva completa

    ;WITH Turnos AS (
        SELECT h.Id_Horario, h.Hora_Inicio AS Hora, h.Hora_Fin, h.Duracion_Turno
        FROM Horario_Doctor h
        WHERE h.Id_Usuario = @Id_Odontologo AND h.Dia_Semana = @Dia
        UNION ALL
        SELECT t.Id_Horario, DATEADD(MINUTE, t.Duracion_Turno, t.Hora), t.Hora_Fin, t.Duracion_Turno
        FROM Turnos t
        WHERE DATEADD(MINUTE, t.Duracion_Turno * 2, t.Hora) <= t.Hora_Fin
          AND DATEADD(MINUTE, t.Duracion_Turno, t.Hora) > t.Hora   -- evita pasar de medianoche
    ),
    Bloques AS (
        SELECT t.Hora, t.Duracion_Turno, DATEADD(MINUTE, t.Duracion_Turno * @N, t.Hora) AS Fin
        FROM Turnos t
        WHERE DATEADD(MINUTE, t.Duracion_Turno * @N, t.Hora) <= t.Hora_Fin
          AND DATEADD(MINUTE, t.Duracion_Turno * @N, t.Hora) > t.Hora
    )
    SELECT b.Hora, b.Duracion_Turno AS Duracion_Min,
           Consultorios_Libres = (SELECT COUNT(*) FROM Consultorio co
                                  WHERE co.Estado = N'Disponible'
                                    AND NOT EXISTS (SELECT 1 FROM Cita c2
                                                    WHERE c2.Id_Consultorio = co.Id_Consultorio AND c2.Fecha = @Fecha
                                                      AND c2.Estado <> N'Cancelada'
                                                      AND (@Id_Cita_Excluir IS NULL OR (c2.Id_Cita <> @Id_Cita_Excluir AND ISNULL(c2.Id_Cita_Principal, 0) <> @Id_Cita_Excluir))
                                                      AND c2.Hora < b.Fin
                                                      AND DATEADD(MINUTE, c2.Duracion_Min, c2.Hora) > b.Hora))
    FROM Bloques b
    WHERE NOT EXISTS (SELECT 1 FROM Cita c
                      WHERE c.Id_Usuario_Atiende = @Id_Odontologo AND c.Fecha = @Fecha AND c.Estado <> N'Cancelada'
                        AND (@Id_Cita_Excluir IS NULL OR (c.Id_Cita <> @Id_Cita_Excluir AND ISNULL(c.Id_Cita_Principal, 0) <> @Id_Cita_Excluir))
                        AND c.Hora < b.Fin
                        AND DATEADD(MINUTE, c.Duracion_Min, c.Hora) > b.Hora)
    ORDER BY b.Hora
    OPTION (MAXRECURSION 200);
END
GO

-- (versión mínima para que sp_Cita_Insertar compile sin aviso; la definición real está más abajo)
CREATE OR ALTER PROCEDURE sp_Cita_AgregarTurnoAdicional
    @Id_Cita INT, @Cantidad INT = 1, @Motivo NVARCHAR(250) = NULL, @Id_Usuario_Registro INT = NULL, @Silencioso BIT = 0
AS RETURN;
GO

-- Valida y registra una cita. Lanza error si el turno no está libre.
--   @Id_Cita_Principal (NUEVO): si tiene valor, registra un TURNO ADICIONAL de esa cita (sin costo de consulta).
--   @Turnos_Adicionales / @Motivo_Adicional (NUEVO): al reservar, agrega N turnos consecutivos en la misma transacción.
CREATE OR ALTER PROCEDURE sp_Cita_Insertar
    @Id_Paciente         INT,
    @Id_Odontologo       INT,
    @Id_Usuario_Registro INT,
    @Id_Consultorio      INT,
    @Id_Especialidad     INT,
    @Fecha               DATE,
    @Hora                TIME(0),
    @Motivo              NVARCHAR(250),
    @Id_Cita_Origen      INT = NULL,
    @Id_Cita_Principal   INT = NULL,
    @Turnos_Adicionales  INT = 0,
    @Motivo_Adicional    NVARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @Msg NVARCHAR(400);
    DECLARE @Pre NVARCHAR(80) = CASE WHEN @Id_Cita_Principal IS NULL THEN N''
                                     ELSE N'Turno adicional de las ' + CONVERT(NVARCHAR(5), @Hora, 108) + N': ' END;
    IF LEN(LTRIM(RTRIM(ISNULL(@Motivo, N'')))) < 5
        THROW 50106, N'El motivo de la cita debe tener al menos 5 caracteres.', 1;
    DECLARE @Dia TINYINT = ((DATEPART(WEEKDAY, @Fecha) + @@DATEFIRST - 2) % 7) + 1;
    DECLARE @Duracion INT;

    SELECT TOP 1 @Duracion = h.Duracion_Turno
    FROM Horario_Doctor h
    WHERE h.Id_Usuario = @Id_Odontologo AND h.Dia_Semana = @Dia
      AND @Hora >= h.Hora_Inicio AND DATEADD(MINUTE, h.Duracion_Turno, @Hora) <= h.Hora_Fin
      AND DATEADD(MINUTE, h.Duracion_Turno, @Hora) > @Hora
      AND DATEDIFF(MINUTE, h.Hora_Inicio, @Hora) % h.Duracion_Turno = 0;

    IF @Duracion IS NULL
    BEGIN SET @Msg = @Pre + N'El odontólogo no atiende en ese día/horario.'; THROW 50100, @Msg, 1; END
    IF NOT EXISTS (SELECT 1 FROM Odontologo_Especialidad WHERE Id_Usuario = @Id_Odontologo AND Id_Especialidad = @Id_Especialidad)
        THROW 50101, N'El odontólogo no tiene la especialidad seleccionada.', 1;

    BEGIN TRAN;
        -- bloqueo para evitar que dos secretarias reserven el mismo turno a la vez
        IF EXISTS (SELECT 1 FROM Cita WITH (UPDLOCK, HOLDLOCK)
                   WHERE Id_Usuario_Atiende = @Id_Odontologo AND Fecha = @Fecha AND Estado <> N'Cancelada'
                     AND Hora < DATEADD(MINUTE, @Duracion, @Hora) AND DATEADD(MINUTE, Duracion_Min, Hora) > @Hora)
        BEGIN SET @Msg = @Pre + N'El odontólogo ya tiene una cita en ese horario.'; THROW 50102, @Msg, 1; END
        IF EXISTS (SELECT 1 FROM Cita WITH (UPDLOCK, HOLDLOCK)
                   WHERE Id_Consultorio = @Id_Consultorio AND Fecha = @Fecha AND Estado <> N'Cancelada'
                     AND Hora < DATEADD(MINUTE, @Duracion, @Hora) AND DATEADD(MINUTE, Duracion_Min, Hora) > @Hora)
        BEGIN SET @Msg = @Pre + N'El consultorio ya está ocupado en ese horario.'; THROW 50103, @Msg, 1; END
        IF EXISTS (SELECT 1 FROM Cita WITH (UPDLOCK, HOLDLOCK)
                   WHERE Id_Paciente = @Id_Paciente AND Fecha = @Fecha AND Estado <> N'Cancelada'
                     AND Hora < DATEADD(MINUTE, @Duracion, @Hora) AND DATEADD(MINUTE, Duracion_Min, Hora) > @Hora)
        BEGIN SET @Msg = @Pre + N'El paciente ya tiene otra cita en ese horario.'; THROW 50104, @Msg, 1; END
        IF NOT EXISTS (SELECT 1 FROM Consultorio WHERE Id_Consultorio = @Id_Consultorio AND Estado = N'Disponible')
            THROW 50105, N'El consultorio no está disponible.', 1;

        INSERT INTO Cita (Id_Paciente, Id_Usuario_Atiende, Id_Usuario_Agenda, Id_Consultorio, Id_Especialidad,
                          Id_Cita_Origen, Id_Cita_Principal, Fecha, Hora, Duracion_Min, Motivo, Estado, Costo_Consulta)
        SELECT @Id_Paciente, @Id_Odontologo, @Id_Usuario_Registro, @Id_Consultorio, @Id_Especialidad,
               @Id_Cita_Origen, @Id_Cita_Principal, @Fecha, @Hora, @Duracion, LTRIM(RTRIM(@Motivo)), N'Pendiente',
               CASE WHEN @Id_Cita_Principal IS NULL THEN e.Costo_Consulta ELSE 0 END   -- el turno adicional no se cobra
        FROM Especialidad e WHERE e.Id_Especialidad = @Id_Especialidad;
        DECLARE @Id INT = SCOPE_IDENTITY();

        IF @Id_Cita_Principal IS NULL AND ISNULL(@Turnos_Adicionales, 0) > 0
        BEGIN
            DECLARE @MotAd NVARCHAR(250) = ISNULL(NULLIF(LTRIM(RTRIM(@Motivo_Adicional)), N''), LEFT(N'Tiempo adicional: ' + @Motivo, 250));
            EXEC sp_Cita_AgregarTurnoAdicional @Id, @Turnos_Adicionales, @MotAd, @Id_Usuario_Registro, 1;
        END
    COMMIT;
    IF @Id_Cita_Principal IS NULL SELECT @Id AS Id_Cita;
END
GO

-- NUEVO (iteración 2): agrega 1..6 turnos ADICIONALES consecutivos a una cita existente (consultas pesadas).
-- Cada turno es una fila de Cita con Id_Cita_Principal = cita original, Costo_Consulta = 0 y el motivo indicado.
-- Lo pueden usar la secretaria (agenda) y el odontólogo (durante la atención).
CREATE OR ALTER PROCEDURE sp_Cita_AgregarTurnoAdicional
    @Id_Cita             INT,
    @Cantidad            INT = 1,
    @Motivo              NVARCHAR(250),
    @Id_Usuario_Registro INT,
    @Silencioso          BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @Pac INT, @Odo INT, @Con INT, @Esp INT, @Fecha DATE, @Estado NVARCHAR(15), @Principal INT;
    SELECT @Pac = Id_Paciente, @Odo = Id_Usuario_Atiende, @Con = Id_Consultorio, @Esp = Id_Especialidad,
           @Fecha = Fecha, @Estado = Estado, @Principal = Id_Cita_Principal
    FROM Cita WHERE Id_Cita = @Id_Cita;
    IF @Pac IS NULL
        THROW 50150, N'La cita no existe.', 1;
    IF @Principal IS NOT NULL
        THROW 50151, N'Ese registro ya es un turno adicional; agregue el turno a la cita original.', 1;
    IF @Estado <> N'Pendiente'
        THROW 50152, N'Solo se pueden agregar turnos a una cita Pendiente (o en atención).', 1;
    IF ISNULL(@Cantidad, 0) NOT BETWEEN 1 AND 6
        THROW 50153, N'Puede agregar de 1 a 6 turnos adicionales.', 1;
    IF LEN(LTRIM(RTRIM(ISNULL(@Motivo, N'')))) < 5
        THROW 50154, N'Indique el motivo del turno adicional (mínimo 5 caracteres).', 1;
    IF (SELECT COUNT(*) FROM Cita WHERE Id_Cita_Principal = @Id_Cita AND Estado <> N'Cancelada') + @Cantidad > 6
        THROW 50155, N'Una cita puede tener como máximo 6 turnos adicionales.', 1;

    BEGIN TRAN;
        DECLARE @i INT = 0, @Hora TIME(0);
        WHILE @i < @Cantidad
        BEGIN
            -- el siguiente turno empieza donde termina la cita (o su último turno adicional)
            SELECT @Hora = MAX(DATEADD(MINUTE, Duracion_Min, Hora))
            FROM Cita WITH (UPDLOCK, HOLDLOCK)
            WHERE (Id_Cita = @Id_Cita OR Id_Cita_Principal = @Id_Cita) AND Estado <> N'Cancelada';
            EXEC sp_Cita_Insertar @Pac, @Odo, @Id_Usuario_Registro, @Con, @Esp, @Fecha, @Hora, @Motivo, NULL, @Id_Cita;
            SET @i += 1;
        END
    COMMIT;
    IF @Silencioso = 0 SELECT @Cantidad AS Turnos;
END
GO

CREATE OR ALTER PROCEDURE sp_Cita_Listar
    @Desde         DATE = NULL,
    @Hasta         DATE = NULL,
    @Id_Odontologo INT = NULL,
    @Estado        NVARCHAR(15) = NULL,
    @Buscar        NVARCHAR(100) = NULL,
    @Id_Paciente   INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_Cita
    WHERE (@Desde IS NULL OR Fecha >= @Desde)
      AND (@Hasta IS NULL OR Fecha <= @Hasta)
      AND (@Id_Odontologo IS NULL OR Id_Odontologo = @Id_Odontologo)
      AND (@Id_Paciente IS NULL OR Id_Paciente = @Id_Paciente)
      AND (@Estado IS NULL OR @Estado = '' OR Estado = @Estado)
      AND (@Buscar IS NULL OR @Buscar = '' OR Paciente LIKE '%' + @Buscar + '%' OR CI_NIT LIKE '%' + @Buscar + '%')
    ORDER BY Fecha, Hora;
END
GO

CREATE OR ALTER PROCEDURE sp_Cita_ObtenerPorId
    @Id_Cita INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_Cita WHERE Id_Cita = @Id_Cita;
END
GO

-- Cancela una cita. Si es la cita original, sus turnos adicionales se cancelan JUNTO con ella.
-- Si es un turno adicional, se cancela solo ese turno.
CREATE OR ALTER PROCEDURE sp_Cita_Cancelar
    @Id_Cita INT,
    @Motivo_Cancelacion NVARCHAR(250)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM Cita WHERE Id_Cita = @Id_Cita AND Estado = N'Pendiente')
        THROW 50110, N'Solo se pueden cancelar citas en estado Pendiente.', 1;
    IF EXISTS (SELECT 1 FROM Consulta WHERE Id_Cita = @Id_Cita)
        THROW 50111, N'La cita ya tiene una consulta iniciada; no se puede cancelar.', 1;
    BEGIN TRAN;
        UPDATE Cita SET Estado = N'Cancelada', Motivo_Cancelacion = @Motivo_Cancelacion WHERE Id_Cita = @Id_Cita;
        UPDATE Cita SET Estado = N'Cancelada',
               Motivo_Cancelacion = LEFT(N'Cancelado junto con la cita #' + CAST(@Id_Cita AS NVARCHAR(10)) + N': ' + @Motivo_Cancelacion, 250)
        WHERE Id_Cita_Principal = @Id_Cita AND Estado = N'Pendiente';
    COMMIT;
END
GO

CREATE OR ALTER PROCEDURE sp_Cita_MarcarNoAsistio
    @Id_Cita INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM Cita WHERE Id_Cita = @Id_Cita AND Estado = N'Pendiente')
        THROW 50112, N'Solo una cita Pendiente puede marcarse como No asistió.', 1;
    IF EXISTS (SELECT 1 FROM Cita WHERE Id_Cita = @Id_Cita AND Id_Cita_Principal IS NOT NULL)
        THROW 50115, N'Es un turno adicional: marque la inasistencia en la cita original.', 1;
    IF EXISTS (SELECT 1 FROM Consulta WHERE Id_Cita = @Id_Cita)
        THROW 50111, N'La cita ya tiene una consulta iniciada.', 1;
    BEGIN TRAN;
        UPDATE Cita SET Estado = N'No asistió' WHERE Id_Cita = @Id_Cita;
        UPDATE Cita SET Estado = N'No asistió' WHERE Id_Cita_Principal = @Id_Cita AND Estado = N'Pendiente';
    COMMIT;
END
GO

-- Reprogramar = cancelar la cita original (motivo "Reprogramada") + crear una nueva enlazada (Id_Cita_Origen).
-- Los turnos adicionales de la cita se cancelan y se vuelven a crear (misma cantidad y motivo) tras la nueva hora.
CREATE OR ALTER PROCEDURE sp_Cita_Reprogramar
    @Id_Cita             INT,
    @Id_Odontologo       INT,
    @Id_Consultorio      INT,
    @Fecha               DATE,
    @Hora                TIME(0),
    @Id_Usuario_Registro INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @Id_Paciente INT, @Id_Especialidad INT, @Motivo NVARCHAR(250), @Principal INT;
    SELECT @Id_Paciente = Id_Paciente, @Id_Especialidad = Id_Especialidad, @Motivo = Motivo, @Principal = Id_Cita_Principal
    FROM Cita WHERE Id_Cita = @Id_Cita AND Estado = N'Pendiente';
    IF @Id_Paciente IS NULL
        THROW 50113, N'Solo se pueden reprogramar citas en estado Pendiente.', 1;
    IF @Principal IS NOT NULL
        THROW 50114, N'Es un turno adicional: reprograme la cita original (sus turnos adicionales se mueven con ella).', 1;
    IF EXISTS (SELECT 1 FROM Consulta WHERE Id_Cita = @Id_Cita)
        THROW 50111, N'La cita ya tiene una consulta iniciada.', 1;

    DECLARE @NumAd INT = (SELECT COUNT(*) FROM Cita WHERE Id_Cita_Principal = @Id_Cita AND Estado = N'Pendiente');
    DECLARE @MotAd NVARCHAR(250) = (SELECT TOP 1 Motivo FROM Cita WHERE Id_Cita_Principal = @Id_Cita AND Estado = N'Pendiente' ORDER BY Hora);
    DECLARE @MotCanc NVARCHAR(250) = N'Reprogramada para el ' + CONVERT(NVARCHAR(10), @Fecha, 103) + N' ' + CONVERT(NVARCHAR(5), @Hora, 108);

    BEGIN TRAN;
        UPDATE Cita SET Estado = N'Cancelada', Motivo_Cancelacion = @MotCanc
        WHERE (Id_Cita = @Id_Cita OR Id_Cita_Principal = @Id_Cita) AND Estado = N'Pendiente';
        EXEC sp_Cita_Insertar @Id_Paciente, @Id_Odontologo, @Id_Usuario_Registro, @Id_Consultorio,
                              @Id_Especialidad, @Fecha, @Hora, @Motivo, @Id_Cita, NULL, @NumAd, @MotAd;
    COMMIT;
END
GO

/* =========================== CONSULTAS (atención del odontólogo) =========================== */
-- Inicia la consulta de una cita (o devuelve la existente)
CREATE OR ALTER PROCEDURE sp_Consulta_Iniciar
    @Id_Cita       INT,
    @Id_Odontologo INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Id INT = (SELECT Id_Consulta FROM Consulta WHERE Id_Cita = @Id_Cita);
    IF @Id IS NOT NULL
    BEGIN
        SELECT @Id AS Id_Consulta; RETURN;
    END
    IF NOT EXISTS (SELECT 1 FROM Cita WHERE Id_Cita = @Id_Cita AND Estado = 'Pendiente')
        THROW 50120, 'Solo se puede iniciar la consulta de una cita Pendiente.', 1;
    IF NOT EXISTS (SELECT 1 FROM Cita WHERE Id_Cita = @Id_Cita AND Id_Usuario_Atiende = @Id_Odontologo)
        THROW 50121, N'La cita está asignada a otro odontólogo.', 1;
    IF EXISTS (SELECT 1 FROM Cita WHERE Id_Cita = @Id_Cita AND Id_Cita_Principal IS NOT NULL)
        THROW 50122, N'Es un turno adicional: la consulta se atiende desde la cita original.', 1;

    INSERT INTO Consulta (Id_Cita, Id_Historial, Estado)
    SELECT c.Id_Cita, h.Id_Historial, 'En curso'
    FROM Cita c JOIN Historial_Clinico h ON h.Id_Paciente = c.Id_Paciente
    WHERE c.Id_Cita = @Id_Cita;
    SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id_Consulta;
END
GO

CREATE OR ALTER PROCEDURE sp_Consulta_ObtenerPorId
    @Id_Consulta INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cs.Id_Consulta, cs.Id_Cita, cs.Id_Historial, co_.Id_Usuario_Atiende AS Id_Odontologo, o.Nombre + ' ' + o.Apellido AS Odontologo,
           cs.Fecha, cs.Hora, cs.Diagnostico_general, cs.Estado, cs.Fecha_Finalizacion,
           p.Id_Paciente, p.Nombre + ' ' + p.Apellido AS Paciente, p.CI_NIT, p.Fecha_Nacimiento, p.Sexo,
           h.Antecedentes, h.Alergias, h.Medicamentos, h.Observaciones AS Observaciones_Historial,
           c.Motivo, c.Id_Especialidad, e.Nombre AS Especialidad, ISNULL(c.Costo_Consulta, 0) AS Costo_Consulta,
           c.Estado AS Estado_Cita
    FROM Consulta cs
    JOIN Historial_Clinico h ON h.Id_Historial = cs.Id_Historial
    JOIN Paciente p ON p.Id_Paciente = h.Id_Paciente
    JOIN Cita co_ ON co_.Id_Cita = cs.Id_Cita
    JOIN Usuario o ON o.Id_Usuario = co_.Id_Usuario_Atiende
    LEFT JOIN Cita c ON c.Id_Cita = cs.Id_Cita
    LEFT JOIN Especialidad e ON e.Id_Especialidad = c.Id_Especialidad
    WHERE cs.Id_Consulta = @Id_Consulta;
END
GO

CREATE OR ALTER PROCEDURE sp_Consulta_GuardarDiagnosticoGeneral
    @Id_Consulta INT,
    @Diagnostico_general NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Consulta WHERE Id_Consulta = @Id_Consulta AND Estado = 'Finalizada')
        THROW 50130, 'La consulta ya fue finalizada.', 1;
    UPDATE Consulta SET Diagnostico_general = @Diagnostico_general WHERE Id_Consulta = @Id_Consulta;
END
GO

-- Agrega un tratamiento a una pieza dental. Copia el costo vigente (Costo_unitario histórico).
CREATE OR ALTER PROCEDURE sp_ConsultaTratamiento_Agregar
    @Id_Consulta    INT,
    @Id_Tratamiento INT,
    @Pieza_Dental   TINYINT = NULL,
    @Cara           NVARCHAR(6) = NULL,
    @Cantidad       INT = 1,
    @Estado         NVARCHAR(12) = 'Realizado',
    @Observaciones  NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Consulta WHERE Id_Consulta = @Id_Consulta AND Estado = 'En curso')
        THROW 50130, 'La consulta no existe o ya fue finalizada.', 1;
    DECLARE @Costo DECIMAL(10,2), @Requiere BIT;
    SELECT @Costo = Costo, @Requiere = Requiere_Pieza FROM Tratamiento WHERE Id_Tratamiento = @Id_Tratamiento AND Estado = 'Activo';
    IF @Costo IS NULL
        THROW 50131, N'El tratamiento no existe o está inactivo.', 1;
    IF @Requiere = 1 AND @Pieza_Dental IS NULL
        THROW 50132, 'Este tratamiento requiere seleccionar una pieza dental.', 1;

    INSERT INTO Consulta_Tratamiento (Id_Consulta, Id_Tratamiento, Pieza_Dental, Cara, Estado, Cantidad, Costo_unitario, Observaciones)
    VALUES (@Id_Consulta, @Id_Tratamiento, @Pieza_Dental, NULLIF(@Cara, ''), @Estado, @Cantidad, @Costo, @Observaciones);
    SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id_Consulta_Tratamiento;
END
GO

CREATE OR ALTER PROCEDURE sp_ConsultaTratamiento_Eliminar
    @Id_Consulta_Tratamiento INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Consulta_Tratamiento ct JOIN Consulta c ON c.Id_Consulta = ct.Id_Consulta
               WHERE ct.Id_Consulta_Tratamiento = @Id_Consulta_Tratamiento AND c.Estado = 'Finalizada')
        THROW 50130, 'La consulta ya fue finalizada.', 1;
    DELETE FROM Consulta_Tratamiento WHERE Id_Consulta_Tratamiento = @Id_Consulta_Tratamiento;
END
GO

CREATE OR ALTER PROCEDURE sp_ConsultaTratamiento_Listar
    @Id_Consulta INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ct.Id_Consulta_Tratamiento, ct.Id_Consulta, ct.Id_Tratamiento, t.Nombre AS Tratamiento,
           e.Nombre AS Especialidad, ct.Pieza_Dental, ct.Cara, ct.Estado, ct.Cantidad,
           ct.Costo_unitario, ct.Subtotal, ct.Observaciones, ct.Fecha_Registro
    FROM Consulta_Tratamiento ct
    JOIN Tratamiento t ON t.Id_Tratamiento = ct.Id_Tratamiento
    JOIN Especialidad e ON e.Id_Especialidad = t.Id_Especialidad
    WHERE ct.Id_Consulta = @Id_Consulta
    ORDER BY ct.Id_Consulta_Tratamiento;
END
GO

CREATE OR ALTER PROCEDURE sp_ConsultaDiagnostico_Agregar
    @Id_Consulta    INT,
    @Id_Diagnostico INT,
    @Pieza_Dental   TINYINT = NULL,
    @Observaciones  NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Consulta WHERE Id_Consulta = @Id_Consulta AND Estado = 'En curso')
        THROW 50130, 'La consulta no existe o ya fue finalizada.', 1;
    IF EXISTS (SELECT 1 FROM Consulta_Diagnostico WHERE Id_Consulta = @Id_Consulta AND Id_Diagnostico = @Id_Diagnostico)
        THROW 50133, N'Ese diagnóstico ya fue agregado a esta consulta (use las observaciones para indicar más piezas).', 1;
    INSERT INTO Consulta_Diagnostico (Id_Consulta, Id_Diagnostico, Pieza_Dental, Observaciones)
    VALUES (@Id_Consulta, @Id_Diagnostico, @Pieza_Dental, @Observaciones);
    SELECT @Id_Diagnostico AS Id;
END
GO

CREATE OR ALTER PROCEDURE sp_ConsultaDiagnostico_Eliminar
    @Id_Consulta    INT,
    @Id_Diagnostico INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Consulta_Diagnostico cd JOIN Consulta c ON c.Id_Consulta = cd.Id_Consulta
               WHERE cd.Id_Consulta = @Id_Consulta AND cd.Id_Diagnostico = @Id_Diagnostico AND c.Estado = 'Finalizada')
        THROW 50130, 'La consulta ya fue finalizada.', 1;
    DELETE FROM Consulta_Diagnostico WHERE Id_Consulta = @Id_Consulta AND Id_Diagnostico = @Id_Diagnostico;
END
GO

CREATE OR ALTER PROCEDURE sp_ConsultaDiagnostico_Listar
    @Id_Consulta INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cd.Id_Consulta, cd.Id_Diagnostico, d.Nombre AS Diagnostico,
           cd.Pieza_Dental, cd.Observaciones
    FROM Consulta_Diagnostico cd JOIN Diagnostico d ON d.Id_Diagnostico = cd.Id_Diagnostico
    WHERE cd.Id_Consulta = @Id_Consulta
    ORDER BY d.Nombre;
END
GO

-- Finaliza la consulta: la cita pasa a Finalizada y queda pendiente de cobro en Secretaría
CREATE OR ALTER PROCEDURE sp_Consulta_Finalizar
    @Id_Consulta INT,
    @Diagnostico_general NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM Consulta WHERE Id_Consulta = @Id_Consulta AND Estado = 'En curso')
        THROW 50130, 'La consulta no existe o ya fue finalizada.', 1;
    IF LEN(LTRIM(RTRIM(ISNULL(ISNULL(@Diagnostico_general, (SELECT Diagnostico_general FROM Consulta WHERE Id_Consulta = @Id_Consulta)), N'')))) < 5
        THROW 50134, N'El diagnóstico general debe tener al menos 5 caracteres.', 1;
    BEGIN TRAN;
        UPDATE Consulta SET Estado = 'Finalizada', Fecha_Finalizacion = SYSDATETIME(),
               Diagnostico_general = ISNULL(@Diagnostico_general, Diagnostico_general)
        WHERE Id_Consulta = @Id_Consulta;
        UPDATE c SET Estado = 'Finalizada'
        FROM Cita c JOIN Consulta cs ON cs.Id_Cita = c.Id_Cita
        WHERE cs.Id_Consulta = @Id_Consulta;
        -- sus turnos adicionales (si los hay) también quedan finalizados (no generan consulta ni cobro)
        UPDATE a SET Estado = N'Finalizada'
        FROM Cita a JOIN Consulta cs ON cs.Id_Cita = a.Id_Cita_Principal
        WHERE cs.Id_Consulta = @Id_Consulta AND a.Estado = N'Pendiente';
    COMMIT;
END
GO

/* =========================== HISTORIAL DEL PACIENTE =========================== */
-- 1) consultas anteriores  2) tratamientos (por pieza)  3) diagnósticos
CREATE OR ALTER PROCEDURE sp_Paciente_Historial
    @Id_Paciente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cs.Id_Consulta, cs.Fecha, cs.Hora, cs.Estado, cs.Diagnostico_general,
           o.Nombre + ' ' + o.Apellido AS Odontologo, e.Nombre AS Especialidad, c.Motivo,
           Total_Tratamientos = ISNULL((SELECT SUM(Subtotal) FROM Consulta_Tratamiento WHERE Id_Consulta = cs.Id_Consulta), 0)
    FROM Consulta cs
    JOIN Historial_Clinico h ON h.Id_Historial = cs.Id_Historial
    JOIN Cita co_ ON co_.Id_Cita = cs.Id_Cita
    JOIN Usuario o ON o.Id_Usuario = co_.Id_Usuario_Atiende
    LEFT JOIN Cita c ON c.Id_Cita = cs.Id_Cita
    LEFT JOIN Especialidad e ON e.Id_Especialidad = c.Id_Especialidad
    WHERE h.Id_Paciente = @Id_Paciente
    ORDER BY cs.Fecha DESC, cs.Hora DESC;

    SELECT ct.Id_Consulta_Tratamiento, ct.Id_Consulta, ct.Id_Tratamiento, t.Nombre AS Tratamiento,
           e.Nombre AS Especialidad, ct.Pieza_Dental, ct.Cara, ct.Estado, ct.Cantidad,
           ct.Costo_unitario, ct.Subtotal, ct.Observaciones, ct.Fecha_Registro
    FROM Consulta_Tratamiento ct
    JOIN Consulta cs ON cs.Id_Consulta = ct.Id_Consulta
    JOIN Historial_Clinico h ON h.Id_Historial = cs.Id_Historial
    JOIN Tratamiento t ON t.Id_Tratamiento = ct.Id_Tratamiento
    JOIN Especialidad e ON e.Id_Especialidad = t.Id_Especialidad
    WHERE h.Id_Paciente = @Id_Paciente
    ORDER BY ct.Fecha_Registro DESC;

    SELECT cd.Id_Consulta, cd.Id_Diagnostico, d.Nombre AS Diagnostico,
           cd.Pieza_Dental, cd.Observaciones
    FROM Consulta_Diagnostico cd
    JOIN Consulta cs ON cs.Id_Consulta = cd.Id_Consulta
    JOIN Historial_Clinico h ON h.Id_Historial = cs.Id_Historial
    JOIN Diagnostico d ON d.Id_Diagnostico = cd.Id_Diagnostico
    WHERE h.Id_Paciente = @Id_Paciente
    ORDER BY cd.Id_Consulta DESC, d.Nombre;
END
GO

/* =========================== COBROS / PAGOS (pagos parciales) =========================== */
-- Pagos con todos los datos para recibo, listados y estado de cuenta
CREATE OR ALTER VIEW vw_Pago
AS
    SELECT pg.Id_Pago, pg.Id_Consulta, pg.Fecha_pago, pg.Total, pg.Estado, pg.Observaciones,
           pg.Saldo_Anterior, pg.Saldo_Restante,
           pg.Motivo_Anulacion, pg.Fecha_Anulacion, ISNULL(ua.Nombre + ' ' + ua.Apellido, N'') AS Anulado_Por,
           mp.Nombre AS Metodo_Pago, ISNULL(uc.Nombre + ' ' + uc.Apellido, N'') AS Cobrado_Por,
           c.Id_Paciente, p.Nombre + ' ' + p.Apellido AS Paciente, p.CI_NIT, o.Nombre + ' ' + o.Apellido AS Odontologo,
           e.Nombre AS Especialidad, c.Fecha AS Fecha_Cita, c.Hora AS Hora_Cita, c.Id_Cita,
           cc.Total AS Total_Consulta, cc.Monto_Consulta, cc.Monto_Tratamientos, cc.Pagado AS Pagado_Consulta,
           cc.Saldo AS Saldo_Actual_Consulta, cc.Estado_Cuenta
    FROM Pago pg
    JOIN Metodo_Pago mp ON mp.Id_Metodo_Pago = pg.Id_Metodo_Pago
    LEFT JOIN Usuario uc ON uc.Id_Usuario = pg.Id_Usuario_Cobro
    LEFT JOIN Usuario ua ON ua.Id_Usuario = pg.Id_Usuario_Anula
    JOIN Consulta cs ON cs.Id_Consulta = pg.Id_Consulta
    JOIN Cita c ON c.Id_Cita = cs.Id_Cita
    JOIN Paciente p ON p.Id_Paciente = c.Id_Paciente
    JOIN Usuario o ON o.Id_Usuario = c.Id_Usuario_Atiende
    JOIN Especialidad e ON e.Id_Especialidad = c.Id_Especialidad
    JOIN vw_Cuenta_Consulta cc ON cc.Id_Consulta = pg.Id_Consulta;
GO

-- Consultas finalizadas con saldo pendiente (sin pagos o con pago parcial)
CREATE OR ALTER PROCEDURE sp_Cobro_ListarPendientes
    @Buscar      NVARCHAR(100) = NULL,
    @Id_Paciente INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cc.Id_Consulta, cc.Id_Cita, cc.Fecha, cc.Hora, p.Id_Paciente, p.CI_NIT,
           p.Nombre + ' ' + p.Apellido AS Paciente, o.Nombre + ' ' + o.Apellido AS Odontologo,
           e.Nombre AS Especialidad, cc.Monto_Consulta AS Costo_Consulta, cc.Monto_Tratamientos AS Total_Tratamientos,
           cc.Total, cc.Pagado, cc.Saldo, cc.Estado_Cuenta, cc.Num_Pagos
    FROM vw_Cuenta_Consulta cc
    JOIN Cita c ON c.Id_Cita = cc.Id_Cita
    JOIN Paciente p ON p.Id_Paciente = c.Id_Paciente
    JOIN Usuario o ON o.Id_Usuario = c.Id_Usuario_Atiende
    JOIN Especialidad e ON e.Id_Especialidad = c.Id_Especialidad
    WHERE cc.Estado_Consulta = N'Finalizada' AND cc.Saldo > 0
      AND (@Id_Paciente IS NULL OR p.Id_Paciente = @Id_Paciente)
      AND (@Buscar IS NULL OR @Buscar = '' OR p.Nombre + ' ' + p.Apellido LIKE '%' + @Buscar + '%' OR p.CI_NIT LIKE '%' + @Buscar + '%')
    ORDER BY cc.Fecha, cc.Hora;
END
GO

-- Cuenta de una consulta (para la pantalla de cobro)
CREATE OR ALTER PROCEDURE sp_Cuenta_Consulta
    @Id_Consulta INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_Cuenta_Consulta WHERE Id_Consulta = @Id_Consulta;
END
GO

-- Registra un pago (total o parcial = abono). El saldo se calcula en la BD; el monto no puede superar el saldo.
CREATE OR ALTER PROCEDURE sp_Pago_Registrar
    @Id_Consulta      INT,
    @Id_Metodo_Pago   INT,
    @Id_Usuario_Cobro INT,
    @Monto            DECIMAL(12,2),
    @Observaciones    NVARCHAR(300) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @Msg NVARCHAR(400);
    IF NOT EXISTS (SELECT 1 FROM Consulta WHERE Id_Consulta = @Id_Consulta AND Estado = N'Finalizada')
        THROW 50140, N'La consulta no existe o todavía no fue finalizada por el odontólogo.', 1;
    IF NOT EXISTS (SELECT 1 FROM Metodo_Pago WHERE Id_Metodo_Pago = @Id_Metodo_Pago AND Estado = N'Activo')
        THROW 50142, N'Método de pago no válido.', 1;
    IF @Monto IS NULL OR @Monto <= 0
        THROW 50143, N'El monto a pagar debe ser mayor a cero.', 1;

    BEGIN TRAN;
        -- bloquea la consulta: dos cajeros no pueden abonar a la vez sobre el mismo saldo
        DECLARE @Bloqueo INT = (SELECT Id_Consulta FROM Consulta WITH (UPDLOCK, HOLDLOCK) WHERE Id_Consulta = @Id_Consulta);
        DECLARE @Saldo DECIMAL(12,2) = (SELECT Saldo FROM vw_Cuenta_Consulta WHERE Id_Consulta = @Id_Consulta);
        IF @Saldo <= 0
            THROW 50141, N'Esta consulta ya está pagada por completo.', 1;
        IF @Monto > @Saldo
        BEGIN
            SET @Msg = N'El monto (Bs ' + FORMAT(@Monto, 'N2', 'en-US') + N') supera el saldo pendiente (Bs ' + FORMAT(@Saldo, 'N2', 'en-US') + N').';
            THROW 50144, @Msg, 1;
        END
        INSERT INTO Pago (Id_Consulta, Id_Metodo_Pago, Id_Usuario_Cobro, Total, Estado, Observaciones, Saldo_Anterior, Saldo_Restante)
        VALUES (@Id_Consulta, @Id_Metodo_Pago, @Id_Usuario_Cobro, @Monto, N'Pagado', @Observaciones, @Saldo, @Saldo - @Monto);
        DECLARE @Id INT = SCOPE_IDENTITY();
    COMMIT;
    SELECT @Id AS Id_Pago;
END
GO

-- NUEVO (iteración 3): ANULAR un pago. No se borra: Estado = 'Anulado' + motivo + quién + cuándo.
-- Solo Administrador o Secretaria (se valida aquí también, no solo en la pantalla). Un pago ya anulado no se puede anular otra vez.
-- Al dejar de contar en vw_Cuenta_Consulta, el saldo pendiente y el estado (Pagado/Parcial/Pendiente) de la consulta se recalculan.
CREATE OR ALTER PROCEDURE sp_Pago_Anular
    @Id_Pago          INT,
    @Motivo           NVARCHAR(300),
    @Id_Usuario_Anula INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @Motivo = LTRIM(RTRIM(ISNULL(@Motivo, N'')));
    IF NOT EXISTS (SELECT 1 FROM Usuario u JOIN Rol r ON r.Id_Rol = u.Id_Rol
                   WHERE u.Id_Usuario = @Id_Usuario_Anula AND u.Estado = N'Activo' AND r.Nombre_Rol IN (N'Administrador', N'Secretaria'))
        THROW 50163, N'Solo el administrador o la secretaria pueden anular pagos.', 1;
    IF LEN(@Motivo) < 5
        THROW 50160, N'Escriba el motivo de la anulación (mínimo 5 caracteres).', 1;
    IF LEN(@Motivo) > 300
        THROW 50160, N'El motivo de la anulación admite hasta 300 caracteres.', 1;
    DECLARE @Id_Consulta INT = (SELECT Id_Consulta FROM Pago WHERE Id_Pago = @Id_Pago);
    IF @Id_Consulta IS NULL
        THROW 50161, N'El pago no existe.', 1;

    BEGIN TRAN;
        -- misma llave que sp_Pago_Registrar: no se puede cobrar y anular a la vez sobre la misma consulta
        DECLARE @Bloqueo INT = (SELECT Id_Consulta FROM Consulta WITH (UPDLOCK, HOLDLOCK) WHERE Id_Consulta = @Id_Consulta);
        DECLARE @Estado NVARCHAR(15) = (SELECT Estado FROM Pago WITH (UPDLOCK) WHERE Id_Pago = @Id_Pago);
        IF @Estado = N'Anulado'
            THROW 50162, N'Este pago ya fue anulado.', 1;
        IF @Estado <> N'Pagado'
            THROW 50164, N'Solo se pueden anular pagos registrados (estado Pagado).', 1;
        UPDATE Pago SET Estado = N'Anulado', Motivo_Anulacion = @Motivo, Id_Usuario_Anula = @Id_Usuario_Anula,
                        Fecha_Anulacion = SYSDATETIME()
        WHERE Id_Pago = @Id_Pago;
    COMMIT;
    SELECT Id_Pago, Id_Consulta, Saldo, Estado_Cuenta FROM Pago p CROSS APPLY (SELECT Saldo, Estado_Cuenta FROM vw_Cuenta_Consulta WHERE Id_Consulta = p.Id_Consulta) c WHERE p.Id_Pago = @Id_Pago;
END
GO

CREATE OR ALTER PROCEDURE sp_Pago_ObtenerPorId
    @Id_Pago INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_Pago WHERE Id_Pago = @Id_Pago;
END
GO

CREATE OR ALTER PROCEDURE sp_Pago_Listar
    @Desde DATE = NULL,
    @Hasta DATE = NULL,
    @Id_Consulta INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_Pago
    WHERE (@Desde IS NULL OR CAST(Fecha_pago AS DATE) >= @Desde)
      AND (@Hasta IS NULL OR CAST(Fecha_pago AS DATE) <= @Hasta)
      AND (@Id_Consulta IS NULL OR Id_Consulta = @Id_Consulta)
    ORDER BY Fecha_pago DESC, Id_Pago DESC;
END
GO

-- NUEVO (iteración 2): estado de cuenta del paciente
-- 1) cada consulta con total, pagado, saldo y estado  2) cada pago (fecha, método, monto, quién cobró)
CREATE OR ALTER PROCEDURE sp_Paciente_EstadoCuenta
    @Id_Paciente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cc.Id_Consulta, cc.Id_Cita, cc.Fecha, cc.Hora, cc.Estado_Consulta,
           o.Nombre + ' ' + o.Apellido AS Odontologo, e.Nombre AS Especialidad, c.Motivo,
           cc.Monto_Consulta, cc.Monto_Tratamientos, cc.Total, cc.Pagado, cc.Saldo, cc.Estado_Cuenta, cc.Num_Pagos
    FROM vw_Cuenta_Consulta cc
    JOIN Cita c ON c.Id_Cita = cc.Id_Cita
    JOIN Usuario o ON o.Id_Usuario = c.Id_Usuario_Atiende
    JOIN Especialidad e ON e.Id_Especialidad = c.Id_Especialidad
    WHERE cc.Id_Paciente = @Id_Paciente AND cc.Estado_Consulta = N'Finalizada'
    ORDER BY cc.Fecha DESC, cc.Hora DESC;

    SELECT * FROM vw_Pago WHERE Id_Paciente = @Id_Paciente ORDER BY Fecha_pago, Id_Pago;
END
GO

/* =========================== PANEL DE INICIO =========================== */
CREATE OR ALTER PROCEDURE sp_Dashboard_Resumen
    @Fecha DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        Citas_Hoy        = (SELECT COUNT(*) FROM Cita WHERE Fecha = @Fecha AND Estado <> N'Cancelada' AND Id_Cita_Principal IS NULL),
        Pendientes_Hoy   = (SELECT COUNT(*) FROM Cita WHERE Fecha = @Fecha AND Estado = N'Pendiente' AND Id_Cita_Principal IS NULL),
        Finalizadas_Hoy  = (SELECT COUNT(*) FROM Cita WHERE Fecha = @Fecha AND Estado = N'Finalizada' AND Id_Cita_Principal IS NULL),
        Por_Cobrar       = (SELECT COUNT(*) FROM vw_Cuenta_Consulta WHERE Estado_Consulta = N'Finalizada' AND Saldo > 0),
        Saldo_Por_Cobrar = ISNULL((SELECT SUM(Saldo) FROM vw_Cuenta_Consulta WHERE Estado_Consulta = N'Finalizada' AND Saldo > 0), 0),
        Cobrado_Hoy      = ISNULL((SELECT SUM(Total) FROM Pago WHERE CAST(Fecha_pago AS DATE) = @Fecha AND Estado = N'Pagado'), 0),
        Total_Pacientes  = (SELECT COUNT(*) FROM Paciente);
END
GO

PRINT 'Procedimientos almacenados creados correctamente.';
GO
