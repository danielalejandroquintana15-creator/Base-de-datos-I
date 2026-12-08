/* =====================================================================
   05_Fix_CambioClave.sql  -  Re-sincroniza los procedimientos del cambio de contraseña
   Ejecutar en SSMS sobre una base ClinicaDB YA EXISTENTE (no borra ni modifica datos).
   Se puede ejecutar todas las veces que quiera (CREATE OR ALTER).

   Para qué sirve: si la base ClinicaDB se creó con una versión anterior de los scripts,
   puede faltar o estar desactualizado alguno de estos procedimientos y la pantalla de
   "Cambiar contraseña" (clave temporal / restablecer) no deja guardar.
   Son las mismas definiciones de 02_ProcedimientosAlmacenados.sql.
   ===================================================================== */
USE ClinicaDB;
GO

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

CREATE OR ALTER PROCEDURE sp_Usuario_ObtenerPorId
    @Id_Usuario INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_Usuario WHERE Id_Usuario = @Id_Usuario;
    SELECT Id_Especialidad FROM Odontologo_Especialidad WHERE Id_Usuario = @Id_Usuario;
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

/* Verificación: las 4 filas deben decir OK */
SELECT Objeto = n.nombre,
       Estado = CASE WHEN OBJECT_ID(n.nombre) IS NOT NULL THEN 'OK' ELSE 'FALTA' END
FROM (VALUES ('vw_Usuario'), ('sp_Usuario_ObtenerPorId'), ('sp_Usuario_CambiarClave'), ('sp_Usuario_EstablecerClaveTemporal')) AS n(nombre);
GO
