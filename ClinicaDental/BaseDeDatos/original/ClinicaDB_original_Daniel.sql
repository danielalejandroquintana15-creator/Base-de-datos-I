/* =========================================================
   Script de base de datos - Sistema de Clínica
   Motor: SQL Server
   Generado a partir del diagrama ER (draw.io)
   ========================================================= */

CREATE DATABASE ClinicaDB
USE ClinicaDB;


/* ---------------------------------------------------------
   1. ROL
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
   2. USUARIO  (Usuario N:1 Rol  -> "Tiene")
   --------------------------------------------------------- */
CREATE TABLE Usuario (
    Id_Usuario      INT IDENTITY(1,1) NOT NULL,
    Nombre          NVARCHAR(50)  NOT NULL,
    Apellido        NVARCHAR(50)  NOT NULL,
    Nombre_Usuario  NVARCHAR(30)  NOT NULL,
    Clave           NVARCHAR(255) NOT NULL,
    Estado_Clave    NVARCHAR(15)  NOT NULL CONSTRAINT DF_Usuario_EstadoClave DEFAULT N'Activa',
    Id_Rol          INT           NOT NULL,
    CONSTRAINT PK_Usuario PRIMARY KEY (Id_Usuario),
    CONSTRAINT UQ_Usuario_NombreUsuario UNIQUE (Nombre_Usuario),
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
    -- y 1 carácter especial, sin espacios.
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
    )
);
GO

/* ---------------------------------------------------------
   3. PACIENTE
   --------------------------------------------------------- */
CREATE TABLE Paciente (
    Id_Paciente INT IDENTITY(1,1) NOT NULL,
    CI_NIT      NVARCHAR(15)  NOT NULL,
    Nombre      NVARCHAR(50)  NOT NULL,
    Apellido    NVARCHAR(50)  NOT NULL,
    Telefono    NVARCHAR(15)  NULL,
    Email       NVARCHAR(100) NULL,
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
    )
);
GO

/* ---------------------------------------------------------
   4. HISTORIAL_CLINICO  (Paciente 1:1 Historial -> "Genera")
   --------------------------------------------------------- */
CREATE TABLE Historial_Clinico (
    Id_Historial    INT IDENTITY(1,1) NOT NULL,
    Fecha_Apertura  DATE NOT NULL CONSTRAINT DF_Historial_Fecha DEFAULT CAST(GETDATE() AS DATE),
    Observaciones   NVARCHAR(500) NULL,
    Id_Paciente     INT NOT NULL,
    CONSTRAINT PK_Historial PRIMARY KEY (Id_Historial),
    CONSTRAINT UQ_Historial_Paciente UNIQUE (Id_Paciente),   -- garantiza el 1:1
    CONSTRAINT FK_Historial_Paciente FOREIGN KEY (Id_Paciente) REFERENCES Paciente(Id_Paciente),
    CONSTRAINT CK_Historial_Fecha CHECK (Fecha_Apertura <= CAST(GETDATE() AS DATE))
);
GO

/* ---------------------------------------------------------
   5. CONSULTORIO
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
   Usuario 1:N Cita ("Agenda")  -> recepcionista/usuario que registra
   Usuario 1:N Cita ("Atiende") -> médico que atiende
   Consultorio 1:N Cita ("Atencion en")
   --------------------------------------------------------- */
CREATE TABLE Cita (
    Id_Cita             INT IDENTITY(1,1) NOT NULL,
    Fecha               DATE          NOT NULL,
    Hora                TIME(0)       NOT NULL,
    Estado              NVARCHAR(15)  NOT NULL CONSTRAINT DF_Cita_Estado DEFAULT N'Pendiente',
    Motivo              NVARCHAR(250) NOT NULL,
    Id_Paciente         INT NOT NULL,
    Id_Usuario_Agenda   INT NOT NULL,
    Id_Usuario_Atiende  INT NOT NULL,
    Id_Consultorio      INT NOT NULL,
    Fecha_Registro      DATETIME2(0)  NOT NULL CONSTRAINT DF_Cita_FechaRegistro DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Cita PRIMARY KEY (Id_Cita),
    CONSTRAINT FK_Cita_Paciente    FOREIGN KEY (Id_Paciente)        REFERENCES Paciente(Id_Paciente),
    CONSTRAINT FK_Cita_UsuAgenda   FOREIGN KEY (Id_Usuario_Agenda)  REFERENCES Usuario(Id_Usuario),
    CONSTRAINT FK_Cita_UsuAtiende  FOREIGN KEY (Id_Usuario_Atiende) REFERENCES Usuario(Id_Usuario),
    CONSTRAINT FK_Cita_Consultorio FOREIGN KEY (Id_Consultorio)     REFERENCES Consultorio(Id_Consultorio),
    -- Un médico no puede tener dos citas a la misma fecha y hora
    CONSTRAINT UQ_Cita_Medico_Horario      UNIQUE (Id_Usuario_Atiende, Fecha, Hora),
    -- Un consultorio no puede tener dos citas a la misma fecha y hora
    CONSTRAINT UQ_Cita_Consultorio_Horario UNIQUE (Id_Consultorio, Fecha, Hora),
    CONSTRAINT CK_Cita_Estado CHECK (
        Estado IN (N'Pendiente', N'Confirmada', N'Atendida', N'Cancelada', N'No asistió')
    ),
    -- Horario de atención: 07:00 a 21:00
    CONSTRAINT CK_Cita_Hora CHECK (Hora BETWEEN '07:00' AND '21:00'),
    -- No se puede agendar una cita en una fecha anterior a su registro
    CONSTRAINT CK_Cita_Fecha CHECK (Fecha >= CAST(Fecha_Registro AS DATE)),
    CONSTRAINT CK_Cita_Motivo CHECK (LEN(LTRIM(RTRIM(Motivo))) >= 5)
);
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
    Diagnostico_general  NVARCHAR(500) NOT NULL,
    Id_Cita              INT NOT NULL,
    Id_Historial         INT NOT NULL,
    CONSTRAINT PK_Consulta PRIMARY KEY (Id_Consulta),
    CONSTRAINT UQ_Consulta_Cita UNIQUE (Id_Cita),   -- una cita genera como máximo una consulta
    CONSTRAINT FK_Consulta_Cita      FOREIGN KEY (Id_Cita)      REFERENCES Cita(Id_Cita),
    CONSTRAINT FK_Consulta_Historial FOREIGN KEY (Id_Historial) REFERENCES Historial_Clinico(Id_Historial),
    CONSTRAINT CK_Consulta_Fecha CHECK (Fecha <= CAST(GETDATE() AS DATE)),
    CONSTRAINT CK_Consulta_Diagnostico CHECK (LEN(LTRIM(RTRIM(Diagnostico_general))) >= 5)
);
GO

/* ---------------------------------------------------------
   8. DIAGNOSTICO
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
   9. TRATAMIENTO
   --------------------------------------------------------- */
CREATE TABLE Tratamiento (
    Id_Tratamiento  INT IDENTITY(1,1) NOT NULL,
    Nombre          NVARCHAR(100) NOT NULL,
    Descripcion     NVARCHAR(500) NULL,
    Costo           DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_Tratamiento PRIMARY KEY (Id_Tratamiento),
    CONSTRAINT UQ_Tratamiento_Nombre UNIQUE (Nombre),
    CONSTRAINT CK_Tratamiento_Nombre CHECK (LEN(LTRIM(RTRIM(Nombre))) >= 3),
    CONSTRAINT CK_Tratamiento_Costo  CHECK (Costo >= 0 AND Costo <= 100000)
);
GO

/* ---------------------------------------------------------
   10. CONSULTA_DIAGNOSTICO  (Consulta N:N Diagnostico)
   --------------------------------------------------------- */
CREATE TABLE Consulta_Diagnostico (
    Id_Consulta     INT NOT NULL,
    Id_Diagnostico  INT NOT NULL,
    Observaciones   NVARCHAR(500) NULL,
    CONSTRAINT PK_Consulta_Diagnostico PRIMARY KEY (Id_Consulta, Id_Diagnostico),
    CONSTRAINT FK_CD_Consulta    FOREIGN KEY (Id_Consulta)    REFERENCES Consulta(Id_Consulta),
    CONSTRAINT FK_CD_Diagnostico FOREIGN KEY (Id_Diagnostico) REFERENCES Diagnostico(Id_Diagnostico)
);
GO

/* ---------------------------------------------------------
   11. CONSULTA_TRATAMIENTO  (Consulta N:N Tratamiento)
   Subtotal calculado = Cantidad * Costo_unitario
   --------------------------------------------------------- */
CREATE TABLE Consulta_Tratamiento (
    Id_Consulta     INT NOT NULL,
    Id_Tratamiento  INT NOT NULL,
    Cantidad        INT           NOT NULL CONSTRAINT DF_CT_Cantidad DEFAULT 1,
    Costo_unitario  DECIMAL(10,2) NOT NULL,
    Subtotal        AS (CAST(Cantidad * Costo_unitario AS DECIMAL(12,2))) PERSISTED,
    Observaciones   NVARCHAR(500) NULL,
    CONSTRAINT PK_Consulta_Tratamiento PRIMARY KEY (Id_Consulta, Id_Tratamiento),
    CONSTRAINT FK_CT_Consulta    FOREIGN KEY (Id_Consulta)    REFERENCES Consulta(Id_Consulta),
    CONSTRAINT FK_CT_Tratamiento FOREIGN KEY (Id_Tratamiento) REFERENCES Tratamiento(Id_Tratamiento),
    CONSTRAINT CK_CT_Cantidad      CHECK (Cantidad BETWEEN 1 AND 100),
    CONSTRAINT CK_CT_CostoUnitario CHECK (Costo_unitario >= 0)
);
GO

/* ---------------------------------------------------------
   12. METODO_PAGO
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
   Consulta 1:1 Pago ("Liquida")
   --------------------------------------------------------- */
CREATE TABLE Pago (
    Id_Pago         INT IDENTITY(1,1) NOT NULL,
    Fecha_pago      DATETIME2(0)  NOT NULL CONSTRAINT DF_Pago_Fecha DEFAULT SYSDATETIME(),
    Total           DECIMAL(12,2) NOT NULL,
    Estado          NVARCHAR(15)  NOT NULL CONSTRAINT DF_Pago_Estado DEFAULT N'Pendiente',
    Observaciones   NVARCHAR(300) NULL,
    Id_Metodo_Pago  INT NOT NULL,
    Id_Consulta     INT NOT NULL,
    CONSTRAINT PK_Pago PRIMARY KEY (Id_Pago),
    CONSTRAINT UQ_Pago_Consulta UNIQUE (Id_Consulta),   -- garantiza el 1:1
    CONSTRAINT FK_Pago_MetodoPago FOREIGN KEY (Id_Metodo_Pago) REFERENCES Metodo_Pago(Id_Metodo_Pago),
    CONSTRAINT FK_Pago_Consulta   FOREIGN KEY (Id_Consulta)    REFERENCES Consulta(Id_Consulta),
    CONSTRAINT CK_Pago_Total  CHECK (Total >= 0),
    CONSTRAINT CK_Pago_Estado CHECK (Estado IN (N'Pendiente', N'Pagado', N'Anulado', N'Reembolsado')),
    CONSTRAINT CK_Pago_Fecha  CHECK (Fecha_pago <= DATEADD(MINUTE, 5, SYSDATETIME()))
);
GO
