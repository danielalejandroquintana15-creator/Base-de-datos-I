/* =========================================================================================
   MIGRACIÓN iteración 3: anulación de pagos
   Úsalo SOLO si ya tenías ClinicaDB creada con la versión anterior de 01_Tablas.sql y no quieres
   borrarla. Si creas la base desde cero, NO hace falta: 01_Tablas.sql ya incluye estos cambios.
   Orden en una base existente:  04_Migracion_Iteracion3.sql  ->  02_ProcedimientosAlmacenados.sql
   (es seguro ejecutarlo más de una vez).
   ========================================================================================= */
USE ClinicaDB;
GO
IF COL_LENGTH('Pago', 'Motivo_Anulacion') IS NULL ALTER TABLE Pago ADD Motivo_Anulacion NVARCHAR(300) NULL;
IF COL_LENGTH('Pago', 'Id_Usuario_Anula') IS NULL ALTER TABLE Pago ADD Id_Usuario_Anula INT NULL;
IF COL_LENGTH('Pago', 'Fecha_Anulacion')  IS NULL ALTER TABLE Pago ADD Fecha_Anulacion  DATETIME2(0) NULL;
GO
IF OBJECT_ID('FK_Pago_UsuAnula', 'F') IS NULL
    ALTER TABLE Pago ADD CONSTRAINT FK_Pago_UsuAnula FOREIGN KEY (Id_Usuario_Anula) REFERENCES Usuario(Id_Usuario);
GO
-- Pagos que ya estuvieran 'Anulado' (no debería haber, no existía el botón) se completan para cumplir el CHECK
UPDATE Pago SET Motivo_Anulacion = N'Anulado antes de la migración', Id_Usuario_Anula = ISNULL(Id_Usuario_Cobro, (SELECT MIN(Id_Usuario) FROM Usuario)),
                Fecha_Anulacion = Fecha_pago
WHERE Estado = N'Anulado' AND Motivo_Anulacion IS NULL;
GO
IF OBJECT_ID('CK_Pago_Anulacion', 'C') IS NULL
    ALTER TABLE Pago ADD CONSTRAINT CK_Pago_Anulacion CHECK (
        (Estado = N'Anulado' AND Motivo_Anulacion IS NOT NULL AND LEN(LTRIM(RTRIM(Motivo_Anulacion))) >= 5
            AND Id_Usuario_Anula IS NOT NULL AND Fecha_Anulacion IS NOT NULL)
        OR (Estado <> N'Anulado' AND Motivo_Anulacion IS NULL AND Id_Usuario_Anula IS NULL AND Fecha_Anulacion IS NULL));
GO
PRINT 'Migración iteración 3 aplicada. Ahora ejecuta 02_ProcedimientosAlmacenados.sql.';
GO
