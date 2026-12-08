# Clínica Dental Sonríe: sistema web de gestión

Es un sistema web en **C# / ASP.NET Core MVC (.NET 8)** con **SQL Server**, hecho para una clínica odontológica. Cubre:
- login con roles y contraseña temporal enviada por correo;
- citas en turnos de **20 minutos** según los horarios de cada odontólogo, con **turnos adicionales** para consultas largas;
- atención con **odontograma interactivo** (numeración FDI) y prefactura en vivo;
- cobro de la consulta y de los tratamientos, **total o parcial**, con recibo por pago y **estado de cuenta** del paciente;
- **anulación de pagos** (con motivo, sin borrarlos) por la secretaria o el administrador.

## Arquitectura (3 capas + MVC)
```
ClinicaDental.sln
├── ClinicaDental.Entidades   → clases del modelo (Usuario, Paciente, Cita, Consulta, Pago...)
├── ClinicaDental.Datos       → acceso a datos con ADO.NET (Microsoft.Data.SqlClient); SOLO llama procedimientos almacenados
├── ClinicaDental.Negocio     → reglas de negocio: validaciones, política y hash de contraseñas (PBKDF2), envío de correos (IEmailService)
├── ClinicaDental.Web         → capa de presentación MVC: Controllers + Views (Razor, Bootstrap 5), autenticación por cookies con roles
├── docs                      → diagrama ER (notación Chen) y diccionario: `ClinicaDB_nuevo.drawio` y los PNG exportados
└── BaseDeDatos               → 01_Tablas.sql, 02_ProcedimientosAlmacenados.sql, 03_DatosIniciales.sql, 04_Migracion_Iteracion3.sql (solo para bases ya creadas), 05_Fix_CambioClave.sql (solo si el cambio de contraseña falla en una base ya creada), 06_DatosDemo.sql (datos ficticios de la presentación), CAMBIOS_BD.md, original/ClinicaDB_original_Daniel.sql
```
Flujo: **Vista → Controlador (Web) → BLL (Negocio) → DAL (Datos) → Procedimiento almacenado (SQL Server)**.

## Modelo de datos

`ClinicaDB` tiene **16 tablas**, definidas en `BaseDeDatos/01_Tablas.sql` (esa es la fuente de verdad; el diagrama se contrastó contra ese script):

Rol, Usuario, Horario_Doctor, Especialidad, Odontologo_Especialidad, Paciente, Historial_Clinico, Consultorio, Cita, Consulta, Diagnostico, Consulta_Diagnostico, Tratamiento, Consulta_Tratamiento, Metodo_Pago y Pago.

Relaciones del modelo actual:

- **Usuario–Especialidad** es N:N, por `Odontologo_Especialidad`.
- **Cita** exige una **Especialidad** (`Id_Especialidad` obligatorio). El costo de esa consulta se copia en `Cita.Costo_Consulta` al reservar.
- **Especialidad** ofrece **Tratamiento** (cada tratamiento pertenece a una especialidad).
- **Cita → Cita** con dos significados: `Id_Cita_Origen` (reprogramación) e `Id_Cita_Principal` (turno adicional de 20 minutos).
- **Usuario** cobra el pago (`Id_Usuario_Cobro`) y lo anula (`Id_Usuario_Anula`).
- **Pago** liquida **Consulta** en 1:N: una consulta admite varios abonos. El saldo y el estado (Pendiente / Parcial / Pagado) los calcula la vista `vw_Cuenta_Consulta`; los pagos anulados no suman.

![Diagrama entidad-relación de ClinicaDB](docs/ClinicaDB_nuevo.png)

El diccionario de columnas está en [docs/ClinicaDB_nuevo_diccionario.png](docs/ClinicaDB_nuevo_diccionario.png) y el archivo editable en [docs/ClinicaDB_nuevo.drawio](docs/ClinicaDB_nuevo.drawio). El documento del curso, con el esquema, la normalización y la instalación, está en [Proyecto/README.md](../Proyecto/README.md).

## Requisitos
- **Visual Studio 2022** (17.8 o más nuevo, con la carga de trabajo "Desarrollo de ASP.NET y web") **o** VS Code con la extensión C# Dev Kit.
- **SDK de .NET 8** (viene con VS 2022; si no, se descarga de https://dotnet.microsoft.com/download/dotnet/8.0).
- **SQL Server** 2019/2022 (la edición Express sirve) y **SSMS**.

## Pasos para ejecutarlo
1. **Base de datos:** abrí SSMS, conectate a tu servidor (por ejemplo `localhost\SQLEXPRESS`) y ejecutá **en este orden** (abrir el archivo → F5):
   1. `BaseDeDatos/01_Tablas.sql` (crea ClinicaDB; si ya existía, la borra y la vuelve a crear)
   2. `BaseDeDatos/02_ProcedimientosAlmacenados.sql`
   3. `BaseDeDatos/03_DatosIniciales.sql`
   4. `BaseDeDatos/06_DatosDemo.sql` (pacientes, citas, consultas y pagos de la demostración; es idempotente y no borra lo que ya exista)

   `04_Migracion_Iteracion3.sql` y `05_Fix_CambioClave.sql` no forman parte de una base nueva: `01` y `02` ya traen la anulación de pagos y los procedimientos del cambio de clave. Úsalos solo si la base ya existía:
   - conservar datos de una versión anterior: `04_Migracion_Iteracion3.sql` y después otra vez `02_ProcedimientosAlmacenados.sql`;
   - la pantalla de cambio de contraseña falla con un error de base de datos: `05_Fix_CambioClave.sql` (vuelve a crear los 4 objetos de ese flujo y no toca datos).
2. **Cadena de conexión:** en `ClinicaDental.Web/appsettings.json`, poné la de tu servidor:
   ```json
   "ClinicaDB": "Server=localhost\\SQLEXPRESS;Database=ClinicaDB;Trusted_Connection=True;TrustServerCertificate=True;"
   ```
   Si usás usuario de SQL Server: `Server=localhost;Database=ClinicaDB;User Id=sa;Password=TU_CLAVE;TrustServerCertificate=True;`
3. **Correo (Gmail):** el sistema manda la contraseña temporal y el enlace de recuperación por correo. Todo se configura en **`ClinicaDental.Web/appsettings.json`**, sección **`"Smtp"`**:
   1. En tu cuenta de Google activá la **verificación en 2 pasos**.
   2. Entrá a https://myaccount.google.com/apppasswords y creá una **contraseña de aplicación** (16 letras). Esa va en `"Clave"`, **no** tu contraseña normal de Gmail.
   3. Reemplazá los valores marcados así:
   ```json
   "Smtp": {
     "Host": "smtp.gmail.com",
     "Puerto": 587,
     "UsarSsl": true,
     "Usuario": "TU_CORREO@gmail.com",
     "Clave": "TU_CONTRASEÑA_DE_APLICACION_16_LETRAS_SIN_ESPACIOS",
     "Remitente": "TU_CORREO@gmail.com",
     "NombreRemitente": "Clínica Dental Sonríe",
     "CarpetaPruebas": "",
     "MostrarClaveSiFallaCorreo": false
   }
   ```
   - **`"CarpetaPruebas"`** es la llave que activa o apaga el **modo pruebas**. Con una carpeta (ej. `"CorreosPrueba"`) los correos **no se envían**: se guardan como archivos `.eml` en esa carpeta. **Vacía (`""`) = se envían de verdad por Gmail.**
   - `"MostrarClaveSiFallaCorreo"`: si es `true` y el correo falla, el sistema le muestra la clave temporal al administrador en pantalla (útil mientras desarrollás). En producción ponelo en `false`.
   - Recomendación: no subas tu contraseña de aplicación a GitHub. Podés ponerla en `appsettings.Development.json` (mismo bloque `"Smtp"`) o en *User Secrets* de Visual Studio (clic derecho en el proyecto Web → *Administrar secretos de usuario*).
4. **Ejecutar:**
   - Visual Studio: abrí `ClinicaDental.sln`, dejá **ClinicaDental.Web** como proyecto de inicio y presioná F5.
   - Consola o VS Code: `dotnet run --project ClinicaDental.Web` y abrí http://localhost:5287
5. **Primer ingreso:** usuario **`admin`**, contraseña temporal **`Admin#2026`**. El sistema obliga a cambiarla al entrar. Después, en *Usuarios*, cambiá el correo del admin por uno real para poder usar "¿Olvidó su contraseña?".

## Usuarios de prueba
`03_DatosIniciales.sql` crea además estos usuarios **listos para usar** (Estado_Clave = *Activa*: entran directo, sin cambio obligatorio de contraseña):

| Rol | Usuario | Contraseña | Notas |
|---|---|---|---|
| Administrador | `admin.prueba` | `AdminPrueba#2026` | acceso total (también anula pagos) |
| Secretaria | `secretaria.prueba` | `Secretaria#2026` | pacientes, citas, cobros (anula pagos) |
| Odontólogo | `odontologo.prueba` | `Odontologo#2026` | especialidades: Odontología General, Operatoria Dental y Endodoncia · horario lunes a sábado 08:00–12:00 y 14:00–18:00, turnos de 20 min |

El `admin` original (`Admin#2026`, temporal) se mantiene. **Los usuarios de prueba son solo para pruebas:** en producción desactivalos (*Usuarios → Editar → Inactivo*) o borrá ese bloque del script.

`06_DatosDemo.sql` agrega estos usuarios, también con Estado_Clave = *Activa*. Si `dra.roca` ya existe, el script no hace nada.

| Rol | Usuario | Contraseña | Especialidades |
|---|---|---|---|
| Odontólogo | `dra.roca` | `Roca#Demo2026` | Odontología General, Periodoncia, Estética Dental |
| Odontólogo | `dr.justiniano` | `Justiniano#Demo2026` | Endodoncia, Operatoria Dental, Cirugía Oral |
| Odontólogo | `dra.vaca` | `Vaca#Demo2026` | Odontopediatría, Odontología General |
| Odontólogo | `dr.parada` | `Parada#Demo2026` | Cirugía Oral, Endodoncia, Estética Dental |
| Secretaria | `lucia.franco` | `Franco#Demo2026` | — |

## Roles
| Rol | Qué puede hacer |
|---|---|
| **Administrador** | Todo lo de Secretaría, más el ABM de usuarios (con clave temporal por correo y restablecer clave), especialidades (con costo de consulta), tratamientos (con costo), horarios de odontólogos, consultorios, diagnósticos y métodos de pago. |
| **Secretaria** | Registrar y editar pacientes (el historial clínico se crea solo). Reservar citas: especialidad → odontólogo → (tratamiento previsto y **turnos adicionales**) → fecha → **solo turnos libres** → consultorio libre; si el paciente tiene deuda aparece un aviso con su saldo. Agregar turnos adicionales a una cita, reprogramar, cancelar (con motivo) y marcar "No asistió". Agenda con filtros. **Cobros**: consultas con saldo, pago **total o parcial** con su método, recibo por pago y **estado de cuenta** de cada paciente, y **anular pagos** con motivo. |
| **Odontologo** | Su agenda del día → iniciar la consulta → **odontograma**: clic en una pieza (y en sus caras) → elegir el tratamiento del catálogo según la especialidad → se suma a la prefactura en vivo. También registra el diagnóstico general y diagnósticos por pieza, ve el historial del paciente con su odontograma histórico y **finaliza la consulta**; entonces la cita pasa a *Finalizada* y queda para cobro en Secretaría. Si la atención necesita más tiempo, agrega **turnos adicionales** desde su agenda o desde la consulta (botón *Más tiempo*). |

## Reglas principales
- **Contraseñas:** se guardan con hash PBKDF2-SHA256 y sal. La política exige 8 caracteres o más, mayúscula, minúscula, número y carácter especial, sin espacios y distinta al usuario.
  - Una clave **Temporal** obliga a cambiarla en el primer ingreso.
  - **5 intentos fallidos** → la cuenta queda *Bloqueada*. Se desbloquea con "Olvidé mi contraseña" o con el botón "Restablecer contraseña" del administrador.
- **Recuperación:** "¿Olvidó su contraseña?" → se escribe el correo registrado → llega un enlace que **vence en 30 minutos** y **sirve una sola vez** → se crea la nueva contraseña.
- **Citas:** los turnos salen del horario del odontólogo (ej. 08:00-12:00 en turnos de **20 min** = 12 turnos), menos las citas ya tomadas y los consultorios ocupados. No se puede reservar dos veces el mismo horario: lo impiden la pantalla, el procedimiento almacenado y un índice único en la base.
- **Turnos adicionales (consultas largas):** a una cita se le pueden agregar de 1 a 6 turnos de 20 min **seguidos**, con un motivo (ej. "Tiempo adicional por endodoncia"). Cada turno queda registrado como **parte de la cita original** (`Cita.Id_Cita_Principal`), ocupa la agenda del odontólogo y el consultorio (nadie más puede reservar ahí), aparece en las agendas como *"Turno adicional de cita #X"*, **se cancela junto con la cita original** (y se mueve con ella si se reprograma), **no genera consulta ni cobro propio** (la consulta se cobra una sola vez). Cada tratamiento puede tener *Turnos sugeridos* (ej. endodoncia multirradicular = 2) y al elegirlo como "tratamiento previsto" la reserva propone esos turnos.
- **Tratamientos:** el precio se carga en el mismo formulario al **crear** o **editar** el tratamiento (obligatorio, de Bs 0 a Bs 100,000, igual que el CHECK `CK_Tratamiento_Costo`).
- **Cobro:** no se cobra al reservar. Al terminar la atención el total es **la consulta** (el costo de la especialidad, guardado en la cita) **+ los tratamientos** realizados (cada uno con el precio del momento, en Bs).
  - Se puede pagar **todo o una parte** (pago parcial). Cada pago guarda saldo anterior, monto y saldo restante; **no puede superar el saldo** (lo controlan la pantalla, la capa de negocio y el procedimiento almacenado).
  - Estado de cuenta de cada consulta: **Pendiente** (sin pagos) → **Parcial** → **Pagado**.
  - **Anular un pago** (Administrador y Secretaria, botón *Anular* en el recibo, el estado de cuenta, la pantalla de cobro y *Pagos registrados*): se pide el **motivo** (obligatorio, mínimo 5 caracteres) y una confirmación. El pago **no se borra**: queda *Anulado* con el motivo, quién lo anuló y la fecha, tachado en los historiales y con sello "ANULADO" en el recibo. Deja de contar como pagado, así que el **saldo pendiente y el estado de la consulta se recalculan** (si se anulan todos los pagos vuelve a *Pendiente*) y se puede volver a cobrar. Un pago ya anulado no se puede anular otra vez, y el odontólogo no puede anular pagos.
  - *Pacientes → Estado de cuenta* muestra cada consulta (total, pagado, saldo), cada pago (fecha, método, monto, quién cobró) y el **saldo pendiente total**; desde ahí se cobra cualquier saldo. El saldo pendiente también se ve en la lista/búsqueda de pacientes y como aviso al reservar una cita nueva.
- Estados de la cita: **Pendiente → Finalizada**, o **Cancelada** / **No asistió**.

## Odontograma (FDI)
- Permanentes: 11-18, 21-28 (arriba) y 31-38, 41-48 (abajo). Temporales: 51-55, 61-65, 71-75 y 81-85 (botón "Temporal (niños)").
- Caras: **O** oclusal/incisal (centro), **V** vestibular, **L** lingual / **P** palatino, **M** mesial y **D** distal.
- Colores: azul = trabajo de esta consulta, verde = trabajos anteriores y una X roja = extracción.

## Capturas
En la carpeta `capturas/` están las pantallas de la prueba completa: login, cambio obligatorio de clave, usuarios, horarios, reservar cita, agenda, odontograma, cobro, recibo e historial. Las nuevas de esta versión:
`22_reserva_turnos_adicionales`, `23_agenda_turno_adicional`, `24_consulta_mas_tiempo`, `25_recibo_pago_parcial`, `26_estado_cuenta_parcial`, `27_aviso_deuda_al_reservar`, `28_estado_cuenta_pagado` y `29_admin_nuevo_tratamiento_precio`.
Anulación de pagos: `30_estado_cuenta_pago_anulado`, `31_modal_anular_pago`, `32_estado_cuenta_todo_anulado`, `33_recibo_modal_anular`, `34_recibo_anulado`, `35_pagos_con_anulados` y `36_estado_cuenta_final_con_anulados`.
