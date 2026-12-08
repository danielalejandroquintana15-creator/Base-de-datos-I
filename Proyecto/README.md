# Clínica Odontológica "Sonríe Odontología Integral"

# Integrantes y descripción

## Integrantes
Daniel Alejandro  De la Quintana Amelunge

## Descripción del problema

La clínica registra citas y atenciones a mano: agendas, fichas, anotaciones y el teléfono. Eso dificulta encontrar a un paciente, revisar lo que se le hizo antes y controlar citas, diagnósticos, tratamientos y pagos en un solo lugar.

El sistema resultante es una aplicación web en C# / ASP.NET Core MVC (.NET 8) sobre SQL Server (`ClinicaDB`). La base concentra pacientes, agenda, atención con odontograma y cobros.

## Narración del cliente

Actualmente, en la clínica llevamos el control de las citas y la atención de los pacientes de forma manual. Cuando un paciente quiere sacar una cita, anotamos su nombre, la fecha, la hora y el motivo de la consulta en una agenda o en el celular. También tenemos fichas donde vamos registrando la información de las atenciones que se realizan.

Para organizar las citas tenemos que revisar constantemente los horarios disponibles de los doctores y de los consultorios. Cuando un paciente cancela o no se presenta, lo anotamos para tenerlo en cuenta y poder reorganizar la agenda. El problema es que, al manejar la información de esta manera, algunas veces cuesta encontrar rápidamente los datos de un paciente o recordar qué atención recibió anteriormente.

Con los pacientes que ya han venido varias veces también tenemos que buscar sus fichas anteriores para revisar sus diagnósticos, tratamientos y observaciones. Esto puede tomar tiempo, especialmente cuando se necesita consultar información de una atención pasada.

En cuanto a los pagos, normalmente los registramos de forma manual y tratamos de relacionarlos con la atención realizada. Aunque este método nos permite trabajar actualmente, consideramos que podría ser más eficiente si toda la información estuviera organizada en un solo lugar y pudiéramos encontrarla rápidamente.

Lo que más nos gustaría mejorar es la organización de las citas y de la información de los pacientes. También sería útil tener un mejor control de las consultas realizadas, los diagnósticos, tratamientos y pagos, sin tener que revisar diferentes agendas, fichas o anotaciones.

## Preguntas y respuestas de la entrevista

### 1. ¿Cómo registran actualmente las citas de los pacientes?

Actualmente las citas las vamos anotando de forma manual, principalmente en una agenda y, en algunos casos, en el celular. Ahí vamos colocando la fecha, hora y nombre del paciente.

### 2. ¿Qué información solicitan cuando un paciente quiere sacar una cita?

Normalmente pedimos el nombre del paciente, número de teléfono, el motivo de la consulta y el día y hora que desea. Si es un paciente que ya conocemos, también revisamos sus datos anteriores.

### 3. ¿Quién se encarga de registrar las citas?

Generalmente la persona que está encargada de la atención en ese momento es quien anota la cita. Dependiendo del día, puede hacerlo la recepción o alguno de los doctores.

### 4. ¿Un paciente puede tener más de una cita?

Sí, claro. Un paciente puede venir varias veces, dependiendo del tratamiento que necesite. Por ejemplo, puede tener una cita para una revisión y después otras para continuar con su tratamiento.

### 5. ¿Cómo saben qué doctor atenderá al paciente?

Lo coordinamos de acuerdo con la disponibilidad del doctor y el tipo de atención que necesita el paciente. Normalmente lo anotamos junto con la cita para saber quién estará encargado.

### 6. ¿Cómo asignan el consultorio para cada cita?

Se revisa qué consultorio está disponible y se coordina con el doctor que atenderá. Esto normalmente lo tenemos presente en la agenda o lo comunicamos entre nosotros.

### 7. ¿Qué pasa cuando un paciente cancela o no se presenta?

Cuando cancela, simplemente anotamos que la cita fue cancelada y, si desea, se le busca otro horario. Si no se presenta, normalmente lo registramos en la agenda para tenerlo en cuenta.

### 8. ¿Qué información registran cuando se atiende a un paciente?

Anotamos los datos más importantes de la atención, como el motivo por el que vino, lo que se encontró durante la revisión, el diagnóstico y el tratamiento que se realizó o que se recomienda.

### 9. ¿Cómo registran actualmente los diagnósticos?

Los diagnósticos se anotan de manera manual en las fichas o registros del paciente. Dependiendo de la atención, se pueden registrar uno o varios diagnósticos.

### 10. ¿Un paciente puede recibir varios tratamientos durante una misma consulta?

Sí. En una misma consulta se puede realizar más de un procedimiento o tratamiento, dependiendo de lo que necesite el paciente.

### 11. ¿Cómo llevan el historial de los pacientes?

Tenemos los datos y antecedentes en registros físicos y fichas de los pacientes. Cuando vuelve una persona, buscamos su información para revisar lo que se le realizó anteriormente.

### 12. ¿Qué información guardan sobre los tratamientos?

Principalmente anotamos qué tratamiento se realizó, la cantidad o las veces que se realizó y algunas observaciones relacionadas con la atención.

### 13. ¿El costo de un tratamiento puede cambiar con el tiempo?

Sí, los precios pueden cambiar. Por eso es importante saber cuánto costaba el tratamiento en el momento en que se atendió al paciente y no solamente tener el precio actual.

### 14. ¿Cómo registran actualmente los pagos?

Los pagos se registran de manera manual. Normalmente anotamos cuánto pagó el paciente y lo relacionamos con la atención que recibió.

### 15. ¿Qué métodos de pago reciben?

Recibimos principalmente efectivo, tarjeta, QR y transferencia, dependiendo de la disponibilidad y de lo que prefiera el paciente.

### 16. ¿Permiten realizar pagos parciales?

Actualmente, por lo general, se trata de completar el pago correspondiente a la atención. Si se presenta algún caso diferente, se coordina directamente con el paciente.

### 17. ¿Quiénes necesitan consultar la información de los pacientes?

Principalmente los doctores y la persona encargada de la atención o administración, porque necesitan consultar las citas, los datos del paciente y la información de las atenciones anteriores.

### 18. ¿Qué información sería importante poder consultar rápidamente?

Sería útil poder buscar rápidamente los datos del paciente, sus próximas citas, las consultas anteriores, los diagnósticos y tratamientos que recibió, además de los pagos realizados.

### 19. ¿Qué problemas tienen actualmente al trabajar de esta manera?

El principal problema es que la información está distribuida entre agendas, fichas y anotaciones. A veces cuesta encontrar rápidamente los datos de un paciente o saber qué se hizo en una consulta anterior. También puede ser difícil llevar un control ordenado de las citas y los pagos.

### 20. ¿Qué espera obtener con un sistema para la clínica?

Esperamos poder tener toda la información más organizada en un solo lugar, poder consultar los datos de los pacientes y sus historiales con mayor facilidad, controlar mejor las citas y tener un registro más ordenado de las consultas, tratamientos y pagos.

## Objetivos

- Guardar en una sola base los pacientes, su historial clínico, las citas, las consultas, los diagnósticos, los tratamientos y los pagos.
- Armar la agenda con el horario de cada odontólogo, la especialidad de la cita y el consultorio, en turnos de 20 minutos, con reprogramación y turnos adicionales.
- Registrar la atención (diagnóstico general, diagnósticos y tratamientos por pieza) y cobrarla en uno o varios pagos, con anulación sin borrar el pago.
- Separar el acceso por rol (Administrador, Secretaria, Odontologo) y guardar la contraseña como hash.

## Alcance

Entra en el sistema lo que crean los scripts y usa la aplicación web:

- catálogos de roles, especialidades, tratamientos, consultorios, diagnósticos y métodos de pago;
- usuarios con horario, especialidades y recuperación de clave;
- pacientes con un historial clínico;
- citas (incluida la reprogramación y el turno adicional), consultas, odontograma y pagos parciales o anulados.

`Historial_Clinico.Medicamentos` guarda el texto de los medicamentos que el paciente ya toma.

# Diseño del modelo

## Modelo entidad-relación

El diseño es un **diagrama entidad-relación en notación Chen**, de dos páginas, alineado con `01_Tablas.sql`. El archivo editable es `ClinicaDental/docs/ClinicaDB_nuevo.drawio`.

![Diagrama entidad-relación de ClinicaDB, notación Chen](../ClinicaDental/docs/ClinicaDB_nuevo.png)

Las 16 entidades son: Rol, Usuario, Horario_Doctor, Especialidad, Odontologo_Especialidad, Paciente, Historial_Clinico, Consultorio, Cita, Consulta, Diagnostico, Consulta_Diagnostico, Tratamiento, Consulta_Tratamiento, Metodo_Pago y Pago.

En la página del ER las claves foráneas no se dibujan como atributos: son los rombos. `Odontologo_Especialidad`, `Consulta_Diagnostico` y `Consulta_Tratamiento` son las entidades de las relaciones N:N (la última tiene clave propia porque el mismo tratamiento puede aplicarse a varias piezas en una consulta).

## Diccionario de datos

La segunda página del mismo archivo lista cada columna con tipo, nulidad, PK, FK y UQ, tal como están en `01_Tablas.sql`.

![Diccionario de datos de ClinicaDB](../ClinicaDental/docs/ClinicaDB_nuevo_diccionario.png)

Dos precisiones que el dibujo resume y el script detalla:

- Las dos líneas `UQ` de `Cita` son índices únicos **filtrados** (`WHERE Estado <> N'Cancelada'`): `UQ_Cita_Medico_Horario` sobre `(Id_Usuario_Atiende, Fecha, Hora)` y `UQ_Cita_Consultorio_Horario` sobre `(Id_Consultorio, Fecha, Hora)`. Una cita cancelada no sigue ocupando el horario.
- `Consulta_Tratamiento.Subtotal` es una columna calculada y persistida: `Cantidad * Costo_unitario`.

El pie del diccionario nombra las vistas `vw_Cita`, `vw_Cuenta_Consulta`, `vw_Pago` y `vw_Usuario`, definidas en `02_ProcedimientosAlmacenados.sql`.

## Esquema relacional

Notación de las 16 tablas. `{PK}` clave primaria, `{FK→TABLA}` clave foránea, `{UQ}` único, y el resto de columnas según `01_Tablas.sql`.

```
ROL(Id_Rol {PK}, Nombre_Rol {UQ, NOT NULL})

USUARIO(Id_Usuario {PK}, Nombre {NOT NULL}, Apellido {NOT NULL}, Nombre_Usuario {UQ, NOT NULL},
        Clave {NOT NULL}, Estado_Clave {NOT NULL}, Id_Rol {FK→ROL, NOT NULL}, Email {UQ, NOT NULL},
        Estado {NOT NULL}, Intentos_Fallidos {NOT NULL}, Token_Recuperacion, Token_Expiracion,
        Fecha_Creacion {NOT NULL}, Ultimo_Acceso)

HORARIO_DOCTOR(Id_Horario {PK}, Id_Usuario {FK→USUARIO, NOT NULL}, Dia_Semana {NOT NULL},
               Hora_Inicio {NOT NULL}, Hora_Fin {NOT NULL}, Duracion_Turno {NOT NULL})

ESPECIALIDAD(Id_Especialidad {PK}, Nombre {UQ, NOT NULL}, Descripcion, Costo_Consulta {NOT NULL}, Estado {NOT NULL})

ODONTOLOGO_ESPECIALIDAD(Id_Usuario {PK, FK→USUARIO}, Id_Especialidad {PK, FK→ESPECIALIDAD})

PACIENTE(Id_Paciente {PK}, CI_NIT {UQ, NOT NULL}, Nombre {NOT NULL}, Apellido {NOT NULL}, Telefono, Email,
         Fecha_Nacimiento, Sexo, Direccion, Fecha_Registro {NOT NULL})

HISTORIAL_CLINICO(Id_Historial {PK}, Fecha_Apertura {NOT NULL}, Observaciones,
                  Id_Paciente {FK→PACIENTE, UQ, NOT NULL}, Antecedentes, Alergias, Medicamentos)

CONSULTORIO(Id_Consultorio {PK}, Nombre {UQ, NOT NULL}, Descripcion, Estado {NOT NULL})

CITA(Id_Cita {PK}, Fecha {NOT NULL}, Hora {NOT NULL}, Estado {NOT NULL}, Motivo {NOT NULL},
     Id_Paciente {FK→PACIENTE, NOT NULL}, Id_Usuario_Agenda {FK→USUARIO, NOT NULL},
     Id_Usuario_Atiende {FK→USUARIO, NOT NULL}, Id_Consultorio {FK→CONSULTORIO, NOT NULL},
     Fecha_Registro {NOT NULL}, Id_Especialidad {FK→ESPECIALIDAD, NOT NULL}, Costo_Consulta {NOT NULL},
     Duracion_Min {NOT NULL}, Id_Cita_Origen {FK→CITA}, Motivo_Cancelacion, Id_Cita_Principal {FK→CITA})

CONSULTA(Id_Consulta {PK}, Fecha {NOT NULL}, Hora {NOT NULL}, Diagnostico_general,
         Id_Cita {FK→CITA, UQ, NOT NULL}, Id_Historial {FK→HISTORIAL_CLINICO, NOT NULL},
         Estado {NOT NULL}, Fecha_Finalizacion)

DIAGNOSTICO(Id_Diagnostico {PK}, Nombre {UQ, NOT NULL}, Descripcion)

CONSULTA_DIAGNOSTICO(Id_Consulta {PK, FK→CONSULTA}, Id_Diagnostico {PK, FK→DIAGNOSTICO},
                     Observaciones, Pieza_Dental)

TRATAMIENTO(Id_Tratamiento {PK}, Nombre {UQ, NOT NULL}, Descripcion, Costo {NOT NULL},
            Id_Especialidad {FK→ESPECIALIDAD, NOT NULL}, Requiere_Pieza {NOT NULL}, Estado {NOT NULL},
            Turnos_Sugeridos {NOT NULL})

CONSULTA_TRATAMIENTO(Id_Consulta_Tratamiento {PK}, Id_Consulta {FK→CONSULTA, NOT NULL},
                     Id_Tratamiento {FK→TRATAMIENTO, NOT NULL}, Cantidad {NOT NULL}, Costo_unitario {NOT NULL},
                     Subtotal {calculado}, Observaciones, Pieza_Dental, Cara, Estado {NOT NULL}, Fecha_Registro {NOT NULL})

METODO_PAGO(Id_Metodo_Pago {PK}, Nombre {UQ, NOT NULL}, Descripcion, Estado {NOT NULL})

PAGO(Id_Pago {PK}, Fecha_pago {NOT NULL}, Total {NOT NULL}, Estado {NOT NULL}, Observaciones,
     Id_Metodo_Pago {FK→METODO_PAGO, NOT NULL}, Id_Consulta {FK→CONSULTA, NOT NULL},
     Id_Usuario_Cobro {FK→USUARIO}, Saldo_Anterior {NOT NULL}, Saldo_Restante {NOT NULL},
     Motivo_Anulacion, Id_Usuario_Anula {FK→USUARIO}, Fecha_Anulacion)
```

Restricciones que el script nombra y que cambian el significado de una columna:

| Restricción | Qué exige |
|---|---|
| `CK_Usuario_EstadoClave` | `Activa`, `Bloqueada`, `Expirada` o `Temporal` |
| `CK_Cita_Estado` | `Pendiente`, `Finalizada`, `Cancelada` o `No asistió` |
| `CK_Cita_Hora` y `CK_Horario_Jornada` | atención entre 07:00 y 21:00 |
| `CK_Cita_MotivoCancelacion` | el motivo de cancelación solo si el estado es `Cancelada` |
| `CK_Cita_TurnoAdicional` | si hay `Id_Cita_Principal`, el costo de esa fila es 0 y no apunta a sí misma |
| `UQ_Consulta_Cita` | una cita genera como máximo una consulta; toda consulta tiene cita (`Id_Cita` NOT NULL) |
| `CK_Consulta_Estado` | `En curso` o `Finalizada`. El diagnóstico general (mínimo 5 caracteres) se exige al finalizar |
| `CK_CT_Estado` | `Recomendado`, `En curso` o `Realizado` |
| `CK_Pago_Estado` | `Pendiente`, `Pagado`, `Anulado` o `Reembolsado` |
| `CK_Pago_Saldo` | `Saldo_Restante = Saldo_Anterior - Total`, ambos ≥ 0 |
| `CK_Pago_Anulacion` | si el estado es `Anulado`, motivo (mínimo 5), usuario y fecha son obligatorios; si no, los tres van vacíos |
| `CK_CD_Pieza` y `CK_CT_Pieza` | pieza FDI permanente (11-18, 21-28, 31-38, 41-48) o temporal (51-55, 61-65, 71-75, 81-85), o NULL |
| `CK_CT_Cara` | solo las letras O, M, D, V, L y P |

`Id_Cita_Origen` no es único: el procedimiento de reprogramación crea una cita nueva que apunta a la cancelada. `Id_Usuario_Cobro` e `Id_Usuario_Anula` aceptan NULL.

### Cardinalidades (según las claves del script)

| Relación | Cardinalidad en la base |
|---|---|
| Rol → Usuario | 1:N (`Id_Rol` obligatorio) |
| Usuario → Horario_Doctor ("Trabaja") | 1:N |
| Usuario ↔ Especialidad ("Odontologo_Especialidad") | N:N |
| Paciente → Historial_Clinico | 1:0..1 (`Id_Paciente` es único y obligatorio en el historial). `sp_Paciente_Insertar` crea los dos en la misma transacción |
| Paciente → Cita ("Solicita") | 1:N |
| Usuario → Cita ("Agenda") | 1:N, por `Id_Usuario_Agenda` |
| Usuario → Cita ("Atiende") | 1:N, por `Id_Usuario_Atiende` |
| Consultorio → Cita ("Atención en") | 1:N |
| Especialidad → Cita ("Requiere") | 1:N |
| Cita → Cita ("Reprograma") | la cita nueva guarda `Id_Cita_Origen` (NULL si no viene de otra) |
| Cita → Cita ("Turno adicional") | 1:N por `Id_Cita_Principal`. El procedimiento admite de 1 a 6 turnos y como máximo 6 vigentes por cita |
| Cita → Consulta ("Genera") | 1:0..1 |
| Historial_Clinico → Consulta ("Contiene") | 1:N |
| Consulta ↔ Diagnostico | N:N por `Consulta_Diagnostico`. La PK impide repetir el mismo diagnóstico en la misma consulta |
| Consulta ↔ Tratamiento | N:N por `Consulta_Tratamiento`, con PK propia |
| Especialidad → Tratamiento ("Ofrece") | 1:N |
| Metodo_Pago → Pago ("Tiene") | 1:N |
| Consulta → Pago ("Liquida") | 1:N (varios abonos). El total, lo pagado, el saldo y el estado de cuenta no se guardan en `Pago`: los calcula `vw_Cuenta_Consulta` |
| Usuario → Pago ("Cobra" y "Anula") | 1:N opcionales |

## Normalización

### Dependencias funcionales

En cada tabla la clave primaria determina el resto de sus columnas. Las que importan para la forma normal son estas:

- `Rol.Id_Rol → Nombre_Rol`, y `Nombre_Rol` también es único.
- `Usuario.Id_Usuario →` nombre, apellido, usuario, hash, estado de clave, rol, correo y columnas de seguridad. El nombre del rol no se guarda aquí: está en `Rol`.
- `Odontologo_Especialidad`: la pareja `(Id_Usuario, Id_Especialidad)` no tiene más atributos.
- `Horario_Doctor.Id_Horario →` usuario, día, hora de inicio, hora de fin y duración. El día y las horas dependen del horario, no solo del usuario (un odontólogo tiene varios bloques).
- `Especialidad.Id_Especialidad →` nombre, descripción, costo y estado.
- `Paciente.Id_Paciente →` CI/NIT, nombre, apellido y datos de contacto. `CI_NIT` es alterno.
- `Historial_Clinico.Id_Historial →` fecha, observaciones, paciente, antecedentes, alergias y medicamentos. `Id_Paciente` es alterno (un historial por paciente).
- `Cita.Id_Cita →` fecha, hora, estado, motivo, paciente, quien agenda, quien atiende, consultorio, especialidad, costo copiado, duración, cita de origen, motivo de cancelación y cita principal.
- `Consulta.Id_Consulta →` fecha, hora, diagnóstico general, cita, historial, estado y fecha de finalización. `Id_Cita` es alterno.
- `Consulta_Diagnostico.(Id_Consulta, Id_Diagnostico) →` observaciones y pieza.
- `Tratamiento.Id_Tratamiento →` nombre, descripción, costo vigente, especialidad, si pide pieza, estado y turnos sugeridos.
- `Consulta_Tratamiento.Id_Consulta_Tratamiento →` consulta, tratamiento, cantidad, costo unitario del momento, pieza, cara, estado y fecha. `Subtotal` se calcula de cantidad y costo unitario.
- `Pago.Id_Pago →` fecha, monto de ese abono, estado, método, consulta, quien cobró, saldos, y, si está anulado, motivo, usuario y fecha. `Saldo_Restante` está atado a `Saldo_Anterior - Total` por el CHECK.

### 1FN

Cada columna guarda un solo valor. No hay grupos repetidos: las especialidades del odontólogo, los diagnósticos y los tratamientos de una consulta están en tablas asociativas. `Cara` es un código de una o varias letras (O, M, D, V, L, P) controlado por `CK_CT_Cara`, no una lista de filas. La PK de `Consulta_Diagnostico` deja una sola pieza por diagnóstico y consulta; para dos piezas con el mismo diagnóstico el script usa `Observaciones`.

### 2FN

Las claves compuestas son `(Id_Usuario, Id_Especialidad)` y `(Id_Consulta, Id_Diagnostico)`. La primera no tiene atributos fuera de la clave. En la segunda, observaciones y pieza dependen de la pareja completa. El resto de las tablas usa una clave subrogada, así que no hay dependencia parcial de una parte de la PK.

### 3FN

No hay dependencia transitiva de un atributo que no es clave hacia otro que tampoco es clave:

- el nombre del rol, de la especialidad, del paciente, del método de pago y del tratamiento se obtiene por la FK, no se copia en la tabla hija;
- `Cita.Costo_Consulta` y `Consulta_Tratamiento.Costo_unitario` guardan el precio del momento de la reserva o de la atención. Si después cambia `Especialidad.Costo_Consulta` o `Tratamiento.Costo`, esas filas no se recalculan: son una foto, no el precio vigente;
- `Subtotal` no se escribe a mano: SQL Server lo mantiene como `Cantidad * Costo_unitario`;
- el total de la consulta, lo pagado, el saldo y `Estado_Cuenta` (`Pendiente`, `Parcial`, `Pagado`) viven en `vw_Cuenta_Consulta`, no en una columna que pueda quedar vieja. `Pago.Saldo_Anterior` y `Pago.Saldo_Restante` son la foto de ese abono, obligada por `CK_Pago_Saldo`.

Con eso el esquema está en 3FN. Las copias de precio y de saldo son históricas y el CHECK o la columna calculada impiden que se contradigan entre sí.

# Implementación en SQL

## Script de tablas

El DDL está en `ClinicaDental/BaseDeDatos/01_Tablas.sql`. Crea `ClinicaDB` (si ya existía, la borra), las 16 tablas, las PK, las FK, los UNIQUE, los CHECK, los DEFAULT y estos índices:

- `UQ_Cita_Medico_Horario` y `UQ_Cita_Consultorio_Horario` (únicos filtrados);
- `IX_Cita_Fecha (Fecha, Estado)`;
- `IX_Cita_Principal`, filtrado a filas con cita principal;
- `IX_CT_Consulta (Id_Consulta)`;
- `IX_Pago_Consulta (Id_Consulta, Estado)`.

Política de borrado y de actualización de las FK, tal como está escrita en el script:

| FK | ON DELETE | ON UPDATE |
|---|---|---|
| `FK_OE_Usuario`, `FK_Horario_Usuario` | CASCADE | no se declara (SQL Server usa NO ACTION) |
| las otras 21 FK | no se declara (NO ACTION) | no se declara (NO ACTION) |

`FK_OE_Usuario` y `FK_Horario_Usuario` usan `ON DELETE CASCADE`. En las demás el script deja el predeterminado de SQL Server, NO ACTION, tanto al borrar como al actualizar.

`02_ProcedimientosAlmacenados.sql` crea las vistas y los procedimientos. `04_Migracion_Iteracion3.sql` agrega, en una base ya creada, `Motivo_Anulacion`, `Id_Usuario_Anula`, `Fecha_Anulacion`, `FK_Pago_UsuAnula` y `CK_Pago_Anulacion`. `05_Fix_CambioClave.sql` vuelve a crear `vw_Usuario`, `sp_Usuario_ObtenerPorId`, `sp_Usuario_CambiarClave` y `sp_Usuario_EstablecerClaveTemporal`.

## Datos de prueba

`03_DatosIniciales.sql` carga el catálogo y los usuarios de arranque:

- 3 roles: Administrador, Secretaria, Odontologo;
- 7 especialidades, con costo de consulta;
- 27 tratamientos, con `Turnos_Sugeridos` en los de atención larga;
- 15 diagnósticos, 3 consultorios y 4 métodos de pago (Efectivo, Tarjeta, Pago QR, Transferencia);
- el usuario `admin` (clave temporal) y tres usuarios de prueba con clave activa.

`06_DatosDemo.sql` corre después, en **una transacción**. Si ya existe `dra.roca`, no cambia nada. No borra filas previas. Inserta, contando las filas de sus tablas temporales:

| Qué carga | Filas |
|---|---|
| Usuarios nuevos | 5 |
| Especialidades de esos odontólogos | 11 |
| Bloques de `Horario_Doctor` | 34 |
| Pacientes | 25 |
| Citas (incluidos turnos adicionales) | 90 |
| Consultas | 33 |
| Diagnósticos de consulta | 39 |
| Tratamientos aplicados | 50 |
| Pagos (incluidos anulados, con motivo, usuario y fecha) | 39 |

Las fechas del script van del 16 de noviembre al 7 de diciembre de 2026 en el pasado, y del 8 al 12 de diciembre de 2026 en la agenda. Los montos respetan `CK_Pago_Saldo`. Los nombres, CI y correos son ficticios (`@example.com` y `@clinicasonrie.com`).

## Consultas

Las consultas de operación de la clínica están en vistas y procedimientos. Las que arman un listado del negocio, además del alta y la edición de una fila, son:

| Objeto | Qué devuelve |
|---|---|
| `sp_Cita_HorariosDisponibles` | turnos libres de un odontólogo en una fecha, descontando citas no canceladas, y los turnos adicionales consecutivos cuando se indican |
| `sp_Cita_Listar` | agenda, con filtros, desde `vw_Cita` |
| `sp_Consultorio_Disponibles` | consultorios libres en una fecha y hora |
| `sp_Odontologo_Listar` | odontólogos activos, con sus especialidades |
| `sp_Paciente_Listar` | pacientes y su saldo pendiente |
| `sp_Paciente_Historial` | consultas, diagnósticos y tratamientos anteriores del paciente |
| `sp_Cobro_ListarPendientes` | consultas finalizadas con saldo mayor que cero |
| `sp_Cuenta_Consulta` | total, pagado, saldo y estado de cuenta de una consulta |
| `sp_Paciente_EstadoCuenta` | consultas y pagos de un paciente |
| `sp_Pago_Listar` | pagos con método, quien cobró y datos de anulación (`vw_Pago`) |
| `sp_Dashboard_Resumen` | resumen del día para la pantalla de inicio, contando como cobrado solo el estado `Pagado` |

## Vistas

Hay cuatro vistas en `02_ProcedimientosAlmacenados.sql`:

| Vista | Para qué sirve |
|---|---|
| `vw_Usuario` | usuario con el nombre de su rol y la lista de especialidades |
| `vw_Cita` | cita con paciente, odontólogo, quien registró, consultorio, especialidad, turnos adicionales, hora de fin, consulta y saldo |
| `vw_Cuenta_Consulta` | por consulta: monto de la cita, suma de subtotales, total, pagado (solo estado `Pagado`), saldo, cantidad de pagos, cantidad de anulados y estado de cuenta |
| `vw_Pago` | pago con método, quien cobró, quien anuló, paciente, odontólogo, especialidad y la cuenta de su consulta |

`05_Fix_CambioClave.sql` vuelve a crear `vw_Usuario` con la misma definición, para una base que se hubiera quedado atrás.

## Procedimientos almacenados, transacciones y seguridad

La aplicación solo entra a la base por procedimientos (`ClinicaDental.Datos`). `02_ProcedimientosAlmacenados.sql` deja **65 procedimientos** (hay un `CREATE OR ALTER` vacío de `sp_Cita_AgregarTurnoAdicional` para que `sp_Cita_Insertar` compile, y más abajo la definición real lo reemplaza).

| Grupo | Procedimientos |
|---|---|
| Rol | `sp_Rol_Listar` |
| Usuario y clave | `sp_Usuario_ObtenerParaLogin`, `sp_Usuario_RegistrarIntentoFallido`, `sp_Usuario_RegistrarAcceso`, `sp_Usuario_Listar`, `sp_Usuario_ObtenerPorId`, `sp_Usuario_ObtenerPorEmail`, `sp_Usuario_ObtenerPorToken`, `sp_Usuario_AsignarEspecialidades`, `sp_Usuario_Insertar`, `sp_Usuario_Actualizar`, `sp_Usuario_CambiarClave`, `sp_Usuario_EstablecerClaveTemporal`, `sp_Usuario_GuardarToken` |
| Catálogos | `sp_Especialidad_Listar`, `sp_Especialidad_ObtenerPorId`, `sp_Especialidad_Guardar`, `sp_Tratamiento_Listar`, `sp_Tratamiento_ObtenerPorId`, `sp_Tratamiento_Guardar`, `sp_Consultorio_Listar`, `sp_Consultorio_ObtenerPorId`, `sp_Consultorio_Guardar`, `sp_Consultorio_Disponibles`, `sp_MetodoPago_Listar`, `sp_MetodoPago_ObtenerPorId`, `sp_MetodoPago_Guardar`, `sp_Diagnostico_Listar`, `sp_Diagnostico_Guardar`, `sp_Horario_Listar`, `sp_Horario_ObtenerPorId`, `sp_Horario_Guardar`, `sp_Horario_Eliminar`, `sp_Odontologo_Listar` |
| Paciente | `sp_Paciente_Listar`, `sp_Paciente_ObtenerPorId`, `sp_Paciente_Insertar`, `sp_Paciente_Actualizar`, `sp_Paciente_Historial`, `sp_Paciente_EstadoCuenta` |
| Cita | `sp_Cita_HorariosDisponibles`, `sp_Cita_Insertar`, `sp_Cita_AgregarTurnoAdicional`, `sp_Cita_Listar`, `sp_Cita_ObtenerPorId`, `sp_Cita_Cancelar`, `sp_Cita_MarcarNoAsistio`, `sp_Cita_Reprogramar` |
| Consulta | `sp_Consulta_Iniciar`, `sp_Consulta_ObtenerPorId`, `sp_Consulta_GuardarDiagnosticoGeneral`, `sp_ConsultaTratamiento_Agregar`, `sp_ConsultaTratamiento_Eliminar`, `sp_ConsultaTratamiento_Listar`, `sp_ConsultaDiagnostico_Agregar`, `sp_ConsultaDiagnostico_Eliminar`, `sp_ConsultaDiagnostico_Listar`, `sp_Consulta_Finalizar` |
| Cobro | `sp_Cobro_ListarPendientes`, `sp_Cuenta_Consulta`, `sp_Pago_Registrar`, `sp_Pago_Anular`, `sp_Pago_ObtenerPorId`, `sp_Pago_Listar`, `sp_Dashboard_Resumen` |

Doce de esos procedimientos abren `BEGIN TRAN` (con `SET XACT_ABORT ON`): `sp_Usuario_Insertar`, `sp_Usuario_Actualizar`, `sp_Paciente_Insertar`, `sp_Paciente_Actualizar`, `sp_Cita_Insertar`, `sp_Cita_AgregarTurnoAdicional`, `sp_Cita_Cancelar`, `sp_Cita_MarcarNoAsistio`, `sp_Cita_Reprogramar`, `sp_Consulta_Finalizar`, `sp_Pago_Registrar` y `sp_Pago_Anular`. `sp_Cita_Insertar` guarda la cita y sus turnos adicionales juntos: si un turno no entra, no queda nada. `sp_Pago_Registrar` y `sp_Pago_Anular` bloquean la consulta (`UPDLOCK`, `HOLDLOCK`) para no cobrar y anular el mismo saldo a la vez. `06_DatosDemo.sql` también carga todo en una transacción.

Seguridad, tomada de `01_Tablas.sql` y de `ClinicaDental.Negocio/Seguridad.cs` y `Servicios.cs`:

- `Usuario.Clave` guarda un hash **PBKDF2-SHA256**, 100.000 iteraciones y sal de 16 bytes. El formato es `PBKDF2-sha256$100000$<sal>$<hash>`. La comparación usa tiempo fijo.
- `PoliticaClave` exige, sobre la clave que escribe la persona: 8 caracteres o más, mayúscula, minúscula, número, carácter especial, sin espacios y distinta del nombre de usuario.
- A los 5 intentos fallidos (`MaxIntentos`) `sp_Usuario_RegistrarIntentoFallido` deja `Estado_Clave = Bloqueada`.
- Una clave `Temporal` obliga a cambiarla al entrar. El enlace de recuperación guarda el SHA-256 del token, dura 30 minutos (`MinutosToken`) y el procedimiento lo invalida al usarlo.
- La web autentica con cookie y `[Authorize(Roles = ...)]`. Anular un pago, además, lo rechaza `sp_Pago_Anular` si el usuario no es Administrador o Secretaria activo.

## Instalación

Hace falta **SQL Server Express** (2019 o 2022 sirven), SSMS o `sqlcmd`, y el **SDK de .NET 8**.

Desde la carpeta del repositorio, con SSMS conectado a `localhost\SQLEXPRESS` (abrir el archivo y F5), o con `sqlcmd`:

1. `ClinicaDental/BaseDeDatos/01_Tablas.sql` — crea `ClinicaDB`. Si ya existía, la borra.
2. `ClinicaDental/BaseDeDatos/02_ProcedimientosAlmacenados.sql`
3. `ClinicaDental/BaseDeDatos/03_DatosIniciales.sql`
4. `ClinicaDental/BaseDeDatos/04_Migracion_Iteracion3.sql` — en una base recién creada por el paso 1 las columnas ya existen y el script no las vuelve a agregar. Está para una base anterior que se quiera conservar; en ese caso se ejecuta y después se vuelve a correr el paso 2.
5. `ClinicaDental/BaseDeDatos/05_Fix_CambioClave.sql` — vuelve a crear los cuatro objetos del cambio de contraseña. En una base nueva es redundante con el paso 2. Sirve si una base ya creada falla al guardar el cambio de clave.
6. `ClinicaDental/BaseDeDatos/06_DatosDemo.sql`

Cadena de la aplicación, en `ClinicaDental/ClinicaDental.Web/appsettings.json`:

```
Server=localhost\SQLEXPRESS;Database=ClinicaDB;Trusted_Connection=True;TrustServerCertificate=True;
```

El correo se configura en la misma sección `Smtp`, con los placeholders `TU_CORREO@gmail.com` y `TU_CONTRASENA_DE_APLICACION`. Los pasos están en `ClinicaDental/README.md`.

Para levantar la web, desde la carpeta del repositorio:

```
dotnet run --project ClinicaDental/ClinicaDental.Web
```

El perfil `http` abre http://localhost:5287 (`Properties/launchSettings.json`). En Visual Studio: abrir `ClinicaDental/ClinicaDental.sln`, proyecto de inicio `ClinicaDental.Web`, F5.

## Usuarios de prueba

Están escritos en los propios scripts. En la base solo se guarda el hash.

De `03_DatosIniciales.sql`:

| Rol | Usuario | Contraseña | Estado_Clave |
|---|---|---|---|
| Administrador | `admin` | `Admin#2026` | Temporal (obliga a cambiarla) |
| Administrador | `admin.prueba` | `AdminPrueba#2026` | Activa |
| Secretaria | `secretaria.prueba` | `Secretaria#2026` | Activa |
| Odontologo | `odontologo.prueba` | `Odontologo#2026` | Activa. Especialidades: Odontología General, Operatoria Dental y Endodoncia. Horario de lunes a sábado, 08:00–12:00 y 14:00–18:00, turnos de 20 minutos |

De `06_DatosDemo.sql` (Estado_Clave = Activa):

| Rol | Usuario | Contraseña | Especialidades |
|---|---|---|---|
| Odontologo | `dra.roca` | `Roca#Demo2026` | Odontología General, Periodoncia, Estética Dental |
| Odontologo | `dr.justiniano` | `Justiniano#Demo2026` | Endodoncia, Operatoria Dental, Cirugía Oral |
| Odontologo | `dra.vaca` | `Vaca#Demo2026` | Odontopediatría, Odontología General |
| Odontologo | `dr.parada` | `Parada#Demo2026` | Cirugía Oral, Endodoncia, Estética Dental |
| Secretaria | `lucia.franco` | `Franco#Demo2026` | — |

