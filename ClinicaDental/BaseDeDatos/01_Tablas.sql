/* =====================================================================
   Clínica Odontológica "Sonríe Odontología Integral"
   01_Tablas.sql  -  Base de datos ClinicaDB
   Motor: SQL Server 2019/2022 (también Express)

   PARTE DE TU SCRIPT ORIGINAL (BaseDeDatos/original/ClinicaDB_original_Daniel.sql).
   Se conservan tus tablas, columnas, tipos (NVARCHAR), restricciones con nombre y CHECKs.
   Lo que cambié o agregué está marcado con comentarios:
        -- NUEVO  : tabla o columna agregada
        -- CAMBIO : algo de tu script que tuve que modificar (justificado en CAMBIOS_BD.md)

   Ejecutar en SSMS en este orden: 01_Tablas.sql -> 02_ProcedimientosAlmacenados.sql -> 03_DatosIniciales.sql
   ADVERTENCIA: este script BORRA y vuelve a crear ClinicaDB.
   ===================================================================== */
USE master;
GO

IF DB_ID('ClinicaDB') IS NOT NULL
BEGIN
    ALTER DATABASE ClinicaDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ClinicaDB;
END
GO

CREATE DATABASE ClinicaDB;
GO   -- CAMBIO: tu script no tenía este GO y el USE siguiente fallaba

USE ClinicaDB;
GO

/* ---------------------------------------------------------
   1. ROL   (igual que tu script)
   --------------------------------------------------------- */
CREATE TABLE Rol (
    Id_Rol      INT IDENTITY(1,1) NOT NULL,
    Nombre_Rol  NVARCHAR(50)      NOT NULL,
    CONSTRAINT PK_Rol PRIMARY KEY (Id_Rol),
    CONSTRAINT UQ_Rol_Nombre UNIQUE (Nombre_Rol),
    CONSTRAINT CK_Rol_Nombre CHECK (
        LEN(LTRIM(RTRIM(Nombre_Rol))) >= 3
        AND Nombre_Rol NOT LIKE N'%[^a-zA-ZáéíóúÁÉÍÓÚñÑ ]%'
    )
);
GO

/* ---------------------------------------------------------
   NUEVO. ESPECIALIDAD
   --------------------------------------------------------- */
CREATE TABLE Especialidad (
    Id_Especialidad INT IDENTITY(1,1) NOT NULL,
    Nombre          NVARCHAR(60)      NOT NULL,
    Descripcion     NVARCHAR(250)     NULL,
    Costo_Consulta  DECIMAL(10,2)     NOT NULL CONSTRAINT DF_Especialidad_Costo DEFAULT 100,
    Estado          NVARCHAR(10)      NOT NULL CONSTRAINT DF_Especialidad_Estado DEFAULT N'Activo',
    CONSTRAINT PK_Especialidad PRIMARY KEY (Id_Especialidad),
    CONSTRAINT UQ_Especialidad_Nombre UNIQUE (Nombre),
    CONSTRAINT CK_Especialidad_Nombre CHECK (LEN(LTRIM(RTRIM(Nombre))) >= 3),
    CONSTRAINT CK_Especialidad_Costo CHECK (Costo_Consulta >= 0 AND Costo_Consulta <= 100000),
    CONSTRAINT CK_Especialidad_Estado CHECK (Estado IN (N'Activo', N'Inactivo'))
);
GO

/* ---------------------------------------------------------
   2. USUARIO  (Usuario N:1 Rol  -> "Tiene")
   Tus columnas y CHECKs se mantienen. Agregué Email y las columnas de seguridad.
   --------------------------------------------------------- */
CREATE TABLE Usuario (
    Id_Usuario      INT IDENTITY(1,1) NOT NULL,
    Nombre          NVARCHAR(50)  NOT NULL,
    Apellido        NVARCHAR(50)  NOT NULL,
    Nombre_Usuario  NVARCHAR(30)  NOT NULL,
    -- CAMBIO (de significado, no de tipo): ahora guarda el HASH de la clave (PBKDF2), nunca texto plano.
    -- El formato del hash es  PBKDF2-sha256$100000$<sal>$<hash>  y por construcción SIEMPRE cumple tu CK_Usuario_Clave
    -- (tiene mayúsculas, minúsculas, dígitos, el símbolo $ y no tiene espacios), así que el CHECK se mantiene tal cual.
    -- La complejidad de la clave real (la que escribe el usuario) se valida en la capa de negocio (PoliticaClave).
    Clave           NVARCHAR(255) NOT NULL,
    Estado_Clave    NVARCHAR(15)  NOT NULL CONSTRAINT DF_Usuario_EstadoClave DEFAULT N'Activa',
    Id_Rol          INT           NOT NULL,
    -- NUEVO:
    Email               NVARCHAR(100) NOT NULL,
    Estado              NVARCHAR(10)  NOT NULL CONSTRAINT DF_Usuario_Estado DEFAULT N'Activo',
    Intentos_Fallidos   INT           NOT NULL CONSTRAINT DF_Usuario_Intentos DEFAULT 0,
    Token_Recuperacion  NVARCHAR(100) NULL,       -- SHA-256 del token enviado por correo
    Token_Expiracion    DATETIME2(0)  NULL,
    Fecha_Creacion      DATETIME2(0)  NOT NULL CONSTRAINT DF_Usuario_FechaCreacion DEFAULT SYSDATETIME(),
    Ultimo_Acceso       DATETIME2(0)  NULL,
    CONSTRAINT PK_Usuario PRIMARY KEY (Id_Usuario),
    CONSTRAINT UQ_Usuario_NombreUsuario UNIQUE (Nombre_Usuario),
    CONSTRAINT UQ_Usuario_Email UNIQUE (Email),                                   -- NUEVO
    CONSTRAINT FK_Usuario_Rol FOREIGN KEY (Id_Rol) REFERENCES Rol(Id_Rol),
    CONSTRAINT CK_Usuario_Nombre CHECK (
        LEN(LTRIM(RTRIM(Nombre))) >= 2
        AND Nombre NOT LIKE N'%[^a-zA-ZáéíóúÁÉÍÓÚñÑ ]%'
    ),
    CONSTRAINT CK_Usuario_Apellido CHECK (
        LEN(LTRIM(RTRIM(Apellido))) >= 2
        AND Apellido NOT LIKE N'%[^a-zA-ZáéíóúÁÉÍÓÚñÑ ]%'
    ),
    -- Usuario: 4 a 30 caracteres, solo letras, números, punto o guion bajo, sin espacios
    CONSTRAINT CK_Usuario_NombreUsuario CHECK (
        LEN(Nombre_Usuario) BETWEEN 4 AND 30
        AND Nombre_Usuario NOT LIKE '%[^a-zA-Z0-9._]%'
    ),
    -- Clave segura: mínimo 8 caracteres, al menos 1 mayúscula, 1 minúscula, 1 número
    -- y 1 carácter especial, sin espacios.  (se mantiene igual; ver nota en la columna Clave)
    CONSTRAINT CK_Usuario_Clave CHECK (
        LEN(Clave) >= 8
        AND Clave COLLATE Latin1_General_BIN LIKE '%[A-Z]%'
        AND Clave COLLATE Latin1_General_BIN LIKE '%[a-z]%'
        AND Clave LIKE '%[0-9]%'
        AND Clave LIKE '%[^a-zA-Z0-9]%'
        AND Clave NOT LIKE '% %'
    ),
    -- La clave no puede ser igual al nombre de usuario
    CONSTRAINT CK_Usuario_ClaveDistinta CHECK (Clave <> Nombre_Usuario),
    CONSTRAINT CK_Usuario_EstadoClave CHECK (
        Estado_Clave IN (N'Activa', N'Bloqueada', N'Expirada', N'Temporal')
    ),
    -- NUEVO:
    CONSTRAINT CK_Usuario_Email CHECK (
        Email LIKE '_%@_%._%' AND Email NOT LIKE '% %' AND Email NOT LIKE '%@%@%' AND Email NOT LIKE '%..%'
    ),
    CONSTRAINT CK_Usuario_Estado CHECK (Estado IN (N'Activo', N'Inactivo')),
    CONSTRAINT CK_Usuario_Intentos CHECK (Intentos_Fallidos >= 0)
);
GO

/* ---------------------------------------------------------
   NUEVO. ODONTOLOGO_ESPECIALIDAD  (Usuario odontólogo N:N Especialidad)
   --------------------------------------------------------- */
CREATE TABLE Odontologo_Especialidad (
    Id_Usuario      INT NOT NULL,
    Id_Especialidad INT NOT NULL,
    CONSTRAINT PK_Odontologo_Especialidad PRIMARY KEY (Id_Usuario, Id_Especialidad),
    CONSTRAINT FK_OE_Usuario      FOREIGN KEY (Id_Usuario)      REFERENCES Usuario(Id_Usuario) ON DELETE CASCADE,
    CONSTRAINT FK_OE_Especialidad FOREIGN KEY (Id_Especialidad) REFERENCES Especialidad(Id_Especialidad)
);
GO

/* ---------------------------------------------------------
   NUEVO. HORARIO_DOCTOR  (Usuario 1:N Horario, "Trabaja")
   Está en tu Avance.md y en tu diagrama ER, pero no estaba en el script.
   --------------------------------------------------------- */
CREATE TABLE Horario_Doctor (
    Id_Horario      INT IDENTITY(1,1) NOT NULL,
    Id_Usuario      INT          NOT NULL,
    Dia_Semana      TINYINT      NOT NULL,                -- 1 = lunes ... 7 = domingo
    Hora_Inicio     TIME(0)      NOT NULL,
    Hora_Fin        TIME(0)      NOT NULL,
    Duracion_Turno  INT          NOT NULL CONSTRAINT DF_Horario_Duracion DEFAULT 20,   -- minutos por turno (20 min, pedido por Daniel)
    CONSTRAINT PK_Horario_Doctor PRIMARY KEY (Id_Horario),
    CONSTRAINT FK_Horario_Usuario FOREIGN KEY (Id_Usuario) REFERENCES Usuario(Id_Usuario) ON DELETE CASCADE,
    CONSTRAINT CK_Horario_Dia      CHECK (Dia_Semana BETWEEN 1 AND 7),
    CONSTRAINT CK_Horario_Rango    CHECK (Hora_Fin > Hora_Inicio),
    CONSTRAINT CK_Horario_Jornada  CHECK (Hora_Inicio >= '07:00' AND Hora_Fin <= '21:00'),   -- mismo horario de atención que CK_Cita_Hora
    CONSTRAINT CK_Horario_Duracion CHECK (Duracion_Turno BETWEEN 10 AND 240)
);
GO

/* ---------------------------------------------------------
   3. PACIENTE   (CHECKs iguales a tu script; se agregan datos personales)
   --------------------------------------------------------- */
CREATE TABLE Paciente (
    Id_Paciente INT IDENTITY(1,1) NOT NULL,
    CI_NIT      NVARCHAR(15)  NOT NULL,
    Nombre      NVARCHAR(50)  NOT NULL,
    Apellido    NVARCHAR(50)  NOT NULL,
    Telefono    NVARCHAR(15)  NULL,
    Email       NVARCHAR(100) NULL,
    -- NUEVO (están en tu Avance.md: FECHA_NACIMIENTO y DIRECCION; Sexo es adicional):
    Fecha_Nacimiento DATE          NULL,
    Sexo             NCHAR(1)      NULL,
    Direccion        NVARCHAR(200) NULL,
    Fecha_Registro   DATETIME2(0)  NOT NULL CONSTRAINT DF_Paciente_FechaRegistro DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Paciente PRIMARY KEY (Id_Paciente),
    CONSTRAINT UQ_Paciente_CINIT UNIQUE (CI_NIT),
    -- CI/NIT: 5 a 15 caracteres, números y opcionalmente letras/guion (complemento, ej. 1234567-1A)
    CONSTRAINT CK_Paciente_CINIT CHECK (
        LEN(CI_NIT) BETWEEN 5 AND 15
        AND CI_NIT LIKE '[0-9]%'
        AND CI_NIT NOT LIKE '%[^0-9A-Za-z-]%'
    ),
    CONSTRAINT CK_Paciente_Nombre CHECK (
        LEN(LTRIM(RTRIM(Nombre))) >= 2
        AND Nombre NOT LIKE N'%[^a-zA-ZáéíóúÁÉÍÓÚñÑ ]%'
    ),
    CONSTRAINT CK_Paciente_Apellido CHECK (
        LEN(LTRIM(RTRIM(Apellido))) >= 2
        AND Apellido NOT LIKE N'%[^a-zA-ZáéíóúÁÉÍÓÚñÑ ]%'
    ),
    -- Teléfono: 7 a 15 dígitos, opcionalmente con + al inicio
    CONSTRAINT CK_Paciente_Telefono CHECK (
        Telefono IS NULL OR (
            LEN(Telefono) BETWEEN 7 AND 15
            AND (Telefono NOT LIKE '%[^0-9]%'
                 OR (Telefono LIKE '+%' AND SUBSTRING(Telefono, 2, 15) NOT LIKE '%[^0-9]%'))
        )
    ),
    -- Email con formato básico válido
    CONSTRAINT CK_Paciente_Email CHECK (
        Email IS NULL OR (
            Email LIKE '_%@_%._%'
            AND Email NOT LIKE '% %'
            AND Email NOT LIKE '%@%@%'
            AND Email NOT LIKE '%..%'
        )
    ),
    -- NUEVO:
    CONSTRAINT CK_Paciente_Sexo CHECK (Sexo IS NULL OR Sexo IN (N'M', N'F')),
    CONSTRAINT CK_Paciente_FechaNac CHECK (Fecha_Nacimiento IS NULL OR (Fecha_Nacimiento >= '1900-01-01' AND Fecha_Nacimiento <= CAST(GETDATE() AS DATE)))
);
GO

/* ---------------------------------------------------------
   4. HISTORIAL_CLINICO  (Paciente 1:1 Historial -> "Genera")
   Se agregan Antecedentes, Alergias y Medicamentos (de tu Avance.md).
   --------------------------------------------------------- */
CREATE TABLE Historial_Clinico (
    Id_Historial    INT IDENTITY(1,1) NOT NULL,
    Fecha_Apertura  DATE NOT NULL CONSTRAINT DF_Historial_Fecha DEFAULT CAST(GETDATE() AS DATE),
    Observaciones   NVARCHAR(500) NULL,
    Id_Paciente     INT NOT NULL,
    -- NUEVO:
    Antecedentes    NVARCHAR(500) NULL,
    Alergias        NVARCHAR(300) NULL,
    Medicamentos    NVARCHAR(300) NULL,   -- medicamentos que el paciente YA toma (dato clínico, no inventario)
    CONSTRAINT PK_Historial PRIMARY KEY (Id_Historial),
    CONSTRAINT UQ_Historial_Paciente UNIQUE (Id_Paciente),   -- garantiza el 1:1
    CONSTRAINT FK_Historial_Paciente FOREIGN KEY (Id_Paciente) REFERENCES Paciente(Id_Paciente),
    CONSTRAINT CK_Historial_Fecha CHECK (Fecha_Apertura <= CAST(GETDATE() AS DATE))
);
GO

/* ---------------------------------------------------------
   5. CONSULTORIO   (igual que tu script)
   --------------------------------------------------------- */
CREATE TABLE Consultorio (
    Id_Consultorio  INT IDENTITY(1,1) NOT NULL,
    Nombre          NVARCHAR(50)  NOT NULL,
    Descripcion     NVARCHAR(200) NULL,
    Estado          NVARCHAR(15)  NOT NULL CONSTRAINT DF_Consultorio_Estado DEFAULT N'Disponible',
    CONSTRAINT PK_Consultorio PRIMARY KEY (Id_Consultorio),
    CONSTRAINT UQ_Consultorio_Nombre UNIQUE (Nombre),
    CONSTRAINT CK_Consultorio_Nombre CHECK (LEN(LTRIM(RTRIM(Nombre))) >= 2),
    CONSTRAINT CK_Consultorio_Estado CHECK (
        Estado IN (N'Disponible', N'Ocupado', N'Mantenimiento', N'Inactivo')
    )
);
GO

/* ---------------------------------------------------------
   6. CITA
   Paciente 1:N Cita ("Solicita")
   Usuario 1:N Cita ("Agenda")  -> secretaria que registra
   Usuario 1:N Cita ("Atiende") -> odontólogo que atiende
   Consultorio 1:N Cita ("Atencion en")
   --------------------------------------------------------- */
CREATE TABLE Cita (
    Id_Cita             INT IDENTITY(1,1) NOT NULL,
    Fecha               DATE          NOT NULL,
    Hora                TIME(0)       NOT NULL,
    -- CAMBIO: tus estados eran Pendiente/Confirmada/Atendida/Cancelada/No asistió.
    -- Según lo que pediste ahora (pendiente, finalizada, cancelada) quedan: Pendiente, Finalizada, Cancelada, No asistió.
    Estado              NVARCHAR(15)  NOT NULL CONSTRAINT DF_Cita_Estado DEFAULT N'Pendiente',
    Motivo              NVARCHAR(250) NOT NULL,
    Id_Paciente         INT NOT NULL,
    Id_Usuario_Agenda   INT NOT NULL,
    Id_Usuario_Atiende  INT NOT NULL,
    Id_Consultorio      INT NOT NULL,
    Fecha_Registro      DATETIME2(0)  NOT NULL CONSTRAINT DF_Cita_FechaRegistro DEFAULT SYSDATETIME(),
    -- NUEVO:
    Id_Especialidad     INT           NOT NULL,
    Costo_Consulta      DECIMAL(10,2) NOT NULL CONSTRAINT DF_Cita_Costo DEFAULT 0,   -- precio de la consulta al reservar (no cambia si luego sube)
    Duracion_Min        INT           NOT NULL CONSTRAINT DF_Cita_Duracion DEFAULT 20,
    Id_Cita_Origen      INT           NULL,           -- "Reprograma" (de tu diagrama ER)
    Motivo_Cancelacion  NVARCHAR(250) NULL,           -- de tu Avance.md
    -- NUEVO (iteración 2): TURNO ADICIONAL. Si tiene valor, esta fila NO es una cita nueva sino un turno extra
    -- consecutivo que pertenece a la cita original (consultas pesadas: endodoncia, cirugía...). El motivo del
    -- turno adicional va en la columna Motivo (ej. 'Tiempo adicional por endodoncia'). Ocupa la agenda del
    -- odontólogo y del consultorio como cualquier cita (mismos índices únicos), no genera consulta ni cobro
    -- (Costo_Consulta = 0) y se cancela junto con la cita original.
    Id_Cita_Principal   INT           NULL,
    CONSTRAINT PK_Cita PRIMARY KEY (Id_Cita),
    CONSTRAINT FK_Cita_Paciente    FOREIGN KEY (Id_Paciente)        REFERENCES Paciente(Id_Paciente),
    CONSTRAINT FK_Cita_UsuAgenda   FOREIGN KEY (Id_Usuario_Agenda)  REFERENCES Usuario(Id_Usuario),
    CONSTRAINT FK_Cita_UsuAtiende  FOREIGN KEY (Id_Usuario_Atiende) REFERENCES Usuario(Id_Usuario),
    CONSTRAINT FK_Cita_Consultorio FOREIGN KEY (Id_Consultorio)     REFERENCES Consultorio(Id_Consultorio),
    CONSTRAINT FK_Cita_Especialidad FOREIGN KEY (Id_Especialidad)   REFERENCES Especialidad(Id_Especialidad),  -- NUEVO
    CONSTRAINT FK_Cita_Origen      FOREIGN KEY (Id_Cita_Origen)     REFERENCES Cita(Id_Cita),                  -- NUEVO
    CONSTRAINT FK_Cita_Principal   FOREIGN KEY (Id_Cita_Principal)  REFERENCES Cita(Id_Cita),                  -- NUEVO (turno adicional)
    CONSTRAINT CK_Cita_Estado CHECK (
        Estado IN (N'Pendiente', N'Finalizada', N'Cancelada', N'No asistió')      -- CAMBIO (ver arriba)
    ),
    -- Horario de atención: 07:00 a 21:00
    CONSTRAINT CK_Cita_Hora CHECK (Hora BETWEEN '07:00' AND '21:00'),
    -- No se puede agendar una cita en una fecha anterior a su registro
    CONSTRAINT CK_Cita_Fecha CHECK (Fecha >= CAST(Fecha_Registro AS DATE)),
    CONSTRAINT CK_Cita_Motivo CHECK (LEN(LTRIM(RTRIM(Motivo))) >= 5),
    -- NUEVO:
    CONSTRAINT CK_Cita_MotivoCancelacion CHECK (Motivo_Cancelacion IS NULL OR Estado = N'Cancelada'),
    CONSTRAINT CK_Cita_Costo    CHECK (Costo_Consulta >= 0),
    CONSTRAINT CK_Cita_Duracion CHECK (Duracion_Min BETWEEN 10 AND 240),
    -- NUEVO: un turno adicional no se cobra (la consulta se cobra una sola vez, en la cita original)
    CONSTRAINT CK_Cita_TurnoAdicional CHECK (Id_Cita_Principal IS NULL OR (Costo_Consulta = 0 AND Id_Cita_Principal <> Id_Cita))
);
GO
-- CAMBIO: en tu script eran CONSTRAINT UNIQUE (Id_Usuario_Atiende, Fecha, Hora) y (Id_Consultorio, Fecha, Hora).
-- Un UNIQUE normal también cuenta las citas CANCELADAS, y eso impediría volver a agendar o reprogramar en un horario
-- que se canceló (tu Avance.md dice: "Las citas canceladas no bloquean el horario, lo que permite reprogramar").
-- Se reemplazan por índices únicos FILTRADOS con los mismos nombres: la regla es la misma pero ignora las canceladas.
CREATE UNIQUE INDEX UQ_Cita_Medico_Horario      ON Cita (Id_Usuario_Atiende, Fecha, Hora) WHERE Estado <> N'Cancelada';
CREATE UNIQUE INDEX UQ_Cita_Consultorio_Horario ON Cita (Id_Consultorio, Fecha, Hora)     WHERE Estado <> N'Cancelada';
CREATE INDEX IX_Cita_Fecha ON Cita (Fecha, Estado);   -- NUEVO (rendimiento de la agenda)
CREATE INDEX IX_Cita_Principal ON Cita (Id_Cita_Principal) WHERE Id_Cita_Principal IS NOT NULL;   -- NUEVO (turnos adicionales)
GO

/* ---------------------------------------------------------
   7. CONSULTA
   Cita 1:0..1 Consulta ("Genera")
   Historial_Clinico 1:N Consulta ("Contiene")
   --------------------------------------------------------- */
CREATE TABLE Consulta (
    Id_Consulta          INT IDENTITY(1,1) NOT NULL,
    Fecha                DATE          NOT NULL CONSTRAINT DF_Consulta_Fecha DEFAULT CAST(GETDATE() AS DATE),
    Hora                 TIME(0)       NOT NULL CONSTRAINT DF_Consulta_Hora  DEFAULT CAST(GETDATE() AS TIME(0)),
    -- CAMBIO: pasa a permitir NULL mientras la consulta está "En curso": el odontólogo abre la consulta antes de
    -- tener el diagnóstico. Tu CHECK (mínimo 5 caracteres) se mantiene, pero se exige al FINALIZAR la consulta.
    Diagnostico_general  NVARCHAR(500) NULL,
    Id_Cita              INT NOT NULL,
    Id_Historial         INT NOT NULL,
    -- NUEVO:
    Estado               NVARCHAR(15)  NOT NULL CONSTRAINT DF_Consulta_Estado DEFAULT N'En curso',
    Fecha_Finalizacion   DATETIME2(0)  NULL,
    CONSTRAINT PK_Consulta PRIMARY KEY (Id_Consulta),
    CONSTRAINT UQ_Consulta_Cita UNIQUE (Id_Cita),   -- una cita genera como máximo una consulta
    CONSTRAINT FK_Consulta_Cita      FOREIGN KEY (Id_Cita)      REFERENCES Cita(Id_Cita),
    CONSTRAINT FK_Consulta_Historial FOREIGN KEY (Id_Historial) REFERENCES Historial_Clinico(Id_Historial),
    CONSTRAINT CK_Consulta_Fecha CHECK (Fecha <= CAST(GETDATE() AS DATE)),
    CONSTRAINT CK_Consulta_Diagnostico CHECK (                      -- CAMBIO: igual que el tuyo, pero solo exigido al finalizar
        Estado = N'En curso' OR LEN(LTRIM(RTRIM(ISNULL(Diagnostico_general, N'')))) >= 5
    ),
    CONSTRAINT CK_Consulta_Estado CHECK (Estado IN (N'En curso', N'Finalizada'))   -- NUEVO
);
GO

/* ---------------------------------------------------------
   8. DIAGNOSTICO   (igual que tu script)
   --------------------------------------------------------- */
CREATE TABLE Diagnostico (
    Id_Diagnostico  INT IDENTITY(1,1) NOT NULL,
    Nombre          NVARCHAR(100) NOT NULL,
    Descripcion     NVARCHAR(500) NULL,
    CONSTRAINT PK_Diagnostico PRIMARY KEY (Id_Diagnostico),
    CONSTRAINT UQ_Diagnostico_Nombre UNIQUE (Nombre),
    CONSTRAINT CK_Diagnostico_Nombre CHECK (LEN(LTRIM(RTRIM(Nombre))) >= 3)
);
GO

/* ---------------------------------------------------------
   9. TRATAMIENTO   (se agrega la especialidad a la que pertenece)
   --------------------------------------------------------- */
CREATE TABLE Tratamiento (
    Id_Tratamiento  INT IDENTITY(1,1) NOT NULL,
    Nombre          NVARCHAR(100) NOT NULL,
    Descripcion     NVARCHAR(500) NULL,
    Costo           DECIMAL(10,2) NOT NULL,
    -- NUEVO:
    Id_Especialidad INT           NOT NULL,
    Requiere_Pieza  BIT           NOT NULL CONSTRAINT DF_Tratamiento_RequierePieza DEFAULT 1,  -- 0 = tratamiento general (limpieza...)
    Estado          NVARCHAR(10)  NOT NULL CONSTRAINT DF_Tratamiento_Estado DEFAULT N'Activo',
    -- NUEVO (iteración 2): turnos de 20 min ADICIONALES que se sugieren al reservar (ej. endodoncia = 2)
    Turnos_Sugeridos TINYINT      NOT NULL CONSTRAINT DF_Tratamiento_Turnos DEFAULT 0,
    CONSTRAINT PK_Tratamiento PRIMARY KEY (Id_Tratamiento),
    CONSTRAINT UQ_Tratamiento_Nombre UNIQUE (Nombre),
    CONSTRAINT FK_Tratamiento_Especialidad FOREIGN KEY (Id_Especialidad) REFERENCES Especialidad(Id_Especialidad),  -- NUEVO
    CONSTRAINT CK_Tratamiento_Nombre CHECK (LEN(LTRIM(RTRIM(Nombre))) >= 3),
    CONSTRAINT CK_Tratamiento_Costo  CHECK (Costo >= 0 AND Costo <= 100000),
    CONSTRAINT CK_Tratamiento_Estado CHECK (Estado IN (N'Activo', N'Inactivo')),  -- NUEVO
    CONSTRAINT CK_Tratamiento_Turnos CHECK (Turnos_Sugeridos BETWEEN 0 AND 6)      -- NUEVO
);
GO

/* ---------------------------------------------------------
   10. CONSULTA_DIAGNOSTICO  (Consulta N:N Diagnostico)   -- igual que tu script; solo se agrega Pieza_Dental
   --------------------------------------------------------- */
CREATE TABLE Consulta_Diagnostico (
    Id_Consulta     INT NOT NULL,
    Id_Diagnostico  INT NOT NULL,
    Observaciones   NVARCHAR(500) NULL,
    Pieza_Dental    TINYINT NULL,          -- NUEVO: pieza (FDI) a la que se refiere el diagnóstico; NULL = general
    CONSTRAINT PK_Consulta_Diagnostico PRIMARY KEY (Id_Consulta, Id_Diagnostico),
    CONSTRAINT FK_CD_Consulta    FOREIGN KEY (Id_Consulta)    REFERENCES Consulta(Id_Consulta),
    CONSTRAINT FK_CD_Diagnostico FOREIGN KEY (Id_Diagnostico) REFERENCES Diagnostico(Id_Diagnostico),
    CONSTRAINT CK_CD_Pieza CHECK (Pieza_Dental IS NULL
        OR (Pieza_Dental / 10 IN (1,2,3,4) AND Pieza_Dental % 10 BETWEEN 1 AND 8)
        OR (Pieza_Dental / 10 IN (5,6,7,8) AND Pieza_Dental % 10 BETWEEN 1 AND 5))
);
GO

/* ---------------------------------------------------------
   11. CONSULTA_TRATAMIENTO  (Consulta N:N Tratamiento)  -> odontograma
   Subtotal calculado = Cantidad * Costo_unitario
   --------------------------------------------------------- */
CREATE TABLE Consulta_Tratamiento (
    -- CAMBIO: tu PK era (Id_Consulta, Id_Tratamiento): impedía aplicar el MISMO tratamiento a varias piezas en una consulta
    -- (ej. resina en la 16 y en la 26). Ahora la PK es un Id propio (como ya decía tu Avance.md) y Id_Consulta/Id_Tratamiento
    -- siguen siendo FKs con sus mismos nombres.
    Id_Consulta_Tratamiento INT IDENTITY(1,1) NOT NULL,
    Id_Consulta     INT NOT NULL,
    Id_Tratamiento  INT NOT NULL,
    Cantidad        INT           NOT NULL CONSTRAINT DF_CT_Cantidad DEFAULT 1,
    Costo_unitario  DECIMAL(10,2) NOT NULL,
    Subtotal        AS (CAST(Cantidad * Costo_unitario AS DECIMAL(12,2))) PERSISTED,
    Observaciones   NVARCHAR(500) NULL,
    -- NUEVO (odontograma):
    Pieza_Dental    TINYINT       NULL,    -- notación FDI (11-18,21-28,31-38,41-48 permanentes; 51-55,61-65,71-75,81-85 temporales). NULL = general
    Cara            NVARCHAR(6)   NULL,    -- O, M, D, V, L, P (combinables, ej. MOD)
    Estado          NVARCHAR(12)  NOT NULL CONSTRAINT DF_CT_Estado DEFAULT N'Realizado',   -- de tu Avance.md
    Fecha_Registro  DATETIME2(0)  NOT NULL CONSTRAINT DF_CT_Fecha DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Consulta_Tratamiento PRIMARY KEY (Id_Consulta_Tratamiento),
    CONSTRAINT FK_CT_Consulta    FOREIGN KEY (Id_Consulta)    REFERENCES Consulta(Id_Consulta),
    CONSTRAINT FK_CT_Tratamiento FOREIGN KEY (Id_Tratamiento) REFERENCES Tratamiento(Id_Tratamiento),
    CONSTRAINT CK_CT_Cantidad      CHECK (Cantidad BETWEEN 1 AND 100),
    CONSTRAINT CK_CT_CostoUnitario CHECK (Costo_unitario >= 0),
    CONSTRAINT CK_CT_Pieza CHECK (Pieza_Dental IS NULL
        OR (Pieza_Dental / 10 IN (1,2,3,4) AND Pieza_Dental % 10 BETWEEN 1 AND 8)
        OR (Pieza_Dental / 10 IN (5,6,7,8) AND Pieza_Dental % 10 BETWEEN 1 AND 5)),
    CONSTRAINT CK_CT_Cara   CHECK (Cara IS NULL OR (LEN(Cara) >= 1 AND Cara NOT LIKE N'%[^OMDVLP]%')),
    CONSTRAINT CK_CT_Estado CHECK (Estado IN (N'Recomendado', N'En curso', N'Realizado'))
);
GO
CREATE INDEX IX_CT_Consulta ON Consulta_Tratamiento (Id_Consulta);   -- NUEVO
GO

/* ---------------------------------------------------------
   12. METODO_PAGO   (igual que tu script)
   --------------------------------------------------------- */
CREATE TABLE Metodo_Pago (
    Id_Metodo_Pago  INT IDENTITY(1,1) NOT NULL,
    Nombre          NVARCHAR(50)  NOT NULL,
    Descripcion     NVARCHAR(200) NULL,
    Estado          NVARCHAR(10)  NOT NULL CONSTRAINT DF_MetodoPago_Estado DEFAULT N'Activo',
    CONSTRAINT PK_Metodo_Pago PRIMARY KEY (Id_Metodo_Pago),
    CONSTRAINT UQ_MetodoPago_Nombre UNIQUE (Nombre),
    CONSTRAINT CK_MetodoPago_Nombre CHECK (LEN(LTRIM(RTRIM(Nombre))) >= 3),
    CONSTRAINT CK_MetodoPago_Estado CHECK (Estado IN (N'Activo', N'Inactivo'))
);
GO

/* ---------------------------------------------------------
   13. PAGO
   Metodo_Pago 1:N Pago ("Tiene")
   CAMBIO (iteración 2): Consulta 1:N Pago ("Liquida") -> PAGOS PARCIALES.
   Tu script tenía UQ_Pago_Consulta (un solo pago por consulta). Daniel pidió que el cobro pueda ser parcial
   (varios tratamientos = monto alto), así que una consulta puede tener VARIOS pagos (abonos).
   Cada fila de Pago es un abono: Total = monto pagado en ese abono. Se guarda el saldo antes y después.
   El total de la consulta (costo de la cita + tratamientos), lo pagado, el saldo y el estado de cuenta
   (Pendiente / Parcial / Pagado) se calculan en la vista vw_Cuenta_Consulta (02_ProcedimientosAlmacenados.sql).
   --------------------------------------------------------- */
CREATE TABLE Pago (
    Id_Pago         INT IDENTITY(1,1) NOT NULL,
    Fecha_pago      DATETIME2(0)  NOT NULL CONSTRAINT DF_Pago_Fecha DEFAULT SYSDATETIME(),
    Total           DECIMAL(12,2) NOT NULL,           -- monto de ESTE pago (abono)
    Estado          NVARCHAR(15)  NOT NULL CONSTRAINT DF_Pago_Estado DEFAULT N'Pendiente',
    Observaciones   NVARCHAR(300) NULL,
    Id_Metodo_Pago  INT NOT NULL,
    Id_Consulta     INT NOT NULL,
    -- NUEVO:
    Id_Usuario_Cobro INT          NULL,               -- quién cobró
    Saldo_Anterior   DECIMAL(12,2) NOT NULL,          -- saldo de la consulta antes de este pago
    Saldo_Restante   DECIMAL(12,2) NOT NULL,          -- saldo que queda después de este pago
    -- NUEVO (iteración 3): ANULACIÓN. Un pago anulado NO se borra: queda con Estado = 'Anulado' y se guarda
    -- el motivo, quién lo anuló y cuándo. Los pagos anulados no cuentan en el total pagado (vw_Cuenta_Consulta).
    Motivo_Anulacion  NVARCHAR(300) NULL,
    Id_Usuario_Anula  INT           NULL,
    Fecha_Anulacion   DATETIME2(0)  NULL,
    CONSTRAINT PK_Pago PRIMARY KEY (Id_Pago),
    -- CAMBIO: se quitó CONSTRAINT UQ_Pago_Consulta UNIQUE (Id_Consulta) para permitir pagos parciales (ver arriba).
    CONSTRAINT FK_Pago_MetodoPago FOREIGN KEY (Id_Metodo_Pago) REFERENCES Metodo_Pago(Id_Metodo_Pago),
    CONSTRAINT FK_Pago_Consulta   FOREIGN KEY (Id_Consulta)    REFERENCES Consulta(Id_Consulta),
    CONSTRAINT FK_Pago_UsuCobro   FOREIGN KEY (Id_Usuario_Cobro) REFERENCES Usuario(Id_Usuario),   -- NUEVO
    CONSTRAINT FK_Pago_UsuAnula   FOREIGN KEY (Id_Usuario_Anula) REFERENCES Usuario(Id_Usuario),   -- NUEVO (iteración 3)
    CONSTRAINT CK_Pago_Total  CHECK (Total >= 0),
    CONSTRAINT CK_Pago_Estado CHECK (Estado IN (N'Pendiente', N'Pagado', N'Anulado', N'Reembolsado')),
    CONSTRAINT CK_Pago_Fecha  CHECK (Fecha_pago <= DATEADD(MINUTE, 5, SYSDATETIME())),
    -- NUEVO: un abono no puede ser mayor que el saldo, y el saldo restante = saldo anterior - abono
    CONSTRAINT CK_Pago_Saldo CHECK (Saldo_Anterior >= 0 AND Saldo_Restante >= 0
        AND Saldo_Restante = Saldo_Anterior - Total),
    -- NUEVO (iteración 3): si el pago está Anulado, motivo (mínimo 5 caracteres), usuario y fecha son obligatorios;
    -- si no está anulado, esos tres campos deben estar vacíos.
    CONSTRAINT CK_Pago_Anulacion CHECK (
        (Estado = N'Anulado' AND Motivo_Anulacion IS NOT NULL AND LEN(LTRIM(RTRIM(Motivo_Anulacion))) >= 5
            AND Id_Usuario_Anula IS NOT NULL AND Fecha_Anulacion IS NOT NULL)
        OR (Estado <> N'Anulado' AND Motivo_Anulacion IS NULL AND Id_Usuario_Anula IS NULL AND Fecha_Anulacion IS NULL))
);
GO
CREATE INDEX IX_Pago_Consulta ON Pago (Id_Consulta, Estado);   -- NUEVO (reemplaza al UNIQUE; acelera el saldo)
GO

PRINT 'ClinicaDB creada correctamente.';
GO
