# Cambios respecto a tu script original

Base: `BaseDeDatos/original/ClinicaDB_original_Daniel.sql` (tu script, sin tocar).
El `01_Tablas.sql` actual **parte de tu script**: mismos nombres de base, tablas, columnas, tipos (`NVARCHAR`), restricciones con nombre (`PK_`, `FK_`, `UQ_`, `CK_`, `DF_`) y CHECKs. Todo lo que agregué está marcado en el código con `-- NUEVO` y todo lo que de tu script tuve que modificar con `-- CAMBIO`.

Verificado automáticamente en una base nueva: **las 13 tablas y todas tus columnas existen, y 80 de las 81 restricciones con nombre de tu script siguen iguales**. La única que ya no está es `UQ_Pago_Consulta`, quitada a propósito para los pagos parciales (fila 7). Solo son 7 los puntos en que algo tuyo cambia (sección 1); lo demás son agregados (secciones 2, 4 y 5).

## 1. Lo que cambié de TU script (y por qué era necesario)

| # | Qué había en tu script | Qué hay ahora | Por qué |
|---|---|---|---|
| 1 | `CREATE DATABASE ClinicaDB;` seguido de `USE ClinicaDB;` | Agregué `GO` entre los dos | Sin el `GO` el `USE` falla porque la base aún no existe en ese lote. |
| 2 | `Usuario.Clave` con `CK_Usuario_Clave` (complejidad) | **Mismo tipo, mismo CHECK**; ahora guarda el **hash** (`PBKDF2-sha256$100000$<sal>$<hash>`), nunca texto plano | El hash se diseñó con ese formato para que siempre cumpla tu CHECK (tiene mayúsculas, minúsculas, dígitos, `$` y no tiene espacios). La complejidad de la clave que escribe la persona (8+ caracteres, mayúscula, minúscula, número, especial, sin espacios, distinta al usuario) la valida la capa de negocio (`PoliticaClave`), porque un CHECK no puede validar una clave ya convertida en hash. |
| 3 | `Cita`: estados `Pendiente / Confirmada / Atendida / Cancelada / No asistió` | `Pendiente / Finalizada / Cancelada / No asistió` (mismo `CK_Cita_Estado`, otro listado) | Es lo que pediste en el chat (Pendiente, Finalizado/Concluido, Cancelado). `Finalizada` reemplaza a `Atendida`, y quité `Confirmada` porque no hay paso de confirmación. Conservé `No asistió`. Si prefieres tus 5 estados originales, basta cambiar el CHECK y el texto en los SP; avísame. |
| 4 | `Cita`: `UQ_Cita_Medico_Horario (Id_Usuario_Atiende, Fecha, Hora)` y `UQ_Cita_Consultorio_Horario (Id_Consultorio, Fecha, Hora)` como `UNIQUE` | Mismos nombres, pero como **índices únicos filtrados** `WHERE Estado <> N'Cancelada'` | Con el UNIQUE normal, una cita cancelada seguía ocupando el horario para siempre y no se podía volver a reservar ni reprogramar a esa hora. Con el filtro sigue sin haber doble reserva, pero las canceladas liberan el turno. |
| 5 | `Consulta.Diagnostico_general NOT NULL` y `CK_Consulta_Diagnostico` (mín. 5 caracteres) | Columna **NULL** y el CHECK se exige solo cuando `Estado = 'Finalizada'` (`Estado = 'En curso' OR LEN(...) >= 5`) | El odontólogo abre la consulta antes de tener el diagnóstico (durante la atención carga diagnósticos, tratamientos y odontograma). Al **finalizar** se exige el mismo mínimo de 5 caracteres que ya tenías. |
| 6 | `Consulta_Tratamiento`: PK `(Id_Consulta, Id_Tratamiento)` | PK `Id_Consulta_Tratamiento` (IDENTITY). Conservé tus columnas `Cantidad`, `Costo_unitario`, `Subtotal` (calculada) y todos tus CHECK/FK | Con tu PK compuesta no se puede aplicar el **mismo tratamiento a dos piezas** en una consulta (ej. dos resinas en las piezas 16 y 26), que es justo lo que hace el odontograma. |
| 7 | `Pago`: `CONSTRAINT UQ_Pago_Consulta UNIQUE (Id_Consulta)` (un solo pago por consulta, relación 1:1) | **Se quitó** y se reemplazó por el índice normal `IX_Pago_Consulta`. Ahora una consulta puede tener **varios pagos** (1:N). Tus columnas y CHECK de `Pago` siguen iguales; `Total` ahora es el monto de **ese** pago | Pediste que **el cobro pueda ser parcial** (varios tratamientos = monto alto). Con el UNIQUE era imposible registrar un segundo pago para la misma consulta. Para que no se pueda pagar de más, cada pago guarda `Saldo_Anterior` y `Saldo_Restante` con `CK_Pago_Saldo` (restante = anterior − pago, nunca negativo), y el SP `sp_Pago_Registrar` bloquea la consulta y rechaza montos mayores al saldo. |

Además, por una restricción tuya (no por un cambio de tu script) los **datos iniciales** usan el método de pago `Pago QR` y no `QR`: tu `CK_MetodoPago_Nombre` exige 3 o más caracteres.

Qué no toqué: `Rol`, `Consultorio` (incluido `Estado` Disponible/Ocupado/Mantenimiento/Inactivo), `Diagnostico`, `Metodo_Pago` y las demás restricciones de `Usuario`, `Paciente`, `Cita` (horario 07:00–21:00, motivo mín. 5, etc.), `Tratamiento`, `Consulta_Diagnostico` (conservé tu PK compuesta `(Id_Consulta, Id_Diagnostico)`), y `Pago` (`Fecha_pago`, `Total`, `Estado` Pendiente/Pagado/Anulado/Reembolsado, `Observaciones`, `Id_Metodo_Pago`, `Id_Consulta`; todo menos `UQ_Pago_Consulta`, ver fila 7).

Una consecuencia de conservar la PK de `Consulta_Diagnostico`: el mismo diagnóstico no se puede registrar dos veces en una misma consulta (el sistema avisa con un mensaje). Para dos piezas con el mismo diagnóstico se usa `Observaciones`.

## 2. Lo que agregué sobre tu esquema

### Tablas nuevas
| Tabla | Para qué |
|---|---|
| **Especialidad** | Especialidades de la clínica con `Costo_Consulta` y `Estado`. Datos iniciales: Odontología General, Operatoria Dental, Endodoncia, Periodoncia, Odontopediatría, Cirugía Oral y Estética Dental. |
| **Odontologo_Especialidad** | Relación N:N: un odontólogo puede tener varias especialidades. |
| **Horario_Doctor** | Horario de trabajo del odontólogo (`Dia_Semana` 1=lunes … 7=domingo, `Hora_Inicio`, `Hora_Fin`, `Duracion_Turno`). Con esto se calculan los turnos libres. CHECK de jornada 07:00–21:00. |

### Columnas nuevas en tablas tuyas
| Tabla | Columnas | Motivo |
|---|---|---|
| Usuario | `Email` (único, con CHECK), `Estado` (Activo/Inactivo), `Intentos_Fallidos`, `Token_Recuperacion`, `Token_Expiracion`, `Fecha_Creacion`, `Ultimo_Acceso` | Envío de clave temporal y recuperación por correo, bloqueo tras 5 intentos (usa tu `Estado_Clave = 'Bloqueada'`), desactivar usuarios sin borrarlos. El token se guarda como SHA-256, vence en 30 min y es de un solo uso. |
| Paciente | `Fecha_Nacimiento`, `Sexo`, `Direccion`, `Fecha_Registro` | Datos del paciente de tu Avance.md. Tus `Telefono`, `Email` y `CI_NIT` y sus CHECK quedaron igual. |
| Historial_Clinico | `Antecedentes`, `Alergias`, `Medicamentos` | Ficha clínica básica visible en la consulta. |
| Cita | `Id_Especialidad`, `Costo_Consulta`, `Duracion_Min`, `Id_Cita_Origen`, `Motivo_Cancelacion` (+ `IX_Cita_Fecha`) | Especialidad y precio de la consulta copiado al reservar (no cambia si luego sube), duración del turno, reprogramación (la cita original queda Cancelada y apunta a la nueva) y motivo de cancelación. |
| Consulta | `Estado` (En curso/Finalizada), `Fecha_Finalizacion` | Flujo de atención. |
| Tratamiento | `Id_Especialidad`, `Requiere_Pieza`, `Estado` | Filtrar por especialidad, saber si pide pieza dental y desactivar sin borrar. |
| Consulta_Diagnostico | `Pieza_Dental` (+ `CK_CD_Pieza`) | Diagnóstico por pieza (NULL = general). |
| Consulta_Tratamiento | `Pieza_Dental`, `Cara`, `Estado`, `Fecha_Registro` (+ `IX_CT_Consulta`) | Odontograma FDI con caras O/M/D/V/L/P. |
| Pago | `Id_Usuario_Cobro`, `Saldo_Anterior`, `Saldo_Restante` (+ `CK_Pago_Saldo`, `IX_Pago_Consulta`) | Quién cobró y el saldo antes/después de cada pago (pagos parciales). *En la versión anterior estaban `Monto_Consulta`/`Monto_Tratamientos` con `CK_Pago_Desglose`; eran agregados míos y los quité porque con pagos parciales el desglose pertenece a la consulta, no a cada pago: ahora lo calcula la vista `vw_Cuenta_Consulta`.* |
| Cita | `Id_Cita_Principal` (+ `FK_Cita_Principal`, `CK_Cita_TurnoAdicional`, `IX_Cita_Principal`) | Turnos adicionales (ver sección 4). |
| Tratamiento | `Turnos_Sugeridos` (+ `CK_Tratamiento_Turnos`, 0 a 6) | Turnos extra que se sugieren al reservar (ver sección 4). |

## 3. Qué se actualizó en el sistema por esto
- **Scripts**: `01_Tablas.sql`, `02_ProcedimientosAlmacenados.sql` (usan tus nombres: `Diagnostico_general`, `Fecha_pago`, `Total`, `Costo_unitario`, `Horario_Doctor`, `Estado_Clave`, etc.) y `03_DatosIniciales.sql` (hash nuevo del administrador, `Pago QR`). Los tres se ejecutan en orden sobre una base nueva y se pueden repetir (el 01 recrea `ClinicaDB`).
- **Validaciones de la capa de negocio y de los formularios** alineadas con tus CHECK, para dar mensajes claros en lugar de un error de SQL: nombre/apellido solo letras (2–50), usuario 4–30 caracteres sin espacios, CI/NIT 5–15 caracteres, teléfono 7–15 dígitos (puede empezar con `+`), motivo de la cita mínimo 5 caracteres, diagnóstico general mínimo 5 al finalizar.
- **C#**: `Pago.Monto` → `Pago.Total`; eliminar un diagnóstico de la consulta ahora usa la clave `(Id_Consulta, Id_Diagnostico)`; el formato del hash pasó a `PBKDF2-sha256$...`; en Consultorios se puede elegir el estado `Ocupado`.

## 4. Iteración 2: turnos de 20 min, turnos adicionales y pagos parciales

Todo esto está marcado como `-- NUEVO (iteración 2)` o `-- CAMBIO (iteración 2)` en `01_Tablas.sql`.

### Turnos de 20 minutos
- `Horario_Doctor.Duracion_Turno` y `Cita.Duracion_Min` tienen ahora **DEFAULT 20** (antes 30). El CHECK `CK_Horario_Duracion` (10 a 240) no cambia, así que el administrador puede seguir usando otra duración si quiere.
- El formulario de horarios propone 20 min. En el odontólogo de prueba, lunes a sábado de 08:00 a 12:00 y de 14:00 a 18:00 dan 12 + 12 turnos por día.

### Turnos adicionales (consultas largas)
- **NUEVO `Cita.Id_Cita_Principal`** (FK a la misma tabla `Cita`). Si tiene valor, esa fila **no es una cita nueva**: es un **turno adicional** que pertenece a la cita original.
  - Su `Motivo` guarda el motivo del tiempo extra (ej. "Tiempo adicional por endodoncia"); tu `CK_Cita_Motivo` (mínimo 5 caracteres) aplica igual.
  - No usé `Id_Cita_Origen` porque ya significa "reprograma" (de tu diagrama ER). Mezclar los dos significados haría ambiguas las consultas.
- Por qué es una fila de `Cita` y no una tabla aparte: así los **mismos índices únicos** `UQ_Cita_Medico_Horario` / `UQ_Cita_Consultorio_Horario` y las validaciones de cruce de horarios protegen también los turnos adicionales. Nadie puede reservar encima de ellos, ni el odontólogo ni el consultorio.
- **NUEVO `CK_Cita_TurnoAdicional`:** un turno adicional tiene `Costo_Consulta = 0` (la consulta se cobra una sola vez, en la cita original) y no puede apuntar a sí mismo.
- Reglas en los procedimientos almacenados:
  - **`sp_Cita_AgregarTurnoAdicional`** (nuevo) agrega de 1 a 6 turnos **seguidos**, empezando donde termina la cita (o su último turno adicional), con el mismo odontólogo, consultorio y paciente. Solo funciona sobre una cita *Pendiente* o en atención, y hay como máximo 6 por cita. Lo usan la secretaria (Agenda → botón ➕) y el odontólogo (Mi agenda → "Necesito más tiempo", o en la consulta → "Más tiempo").
  - **`sp_Cita_Insertar`** acepta `@Turnos_Adicionales`, así que la reserva con turnos extra se guarda en **una sola transacción**: si un turno extra no entra, no se guarda nada.
  - **`sp_Cita_HorariosDisponibles`** acepta `@Turnos_Adicionales` y solo ofrece horas donde también están libres los turnos siguientes.
  - **`sp_Cita_Cancelar`** cancela la cita original **junto con** sus turnos adicionales (motivo "Cancelado junto con la cita #X: …"). Un turno adicional también se puede cancelar solo.
  - **`sp_Cita_Reprogramar`** mueve los turnos adicionales con la cita. **`sp_Cita_MarcarNoAsistio`** y **`sp_Consulta_Finalizar`** actualizan también sus turnos adicionales.
  - **`sp_Consulta_Iniciar`** rechaza iniciar una consulta desde un turno adicional, así que **no se crea consulta ni cobro propio**.
- **NUEVO `Tratamiento.Turnos_Sugeridos`** (0 a 6): por ejemplo, endodoncia uni = 1, bi/multirradicular = 2, retratamiento = 3. Al reservar, si se elige el "tratamiento previsto", la pantalla propone esos turnos.

### Pagos parciales y estado de cuenta
- `Pago` pasa de 1:1 a **1:N** con `Consulta` (fila 7 de la sección 1).
- **NUEVA vista `vw_Cuenta_Consulta`:** para cada consulta calcula `Total` (costo de la cita + suma de subtotales de tratamientos), `Pagado` (suma de pagos en estado *Pagado*), `Saldo` y **`Estado_Cuenta`**: *Pendiente* (sin pagos), *Parcial* o *Pagado*. No lo guardé en una columna para que nunca quede desactualizado.
- **NUEVA vista `vw_Pago`** y **NUEVO SP `sp_Paciente_EstadoCuenta`:** cada consulta con su total, pagado, saldo y estado, más cada pago (fecha, método, monto, quién cobró, saldo anterior y restante).
- `sp_Pago_Registrar` recibe `@Monto`. Rechaza montos ≤ 0 y **montos mayores al saldo**, y guarda `Saldo_Anterior` y `Saldo_Restante`.
- `sp_Cobro_ListarPendientes` lista las consultas finalizadas con **saldo > 0**. `sp_Paciente_Listar` devuelve el **`Saldo_Pendiente`** de cada paciente.

### Tratamientos: precio al crear
- El formulario de **nuevo** y de **editar** tratamiento tiene el campo **Precio (Bs)**: obligatorio, de 0 a 100,000, igual que tu `CK_Tratamiento_Costo`.
- La capa de negocio y `sp_Tratamiento_Guardar` repiten esa validación con un mensaje claro.

### Datos iniciales
- `03_DatosIniciales.sql` carga los `Turnos_Sugeridos` de los tratamientos largos y crea los **usuarios de prueba** con `Estado_Clave = 'Activa'`:
  - `admin.prueba` / `AdminPrueba#2026`
  - `secretaria.prueba` / `Secretaria#2026`
  - `odontologo.prueba` / `Odontologo#2026`: especialidades General, Operatoria y Endodoncia; horario lunes a sábado con turnos de 20 min.
- El `admin` / `Admin#2026` temporal no cambia.

## 5. Iteración 3: anular pagos

Todo está marcado como `-- NUEVO (iteración 3)` en `01_Tablas.sql` y `02_ProcedimientosAlmacenados.sql`. **Tus columnas y restricciones de `Pago` no cambian**: tu CHECK `CK_Pago_Estado` ya admitía el valor `'Anulado'` y ahora se usa.

### Columnas nuevas en `Pago` (todas NULL: solo se llenan al anular)
| Columna | Tipo | Para qué |
|---|---|---|
| `Motivo_Anulacion` | NVARCHAR(300) NULL | Por qué se anuló (obligatorio al anular, mínimo 5 caracteres) |
| `Id_Usuario_Anula` | INT NULL, FK `FK_Pago_UsuAnula` → `Usuario` | Quién anuló |
| `Fecha_Anulacion` | DATETIME2(0) NULL | Cuándo se anuló |

- **NUEVO `CK_Pago_Anulacion`:** si `Estado = 'Anulado'`, motivo (≥ 5 caracteres), usuario y fecha son obligatorios; si no está anulado, los tres campos deben estar vacíos. Así la base de datos impide un "Anulado" sin responsable.
- **El pago nunca se borra.** Se queda en la tabla con su `Total`, `Saldo_Anterior` y `Saldo_Restante` originales (son el registro de lo que se emitió en el recibo).

### Cómo se recalcula el saldo
- `vw_Cuenta_Consulta` **solo suma los pagos con `Estado = 'Pagado'`**. Al anular un pago deja de sumar y, sin tocar nada más, `Pagado`, `Saldo` y `Estado_Cuenta` (*Pagado* / *Parcial* / *Pendiente*) se recalculan, y con ellos el saldo de las listas de pacientes, los cobros pendientes, el estado de cuenta y el aviso al reservar. Si se anulan todos los pagos la consulta vuelve a *Pendiente*.
- La vista tiene una columna nueva `Num_Anulados`. `Num_Pagos` cuenta solo los vigentes.
- `vw_Pago` agrega `Motivo_Anulacion`, `Fecha_Anulacion` y `Anulado_Por` (nombre del usuario).
- `Saldo_Anterior` / `Saldo_Restante` de un pago son una **foto del momento en que se cobró**. Si después se anula un pago anterior, esas fotos no se reescriben (siguen siendo lo que dice el recibo impreso); el saldo real y actual siempre sale de `vw_Cuenta_Consulta` y se muestra en el recibo anulado y en el estado de cuenta.
- `sp_Dashboard_Resumen` ("Cobrado hoy") ya sumaba solo `Estado = 'Pagado'`, así que los anulados no cuentan.

### Procedimiento nuevo `sp_Pago_Anular (@Id_Pago, @Motivo, @Id_Usuario_Anula)`
- Solo **Administrador** o **Secretaria** activos (se valida en el procedimiento, no solo en la pantalla; el odontólogo recibe el error 50163 aunque lo llame directo).
- Rechaza: motivo vacío o menor a 5 caracteres (50160), pago inexistente (50161), **pago ya anulado (50162)** y pagos que no estén en `Pagado` (50164).
- Bloquea la consulta con la misma llave que `sp_Pago_Registrar` (UPDLOCK/HOLDLOCK): no se puede cobrar y anular a la vez sobre el mismo saldo.
- Después de anular, **se puede volver a cobrar** con `sp_Pago_Registrar`: como el saldo se recalculó, el nuevo pago no supera nada.

### Para una base ya creada
- **Base nueva:** ejecuta los tres scripts como siempre (`01_Tablas.sql` ya trae las columnas).
- **Base existente con datos:** ejecuta `04_Migracion_Iteracion3.sql` (agrega las 3 columnas, la FK y el CHECK con `IF ... IS NULL`, se puede repetir sin problema) y luego `02_ProcedimientosAlmacenados.sql`. No borra ningún dato.

### En el sistema
- Botón **Anular** (con ventana para escribir el motivo y un diálogo de confirmación) en el **recibo**, el **estado de cuenta**, la pantalla de **cobro** y *Pagos registrados*. Solo Administrador y Secretaria; el odontólogo no entra a esas pantallas.
- Los pagos anulados se ven **tachados**, con la etiqueta **Anulado**, el motivo, quién y cuándo; el recibo muestra el aviso, el sello ANULADO y el encabezado "RECIBO ANULADO". "Pagos registrados" no los suma en el total cobrado.

## 6. Preguntas abiertas para ti
1. ¿Quieres volver a tus 5 estados de cita (con `Confirmada`/`Atendida`) en lugar de los 4 del chat?
2. ¿La consulta tiene un costo por especialidad (como está ahora) o un monto único?
3. ~~¿Se admiten pagos parciales?~~ Respondido: sí. Ver sección 4.
4. ~~¿Hace falta anular un pago mal registrado?~~ Respondido: sí. Ver sección 5.
5. ¿Se usa `Reembolsado`? Tu CHECK lo admite, pero no hay pantalla: hoy un pago devuelto al paciente se registra anulándolo con el motivo.
