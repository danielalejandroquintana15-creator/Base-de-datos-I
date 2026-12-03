/* =====================================================================
   03_DatosIniciales.sql  -  Datos iniciales (catálogos + administrador)
   Ejecutar después de 01_Tablas.sql y 02_ProcedimientosAlmacenados.sql
   Costos en bolivianos (Bs). Son referenciales: el administrador los puede cambiar desde el sistema.
   ===================================================================== */
USE ClinicaDB;
GO
SET NOCOUNT ON;

/* ---------- Roles (solo letras, por el CHECK CK_Rol_Nombre) ---------- */
INSERT INTO Rol (Nombre_Rol) VALUES ('Administrador'), ('Secretaria'), ('Odontologo');

/* ---------- Especialidades que ofrece la clínica (costo de la consulta por especialidad) ---------- */
INSERT INTO Especialidad (Nombre, Descripcion, Costo_Consulta) VALUES
(N'Odontología General', N'Diagnóstico, prevención y tratamientos básicos.', 100),
('Operatoria Dental',   'Restauraciones de piezas con caries o fracturas.', 100),
('Endodoncia',          'Tratamiento de conductos y de la pulpa dental.', 150),
('Periodoncia',         N'Tratamiento de encías y tejidos de soporte.', 150),
(N'Odontopediatría',     N'Atención odontológica de niños.', 100),
(N'Cirugía Oral',        N'Extracciones simples y quirúrgicas.', 150),
(N'Estética Dental',     N'Blanqueamientos, carillas y coronas estéticas.', 120);

/* ---------- Tratamientos (catálogo con costo en Bs) ---------- */
DECLARE @Gen INT = (SELECT Id_Especialidad FROM Especialidad WHERE Nombre = N'Odontología General');
DECLARE @Ope INT = (SELECT Id_Especialidad FROM Especialidad WHERE Nombre = 'Operatoria Dental');
DECLARE @End INT = (SELECT Id_Especialidad FROM Especialidad WHERE Nombre = 'Endodoncia');
DECLARE @Per INT = (SELECT Id_Especialidad FROM Especialidad WHERE Nombre = 'Periodoncia');
DECLARE @Ped INT = (SELECT Id_Especialidad FROM Especialidad WHERE Nombre = N'Odontopediatría');
DECLARE @Cir INT = (SELECT Id_Especialidad FROM Especialidad WHERE Nombre = N'Cirugía Oral');
DECLARE @Est INT = (SELECT Id_Especialidad FROM Especialidad WHERE Nombre = N'Estética Dental');

INSERT INTO Tratamiento (Id_Especialidad, Nombre, Descripcion, Costo, Requiere_Pieza) VALUES
(@Gen, 'Profilaxis (limpieza dental)',          'Limpieza y pulido de toda la boca.', 150, 0),
(@Gen, N'Destartraje (eliminación de sarro)',    N'Remoción de cálculo supra y subgingival.', 200, 0),
(@Gen, N'Aplicación de flúor',                   N'Barniz o gel de flúor en toda la boca.', 100, 0),
(@Gen, N'Radiografía periapical',                N'Radiografía de una pieza.', 40, 1),
(@Gen, 'Sellante de fosas y fisuras',           'Sellado preventivo por pieza.', 80, 1),
(@Ope, N'Restauración con resina (1 cara)',      N'Obturación estética simple.', 200, 1),
(@Ope, N'Restauración con resina (2 o más caras)', N'Obturación estética compuesta.', 300, 1),
(@Ope, N'Restauración con amalgama',             N'Obturación con amalgama de plata.', 150, 1),
(@Ope, N'Incrustación (inlay/onlay)',            N'Restauración indirecta de resina o cerámica.', 900, 1),
(@End, 'Endodoncia unirradicular',              N'Tratamiento de conducto, pieza de 1 raíz.', 700, 1),
(@End, 'Endodoncia birradicular',               N'Tratamiento de conductos, pieza de 2 raíces.', 900, 1),
(@End, 'Endodoncia multirradicular',            'Tratamiento de conductos, molares.', 1200, 1),
(@End, N'Retratamiento endodóntico',             N'Repetición de un tratamiento de conducto.', 1400, 1),
(@Per, 'Curetaje por cuadrante',                'Raspado y alisado radicular por cuadrante.', 300, 0),
(@Per, 'Raspado y alisado radicular por pieza', 'Tratamiento periodontal localizado.', 120, 1),
(@Per, N'Gingivectomía por pieza',               N'Remodelado de encía.', 250, 1),
(@Ped, N'Pulpotomía',                            N'Remoción de pulpa coronaria (piezas temporales).', 300, 1),
(@Ped, N'Pulpectomía en pieza temporal',         'Tratamiento pulpar total en pieza temporal.', 400, 1),
(@Ped, 'Exodoncia de pieza temporal',           N'Extracción de diente de leche.', 100, 1),
(@Ped, 'Corona de acero (pieza temporal)',      'Corona preformada para molar temporal.', 350, 1),
(@Cir, 'Exodoncia simple',                      N'Extracción de pieza erupcionada.', 200, 1),
(@Cir, N'Exodoncia quirúrgica',                  N'Extracción con colgajo u osteotomía.', 500, 1),
(@Cir, 'Exodoncia de tercer molar retenido',    N'Cirugía de muela del juicio.', 900, 1),
(@Est, 'Blanqueamiento por pieza',              'Blanqueamiento interno de una pieza.', 250, 1),
(@Est, 'Blanqueamiento dental completo',        'Blanqueamiento en consultorio, ambas arcadas.', 1200, 0),
(@Est, 'Carilla de resina',                     N'Carilla estética directa.', 600, 1),
(@Est, 'Corona de porcelana',                   N'Corona metal-cerámica o libre de metal.', 2000, 1);

/* NUEVO (iteración 2): turnos de 20 min ADICIONALES que se sugieren al reservar tratamientos largos */
UPDATE Tratamiento SET Turnos_Sugeridos = 1 WHERE Nombre IN (N'Endodoncia unirradicular', N'Incrustación (inlay/onlay)', N'Exodoncia quirúrgica', N'Curetaje por cuadrante', N'Corona de porcelana');
UPDATE Tratamiento SET Turnos_Sugeridos = 2 WHERE Nombre IN (N'Endodoncia birradicular', N'Endodoncia multirradicular', N'Exodoncia de tercer molar retenido', N'Blanqueamiento dental completo');
UPDATE Tratamiento SET Turnos_Sugeridos = 3 WHERE Nombre IN (N'Retratamiento endodóntico');

/* ---------- Diagnósticos frecuentes ---------- */
INSERT INTO Diagnostico (Nombre, Descripcion) VALUES
('Caries de esmalte',           N'Lesión cariosa limitada al esmalte.'),
('Caries de dentina',           N'Lesión cariosa que llega a la dentina.'),
('Pulpitis reversible',         N'Inflamación pulpar leve.'),
('Pulpitis irreversible',       N'Inflamación pulpar que requiere endodoncia.'),
('Necrosis pulpar',             'Muerte del tejido pulpar.'),
('Absceso periapical',          N'Infección en el ápice de la raíz.'),
('Gingivitis',                  N'Inflamación de las encías.'),
('Periodontitis',               N'Pérdida de inserción periodontal.'),
(N'Cálculo dental (sarro)',      N'Depósitos mineralizados.'),
('Fractura dental',             'Fractura coronaria o radicular.'),
('Resto radicular',             N'Raíz remanente.'),
('Tercer molar retenido',       'Muela del juicio sin erupcionar.'),
('Sensibilidad dentinaria',     N'Dolor ante estímulos térmicos.'),
(N'Pigmentación dental',         'Cambio de color de las piezas.'),
('Paciente sano / control',     N'Sin patología, control preventivo.');

/* ---------- Consultorios ---------- */
INSERT INTO Consultorio (Nombre, Descripcion, Estado) VALUES
('Consultorio 1', N'Planta baja - sillón A', 'Disponible'),
('Consultorio 2', N'Planta baja - sillón B', 'Disponible'),
('Consultorio 3', N'Primer piso - cirugía', 'Disponible');

/* ---------- Métodos de pago ---------- */
INSERT INTO Metodo_Pago (Nombre, Descripcion) VALUES
('Efectivo', 'Pago en caja'),
('Tarjeta', N'Débito o crédito'),
('Pago QR', 'Pago con QR bancario'),
('Transferencia', 'Transferencia bancaria');

/* ---------- Usuario administrador inicial ----------
   Usuario: admin   Contraseña temporal: Admin#2026
   Estado_Clave = 'Temporal' -> al ingresar por primera vez el sistema obliga a cambiarla.
   Cambie el correo por uno real para poder usar "¿Olvidó su contraseña?". */
INSERT INTO Usuario (Id_Rol, Nombre, Apellido, Nombre_Usuario, Email, Clave, Estado_Clave, Estado)
VALUES ((SELECT Id_Rol FROM Rol WHERE Nombre_Rol = 'Administrador'),
        'Administrador', 'General', 'admin', 'admin@clinicasonrie.com',
        'PBKDF2-sha256$100000$G0FsX4Z5kqz3psgLqmHStg==$TOdbSIUOUFP0NMNU7z/Va5w/kBeCcx5kqtDTmNxxThg=',
        'Temporal', 'Activo');

/* ---------- NUEVO (iteración 2): USUARIOS DE PRUEBA listos para usar ----------
   Estado_Clave = 'Activa' -> entran directo, sin cambio obligatorio de contraseña.
   | Rol           | Usuario            | Contraseña        |
   | Administrador | admin.prueba       | AdminPrueba#2026  |
   | Secretaria    | secretaria.prueba  | Secretaria#2026   |
   | Odontólogo    | odontologo.prueba  | Odontologo#2026   |
   IMPORTANTE: son solo para pruebas. En producción desactívelos (Usuarios -> Editar -> Inactivo) o borre este bloque. */
INSERT INTO Usuario (Id_Rol, Nombre, Apellido, Nombre_Usuario, Email, Clave, Estado_Clave, Estado)
VALUES ((SELECT Id_Rol FROM Rol WHERE Nombre_Rol = 'Administrador'), N'Admin', N'De Prueba', 'admin.prueba', 'admin.prueba@clinicasonrie.com',
        'PBKDF2-sha256$100000$FsP7Bxngs0209mXZ6UQlxQ==$weRKfmHYhyo//seAX9uDDp4p4cKj73ZaQoz7KG5RUIQ=', N'Activa', N'Activo'),
((SELECT Id_Rol FROM Rol WHERE Nombre_Rol = 'Secretaria'), N'Sara', N'Prueba', 'secretaria.prueba', 'secretaria.prueba@clinicasonrie.com',
        'PBKDF2-sha256$100000$bomOmF5AKeEyIgK3KTbUEQ==$zfAw2feCXY1HL5qbpXfE1k9G4HupfsYpwrk3TU3RKlM=', N'Activa', N'Activo'),
((SELECT Id_Rol FROM Rol WHERE Nombre_Rol = 'Odontologo'), N'Omar', N'Prueba', 'odontologo.prueba', 'odontologo.prueba@clinicasonrie.com',
        'PBKDF2-sha256$100000$gm1wwqi7K3y0CsZH9mG4ag==$JYZAMpiZIzyET6dm3ec2W+13NEMcsaXjPv2ysNlZaTU=', N'Activa', N'Activo');

-- El odontólogo de prueba: especialidades y horario de lunes a sábado con turnos de 20 minutos
DECLARE @OdoPrueba INT = (SELECT Id_Usuario FROM Usuario WHERE Nombre_Usuario = 'odontologo.prueba');
INSERT INTO Odontologo_Especialidad (Id_Usuario, Id_Especialidad)
SELECT @OdoPrueba, Id_Especialidad FROM Especialidad
WHERE Nombre IN (N'Odontología General', N'Operatoria Dental', N'Endodoncia');
INSERT INTO Horario_Doctor (Id_Usuario, Dia_Semana, Hora_Inicio, Hora_Fin, Duracion_Turno)
SELECT @OdoPrueba, d.Dia, v.Ini, v.Fin, 20
FROM (VALUES (1),(2),(3),(4),(5),(6)) d(Dia)
CROSS JOIN (VALUES (CAST('08:00' AS TIME(0)), CAST('12:00' AS TIME(0))), (CAST('14:00' AS TIME(0)), CAST('18:00' AS TIME(0)))) v(Ini, Fin);

PRINT N'Datos iniciales cargados.';
PRINT N'  admin / Admin#2026 (temporal: obliga a cambiarla)';
PRINT N'  Usuarios de prueba (Activa): admin.prueba / AdminPrueba#2026 · secretaria.prueba / Secretaria#2026 · odontologo.prueba / Odontologo#2026';
GO
