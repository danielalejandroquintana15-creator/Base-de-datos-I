/* =====================================================================
   06_DatosDemo.sql  -  Datos de demostración (todo ficticio) para la presentación
   Ejecutar DESPUÉS de 01, 02 y 03, sobre la base ClinicaDB ya creada:
       sqlcmd -S "localhost\SQLEXPRESS" -E -d ClinicaDB -I -f 65001 -i 06_DatosDemo.sql
   (o abrirlo en SSMS y ejecutar).

   - NO borra ni modifica nada existente (usuarios, catálogos, pacientes o citas que ya tenga).
   - Es IDEMPOTENTE: si ya se cargó (existe el usuario 'dra.roca') no hace nada.
   - Todo se carga en UNA transacción: o se carga completo o no se carga nada.
   - Fechas fijas alrededor de la demo: pasado del 16-nov al 7-dic-2026, agenda futura del 8 al 12-dic-2026.
   - Respeta las reglas del sistema: turnos de 20 min dentro de Horario_Doctor, turnos adicionales consecutivos,
     pagos con saldo coherente, pagos anulados con motivo/quién/fecha, y un solo odontólogo/consultorio/paciente por horario.

   Usuarios nuevos (clave de prueba, Estado_Clave = 'Activa'):
     dra.roca / Roca#Demo2026            odontóloga (General, Periodoncia, Estética)
     dr.justiniano / Justiniano#Demo2026 odontólogo (Endodoncia, Operatoria, Cirugía)
     dra.vaca / Vaca#Demo2026            odontóloga (Odontopediatría, General)
     dr.parada / Parada#Demo2026         odontólogo (Cirugía, Endodoncia, Estética)
     lucia.franco / Franco#Demo2026      secretaria
   ===================================================================== */
USE ClinicaDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON;
SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;

IF EXISTS (SELECT 1 FROM Usuario WHERE Nombre_Usuario = 'dra.roca')
BEGIN
    PRINT N'Los datos de demostración ya estaban cargados: no se hizo ningún cambio.';
    RETURN;
END
IF NOT EXISTS (SELECT 1 FROM Usuario WHERE Nombre_Usuario = 'odontologo.prueba')
   OR NOT EXISTS (SELECT 1 FROM Tratamiento) OR NOT EXISTS (SELECT 1 FROM Consultorio) OR NOT EXISTS (SELECT 1 FROM Metodo_Pago)
BEGIN
    THROW 50900, N'Faltan los datos iniciales. Ejecute primero 01_Tablas.sql, 02_ProcedimientosAlmacenados.sql y 03_DatosIniciales.sql.', 1;
END

/* ---------------------------------------------------------------- datos a cargar (tablas temporales) */
CREATE TABLE #Usr  (Usuario NVARCHAR(30), Nombre NVARCHAR(50), Apellido NVARCHAR(50), Email NVARCHAR(100), Hash NVARCHAR(255), Rol NVARCHAR(30));
CREATE TABLE #Esp  (Usuario NVARCHAR(30), Especialidad NVARCHAR(100));
CREATE TABLE #Hor  (Usuario NVARCHAR(30), Dia TINYINT, Ini TIME(0), Fin TIME(0));
CREATE TABLE #Pac  (CI NVARCHAR(15), Nombre NVARCHAR(50), Apellido NVARCHAR(50), FNac DATE, Sexo NCHAR(1), Tel NVARCHAR(15), Email NVARCHAR(100),
                    Dir NVARCHAR(200), Ant NVARCHAR(500), Alerg NVARCHAR(300), Med NVARCHAR(300), Obs NVARCHAR(500), Reg DATETIME2(0));
CREATE TABLE #Cita (Clave VARCHAR(8), CI NVARCHAR(15), Odo NVARCHAR(30), Sec NVARCHAR(30), Consultorio NVARCHAR(50), Esp NVARCHAR(100), Fecha DATE, Hora TIME(0),
                    Motivo NVARCHAR(250), Estado NVARCHAR(15), MotCanc NVARCHAR(250), Reg DATETIME2(0), Principal VARCHAR(8), Origen VARCHAR(8));
CREATE TABLE #Cons (Clave VARCHAR(8), Dg NVARCHAR(500), Fin DATETIME2(0), Inicio DATETIME2(0));
CREATE TABLE #Dx   (Clave VARCHAR(8), Diag NVARCHAR(100), Pieza TINYINT, Obs NVARCHAR(500));
CREATE TABLE #Tx   (Clave VARCHAR(8), Trat NVARCHAR(100), Pieza TINYINT, Cara NVARCHAR(6), Cant INT, Obs NVARCHAR(500));
CREATE TABLE #Pago (Clave VARCHAR(8), Seq INT, Fecha DATETIME2(0), Metodo NVARCHAR(50), Monto DECIMAL(12,2), Cobra NVARCHAR(30), Obs NVARCHAR(300),
                    SaldoAnt DECIMAL(12,2), SaldoRest DECIMAL(12,2), Estado NVARCHAR(15), MotAnul NVARCHAR(300), Anula NVARCHAR(30), FecAnul DATETIME2(0));

INSERT INTO #Usr VALUES
(N'dra.roca',N'Valeria',N'Roca Suárez',N'valeria.roca@clinicasonrie.com',N'PBKDF2-sha256$100000$i3HxahYBZv0v1OBqczzYfw==$fqN7MkuKv+XKIVIdwbPpSBP+nnncjTLnylAlxM+EHQI=',N'Odontologo'),
(N'dr.justiniano',N'Marcelo',N'Justiniano Peña',N'marcelo.justiniano@clinicasonrie.com',N'PBKDF2-sha256$100000$AVCR9KgE2aaykGy1Ck56Pw==$likckWsLyKTcxwg861vrsJc//IbBSTu3SXVQQ/UaQtI=',N'Odontologo'),
(N'dra.vaca',N'Camila',N'Vaca Terrazas',N'camila.vaca@clinicasonrie.com',N'PBKDF2-sha256$100000$L9r6spED49GTi8I11DjpDA==$j41KQw2anHPb20oaFApCkX3cF+FF+G3h9ek89Sz8pow=',N'Odontologo'),
(N'dr.parada',N'Gonzalo',N'Parada Egüez',N'gonzalo.parada@clinicasonrie.com',N'PBKDF2-sha256$100000$/4kz2dqP4vScrRLSWjFpog==$/MiFXlYP/VEICrQ4mIDCwHgtP7/yKrppa5RjmpPAJEA=',N'Odontologo'),
(N'lucia.franco',N'Lucía',N'Franco Añez',N'lucia.franco@clinicasonrie.com',N'PBKDF2-sha256$100000$7mlZK+o1PHQV9JQgwS5N7g==$g97YS3mGvJqDocMeao5MtdQFCr1Bz7VnsX6MfSUUYzU=',N'Secretaria');
INSERT INTO #Esp VALUES
(N'dra.roca',N'Odontología General'),
(N'dra.roca',N'Periodoncia'),
(N'dra.roca',N'Estética Dental'),
(N'dr.justiniano',N'Endodoncia'),
(N'dr.justiniano',N'Operatoria Dental'),
(N'dr.justiniano',N'Cirugía Oral'),
(N'dra.vaca',N'Odontopediatría'),
(N'dra.vaca',N'Odontología General'),
(N'dr.parada',N'Cirugía Oral'),
(N'dr.parada',N'Endodoncia'),
(N'dr.parada',N'Estética Dental');
INSERT INTO #Hor VALUES
(N'dra.roca',1,'08:00','13:00'),
(N'dra.roca',2,'08:00','13:00'),
(N'dra.roca',3,'08:00','13:00'),
(N'dra.roca',4,'08:00','13:00'),
(N'dra.roca',5,'08:00','13:00'),
(N'dra.roca',6,'08:00','12:00'),
(N'dr.justiniano',1,'14:00','20:00'),
(N'dr.justiniano',2,'14:00','20:00'),
(N'dr.justiniano',3,'14:00','20:00'),
(N'dr.justiniano',4,'14:00','20:00'),
(N'dr.justiniano',5,'14:00','20:00'),
(N'dr.justiniano',6,'09:00','13:00'),
(N'dra.vaca',1,'09:00','13:00'),
(N'dra.vaca',1,'15:00','19:00'),
(N'dra.vaca',2,'09:00','13:00'),
(N'dra.vaca',2,'15:00','19:00'),
(N'dra.vaca',3,'09:00','13:00'),
(N'dra.vaca',3,'15:00','19:00'),
(N'dra.vaca',4,'09:00','13:00'),
(N'dra.vaca',4,'15:00','19:00'),
(N'dra.vaca',5,'09:00','13:00'),
(N'dra.vaca',5,'15:00','19:00'),
(N'dra.vaca',6,'09:00','13:00'),
(N'dr.parada',1,'10:00','14:00'),
(N'dr.parada',1,'16:00','20:00'),
(N'dr.parada',2,'10:00','14:00'),
(N'dr.parada',2,'16:00','20:00'),
(N'dr.parada',3,'10:00','14:00'),
(N'dr.parada',3,'16:00','20:00'),
(N'dr.parada',4,'10:00','14:00'),
(N'dr.parada',4,'16:00','20:00'),
(N'dr.parada',5,'10:00','14:00'),
(N'dr.parada',5,'16:00','20:00'),
(N'dr.parada',6,'08:00','12:00');
INSERT INTO #Pac VALUES
(N'6104871',N'Carlos Andrés',N'Rojas Mendoza','1987-03-14',N'M',N'70451203',N'carlos.rojas@example.com',N'Plan 3000, Av. Paraguá, Mza 12',N'Bruxismo nocturno.',NULL,NULL,N'Prefiere citas por la mañana.','2026-09-01 09:30:00'),
(N'7210934-1A',N'María Fernanda',N'Justiniano Salvatierra','1992-07-02',N'F',N'76018842',N'maria.justiniano@example.com',N'Equipetrol, Calle 7 Este #120',N'Ninguno relevante.',N'Penicilina',NULL,N'Alergia a penicilina: avisar al odontólogo.','2026-09-04 10:30:00'),
(N'5897123',N'José Luis',N'Montaño Vaca','1979-11-23',N'M',N'69077315',NULL,N'Barrio Hamacas, Calle Los Mangos #45',N'Fumador (10 cigarrillos al día).',NULL,NULL,NULL,'2026-09-07 11:30:00'),
(N'8431560',N'Ana Lucía',N'Barba Suárez','2001-01-30',N'F',N'72234019',N'ana.barba@example.com',N'Urbarí, Calle 3 #88',N'Ortodoncia finalizada en 2023.',NULL,NULL,NULL,'2026-09-10 12:30:00'),
(N'4562781',N'Luis Fernando',N'Camacho Rivero','1965-05-09',N'M',N'77123098',N'luis.camacho@example.com',N'Av. Banzer km 5, Zona Norte',N'Diabetes tipo 2 controlada. Hipertensión.',N'Látex',N'Metformina 850 mg; Losartán 50 mg',N'Paciente diabético: citas cortas y en la mañana.','2026-09-13 13:30:00'),
(N'9012345',N'Daniela Alejandra',N'Cuéllar Roca','1998-09-18',N'F',N'71654420',N'daniela.cuellar@example.com',N'Las Palmas, Calle Cochabamba #310',NULL,NULL,NULL,NULL,'2026-09-16 09:30:00'),
(N'6678912',N'Jorge Eduardo',N'Parada Antelo','1984-12-05',N'M',N'78890241',N'jorge.parada@example.com',N'Villa 1ro de Mayo, Calle 5 #77',N'Gastritis crónica.',NULL,N'Omeprazol 20 mg',NULL,'2026-09-19 10:30:00'),
(N'7345098',N'Gabriela',N'Soliz Ribera','1990-04-27',N'F',N'75560138',N'gabriela.soliz@example.com',N'Barrio Equipetrol Norte, Calle Las Dalias #15',NULL,NULL,NULL,NULL,'2026-09-22 11:30:00'),
(N'3987654',N'Miguel Ángel',N'Choque Mamani','1976-08-15',N'M',N'68112570',NULL,N'Plan 3000, Mza 40 Lote 6',N'Ninguno relevante.',NULL,NULL,NULL,'2026-09-25 12:30:00'),
(N'3345671-2B',N'Rosa Elena',N'Gutiérrez Cabrera','1958-02-11',N'F',N'72871390',N'rosa.gutierrez@example.com',N'Av. Cañoto #455, Centro',N'Hipertensión arterial. Osteoporosis.',N'Aspirina',N'Enalapril 10 mg; Calcio + vitamina D',N'Toma anticoagulante leve: consultar antes de cirugías.','2026-09-28 13:30:00'),
(N'9234187',N'Diego Armando',N'Terrazas Méndez','2005-06-21',N'M',N'70938816',N'diego.terrazas@example.com',N'Calle Libertad #230, 2do anillo',NULL,NULL,NULL,N'Universitario, disponibilidad por la tarde.','2026-10-01 09:30:00'),
(N'8123645',N'Paola Andrea',N'Saucedo Ortiz','1995-10-08',N'F',N'76640932',N'paola.saucedo@example.com',N'Av. Beni, Calle 21 #190',NULL,NULL,NULL,NULL,'2026-10-04 10:30:00'),
(N'5123789',N'Roberto Carlos',N'Eguez Landívar','1971-01-19',N'M',N'77452861',N'roberto.eguez@example.com',N'Av. Roca y Coronado #1120',N'Hipertensión.',NULL,N'Amlodipino 5 mg',NULL,'2026-10-07 11:30:00'),
(N'12345678',N'Sofía Valentina',N'Peña Hurtado','2016-03-12',N'F',N'72001945',N'familia.pena@example.com',N'Urbanización Los Pozos, Calle 4 #55',N'Respiradora bucal.',NULL,NULL,N'Menor de edad: viene con su mamá, Sra. Hurtado.','2026-10-10 12:30:00'),
(N'12987456',N'Mateo Sebastián',N'Ibáñez Rivera','2018-08-30',N'M',N'70559321',N'familia.ibanez@example.com',N'Barrio Las Palmas, Calle Tarija #77',NULL,NULL,NULL,N'Menor de edad: viene con su papá.','2026-10-13 13:30:00'),
(N'13210987',N'Lucas Gabriel',N'Aguilera Franco','2019-05-04',N'M',N'71987034',N'familia.aguilera@example.com',N'Av. Virgen de Cotoca km 3',NULL,NULL,NULL,N'Menor de edad.','2026-10-16 09:30:00'),
(N'6234501',N'Verónica Beatriz',N'Flores Chávez','1982-11-14',N'F',N'77348906',N'veronica.flores@example.com',N'Calle Charcas #610, 1er anillo',N'Ninguno relevante.',NULL,NULL,NULL,'2026-10-19 10:30:00'),
(N'4890123',N'Héctor Hugo',N'Pinto Salces','1968-07-25',N'M',N'69887412',NULL,N'Av. Mutualista, Calle 6 #204',N'Diabetes tipo 2. Fumador.',NULL,N'Glibenclamida 5 mg',N'Control periodontal cada 3 meses.','2026-10-22 11:30:00'),
(N'7456012',N'Natalia Cristina',N'Moreno Dorado','1989-02-03',N'F',N'75209843',N'natalia.moreno@example.com',N'Equipetrol, Av. San Martín #75',NULL,NULL,NULL,NULL,'2026-10-25 12:30:00'),
(N'9345012',N'Fabián Alejandro',N'Suárez Cortez','2000-12-16',N'M',N'72564018',N'fabian.suarez@example.com',N'Barrio Hamacas, Calle 2 #31',NULL,NULL,NULL,NULL,'2026-10-28 13:30:00'),
(N'2987451-1C',N'Carmen Rosa',N'Vargas Pedraza','1953-09-09',N'F',N'73310987',NULL,N'Calle Sucre #812, Centro',N'Usa prótesis parcial superior. Hipertensión.',NULL,N'Losartán 50 mg',NULL,'2026-10-31 09:30:00'),
(N'8765123',N'Andrés Felipe',N'Roca Gómez','1993-06-07',N'M',N'76903215',N'andres.roca@example.com',N'Av. Alemana, Calle Los Cedros #20',NULL,NULL,NULL,NULL,'2026-11-03 10:30:00'),
(N'7890165',N'Lorena Isabel',N'Arteaga Peredo','1986-10-29',N'F',N'71230964',N'lorena.arteaga@example.com',N'Barrio Sirari, Calle 1 #14',NULL,N'Ibuprofeno',NULL,N'Alergia a ibuprofeno.','2026-11-06 11:30:00'),
(N'9456781',N'Pablo Esteban',N'Zeballos Cuéllar','1999-03-22',N'M',N'70871429',N'pablo.zeballos@example.com',N'Av. Santos Dumont, Calle 9 #330',NULL,NULL,NULL,NULL,'2026-11-09 12:30:00'),
(N'9567812',N'Jimena Alejandra',N'Rivero Salvatierra','2003-12-01',N'F',N'78215604',N'jimena.rivero@example.com',N'Villa Bolívar, Calle 12 #66',NULL,NULL,NULL,NULL,'2026-11-12 13:30:00');
INSERT INTO #Cita VALUES
('P01',N'6104871',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Odontología General','2026-11-16','09:00',N'Dolor de encías y control general',N'Finalizada',NULL,'2026-11-15 11:00:00',NULL,NULL),
('P02',N'4562781',N'dr.justiniano',N'lucia.franco',N'Consultorio 3',N'Endodoncia','2026-11-16','15:00',N'Dolor intenso en molar inferior derecho',N'Finalizada',NULL,'2026-11-14 16:41:00',NULL,NULL),
('P02a',N'4562781',N'dr.justiniano',N'lucia.franco',N'Consultorio 3',N'Endodoncia','2026-11-16','15:20',N'Tiempo adicional por endodoncia',N'Finalizada',NULL,'2026-11-14 16:41:00',N'P02',NULL),
('P02b',N'4562781',N'dr.justiniano',N'lucia.franco',N'Consultorio 3',N'Endodoncia','2026-11-16','15:40',N'Tiempo adicional por endodoncia',N'Finalizada',NULL,'2026-11-14 16:41:00',N'P02',NULL),
('P03',N'12345678',N'dra.vaca',N'secretaria.prueba',N'Consultorio 2',N'Odontopediatría','2026-11-17','10:00',N'Control y caries en molares de leche',N'Finalizada',NULL,'2026-11-13 16:41:00',NULL,NULL),
('P04',N'6678912',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Cirugía Oral','2026-11-17','16:00',N'Extracción de muela del juicio',N'Finalizada',NULL,'2026-11-15 09:00:00',NULL,NULL),
('P04a',N'6678912',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Cirugía Oral','2026-11-17','16:20',N'Tiempo adicional por cirugía de tercer molar',N'Finalizada',NULL,'2026-11-15 09:00:00',N'P04',NULL),
('P04b',N'6678912',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Cirugía Oral','2026-11-17','16:40',N'Tiempo adicional por cirugía de tercer molar',N'Finalizada',NULL,'2026-11-15 09:00:00',N'P04',NULL),
('P05',N'7210934-1A',N'odontologo.prueba',N'secretaria.prueba',N'Consultorio 1',N'Odontología General','2026-11-18','08:00',N'Revisión y limpieza dental',N'Finalizada',NULL,'2026-11-17 11:00:00',NULL,NULL),
('P06',N'3987654',N'dr.justiniano',N'lucia.franco',N'Consultorio 3',N'Operatoria Dental','2026-11-18','14:00',N'Caries en molar superior',N'Finalizada',NULL,'2026-11-14 09:41:00',NULL,NULL),
('P07',N'8123645',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Estética Dental','2026-11-19','09:40',N'Blanqueamiento dental',N'Finalizada',NULL,'2026-11-16 10:41:00',NULL,NULL),
('P07a',N'8123645',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Estética Dental','2026-11-19','10:00',N'Tiempo adicional por blanqueamiento',N'Finalizada',NULL,'2026-11-16 10:41:00',N'P07',NULL),
('P07b',N'8123645',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Estética Dental','2026-11-19','10:20',N'Tiempo adicional por blanqueamiento',N'Finalizada',NULL,'2026-11-16 10:41:00',N'P07',NULL),
('P08',N'12987456',N'dra.vaca',N'lucia.franco',N'Consultorio 2',N'Odontopediatría','2026-11-19','15:20',N'Dolor en muela de leche',N'Finalizada',NULL,'2026-11-16 11:25:00',NULL,NULL),
('P09',N'5897123',N'odontologo.prueba',N'secretaria.prueba',N'Consultorio 1',N'Odontología General','2026-11-20','08:20',N'Dolor dental y radiografía',N'Finalizada',NULL,'2026-11-16 16:00:00',NULL,NULL),
('P10',N'7345098',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Odontología General','2026-11-20','11:00',N'Limpieza dental',N'No asistió',NULL,'2026-11-17 09:25:00',NULL,NULL),
('P11',N'8765123',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Cirugía Oral','2026-11-20','16:00',N'Revisión de cordal',N'Cancelada',N'El paciente avisó que viajó por trabajo.','2026-11-17 15:12:00',NULL,NULL),
('P12',N'3345671-2B',N'dr.justiniano',N'lucia.franco',N'Consultorio 3',N'Cirugía Oral','2026-11-21','09:00',N'Extracción de resto radicular',N'Finalizada',NULL,'2026-11-18 09:25:00',NULL,NULL),
('P13',N'13210987',N'dra.vaca',N'secretaria.prueba',N'Consultorio 2',N'Odontopediatría','2026-11-23','10:00',N'Control odontopediátrico y flúor',N'Finalizada',NULL,'2026-11-20 15:41:00',NULL,NULL),
('P14',N'5123789',N'odontologo.prueba',N'lucia.franco',N'Consultorio 1',N'Endodoncia','2026-11-23','17:00',N'Dolor al frío y al calor',N'Finalizada',NULL,'2026-11-22 15:41:00',NULL,NULL),
('P14a',N'5123789',N'odontologo.prueba',N'lucia.franco',N'Consultorio 1',N'Endodoncia','2026-11-23','17:20',N'Tiempo adicional por endodoncia',N'Finalizada',NULL,'2026-11-22 15:41:00',N'P14',NULL),
('P15',N'6234501',N'dr.justiniano',N'secretaria.prueba',N'Consultorio 3',N'Operatoria Dental','2026-11-24','14:20',N'Caries en premolares',N'Finalizada',NULL,'2026-11-23 15:41:00',NULL,NULL),
('P16',N'7456012',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Estética Dental','2026-11-24','18:00',N'Carillas en incisivos superiores',N'Finalizada',NULL,'2026-11-20 16:25:00',NULL,NULL),
('P16a',N'7456012',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Estética Dental','2026-11-24','18:20',N'Tiempo adicional por carillas',N'Finalizada',NULL,'2026-11-20 16:25:00',N'P16',NULL),
('P16b',N'7456012',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Estética Dental','2026-11-24','18:40',N'Tiempo adicional por carillas',N'Finalizada',NULL,'2026-11-20 16:25:00',N'P16',NULL),
('P17',N'4890123',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Periodoncia','2026-11-25','08:40',N'Sangrado de encías y movilidad dental',N'Finalizada',NULL,'2026-11-21 16:41:00',NULL,NULL),
('P17a',N'4890123',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Periodoncia','2026-11-25','09:00',N'Tiempo adicional por curetaje',N'Finalizada',NULL,'2026-11-21 16:41:00',N'P17',NULL),
('P18',N'8431560',N'dra.vaca',N'lucia.franco',N'Consultorio 2',N'Odontología General','2026-11-25','15:00',N'Control general',N'No asistió',NULL,'2026-11-24 16:12:00',NULL,NULL),
('P19',N'9345012',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Cirugía Oral','2026-11-26','11:00',N'Extracción de cordal inferior',N'Finalizada',NULL,'2026-11-24 09:00:00',NULL,NULL),
('P19a',N'9345012',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Cirugía Oral','2026-11-26','11:20',N'Tiempo adicional por cirugía de tercer molar',N'Finalizada',NULL,'2026-11-24 09:00:00',N'P19',NULL),
('P19b',N'9345012',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Cirugía Oral','2026-11-26','11:40',N'Tiempo adicional por cirugía de tercer molar',N'Finalizada',NULL,'2026-11-24 09:00:00',N'P19',NULL),
('P20',N'2987451-1C',N'odontologo.prueba',N'secretaria.prueba',N'Consultorio 1',N'Odontología General','2026-11-26','15:40',N'Dolor en prótesis y revisión',N'Finalizada',NULL,'2026-11-22 15:12:00',NULL,NULL),
('P21',N'7890165',N'dra.roca',N'lucia.franco',N'Consultorio 1',N'Odontología General','2026-11-27','09:20',N'Limpieza y control',N'Finalizada',NULL,'2026-11-23 10:00:00',NULL,NULL),
('P22',N'9456781',N'dr.justiniano',N'secretaria.prueba',N'Consultorio 3',N'Endodoncia','2026-11-27','16:20',N'Dolor espontáneo nocturno',N'Finalizada',NULL,'2026-11-23 15:25:00',NULL,NULL),
('P22a',N'9456781',N'dr.justiniano',N'secretaria.prueba',N'Consultorio 3',N'Endodoncia','2026-11-27','16:40',N'Tiempo adicional por endodoncia',N'Finalizada',NULL,'2026-11-23 15:25:00',N'P22',NULL),
('P22b',N'9456781',N'dr.justiniano',N'secretaria.prueba',N'Consultorio 3',N'Endodoncia','2026-11-27','17:00',N'Tiempo adicional por endodoncia',N'Finalizada',NULL,'2026-11-23 15:25:00',N'P22',NULL),
('P23',N'9567812',N'dra.roca',N'lucia.franco',N'Consultorio 2',N'Odontología General','2026-11-28','08:20',N'Dolor de muelas',N'Finalizada',NULL,'2026-11-24 11:41:00',NULL,NULL),
('P24',N'9234187',N'dra.vaca',N'secretaria.prueba',N'Consultorio 2',N'Odontología General','2026-11-28','10:00',N'Control dental',N'Cancelada',N'Cambio de horario por examen en la universidad.','2026-11-24 15:12:00',NULL,NULL),
('P25',N'9012345',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Estética Dental','2026-11-30','08:00',N'Blanqueamiento dental',N'Finalizada',NULL,'2026-11-27 11:00:00',NULL,NULL),
('P25a',N'9012345',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Estética Dental','2026-11-30','08:20',N'Tiempo adicional por blanqueamiento',N'Finalizada',NULL,'2026-11-27 11:00:00',N'P25',NULL),
('P25b',N'9012345',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Estética Dental','2026-11-30','08:40',N'Tiempo adicional por blanqueamiento',N'Finalizada',NULL,'2026-11-27 11:00:00',N'P25',NULL),
('P26',N'4562781',N'odontologo.prueba',N'lucia.franco',N'Consultorio 1',N'Operatoria Dental','2026-11-30','14:00',N'Restauración en molar',N'Finalizada',NULL,'2026-11-29 10:41:00',NULL,NULL),
('P27',N'12987456',N'dra.vaca',N'secretaria.prueba',N'Consultorio 2',N'Odontopediatría','2026-12-01','10:20',N'Control después de pulpectomía',N'Finalizada',NULL,'2026-11-27 11:12:00',NULL,NULL),
('P28',N'5897123',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Cirugía Oral','2026-12-01','16:00',N'Dolor en muela del juicio',N'Finalizada',NULL,'2026-11-28 15:41:00',NULL,NULL),
('P28a',N'5897123',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Cirugía Oral','2026-12-01','16:20',N'Tiempo adicional por exodoncia quirúrgica',N'Finalizada',NULL,'2026-11-28 15:41:00',N'P28',NULL),
('P29',N'3345671-2B',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Periodoncia','2026-12-02','09:00',N'Control de encías',N'Finalizada',NULL,'2026-11-28 15:00:00',NULL,NULL),
('P30',N'5123789',N'dr.justiniano',N'lucia.franco',N'Consultorio 3',N'Operatoria Dental','2026-12-02','15:00',N'Restauración de molar',N'Finalizada',NULL,'2026-11-29 11:41:00',NULL,NULL),
('P31',N'13210987',N'dra.vaca',N'secretaria.prueba',N'Consultorio 2',N'Odontopediatría','2026-12-03','10:40',N'Dolor al comer',N'Finalizada',NULL,'2026-12-02 15:25:00',NULL,NULL),
('P32',N'7456012',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Estética Dental','2026-12-03','18:20',N'Control de carillas',N'Finalizada',NULL,'2026-11-29 10:41:00',NULL,NULL),
('P33',N'8765123',N'odontologo.prueba',N'secretaria.prueba',N'Consultorio 1',N'Odontología General','2026-12-04','08:00',N'Revisión general',N'Finalizada',NULL,'2026-11-30 09:25:00',NULL,NULL),
('P34',N'7210934-1A',N'dr.justiniano',N'lucia.franco',N'Consultorio 3',N'Endodoncia','2026-12-04','14:40',N'Retratamiento por dolor persistente',N'Finalizada',NULL,'2026-11-30 11:00:00',NULL,NULL),
('P34a',N'7210934-1A',N'dr.justiniano',N'lucia.franco',N'Consultorio 3',N'Endodoncia','2026-12-04','15:00',N'Tiempo adicional por retratamiento endodóntico',N'Finalizada',NULL,'2026-11-30 11:00:00',N'P34',NULL),
('P34b',N'7210934-1A',N'dr.justiniano',N'lucia.franco',N'Consultorio 3',N'Endodoncia','2026-12-04','15:20',N'Tiempo adicional por retratamiento endodóntico',N'Finalizada',NULL,'2026-11-30 11:00:00',N'P34',NULL),
('P34c',N'7210934-1A',N'dr.justiniano',N'lucia.franco',N'Consultorio 3',N'Endodoncia','2026-12-04','15:40',N'Tiempo adicional por retratamiento endodóntico',N'Finalizada',NULL,'2026-11-30 11:00:00',N'P34',NULL),
('P35',N'7345098',N'dra.roca',N'lucia.franco',N'Consultorio 1',N'Odontología General','2026-12-05','09:00',N'Limpieza dental',N'Finalizada',NULL,'2026-12-03 15:12:00',NULL,NULL),
('P36',N'8123645',N'dr.justiniano',N'secretaria.prueba',N'Consultorio 3',N'Endodoncia','2026-12-05','10:00',N'Control de endodoncia',N'No asistió',NULL,'2026-12-01 09:00:00',NULL,NULL),
('P37',N'8431560',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Odontología General','2026-12-07','08:40',N'Dolor en muela',N'Finalizada',NULL,'2026-12-06 15:00:00',NULL,NULL),
('P38',N'9234187',N'dra.vaca',N'lucia.franco',N'Consultorio 2',N'Odontología General','2026-12-07','09:20',N'Control y limpieza',N'Finalizada',NULL,'2026-12-05 10:00:00',NULL,NULL),
('P39',N'6234501',N'dr.justiniano',N'lucia.franco',N'Consultorio 3',N'Operatoria Dental','2026-12-07','16:00',N'Restauración de premolar',N'Cancelada',N'Reprogramada para el 09/12/2026 17:00','2026-12-06 16:25:00',NULL,NULL),
('F01',N'6104871',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Odontología General','2026-12-08','08:00',N'Control de resina y limpieza',N'Pendiente',NULL,'2026-12-07 11:18:00',NULL,NULL),
('F02',N'9345012',N'odontologo.prueba',N'lucia.franco',N'Consultorio 1',N'Odontología General','2026-12-08','09:00',N'Control después de cirugía de cordal',N'Pendiente',NULL,'2026-12-04 11:47:00',NULL,NULL),
('F11',N'9012345',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Estética Dental','2026-12-08','09:20',N'Control de blanqueamiento',N'Cancelada',N'La paciente pidió cancelar por motivos personales.','2026-12-07 10:18:00',NULL,NULL),
('F03',N'12345678',N'dra.vaca',N'secretaria.prueba',N'Consultorio 2',N'Odontopediatría','2026-12-08','10:00',N'Control de corona de acero',N'Pendiente',NULL,'2026-12-05 16:18:00',NULL,NULL),
('F04',N'4562781',N'odontologo.prueba',N'lucia.franco',N'Consultorio 1',N'Operatoria Dental','2026-12-08','11:00',N'Restauración de molar pendiente',N'Pendiente',NULL,'2026-12-07 16:33:00',NULL,NULL),
('F05',N'8123645',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Periodoncia','2026-12-08','11:20',N'Control de encías',N'Pendiente',NULL,'2026-12-04 15:18:00',NULL,NULL),
('F06',N'6678912',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Estética Dental','2026-12-08','12:00',N'Blanqueamiento dental',N'Pendiente',NULL,'2026-12-04 16:33:00',NULL,NULL),
('F06a',N'6678912',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Estética Dental','2026-12-08','12:20',N'Tiempo adicional por blanqueamiento',N'Pendiente',NULL,'2026-12-04 16:33:00',N'F06',NULL),
('F06b',N'6678912',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Estética Dental','2026-12-08','12:40',N'Tiempo adicional por blanqueamiento',N'Pendiente',NULL,'2026-12-04 16:33:00',N'F06',NULL),
('F07',N'5123789',N'dr.justiniano',N'secretaria.prueba',N'Consultorio 3',N'Endodoncia','2026-12-08','14:00',N'Endodoncia en molar superior',N'Pendiente',NULL,'2026-12-07 15:47:00',NULL,NULL),
('F07a',N'5123789',N'dr.justiniano',N'secretaria.prueba',N'Consultorio 3',N'Endodoncia','2026-12-08','14:20',N'Tiempo adicional por endodoncia',N'Pendiente',NULL,'2026-12-07 15:47:00',N'F07',NULL),
('F07b',N'5123789',N'dr.justiniano',N'secretaria.prueba',N'Consultorio 3',N'Endodoncia','2026-12-08','14:40',N'Tiempo adicional por endodoncia',N'Pendiente',NULL,'2026-12-07 15:47:00',N'F07',NULL),
('F08',N'12987456',N'dra.vaca',N'lucia.franco',N'Consultorio 2',N'Odontopediatría','2026-12-08','15:00',N'Control odontopediátrico',N'Pendiente',NULL,'2026-12-04 16:18:00',NULL,NULL),
('F09',N'3987654',N'dr.parada',N'secretaria.prueba',N'Consultorio 3',N'Cirugía Oral','2026-12-08','16:00',N'Extracción de premolar por indicación de ortodoncia',N'Pendiente',NULL,'2026-12-05 09:05:00',NULL,NULL),
('F09a',N'3987654',N'dr.parada',N'secretaria.prueba',N'Consultorio 3',N'Cirugía Oral','2026-12-08','16:20',N'Tiempo adicional por exodoncia quirúrgica',N'Pendiente',NULL,'2026-12-05 09:05:00',N'F09',NULL),
('F10',N'9567812',N'odontologo.prueba',N'lucia.franco',N'Consultorio 1',N'Odontología General','2026-12-08','17:20',N'Limpieza dental',N'Pendiente',NULL,'2026-12-05 09:05:00',NULL,NULL),
('F12',N'2987451-1C',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Odontología General','2026-12-09','08:20',N'Revisión de prótesis y limpieza',N'Pendiente',NULL,'2026-12-05 11:05:00',NULL,NULL),
('F13',N'13210987',N'dra.vaca',N'lucia.franco',N'Consultorio 2',N'Odontopediatría','2026-12-09','09:00',N'Control de sellante y flúor',N'Pendiente',NULL,'2026-12-04 16:47:00',NULL,NULL),
('F15',N'5897123',N'odontologo.prueba',N'secretaria.prueba',N'Consultorio 1',N'Odontología General','2026-12-09','10:00',N'Control general',N'Pendiente',NULL,'2026-12-05 11:47:00',NULL,NULL),
('F14',N'6234501',N'dr.justiniano',N'lucia.franco',N'Consultorio 3',N'Operatoria Dental','2026-12-09','17:00',N'Restauración de premolar',N'Pendiente',NULL,'2026-12-07 16:05:00',NULL,N'P39'),
('F16',N'7456012',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Estética Dental','2026-12-09','18:00',N'Blanqueamiento de mantenimiento',N'Pendiente',NULL,'2026-12-05 16:18:00',NULL,NULL),
('F17',N'4890123',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Periodoncia','2026-12-10','09:00',N'Control periodontal',N'Pendiente',NULL,'2026-12-04 16:18:00',NULL,NULL),
('F17a',N'4890123',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Periodoncia','2026-12-10','09:20',N'Tiempo adicional por curetaje',N'Pendiente',NULL,'2026-12-04 16:18:00',N'F17',NULL),
('F20',N'3345671-2B',N'dr.parada',N'lucia.franco',N'Consultorio 3',N'Cirugía Oral','2026-12-10','11:00',N'Control posoperatorio',N'Pendiente',NULL,'2026-12-05 16:33:00',NULL,NULL),
('F19',N'7345098',N'odontologo.prueba',N'secretaria.prueba',N'Consultorio 1',N'Odontología General','2026-12-10','14:00',N'Revisión general',N'Pendiente',NULL,'2026-12-05 16:18:00',NULL,NULL),
('F18',N'8431560',N'dra.vaca',N'lucia.franco',N'Consultorio 2',N'Odontología General','2026-12-10','15:20',N'Control de restauración',N'Pendiente',NULL,'2026-12-07 09:47:00',NULL,NULL),
('F21',N'7890165',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Odontología General','2026-12-11','08:00',N'Dolor al masticar',N'Pendiente',NULL,'2026-12-04 10:18:00',NULL,NULL),
('F22',N'7210934-1A',N'dr.justiniano',N'lucia.franco',N'Consultorio 3',N'Endodoncia','2026-12-11','16:00',N'Control de retratamiento endodóntico',N'Pendiente',NULL,'2026-12-04 16:05:00',NULL,NULL),
('F23',N'9456781',N'dra.roca',N'secretaria.prueba',N'Consultorio 1',N'Odontología General','2026-12-12','09:00',N'Control de endodoncia y limpieza',N'Pendiente',NULL,'2026-12-05 10:47:00',NULL,NULL),
('F24',N'8765123',N'odontologo.prueba',N'lucia.franco',N'Consultorio 2',N'Odontología General','2026-12-12','09:00',N'Control de sellantes',N'Pendiente',NULL,'2026-12-07 09:18:00',NULL,NULL),
('F25',N'9234187',N'dra.vaca',N'secretaria.prueba',N'Consultorio 2',N'Odontología General','2026-12-12','10:00',N'Control dental',N'Pendiente',NULL,'2026-12-07 16:18:00',NULL,NULL);
INSERT INTO #Cons VALUES
('P01',N'Gingivitis leve con abundante cálculo dental. Se realizó limpieza completa.','2026-11-16 09:20:00','2026-11-16 09:00:00'),
('P02',N'Pulpitis irreversible en la pieza 46. Se realizó endodoncia en una sola sesión.','2026-11-16 16:00:00','2026-11-16 15:00:00'),
('P03',N'Caries profunda en molar temporal inferior izquierdo. Pulpotomía y corona de acero.','2026-11-17 10:20:00','2026-11-17 10:00:00'),
('P04',N'Tercer molar inferior derecho retenido. Exodoncia sin complicaciones; se indicó antibiótico y analgésico.','2026-11-17 17:00:00','2026-11-17 16:00:00'),
('P05',N'Paciente con buena salud bucal. Limpieza y aplicación de flúor.','2026-11-18 08:20:00','2026-11-18 08:00:00'),
('P06',N'Caries de dentina en pieza 26. Restauración con resina de dos caras.','2026-11-18 14:20:00','2026-11-18 14:00:00'),
('P07',N'Pigmentación dental por café. Blanqueamiento en consultorio, ambas arcadas, sin sensibilidad.','2026-11-19 10:40:00','2026-11-19 09:40:00'),
('P08',N'Pulpitis irreversible en molar temporal inferior derecho. Pulpectomía.','2026-11-19 15:40:00','2026-11-19 15:20:00'),
('P09',N'Fractura coronaria del incisivo central superior izquierdo. Restauración con resina.','2026-11-20 08:40:00','2026-11-20 08:20:00'),
('P12',N'Resto radicular de la pieza 47 sin infección. Exodoncia simple.','2026-11-21 09:20:00','2026-11-21 09:00:00'),
('P13',N'Caries de esmalte incipiente. Se aplicó flúor y sellante en el primer molar permanente.','2026-11-23 10:20:00','2026-11-23 10:00:00'),
('P14',N'Necrosis pulpar de la pieza 35. Endodoncia unirradicular.','2026-11-23 17:40:00','2026-11-23 17:00:00'),
('P15',N'Caries de dentina en 14 y caries de esmalte en 24. Restauraciones con resina.','2026-11-24 14:40:00','2026-11-24 14:20:00'),
('P16',N'Fractura y pigmentación en incisivos centrales superiores. Dos carillas de resina.','2026-11-24 19:00:00','2026-11-24 18:00:00'),
('P17',N'Periodontitis moderada generalizada. Curetaje de dos cuadrantes y destartraje.','2026-11-25 09:20:00','2026-11-25 08:40:00'),
('P19',N'Tercer molar inferior izquierdo retenido. Exodoncia sin complicaciones.','2026-11-26 12:00:00','2026-11-26 11:00:00'),
('P20',N'Gingivitis localizada bajo la prótesis parcial. Limpieza y ajuste de higiene.','2026-11-26 16:00:00','2026-11-26 15:40:00'),
('P21',N'Control semestral sin hallazgos importantes. Limpieza y flúor.','2026-11-27 09:40:00','2026-11-27 09:20:00'),
('P22',N'Pulpitis irreversible del primer molar superior derecho. Endodoncia multirradicular.','2026-11-27 17:20:00','2026-11-27 16:20:00'),
('P23',N'Caries de dentina en la pieza 37. Restauración con resina.','2026-11-28 08:40:00','2026-11-28 08:20:00'),
('P25',N'Pigmentación leve. Blanqueamiento dental en consultorio.','2026-11-30 09:00:00','2026-11-30 08:00:00'),
('P26',N'Caries de dentina en pieza 37. Resina de dos caras.','2026-11-30 14:20:00','2026-11-30 14:00:00'),
('P27',N'Evolución favorable, sin dolor ni fístula.','2026-12-01 10:40:00','2026-12-01 10:20:00'),
('P28',N'Tercer molar superior derecho semirretenido. Exodoncia quirúrgica.','2026-12-01 16:40:00','2026-12-01 16:00:00'),
('P29',N'Periodontitis localizada en incisivos inferiores. Raspado y alisado.','2026-12-02 09:20:00','2026-12-02 09:00:00'),
('P30',N'Caries de dentina en la pieza 46. Resina de dos caras.','2026-12-02 15:20:00','2026-12-02 15:00:00'),
('P31',N'Caries profunda en molar temporal superior izquierdo. Pulpotomía.','2026-12-03 11:00:00','2026-12-03 10:40:00'),
('P32',N'Carillas en buen estado. Blanqueamiento de una pieza vecina.','2026-12-03 18:40:00','2026-12-03 18:20:00'),
('P33',N'Caries de esmalte incipiente en 25. Flúor y sellantes preventivos.','2026-12-04 08:20:00','2026-12-04 08:00:00'),
('P34',N'Necrosis pulpar con lesión periapical en incisivo central superior con endodoncia previa. Retratamiento.','2026-12-04 16:00:00','2026-12-04 14:40:00'),
('P35',N'Limpieza de rutina, sarro leve.','2026-12-05 09:20:00','2026-12-05 09:00:00'),
('P37',N'Caries de dentina en pieza 36. Restauración con resina.','2026-12-07 09:00:00','2026-12-07 08:40:00'),
('P38',N'Control sin patología. Limpieza realizada.','2026-12-07 09:40:00','2026-12-07 09:20:00');
INSERT INTO #Dx VALUES
('P01',N'Gingivitis',NULL,N'Encías inflamadas, sangrado al sondaje.'),
('P01',N'Cálculo dental (sarro)',NULL,NULL),
('P02',N'Pulpitis irreversible',46,N'Dolor espontáneo y nocturno; no cede con analgésicos.'),
('P03',N'Caries de dentina',75,NULL),
('P04',N'Tercer molar retenido',48,N'Retención mesioangular, con dolor recurrente.'),
('P05',N'Paciente sano / control',NULL,NULL),
('P05',N'Cálculo dental (sarro)',NULL,N'Sarro leve en incisivos inferiores.'),
('P06',N'Caries de dentina',26,N'Lesión oclusodistal.'),
('P07',N'Pigmentación dental',NULL,NULL),
('P08',N'Pulpitis irreversible',84,NULL),
('P09',N'Fractura dental',21,N'Fractura del ángulo mesial por golpe.'),
('P12',N'Resto radicular',47,NULL),
('P13',N'Caries de esmalte',16,NULL),
('P14',N'Necrosis pulpar',35,N'Sin respuesta a pruebas de frío.'),
('P15',N'Caries de dentina',14,NULL),
('P15',N'Caries de esmalte',24,NULL),
('P16',N'Fractura dental',11,NULL),
('P16',N'Pigmentación dental',21,NULL),
('P17',N'Periodontitis',NULL,N'Pérdida de inserción de 4 a 5 mm en molares.'),
('P17',N'Cálculo dental (sarro)',NULL,NULL),
('P19',N'Tercer molar retenido',38,NULL),
('P20',N'Gingivitis',NULL,NULL),
('P21',N'Cálculo dental (sarro)',NULL,NULL),
('P22',N'Pulpitis irreversible',16,NULL),
('P23',N'Caries de dentina',37,N'Lesión oclusal profunda.'),
('P25',N'Pigmentación dental',NULL,NULL),
('P26',N'Caries de dentina',37,NULL),
('P27',N'Paciente sano / control',NULL,NULL),
('P28',N'Tercer molar retenido',18,NULL),
('P29',N'Periodontitis',31,NULL),
('P30',N'Caries de dentina',46,NULL),
('P31',N'Caries de dentina',64,NULL),
('P32',N'Paciente sano / control',NULL,NULL),
('P33',N'Caries de esmalte',25,NULL),
('P34',N'Necrosis pulpar',21,N'Endodoncia antigua filtrada.'),
('P34',N'Absceso periapical',21,NULL),
('P35',N'Cálculo dental (sarro)',NULL,NULL),
('P37',N'Caries de dentina',36,NULL),
('P38',N'Paciente sano / control',NULL,NULL);
INSERT INTO #Tx VALUES
('P01',N'Destartraje (eliminación de sarro)',NULL,NULL,1,NULL),
('P01',N'Profilaxis (limpieza dental)',NULL,NULL,1,N'Pulido y flúor tópico.'),
('P02',N'Endodoncia multirradicular',46,NULL,1,N'Tres conductos instrumentados y obturados.'),
('P02',N'Radiografía periapical',46,NULL,1,N'Control final de obturación.'),
('P03',N'Pulpotomía',75,NULL,1,NULL),
('P03',N'Corona de acero (pieza temporal)',75,NULL,1,NULL),
('P04',N'Exodoncia de tercer molar retenido',48,NULL,1,N'Sutura con 3 puntos; retirar a los 7 días.'),
('P05',N'Profilaxis (limpieza dental)',NULL,NULL,1,NULL),
('P05',N'Aplicación de flúor',NULL,NULL,1,NULL),
('P06',N'Restauración con resina (2 o más caras)',26,N'OD',1,NULL),
('P07',N'Blanqueamiento dental completo',NULL,NULL,1,N'Dos ciclos de gel al 35 %.'),
('P08',N'Pulpectomía en pieza temporal',84,NULL,1,NULL),
('P09',N'Radiografía periapical',21,NULL,1,NULL),
('P09',N'Restauración con resina (1 cara)',21,N'M',1,NULL),
('P12',N'Exodoncia simple',47,NULL,1,N'Paciente hipertensa: control de presión previo, sin incidentes.'),
('P13',N'Aplicación de flúor',NULL,NULL,1,NULL),
('P13',N'Sellante de fosas y fisuras',16,NULL,1,NULL),
('P14',N'Endodoncia unirradicular',35,NULL,1,NULL),
('P14',N'Radiografía periapical',35,NULL,1,NULL),
('P15',N'Restauración con resina (1 cara)',14,N'O',1,NULL),
('P15',N'Restauración con resina (1 cara)',24,N'M',1,NULL),
('P16',N'Carilla de resina',11,N'V',1,NULL),
('P16',N'Carilla de resina',21,N'V',1,NULL),
('P17',N'Curetaje por cuadrante',NULL,NULL,2,N'Cuadrantes 1 y 4.'),
('P17',N'Destartraje (eliminación de sarro)',NULL,NULL,1,NULL),
('P19',N'Exodoncia de tercer molar retenido',38,NULL,1,NULL),
('P20',N'Profilaxis (limpieza dental)',NULL,NULL,1,NULL),
('P21',N'Profilaxis (limpieza dental)',NULL,NULL,1,NULL),
('P21',N'Aplicación de flúor',NULL,NULL,1,NULL),
('P22',N'Endodoncia multirradicular',16,NULL,1,N'Cuatro conductos.'),
('P22',N'Radiografía periapical',16,NULL,1,NULL),
('P23',N'Radiografía periapical',37,NULL,1,NULL),
('P23',N'Restauración con resina (1 cara)',37,N'O',1,NULL),
('P25',N'Blanqueamiento dental completo',NULL,NULL,1,NULL),
('P26',N'Restauración con resina (2 o más caras)',37,N'OD',1,NULL),
('P27',N'Aplicación de flúor',NULL,NULL,1,NULL),
('P28',N'Exodoncia quirúrgica',18,NULL,1,NULL),
('P29',N'Raspado y alisado radicular por pieza',31,NULL,1,NULL),
('P29',N'Raspado y alisado radicular por pieza',41,NULL,1,NULL),
('P29',N'Destartraje (eliminación de sarro)',NULL,NULL,1,NULL),
('P30',N'Restauración con resina (2 o más caras)',46,N'OM',1,NULL),
('P31',N'Pulpotomía',64,NULL,1,NULL),
('P32',N'Blanqueamiento por pieza',12,NULL,1,NULL),
('P33',N'Aplicación de flúor',NULL,NULL,1,NULL),
('P33',N'Sellante de fosas y fisuras',36,NULL,1,NULL),
('P33',N'Sellante de fosas y fisuras',46,NULL,1,NULL),
('P34',N'Retratamiento endodóntico',21,NULL,1,NULL),
('P35',N'Profilaxis (limpieza dental)',NULL,NULL,1,NULL),
('P37',N'Restauración con resina (1 cara)',36,N'O',1,NULL),
('P38',N'Profilaxis (limpieza dental)',NULL,NULL,1,NULL);
INSERT INTO #Pago VALUES
('P01',1,'2026-11-16 09:30:00',N'Efectivo',450,N'secretaria.prueba',N'Cancelación total',450,0,N'Pagado',NULL,NULL,NULL),
('P02',1,'2026-11-16 16:10:00',N'Efectivo',700,N'lucia.franco',N'Abono inicial; el saldo se paga en la siguiente visita',1390,690,N'Pagado',NULL,NULL,NULL),
('P03',1,'2026-11-17 10:30:00',N'Pago QR',750,N'lucia.franco',N'Cancelación total (pago QR de la mamá)',750,0,N'Pagado',NULL,NULL,NULL),
('P04',1,'2026-11-17 17:10:00',N'Tarjeta',500,N'lucia.franco',N'Abono 1 de 2',1050,550,N'Pagado',NULL,NULL,NULL),
('P04',2,'2026-11-20 10:30:00',N'Transferencia',550,N'secretaria.prueba',N'Abono 2 de 2: saldo cancelado',550,0,N'Pagado',NULL,NULL,NULL),
('P05',1,'2026-11-18 08:30:00',N'Efectivo',350,N'secretaria.prueba',N'Cancelación total',350,0,N'Pagado',NULL,NULL,NULL),
('P06',1,'2026-11-18 14:30:00',N'Pago QR',400,N'lucia.franco',N'Cancelación total',400,0,N'Anulado',N'Se registró como Pago QR pero el paciente pagó en efectivo.',N'admin.prueba','2026-11-18 17:45:00'),
('P06',2,'2026-11-18 17:50:00',N'Efectivo',400,N'admin.prueba',N'Cancelación total (registrada de nuevo en efectivo)',400,0,N'Pagado',NULL,NULL,NULL),
('P07',1,'2026-11-19 10:50:00',N'Tarjeta',660,N'secretaria.prueba',N'Abono 1 de 2',1320,660,N'Pagado',NULL,NULL,NULL),
('P07',2,'2026-11-26 16:00:00',N'Transferencia',660,N'lucia.franco',N'Abono 2 de 2: saldo cancelado',660,0,N'Pagado',NULL,NULL,NULL),
('P08',1,'2026-11-19 15:50:00',N'Efectivo',500,N'lucia.franco',N'Cancelación total',500,0,N'Pagado',NULL,NULL,NULL),
('P09',1,'2026-11-20 08:50:00',N'Pago QR',340,N'secretaria.prueba',N'Cancelación total',340,0,N'Pagado',NULL,NULL,NULL),
('P12',1,'2026-11-21 09:30:00',N'Efectivo',350,N'lucia.franco',N'Cancelación total',350,0,N'Pagado',NULL,NULL,NULL),
('P13',1,'2026-11-23 10:30:00',N'Efectivo',280,N'secretaria.prueba',N'Cancelación total',280,0,N'Pagado',NULL,NULL,NULL),
('P14',1,'2026-11-23 17:50:00',N'Efectivo',300,N'lucia.franco',N'Abono inicial',890,590,N'Pagado',NULL,NULL,NULL),
('P15',1,'2026-11-24 14:50:00',N'Tarjeta',250,N'secretaria.prueba',N'Abono 1 de 2',500,250,N'Pagado',NULL,NULL,NULL),
('P15',2,'2026-12-04 11:15:00',N'Tarjeta',250,N'lucia.franco',N'Abono 2 de 2: saldo cancelado',250,0,N'Pagado',NULL,NULL,NULL),
('P16',1,'2026-11-24 19:10:00',N'Transferencia',800,N'lucia.franco',N'Abono 1 de 2',1320,520,N'Pagado',NULL,NULL,NULL),
('P16',2,'2026-12-01 17:30:00',N'Efectivo',520,N'secretaria.prueba',N'Abono 2 de 2: saldo cancelado',520,0,N'Pagado',NULL,NULL,NULL),
('P17',1,'2026-11-25 09:30:00',N'Efectivo',400,N'secretaria.prueba',N'Abono 1',950,550,N'Pagado',NULL,NULL,NULL),
('P17',2,'2026-12-02 09:30:00',N'Efectivo',300,N'secretaria.prueba',N'Abono 2',550,250,N'Pagado',NULL,NULL,NULL),
('P19',1,'2026-11-26 12:10:00',N'Tarjeta',1050,N'lucia.franco',N'Cancelación total con tarjeta',1050,0,N'Anulado',N'Voucher de tarjeta rechazado por el banco: el pago no se acreditó.',N'lucia.franco','2026-11-27 09:10:00'),
('P21',1,'2026-11-27 09:50:00',N'Pago QR',350,N'lucia.franco',N'Cancelación total',350,0,N'Pagado',NULL,NULL,NULL),
('P22',1,'2026-11-27 17:30:00',N'Pago QR',700,N'secretaria.prueba',N'Abono 1 de 2',1390,690,N'Pagado',NULL,NULL,NULL),
('P22',2,'2026-12-04 16:45:00',N'Transferencia',690,N'lucia.franco',N'Abono 2 de 2: saldo cancelado',690,0,N'Pagado',NULL,NULL,NULL),
('P23',1,'2026-11-28 08:50:00',N'Efectivo',340,N'lucia.franco',N'Cancelación total',340,0,N'Pagado',NULL,NULL,NULL),
('P25',1,'2026-11-30 09:10:00',N'Tarjeta',1320,N'secretaria.prueba',N'Cancelación total',1320,0,N'Pagado',NULL,NULL,NULL),
('P26',1,'2026-11-30 14:30:00',N'Efectivo',200,N'lucia.franco',N'Abono inicial',400,200,N'Pagado',NULL,NULL,NULL),
('P27',1,'2026-12-01 10:50:00',N'Efectivo',200,N'secretaria.prueba',N'Cancelación total',200,0,N'Pagado',NULL,NULL,NULL),
('P28',1,'2026-12-01 16:50:00',N'Transferencia',650,N'lucia.franco',N'Cancelación total',650,0,N'Pagado',NULL,NULL,NULL),
('P29',1,'2026-12-02 09:30:00',N'Efectivo',590,N'secretaria.prueba',N'Cancelación total',590,0,N'Pagado',NULL,NULL,NULL),
('P31',1,'2026-12-03 11:10:00',N'Efectivo',200,N'secretaria.prueba',N'Abono 1 de 2',400,200,N'Pagado',NULL,NULL,NULL),
('P31',2,'2026-12-05 10:00:00',N'Efectivo',200,N'lucia.franco',N'Abono 2 de 2: saldo cancelado',200,0,N'Pagado',NULL,NULL,NULL),
('P32',1,'2026-12-03 18:50:00',N'Efectivo',370,N'lucia.franco',N'Cancelación total',370,0,N'Pagado',NULL,NULL,NULL),
('P33',1,'2026-12-04 08:30:00',N'Pago QR',360,N'secretaria.prueba',N'Cancelación total',360,0,N'Pagado',NULL,NULL,NULL),
('P34',1,'2026-12-04 16:10:00',N'Tarjeta',1000,N'lucia.franco',N'Abono 1 de 2',1550,550,N'Pagado',NULL,NULL,NULL),
('P34',2,'2026-12-07 09:30:00',N'Efectivo',300,N'secretaria.prueba',N'Abono 2',550,250,N'Pagado',NULL,NULL,NULL),
('P35',1,'2026-12-05 09:30:00',N'Efectivo',250,N'lucia.franco',N'Cancelación total',250,0,N'Pagado',NULL,NULL,NULL),
('P37',1,'2026-12-07 09:10:00',N'Pago QR',300,N'secretaria.prueba',N'Cancelación total',300,0,N'Pagado',NULL,NULL,NULL);

/* ---------------------------------------------------------------- comprobaciones previas */
DECLARE @Falta NVARCHAR(400);
SELECT TOP 1 @Falta = N'No existe la especialidad: ' + e.Especialidad FROM (SELECT Especialidad FROM #Esp UNION SELECT Esp FROM #Cita) e
 WHERE NOT EXISTS (SELECT 1 FROM Especialidad x WHERE x.Nombre = e.Especialidad);
IF @Falta IS NULL SELECT TOP 1 @Falta = N'No existe el tratamiento: ' + Trat FROM #Tx t WHERE NOT EXISTS (SELECT 1 FROM Tratamiento x WHERE x.Nombre = t.Trat);
IF @Falta IS NULL SELECT TOP 1 @Falta = N'No existe el diagnóstico: ' + Diag FROM #Dx t WHERE NOT EXISTS (SELECT 1 FROM Diagnostico x WHERE x.Nombre = t.Diag);
IF @Falta IS NULL SELECT TOP 1 @Falta = N'No existe el consultorio: ' + Consultorio FROM #Cita t WHERE NOT EXISTS (SELECT 1 FROM Consultorio x WHERE x.Nombre = t.Consultorio);
IF @Falta IS NULL SELECT TOP 1 @Falta = N'No existe el método de pago: ' + Metodo FROM #Pago t WHERE NOT EXISTS (SELECT 1 FROM Metodo_Pago x WHERE x.Nombre = t.Metodo);
IF @Falta IS NULL SELECT TOP 1 @Falta = N'No existe el usuario: ' + u FROM (SELECT Odo u FROM #Cita UNION SELECT Sec FROM #Cita UNION SELECT Cobra FROM #Pago UNION SELECT Anula FROM #Pago WHERE Anula IS NOT NULL) z
 WHERE NOT EXISTS (SELECT 1 FROM Usuario x WHERE x.Nombre_Usuario = z.u) AND NOT EXISTS (SELECT 1 FROM #Usr y WHERE y.Usuario = z.u);
IF @Falta IS NULL SELECT TOP 1 @Falta = N'Ya existe un usuario con el correo ' + Email FROM #Usr u WHERE EXISTS (SELECT 1 FROM Usuario x WHERE x.Email = u.Email OR x.Nombre_Usuario = u.Usuario);
IF @Falta IS NOT NULL THROW 50901, @Falta, 1;

-- choques con citas que ya existan en la base (mismo odontólogo, consultorio o paciente a la misma hora)
DECLARE @Choque NVARCHAR(400);
SELECT TOP 1 @Choque = N'La cita demo ' + t.Clave + N' (' + CONVERT(NVARCHAR(10), t.Fecha, 103) + N' ' + CONVERT(NVARCHAR(5), t.Hora, 108) + N') choca con la cita #' + CAST(c.Id_Cita AS NVARCHAR(10)) + N' que ya existe.'
FROM #Cita t
JOIN Usuario uo ON uo.Nombre_Usuario = t.Odo
JOIN Consultorio co ON co.Nombre = t.Consultorio
LEFT JOIN Paciente pa ON pa.CI_NIT = t.CI
JOIN Cita c ON c.Fecha = t.Fecha AND c.Estado <> N'Cancelada' AND t.Estado <> N'Cancelada'
           AND c.Hora < DATEADD(MINUTE, 20, t.Hora) AND DATEADD(MINUTE, c.Duracion_Min, c.Hora) > t.Hora
           AND (c.Id_Usuario_Atiende = uo.Id_Usuario OR c.Id_Consultorio = co.Id_Consultorio OR c.Id_Paciente = pa.Id_Paciente);
IF @Choque IS NOT NULL THROW 50902, @Choque, 1;

/* ---------------------------------------------------------------- carga */
BEGIN TRY
BEGIN TRAN;

-- 1) Usuarios nuevos (clave PBKDF2 generada con el código del sistema, Estado_Clave = 'Activa')
INSERT INTO Usuario (Id_Rol, Nombre, Apellido, Nombre_Usuario, Email, Clave, Estado_Clave, Estado)
SELECT r.Id_Rol, u.Nombre, u.Apellido, u.Usuario, u.Email, u.Hash, N'Activa', N'Activo'
FROM #Usr u JOIN Rol r ON r.Nombre_Rol = u.Rol
WHERE NOT EXISTS (SELECT 1 FROM Usuario x WHERE x.Nombre_Usuario = u.Usuario);

INSERT INTO Odontologo_Especialidad (Id_Usuario, Id_Especialidad)
SELECT u.Id_Usuario, e.Id_Especialidad FROM #Esp s
JOIN Usuario u ON u.Nombre_Usuario = s.Usuario JOIN Especialidad e ON e.Nombre = s.Especialidad
WHERE NOT EXISTS (SELECT 1 FROM Odontologo_Especialidad x WHERE x.Id_Usuario = u.Id_Usuario AND x.Id_Especialidad = e.Id_Especialidad);

INSERT INTO Horario_Doctor (Id_Usuario, Dia_Semana, Hora_Inicio, Hora_Fin, Duracion_Turno)
SELECT u.Id_Usuario, h.Dia, h.Ini, h.Fin, 20 FROM #Hor h JOIN Usuario u ON u.Nombre_Usuario = h.Usuario
WHERE NOT EXISTS (SELECT 1 FROM Horario_Doctor x WHERE x.Id_Usuario = u.Id_Usuario AND x.Dia_Semana = h.Dia AND x.Hora_Inicio = h.Ini);

-- 2) Pacientes con su historial clínico (1:1)
INSERT INTO Paciente (CI_NIT, Nombre, Apellido, Fecha_Nacimiento, Sexo, Telefono, Email, Direccion, Fecha_Registro)
SELECT p.CI, p.Nombre, p.Apellido, p.FNac, p.Sexo, p.Tel, p.Email, p.Dir, p.Reg FROM #Pac p
WHERE NOT EXISTS (SELECT 1 FROM Paciente x WHERE x.CI_NIT = p.CI);

INSERT INTO Historial_Clinico (Fecha_Apertura, Id_Paciente, Antecedentes, Alergias, Medicamentos, Observaciones)
SELECT CAST(p.Reg AS DATE), pa.Id_Paciente, p.Ant, p.Alerg, p.Med, p.Obs FROM #Pac p JOIN Paciente pa ON pa.CI_NIT = p.CI
WHERE NOT EXISTS (SELECT 1 FROM Historial_Clinico h WHERE h.Id_Paciente = pa.Id_Paciente);

-- 3) Citas: primero las citas, luego sus turnos adicionales (Id_Cita_Principal, sin costo)
INSERT INTO Cita (Fecha, Hora, Estado, Motivo, Id_Paciente, Id_Usuario_Agenda, Id_Usuario_Atiende, Id_Consultorio, Fecha_Registro,
                  Id_Especialidad, Costo_Consulta, Duracion_Min, Motivo_Cancelacion)
SELECT t.Fecha, t.Hora, t.Estado, t.Motivo, pa.Id_Paciente, us.Id_Usuario, uo.Id_Usuario, co.Id_Consultorio, t.Reg,
       e.Id_Especialidad, e.Costo_Consulta, 20, t.MotCanc
FROM #Cita t
JOIN Paciente pa ON pa.CI_NIT = t.CI JOIN Usuario us ON us.Nombre_Usuario = t.Sec JOIN Usuario uo ON uo.Nombre_Usuario = t.Odo
JOIN Consultorio co ON co.Nombre = t.Consultorio JOIN Especialidad e ON e.Nombre = t.Esp
WHERE t.Principal IS NULL ORDER BY t.Fecha, t.Hora;

CREATE TABLE #Map (Clave VARCHAR(8) PRIMARY KEY, Id_Cita INT NOT NULL);
INSERT INTO #Map (Clave, Id_Cita)
SELECT t.Clave, c.Id_Cita FROM #Cita t JOIN Paciente pa ON pa.CI_NIT = t.CI
JOIN Cita c ON c.Id_Paciente = pa.Id_Paciente AND c.Fecha = t.Fecha AND c.Hora = t.Hora AND c.Id_Cita_Principal IS NULL
WHERE t.Principal IS NULL;

INSERT INTO Cita (Fecha, Hora, Estado, Motivo, Id_Paciente, Id_Usuario_Agenda, Id_Usuario_Atiende, Id_Consultorio, Fecha_Registro,
                  Id_Especialidad, Costo_Consulta, Duracion_Min, Id_Cita_Principal)
SELECT t.Fecha, t.Hora, t.Estado, t.Motivo, pa.Id_Paciente, us.Id_Usuario, uo.Id_Usuario, co.Id_Consultorio, t.Reg,
       e.Id_Especialidad, 0, 20, m.Id_Cita
FROM #Cita t
JOIN Paciente pa ON pa.CI_NIT = t.CI JOIN Usuario us ON us.Nombre_Usuario = t.Sec JOIN Usuario uo ON uo.Nombre_Usuario = t.Odo
JOIN Consultorio co ON co.Nombre = t.Consultorio JOIN Especialidad e ON e.Nombre = t.Esp
JOIN #Map m ON m.Clave = t.Principal
WHERE t.Principal IS NOT NULL ORDER BY t.Fecha, t.Hora;

INSERT INTO #Map (Clave, Id_Cita)
SELECT t.Clave, c.Id_Cita FROM #Cita t JOIN Paciente pa ON pa.CI_NIT = t.CI
JOIN Cita c ON c.Id_Paciente = pa.Id_Paciente AND c.Fecha = t.Fecha AND c.Hora = t.Hora AND c.Id_Cita_Principal IS NOT NULL
WHERE t.Principal IS NOT NULL;

-- reprogramación: la cita nueva apunta a la cancelada (Id_Cita_Origen)
UPDATE c SET Id_Cita_Origen = mo.Id_Cita
FROM #Cita t JOIN #Map m ON m.Clave = t.Clave JOIN Cita c ON c.Id_Cita = m.Id_Cita JOIN #Map mo ON mo.Clave = t.Origen
WHERE t.Origen IS NOT NULL;

-- 4) Consultas atendidas (Finalizada) con diagnósticos y tratamientos (odontograma, costo vigente del catálogo)
INSERT INTO Consulta (Fecha, Hora, Diagnostico_general, Id_Cita, Id_Historial, Estado, Fecha_Finalizacion)
SELECT CAST(k.Inicio AS DATE), CAST(k.Inicio AS TIME(0)), k.Dg, m.Id_Cita, h.Id_Historial, N'Finalizada', k.Fin
FROM #Cons k JOIN #Map m ON m.Clave = k.Clave JOIN Cita c ON c.Id_Cita = m.Id_Cita JOIN Historial_Clinico h ON h.Id_Paciente = c.Id_Paciente;

INSERT INTO Consulta_Diagnostico (Id_Consulta, Id_Diagnostico, Observaciones, Pieza_Dental)
SELECT cs.Id_Consulta, d.Id_Diagnostico, x.Obs, x.Pieza
FROM #Dx x JOIN #Map m ON m.Clave = x.Clave JOIN Consulta cs ON cs.Id_Cita = m.Id_Cita JOIN Diagnostico d ON d.Nombre = x.Diag;

INSERT INTO Consulta_Tratamiento (Id_Consulta, Id_Tratamiento, Cantidad, Costo_unitario, Observaciones, Pieza_Dental, Cara, Estado, Fecha_Registro)
SELECT cs.Id_Consulta, tr.Id_Tratamiento, x.Cant, tr.Costo, x.Obs, x.Pieza, x.Cara, N'Realizado', k.Fin
FROM #Tx x JOIN #Map m ON m.Clave = x.Clave JOIN Consulta cs ON cs.Id_Cita = m.Id_Cita
JOIN #Cons k ON k.Clave = x.Clave JOIN Tratamiento tr ON tr.Nombre = x.Trat;

-- 5) Pagos (abonos). Saldo_Anterior / Saldo_Restante calculados según el saldo vigente al momento de cada pago.
INSERT INTO Pago (Fecha_pago, Total, Estado, Observaciones, Id_Metodo_Pago, Id_Consulta, Id_Usuario_Cobro, Saldo_Anterior, Saldo_Restante,
                  Motivo_Anulacion, Id_Usuario_Anula, Fecha_Anulacion)
SELECT p.Fecha, p.Monto, p.Estado, p.Obs, mp.Id_Metodo_Pago, cs.Id_Consulta, uc.Id_Usuario, p.SaldoAnt, p.SaldoRest,
       p.MotAnul, ua.Id_Usuario, p.FecAnul
FROM #Pago p JOIN #Map m ON m.Clave = p.Clave JOIN Consulta cs ON cs.Id_Cita = m.Id_Cita
JOIN Metodo_Pago mp ON mp.Nombre = p.Metodo JOIN Usuario uc ON uc.Nombre_Usuario = p.Cobra
LEFT JOIN Usuario ua ON ua.Nombre_Usuario = p.Anula
ORDER BY p.Fecha, p.Seq;

/* ---------------------------------------------------------------- autocomprobación (si algo no cuadra, se deshace todo) */
DECLARE @Err NVARCHAR(400);
-- a) cada cita demo cae dentro de Horario_Doctor y el odontólogo tiene la especialidad
SELECT TOP 1 @Err = N'Cita ' + t.Clave + N' fuera del horario del odontólogo o sin la especialidad.'
FROM #Cita t JOIN Usuario uo ON uo.Nombre_Usuario = t.Odo JOIN Especialidad e ON e.Nombre = t.Esp
WHERE NOT EXISTS (SELECT 1 FROM Horario_Doctor h WHERE h.Id_Usuario = uo.Id_Usuario
                    AND h.Dia_Semana = ((DATEPART(WEEKDAY, t.Fecha) + @@DATEFIRST - 2) % 7) + 1
                    AND t.Hora >= h.Hora_Inicio AND DATEADD(MINUTE, h.Duracion_Turno, t.Hora) <= h.Hora_Fin
                    AND DATEDIFF(MINUTE, h.Hora_Inicio, t.Hora) % h.Duracion_Turno = 0)
   OR NOT EXISTS (SELECT 1 FROM Odontologo_Especialidad oe WHERE oe.Id_Usuario = uo.Id_Usuario AND oe.Id_Especialidad = e.Id_Especialidad);
IF @Err IS NOT NULL THROW 50910, @Err, 1;
-- b) el saldo que muestra el sistema coincide con el calculado al registrar el último pago
SELECT TOP 1 @Err = N'Saldo incoherente en la consulta de la cita ' + k.Clave
FROM #Cons k JOIN #Map m ON m.Clave = k.Clave JOIN Consulta cs ON cs.Id_Cita = m.Id_Cita JOIN vw_Cuenta_Consulta v ON v.Id_Consulta = cs.Id_Consulta
OUTER APPLY (SELECT TOP 1 p.Saldo_Restante FROM Pago p WHERE p.Id_Consulta = cs.Id_Consulta AND p.Estado = N'Pagado' ORDER BY p.Fecha_pago DESC, p.Id_Pago DESC) u
WHERE v.Saldo <> ISNULL(u.Saldo_Restante, v.Total) OR v.Saldo < 0;
IF @Err IS NOT NULL THROW 50911, @Err, 1;

COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH

/* ---------------------------------------------------------------- resumen */
PRINT N'Datos de demostración cargados correctamente.';
SELECT Concepto, Cantidad FROM (VALUES
  (1, N'Usuarios nuevos', (SELECT COUNT(*) FROM #Usr)),
  (2, N'Pacientes nuevos', (SELECT COUNT(*) FROM #Pac)),
  (3, N'Citas (sin turnos adicionales)', (SELECT COUNT(*) FROM #Cita WHERE Principal IS NULL)),
  (4, N'Turnos adicionales', (SELECT COUNT(*) FROM #Cita WHERE Principal IS NOT NULL)),
  (5, N'Consultas finalizadas', (SELECT COUNT(*) FROM #Cons)),
  (6, N'Pagos registrados', (SELECT COUNT(*) FROM #Pago))) v(Ord, Concepto, Cantidad) ORDER BY Ord;
DROP TABLE #Usr, #Esp, #Hor, #Pac, #Cita, #Cons, #Dx, #Tx, #Pago, #Map;
GO
