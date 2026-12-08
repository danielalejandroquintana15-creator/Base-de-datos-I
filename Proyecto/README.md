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


# Casos de uso

El sistema tiene tres roles: **Administrador**, **Secretaria** y **Odontologo** (así está escrito en la tabla `Rol`; en pantalla el tercer rol se muestra como Odontologo). El menú lateral se divide en tres bloques: **Odontólogo** (solo el odontólogo), **Secretaría** (secretaria y administrador) y **Administración** (solo el administrador).

El administrador usa, además de sus paneles, todos los de secretaría: pacientes, citas, cobros y anulación de pagos. La atención clínica (agenda del día, consulta y odontograma) es solo del odontólogo, y cada acción comprueba que la cita sea suya.

Una contraseña en estado `Temporal` o `Expirada` deja al usuario únicamente en *Cambiar contraseña* hasta que defina una nueva.

## Permisos por rol

| Panel | Administrador | Secretaria | Odontologo |
|---|:-:|:-:|:-:|
| Inicio (resumen del día). El odontólogo entra directo a *Mi agenda* | ✔ | ✔ | — |
| Mi agenda | — | — | ✔ |
| Consulta con odontograma | — | — | ✔ (solo sus citas) |
| Pacientes: listado e historial | ✔ | ✔ | ✔ (solo lectura) |
| Registrar o editar paciente | ✔ | ✔ | — |
| Estado de cuenta del paciente | ✔ | ✔ | — |
| Reservar cita y agenda de citas | ✔ | ✔ | — |
| Cobros: pendientes, cobrar, recibo, pagos y anular | ✔ | ✔ | — |
| Usuarios | ✔ | — | — |
| Especialidades | ✔ | — | — |
| Tratamientos | ✔ | — | — |
| Horarios | ✔ | — | — |
| Consultorios | ✔ | — | — |
| Diagnósticos (catálogo) | ✔ | — | — |
| Métodos de pago | ✔ | — | — |
| Cambiar contraseña y salir | ✔ | ✔ | ✔ |
| Login, olvidé mi contraseña, restablecer y acceso denegado | público | público | público |

## Comunes

Estas pantallas las usan los tres roles. El ingreso, la recuperación y el acceso denegado están abiertos sin sesión.

### CU-C01 — Iniciar sesión

Cualquier usuario registrado entra con su nombre de usuario o su correo y su contraseña.

1. Abrir `/Cuenta/Login`.
2. Escribir usuario y contraseña.
3. El sistema valida el hash PBKDF2, registra el acceso y abre *Inicio* (administrador y secretaria) o *Mi agenda* (odontólogo).
4. Si la contraseña es temporal, abre *Cambiar contraseña*.

Un usuario inactivo no ingresa: «El usuario está inactivo. Comuníquese con el administrador.» Una contraseña incorrecta indica cuántos intentos quedan. Si el usuario no existe, el mensaje es el mismo que el de contraseña incorrecta.

![Pantalla de inicio de sesión](../ClinicaDental/docs/casos_uso/publico_01_login.png)

![Mensaje cuando el usuario o la contraseña no coinciden](../ClinicaDental/docs/casos_uso/publico_02_login_error.png)

### CU-C02 — Bloqueo de cuenta por intentos fallidos

El login frena los intentos repetidos de adivinar la contraseña.

1. Se escribe mal la contraseña.
2. Cada fallo suma `Intentos_Fallidos` y muestra «Le quedan N intento(s)».
3. Al quinto fallo la cuenta pasa a `Estado_Clave = Bloqueada`.
4. Un ingreso posterior, aunque la clave sea la correcta, informa que la cuenta está bloqueada.
5. Se desbloquea con «¿Olvidó su contraseña?» o cuando el administrador restablece la contraseña.

El máximo es 5 intentos. Una clave temporal nueva o un cambio de contraseña dejan los intentos en 0.

![Aviso de intentos restantes](../ClinicaDental/docs/casos_uso/publico_04_intentos_restantes.png)

![Cuenta bloqueada](../ClinicaDental/docs/casos_uso/publico_05_cuenta_bloqueada.png)

### CU-C03 — Cambio obligatorio de contraseña temporal

La primera vez que un usuario entra con la clave temporal (cuenta nueva o contraseña restablecida por el administrador), el sistema le pide definir la suya.

1. Ingresar con la clave temporal recibida por correo.
2. Se abre *Cambiar contraseña* con el aviso de que está usando una contraseña temporal.
3. Escribir la clave actual, la nueva y su confirmación.
4. Si cumple la política, se guarda, el estado pasa a `Activa` y se entra a *Inicio*.

La nueva contraseña tiene como mínimo 8 caracteres, una mayúscula, una minúscula, un número y un carácter especial, sin espacios y distinta del nombre de usuario. La nueva y la confirmación coinciden, y la clave actual tiene que ser la correcta. Hasta cambiarla no se puede usar el resto del sistema.

![Cambio obligatorio de la contraseña temporal](../ClinicaDental/docs/casos_uso/publico_06_cambio_clave_obligatorio.png)

![Rechazo de una contraseña que no cumple la política](../ClinicaDental/docs/casos_uso/publico_07_clave_debil_rechazada.png)

![Inicio después de cambiar la contraseña](../ClinicaDental/docs/casos_uso/publico_08_clave_cambiada_inicio.png)

### CU-C04 — Recuperar contraseña por correo

Quien no tiene sesión puede recuperar el acceso con el correo registrado.

1. En el login, pulsar «¿Olvidó su contraseña?».
2. Escribir el correo registrado.
3. El sistema responde siempre con un mensaje neutro («Si el correo está registrado, recibirá un enlace…») y envía un enlace con token.
4. Abrir `/Cuenta/Restablecer?token=…`.
5. Escribir y confirmar la nueva contraseña.
6. Vuelve al login con el mensaje de éxito.

El token vale 30 minutos. Un enlace inválido o vencido vuelve a la pantalla para pedir otro. La nueva contraseña cumple la misma política del cambio obligatorio. Al restablecer se limpian el bloqueo y el token.

![Formulario de recuperación](../ClinicaDental/docs/casos_uso/publico_03_olvide_clave.png)

![Aviso de que se envió el enlace si el correo existe](../ClinicaDental/docs/casos_uso/publico_10_recuperacion_enviada.png)

![Nueva contraseña a partir del enlace](../ClinicaDental/docs/casos_uso/publico_11_restablecer_con_enlace.png)

### CU-C05 — Cambiar contraseña

Con la sesión abierta, administrador, secretaria y odontólogo cambian su contraseña desde el menú.

1. Menú lateral → *Cambiar contraseña*.
2. Escribir la clave actual, la nueva y la confirmación.
3. Guardar.

Rigen las mismas reglas del cambio obligatorio.

![Cambio voluntario de contraseña](../ClinicaDental/docs/casos_uso/publico_12_cambiar_clave_voluntario.png)

### CU-C06 — Acceso denegado por rol

Si secretaria u odontólogo abren una URL de otro rol, el sistema muestra «Acceso denegado — Su rol no tiene permiso para esta página.» Por ejemplo, secretaria en `/Usuarios` u odontólogo en `/Cobros`.

![Acceso denegado para un rol sin permiso](../ClinicaDental/docs/casos_uso/publico_09_acceso_denegado.png)

![Odontólogo al abrir un panel que no le corresponde](../ClinicaDental/docs/casos_uso/odontologo_11_acceso_denegado.png)

## Administrador

Estos paneles son solo de administración. El administrador, además, tiene todos los paneles de secretaría (CU-S01 a CU-S17), incluida la anulación de pagos. Esas pantallas se describen en la sección Secretaria y no se repiten aquí.

### CU-A01 — Ver el panel de inicio

Resumen del día, la misma pantalla que ve la secretaria.

Muestra cuatro indicadores: *Citas de hoy* (pendientes y finalizadas), *Por cobrar* (consultas con saldo y monto; enlaza a Cobros), *Cobrado hoy* y *Pacientes registrados*. Debajo, la tabla «Citas de hoy» con hora, paciente, odontólogo, especialidad, consultorio y estado. Atajos: *Nuevo paciente* y *Reservar cita*.

![Inicio del administrador](../ClinicaDental/docs/casos_uso/admin_01_inicio.png)

### CU-A02 — Listar y buscar usuarios

El panel *Usuarios* lista todas las cuentas.

La tabla muestra nombre, usuario, correo, rol, especialidades (solo odontólogos), estado de la clave (`Activa`, `Temporal`, `Bloqueada`, `Expirada`), estado (`Activo`/`Inactivo`) y último acceso. Se busca por nombre, usuario o correo. Cada fila tiene *Editar* y *Restablecer contraseña*.

![Listado de usuarios](../ClinicaDental/docs/casos_uso/admin_02_usuarios.png)

### CU-A03 — Crear usuario

1. *Usuarios → Nuevo usuario*.
2. Completar nombre, apellido, nombre de usuario, correo y rol. Si el rol es Odontologo, marcar al menos una especialidad.
3. *Crear y enviar contraseña*.
4. El sistema genera una contraseña temporal aleatoria de 10 caracteres que cumple la política, guarda su hash y la envía por correo. La cuenta queda con clave `Temporal`.

El nombre de usuario tiene de 4 a 30 caracteres (letras, números, punto o guion bajo) y es único. El correo es válido y único. El rol es obligatorio. Un odontólogo tiene al menos una especialidad. El administrador no escribe ni ve esa contraseña al crearla. En desarrollo, si el correo falla y `MostrarClaveSiFallaCorreo` está activo, la clave temporal se muestra en pantalla para entregarla a mano.

![Formulario de usuario nuevo](../ClinicaDental/docs/casos_uso/admin_03_usuario_nuevo.png)

![Usuario creado](../ClinicaDental/docs/casos_uso/admin_03b_usuario_creado.png)

### CU-A04 — Editar usuario

En *Usuarios → Editar* se cambian nombre, apellido, correo, rol, estado (Activo/Inactivo) y especialidades. El nombre de usuario no se modifica. Un usuario *Inactivo* ya no puede ingresar.

![Edición de un usuario](../ClinicaDental/docs/casos_uso/admin_03c_usuario_editar.png)

### CU-A05 — Restablecer contraseña y desbloquear la cuenta

1. En *Usuarios*, la cuenta aparece con clave `Bloqueada`, o se quiere forzar un cambio.
2. Pulsar el botón de la llave (*Restablecer contraseña*) y confirmar.
3. El sistema genera una nueva clave temporal, la envía por correo y deja la clave en `Temporal` con los intentos en 0.
4. Al ingresar, la persona tiene que cambiarla.

![Usuario con la cuenta bloqueada](../ClinicaDental/docs/casos_uso/admin_04_usuario_bloqueado.png)

![Contraseña restablecida](../ClinicaDental/docs/casos_uso/admin_04b_clave_restablecida.png)

### CU-A06 — Gestionar especialidades

Listado con nombre, descripción, costo de la consulta (Bs), cantidad de odontólogos y estado. El formulario crea o edita nombre, descripción, costo de consulta y estado.

El nombre es obligatorio y único. El costo no puede ser negativo. Ese costo es el que se copia en cada cita de esa especialidad al reservarla.

![Listado de especialidades](../ClinicaDental/docs/casos_uso/admin_05_especialidades.png)

![Formulario de especialidad](../ClinicaDental/docs/casos_uso/admin_06_especialidad_form.png)

### CU-A07 — Gestionar tratamientos y precios

Listado filtrable por especialidad, con precio, si se aplica a una pieza, turnos adicionales sugeridos y estado. El formulario pide nombre, especialidad, descripción, precio (Bs 0 a 100.000, obligatorio), turnos adicionales sugeridos (0 a 6), estado y si se aplica a una pieza dental.

El nombre tiene al menos 3 caracteres y es único. La especialidad es obligatoria. Si el precio cambia, las consultas ya registradas conservan el precio del momento de la atención. Los turnos sugeridos se proponen al reservar (por ejemplo, una endodoncia puede sugerir 2).

![Listado de tratamientos](../ClinicaDental/docs/casos_uso/admin_07_tratamientos.png)

![Formulario de tratamiento](../ClinicaDental/docs/casos_uso/admin_08_tratamiento_form.png)

### CU-A08 — Gestionar horarios de odontólogos

Listado por odontólogo, con día, hora de inicio, hora de fin y duración del turno. El formulario elige odontólogo, varios días a la vez (de lunes a viernes vienen marcados), desde, hasta y duración del turno (20 minutos es el valor habitual). Los horarios se pueden eliminar.

La clínica atiende de 07:00 a 21:00. La hora de fin es mayor que la de inicio. La duración del turno va de 10 a 240 minutos y no supera el rango. El usuario tiene que ser odontólogo. Un horario no se cruza con otro del mismo odontólogo el mismo día. De estos bloques salen los turnos libres que ve la secretaria al reservar.

![Listado de horarios](../ClinicaDental/docs/casos_uso/admin_09_horarios.png)

![Formulario de horario](../ClinicaDental/docs/casos_uso/admin_10_horario_form.png)

### CU-A09 — Gestionar consultorios

Listado con nombre, descripción y estado, y formulario de alta o edición. En la base el estado puede ser Disponible, Ocupado, Mantenimiento o Inactivo.

El nombre es obligatorio y único. Al reservar solo se ofrecen consultorios disponibles y libres en ese horario.

![Listado de consultorios](../ClinicaDental/docs/casos_uso/admin_11_consultorios.png)

![Formulario de consultorio](../ClinicaDental/docs/casos_uso/admin_12_consultorio_form.png)

### CU-A10 — Gestionar el catálogo de diagnósticos

Listado de nombre y descripción, y formulario de alta o edición. El odontólogo elige de este catálogo al registrar diagnósticos en la consulta.

El nombre es obligatorio y único.

![Listado de diagnósticos](../ClinicaDental/docs/casos_uso/admin_13_diagnosticos.png)

![Formulario de diagnóstico](../ClinicaDental/docs/casos_uso/admin_14_diagnostico_form.png)

### CU-A11 — Gestionar métodos de pago

Listado de los métodos (en los datos de demostración: efectivo, tarjeta, pago QR y transferencia) con estado Activo o Inactivo, y formulario de alta o edición. Al cobrar solo aparecen los activos.

El nombre es obligatorio y único.

![Listado de métodos de pago](../ClinicaDental/docs/casos_uso/admin_15_metodos_pago.png)

![Formulario de método de pago](../ClinicaDental/docs/casos_uso/admin_16_metodo_pago_form.png)

## Secretaria

El administrador entra a estas mismas pantallas. El odontólogo solo ve el listado de pacientes y el historial, en lectura.

### CU-S01 — Ver el panel de inicio

El mismo resumen del día que el administrador: citas de hoy, por cobrar, cobrado hoy, pacientes registrados y la tabla de citas del día.

![Inicio de secretaría](../ClinicaDental/docs/casos_uso/secretaria_01_inicio.png)

### CU-S02 — Listar y buscar pacientes

Tabla con CI/NIT, paciente, edad, teléfono, correo, alergias (en rojo) y saldo pendiente (insignia «Debe Bs …»). Se busca por CI/NIT, nombre o teléfono. En cada fila: *Historial clínico*, *Editar*, *Estado de cuenta* y *Reservar cita*.

![Listado de pacientes](../ClinicaDental/docs/casos_uso/secretaria_02_pacientes.png)

![Búsqueda de pacientes](../ClinicaDental/docs/casos_uso/secretaria_02b_pacientes_busqueda.png)

### CU-S03 — Registrar y editar pacientes

1. *Pacientes → Nuevo paciente*.
2. Datos personales: CI/NIT, nombre, apellido, fecha de nacimiento, sexo, teléfono, correo y dirección. Datos clínicos: antecedentes, alergias, medicamentos y observaciones.
3. *Guardar*, o *Guardar y reservar cita* para pasar directo a la reserva.
4. Al guardar se crea el historial clínico del paciente.

El CI/NIT tiene de 5 a 15 caracteres, empieza con número y es único. Nombre y apellido tienen de 2 a 50 letras. El teléfono tiene de 7 a 15 dígitos y puede empezar con +. El correo, si se escribe, tiene formato válido. La fecha de nacimiento no es futura. Antecedentes y observaciones admiten hasta 500 caracteres; alergias y medicamentos, hasta 300.

![Formulario de paciente](../ClinicaDental/docs/casos_uso/secretaria_03_paciente_form.png)

![Paciente registrado](../ClinicaDental/docs/casos_uso/secretaria_03b_paciente_registrado.png)

### CU-S04 — Consultar el historial clínico de un paciente

Ficha con antecedentes, alergias, medicamentos y observaciones. Odontograma histórico (trabajos y extracciones; dentición permanente, temporal o ambas). Lista de consultas con diagnóstico general, diagnósticos y tratamientos por pieza y cara, con estado y subtotal. Lista de citas con estado y motivo, o motivo de cancelación. Hay botón *Imprimir*.

El odontólogo abre la misma ficha desde su menú.

![Historial clínico del paciente](../ClinicaDental/docs/casos_uso/secretaria_04_historial_paciente.png)

### CU-S05 — Reservar una cita

1. *Reservar cita*, o el botón desde un paciente.
2. Buscar al paciente por nombre o CI (autocompletado).
3. Elegir la especialidad; se muestra el costo de la consulta.
4. Elegir el odontólogo entre los que tienen esa especialidad.
5. Escribir el motivo.
6. Elegir fecha y un turno libre de 20 minutos.
7. Elegir el consultorio libre en ese horario.
8. *Reservar cita*. El resumen muestra fecha y hora de inicio y de fin.

El motivo tiene al menos 5 caracteres. No se reserva en fecha u hora pasada. El odontólogo atiende ese día y ese horario y tiene la especialidad. No puede haber choque de odontólogo, consultorio ni paciente en el mismo horario. El cobro no se hace al reservar: se hace cuando termina la atención.

![Búsqueda del paciente al reservar](../ClinicaDental/docs/casos_uso/secretaria_05_reservar_buscar_paciente.png)

![Reserva con turnos de la especialidad elegida](../ClinicaDental/docs/casos_uso/secretaria_07_reservar_turnos_adicionales.png)

### CU-S06 — Aviso de deuda al reservar

Al elegir un paciente con saldo pendiente aparece el aviso «El paciente tiene un saldo pendiente de Bs …» y el enlace *Ver estado de cuenta*. En el buscador el paciente lleva la insignia «Debe Bs …».

El aviso informa; no impide reservar.

![Paciente con deuda en el buscador de la reserva](../ClinicaDental/docs/casos_uso/secretaria_05_reservar_buscar_paciente.png)

![Aviso de saldo pendiente al reservar](../ClinicaDental/docs/casos_uso/secretaria_06_reservar_aviso_deuda.png)

### CU-S07 — Reservar con turnos adicionales

En la misma pantalla de reserva se elige un *Tratamiento previsto* (sugiere los turnos extra; por ejemplo, una endodoncia birradicular puede sugerir +2) o se escribe la cantidad en *Turnos extra* y el motivo del tiempo adicional. Solo se ofrecen horas en las que los turnos siguientes también están libres. Al reservar se crean esos turnos seguidos a la cita.

Van de 0 a 6 turnos adicionales. Si hay turnos extra, el motivo es obligatorio y tiene al menos 5 caracteres. Esos turnos bloquean la agenda y el consultorio, quedan ligados a la cita original y no se cobran aparte. La confirmación dice «Cita reservada correctamente con N turno(s) adicional(es)».

![Turnos adicionales en la reserva](../ClinicaDental/docs/casos_uso/secretaria_07_reservar_turnos_adicionales.png)

![Cita reservada con turnos adicionales](../ClinicaDental/docs/casos_uso/secretaria_08_cita_reservada.png)

### CU-S08 — Consultar la agenda de citas

*Agenda de citas* filtra por Desde, Hasta, Odontólogo, Estado y Paciente (nombre o CI). La tabla muestra fecha, hora, paciente, especialidad, odontólogo, consultorio, costo de consulta y estado (`Pendiente`, `Finalizada`, `Cancelada`, `No asistió`). Los turnos adicionales aparecen como filas ligadas a su cita. Según el estado, la fila permite agregar un turno, reprogramar, cancelar o marcar «No asistió».

![Agenda de citas](../ClinicaDental/docs/casos_uso/secretaria_09_agenda.png)

![Agenda con filtros aplicados](../ClinicaDental/docs/casos_uso/secretaria_10_agenda_filtrada.png)

### CU-S09 — Cancelar una cita

En la agenda, *Cancelar* abre una ventana con el motivo y el botón *Cancelar cita*.

Solo se cancelan citas `Pendiente` sin consulta iniciada. El motivo es obligatorio. Si la cita tiene turnos adicionales, se cancelan con ella. Un turno adicional también se puede cancelar solo.

![Ventana para cancelar una cita](../ClinicaDental/docs/casos_uso/secretaria_11_modal_cancelar.png)

### CU-S10 — Agregar un turno adicional a una cita ya reservada

En la agenda, *Agregar turno adicional* pide la cantidad (1 a 6) y el motivo, y confirma con *Agregar turno(s)*. El odontólogo puede hacer lo mismo desde la consulta.

Solo sobre la cita original, no sobre un turno adicional, y solo si está `Pendiente` o en atención. Máximo 6 turnos adicionales por cita. El motivo tiene al menos 5 caracteres. Los turnos siguientes tienen que estar libres.

![Ventana de turno adicional](../ClinicaDental/docs/casos_uso/secretaria_12_modal_turno_adicional.png)

### CU-S11 — Reprogramar una cita

En la agenda, *Reprogramar* abre la reserva con la cita actual resaltada. Paciente, especialidad y motivo quedan fijos. Se eligen odontólogo, nueva fecha, turno y consultorio, y se confirma con *Reprogramar*.

Solo citas `Pendiente`. No se reprograma a una fecha u hora pasada. Un turno adicional no se reprograma solo: se mueve la cita original y sus turnos van con ella. La cita anterior queda cancelada con el motivo de reprogramación y se crea una nueva enlazada.

![Reprogramación de una cita](../ClinicaDental/docs/casos_uso/secretaria_13_reprogramar.png)

### CU-S12 — Marcar «No asistió»

En la agenda, el botón de la persona tachada marca *No asistió* sobre una cita pendiente.

Solo citas `Pendiente` y sin consulta iniciada. Si la fila es un turno adicional, la inasistencia se marca en la cita original. El botón está en la columna de acciones de la agenda.

![Acciones de la agenda, incluido No asistió](../ClinicaDental/docs/casos_uso/secretaria_09_agenda.png)

![Agenda filtrada, con las acciones de cada cita](../ClinicaDental/docs/casos_uso/secretaria_10_agenda_filtrada.png)

### CU-S13 — Ver cobros pendientes

*Cobros* lista las consultas finalizadas que todavía tienen saldo: fecha, paciente (enlace a su estado de cuenta), odontólogo, total (consulta más tratamientos), pagado, saldo, estado (`Pendiente` o `Parcial`) y el botón *Cobrar* o *Abonar*. Se busca por paciente o CI. Arriba figura el total general por cobrar.

![Cobros pendientes](../ClinicaDental/docs/casos_uso/secretaria_14_cobros_pendientes.png)

### CU-S14 — Cobrar una consulta y emitir el recibo

1. En *Cobros*, pulsar *Cobrar* o *Abonar*.
2. La pantalla muestra la prefactura (consulta más tratamientos por pieza), el resumen de la cuenta (total, pagado, saldo) y los pagos anteriores de esa consulta.
3. El monto viene con el saldo. Se puede bajar para registrar un abono, o usar *Todo* para pagar el saldo completo.
4. Elegir el método de pago y, si hace falta, observaciones.
5. *Confirmar pago*.
6. Se abre el recibo, listo para imprimir, con lo pagado en ese recibo, el saldo anterior y el saldo pendiente.
7. Si queda saldo, la consulta sigue en *Cobros* como `Parcial` y se puede volver a abonar.

El método de pago es obligatorio y tiene que estar activo. El monto es mayor que cero, con máximo 2 decimales, y no supera el saldo pendiente. Solo se cobran consultas que el odontólogo ya finalizó. Si ya está pagada por completo, no se cobra de nuevo. El saldo se calcula en la base y la consulta se bloquea mientras se registra el pago, para que dos cobros no corran a la vez. Las observaciones admiten hasta 300 caracteres.

![Prefactura antes de cobrar](../ClinicaDental/docs/casos_uso/secretaria_15_cobrar_prefactura.png)

![Pago parcial](../ClinicaDental/docs/casos_uso/secretaria_16_cobrar_pago_parcial.png)

![Recibo de un pago parcial](../ClinicaDental/docs/casos_uso/secretaria_17_recibo_parcial.png)

![Cobro del saldo restante](../ClinicaDental/docs/casos_uso/secretaria_18_cobrar_saldo_restante.png)

![Recibo del pago que salda la consulta](../ClinicaDental/docs/casos_uso/secretaria_19_recibo_pago_total.png)

### CU-S15 — Anular un pago

1. En el recibo, en la pantalla de cobro, en el estado de cuenta o en *Pagos registrados*, pulsar *Anular pago*.
2. Escribir el motivo en la ventana.
3. *Anular pago*.
4. El recibo queda con el sello ANULADO, el motivo, quién anuló y la fecha. El saldo de la consulta se recalcula.

El pago no se borra: queda en estado `Anulado`. El motivo tiene de 5 a 300 caracteres. Un pago ya anulado no se anula otra vez. Solo se anulan pagos en estado `Pagado`. El procedimiento también comprueba que quien anula sea administrador o secretaria. Los anulados no entran en el total pagado ni en el total cobrado. El odontólogo no entra a Cobros.

![Ventana para anular un pago](../ClinicaDental/docs/casos_uso/secretaria_20_modal_anular_pago.png)

![Recibo con el sello de anulado](../ClinicaDental/docs/casos_uso/secretaria_21_recibo_anulado.png)

### CU-S16 — Consultar el estado de cuenta de un paciente

Tres totales: total de consultas, pagado y saldo pendiente. Tabla de consultas con total, pagado, saldo, estado y botón *Pagar saldo*. Historial de pagos (recibo, fecha, consulta, método, quién cobró, saldo anterior, monto, saldo restante y estado), con los anulados tachados y su motivo. Desde aquí también se anula un pago.

![Estado de cuenta del paciente](../ClinicaDental/docs/casos_uso/secretaria_22_estado_cuenta.png)

### CU-S17 — Listar los pagos registrados

*Cobros → Pagos registrados* filtra por Desde y Hasta; por defecto muestra los últimos 30 días. Cada fila tiene número de recibo, fecha, paciente, odontólogo, método, quién cobró, monto, saldo restante y estado, y abre el recibo o la anulación. El pie muestra el total cobrado en el periodo, sin los anulados.

![Pagos registrados](../ClinicaDental/docs/casos_uso/secretaria_23_pagos_registrados.png)

## Odontólogo

### CU-O01 — Ver mi agenda

Al ingresar se abre *Mi agenda* con las citas del día de ese odontólogo: hora y rango (con los turnos adicionales), paciente, CI, especialidad, consultorio, motivo y estado. Los turnos adicionales se ven como tarjetas ligadas a su cita. Se cambia de día con anterior, siguiente, *Hoy* y el selector de fecha. En cada cita: *Iniciar consulta* (o *Continuar consulta* / *Ver consulta*) e *Historial*. En una cita pendiente, el desplegable «Necesito más tiempo (+ turno)» agrega turnos adicionales.

![Agenda del odontólogo](../ClinicaDental/docs/casos_uso/odontologo_01_agenda.png)

### CU-O02 — Iniciar una consulta

En la agenda, *Iniciar consulta* sobre una cita pendiente crea la consulta en estado `En curso`, ligada al historial clínico, y abre la atención con las pestañas *Atención y odontograma* e *Historial del paciente*. Si el paciente tiene alergias, salen en una alerta roja.

Solo citas `Pendiente` asignadas a ese odontólogo. Un turno adicional no genera consulta: se atiende desde la cita original. Si la consulta ya existe, el botón la continúa.

![Consulta recién iniciada](../ClinicaDental/docs/casos_uso/odontologo_02_consulta_inicio.png)

### CU-O03 — Registrar tratamientos en el odontograma

1. Clic en una pieza (notación FDI; dentición permanente, temporal o ambas). Si hace falta, clic en una cara o marcar O, M, D, V, L y P.
2. Elegir especialidad y tratamiento (con su precio), estado (*Realizado*, *En curso* o *Recomendado*), cantidad y observaciones.
3. *Agregar a la consulta*.
4. La prefactura de la derecha se actualiza (consulta más tratamientos). Cada tratamiento se quita con la X. Un tratamiento general (limpieza, flúor) se carga con *Tratamiento general (sin pieza)*.

La pieza tiene que ser válida en FDI. Los tratamientos que piden pieza no se agregan sin ella. Las caras solo admiten O, M, D, V, L o P. La cantidad va de 1 a 100. El odontograma pinta de azul el trabajo de esta consulta, de verde los anteriores y con una X roja las extracciones. Solo se edita mientras la consulta está `En curso`.

![Selección de una pieza en el odontograma](../ClinicaDental/docs/casos_uso/odontologo_03_consulta_seleccionar_pieza.png)

![Odontograma, tratamientos y prefactura](../ClinicaDental/docs/casos_uso/odontologo_04_consulta_odontograma_prefactura.png)

### CU-O04 — Registrar diagnósticos

En la sección *Diagnóstico* de la misma consulta se escribe el diagnóstico general (se guarda mientras se escribe) y se agregan diagnósticos del catálogo, con pieza y observación opcionales. Se quitan con la X.

Un diagnóstico del catálogo no se repite en la misma consulta; para indicar más piezas se usa la observación. El diagnóstico general admite hasta 500 caracteres y, para finalizar, tiene al menos 5.

![Diagnósticos junto a la prefactura de la consulta](../ClinicaDental/docs/casos_uso/odontologo_04_consulta_odontograma_prefactura.png)

### CU-O05 — Pedir más tiempo durante la consulta

Desde la consulta, *Más tiempo*, o el desplegable «Necesito más tiempo (+ turno)» de la agenda, pide la cantidad de turnos (1 a 6) y el motivo, y confirma con *Agregar turno(s)*. Se agregan turnos de 20 minutos seguidos a la cita en curso.

Solo sobre las citas propias. Quedan como parte de la cita, bloquean su agenda y el consultorio, y no se cobran aparte. El motivo tiene al menos 5 caracteres. Máximo 6 por cita.

![Más tiempo en la consulta](../ClinicaDental/docs/casos_uso/odontologo_05_mas_tiempo.png)

### CU-O06 — Ver el historial del paciente durante la consulta

La pestaña *Historial del paciente* dentro de la consulta muestra antecedentes, medicamentos, observaciones y las consultas previas, con diagnósticos y tratamientos. Si es la primera consulta, lo indica.

![Historial dentro de la consulta](../ClinicaDental/docs/casos_uso/odontologo_06_historial_en_consulta.png)

### CU-O07 — Finalizar la consulta

*Finalizar consulta* pide confirmación. La consulta pasa a `Finalizada` y la cita también, junto con sus turnos adicionales. La agenda avisa: «Consulta finalizada. La cita pasó a Secretaría para el cobro.» A partir de ahí la consulta es de solo lectura (*Ver consulta*) y aparece en *Cobros*.

El diagnóstico general es obligatorio: mínimo 5 caracteres y máximo 500. Una consulta finalizada ya no admite cambios de tratamientos ni de diagnósticos.

![Agenda después de finalizar](../ClinicaDental/docs/casos_uso/odontologo_07_agenda_tras_finalizar.png)

![Consulta finalizada, en solo lectura](../ClinicaDental/docs/casos_uso/odontologo_08_consulta_finalizada.png)

### CU-O08 — Consultar pacientes

*Pacientes / historial* usa el mismo listado y el mismo buscador, sin *Nuevo paciente*, *Editar*, *Estado de cuenta* ni *Reservar cita*. Solo queda el botón del historial clínico.

![Pacientes en solo lectura](../ClinicaDental/docs/casos_uso/odontologo_09_pacientes_solo_lectura.png)

### CU-O09 — Consultar el historial clínico de un paciente

La misma ficha de secretaría: datos clínicos, odontograma histórico, consultas y citas.

![Historial clínico visto por el odontólogo](../ClinicaDental/docs/casos_uso/odontologo_10_historial_paciente.png)

### CU-O10 — Acceso restringido a otras áreas

Si abre Cobros, Citas, Usuarios o cualquier panel de secretaría o de administración, ve *Acceso denegado*. Tampoco abre consultas de otro odontólogo.

![Acceso denegado al odontólogo](../ClinicaDental/docs/casos_uso/odontologo_11_acceso_denegado.png)
