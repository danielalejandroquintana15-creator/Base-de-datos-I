using System.Net;
using System.Net.Mail;

namespace ClinicaDental.Negocio;

/// <summary>Configuración SMTP (sección "Smtp" de appsettings.json).</summary>
public class SmtpConfig
{
    public string Host { get; set; } = "smtp.gmail.com";
    public int Puerto { get; set; } = 587;
    public bool UsarSsl { get; set; } = true;
    public string Usuario { get; set; } = "";
    public string Clave { get; set; } = "";
    public string Remitente { get; set; } = "";
    public string NombreRemitente { get; set; } = "Clínica Dental Sonríe";
    /// <summary>Si tiene una ruta, los correos se guardan como archivos .eml en esa carpeta en vez de enviarse (modo pruebas).</summary>
    public string? CarpetaPruebas { get; set; }
    /// <summary>Solo para desarrollo: si el correo falla, mostrar la clave temporal en pantalla al administrador.</summary>
    public bool MostrarClaveSiFallaCorreo { get; set; } = true;
}

public interface IEmailService
{
    Task EnviarAsync(string para, string asunto, string cuerpoHtml);
}

public class SmtpEmailService : IEmailService
{
    private readonly SmtpConfig _cfg;
    public SmtpEmailService(SmtpConfig cfg) => _cfg = cfg;

    public async Task EnviarAsync(string para, string asunto, string cuerpoHtml)
    {
        var remitente = string.IsNullOrWhiteSpace(_cfg.Remitente) ? (string.IsNullOrWhiteSpace(_cfg.Usuario) ? "no-responder@clinica.local" : _cfg.Usuario) : _cfg.Remitente;
        using var msg = new MailMessage
        {
            From = new MailAddress(remitente, _cfg.NombreRemitente),
            Subject = asunto,
            Body = cuerpoHtml,
            IsBodyHtml = true,
            BodyEncoding = System.Text.Encoding.UTF8,
            SubjectEncoding = System.Text.Encoding.UTF8
        };
        msg.To.Add(para);

        using var smtp = new SmtpClient();
        if (!string.IsNullOrWhiteSpace(_cfg.CarpetaPruebas))
        {
            Directory.CreateDirectory(_cfg.CarpetaPruebas);
            smtp.DeliveryMethod = SmtpDeliveryMethod.SpecifiedPickupDirectory;
            smtp.PickupDirectoryLocation = Path.GetFullPath(_cfg.CarpetaPruebas);
        }
        else
        {
            smtp.Host = _cfg.Host;
            smtp.Port = _cfg.Puerto;
            smtp.EnableSsl = _cfg.UsarSsl;
            smtp.DeliveryMethod = SmtpDeliveryMethod.Network;
            if (!string.IsNullOrWhiteSpace(_cfg.Usuario))
            {
                smtp.UseDefaultCredentials = false;
                smtp.Credentials = new NetworkCredential(_cfg.Usuario, _cfg.Clave);
            }
        }
        await smtp.SendMailAsync(msg);
    }
}

/// <summary>Plantillas HTML de los correos del sistema.</summary>
public static class PlantillasCorreo
{
    private static string Base(string titulo, string contenido) => $@"
<div style=""font-family:Segoe UI,Arial,sans-serif;max-width:560px;margin:auto;border:1px solid #e3e8ef;border-radius:10px;overflow:hidden"">
  <div style=""background:#0d6efd;color:#fff;padding:16px 20px;font-size:18px"">🦷 Clínica Dental Sonríe</div>
  <div style=""padding:20px;color:#222"">
    <h2 style=""margin-top:0;font-size:18px"">{titulo}</h2>
    {contenido}
    <p style=""color:#888;font-size:12px;margin-top:24px"">Este es un mensaje automático, por favor no responda.</p>
  </div>
</div>";

    public static string ClaveTemporal(string nombre, string usuario, string clave, string urlLogin, bool esNuevo) => Base(
        esNuevo ? "Bienvenido/a al sistema" : "Se restableció su contraseña",
        $@"<p>Hola <b>{WebUtility.HtmlEncode(nombre)}</b>,</p>
           <p>{(esNuevo ? "Se creó su cuenta en el sistema de gestión de la clínica." : "El administrador generó una nueva contraseña temporal para su cuenta.")}</p>
           <table style=""background:#f5f8fc;padding:12px;border-radius:8px"">
             <tr><td>Usuario:</td><td><b>{WebUtility.HtmlEncode(usuario)}</b></td></tr>
             <tr><td>Contraseña temporal:</td><td><b style=""font-family:monospace;font-size:16px"">{WebUtility.HtmlEncode(clave)}</b></td></tr>
           </table>
           <p>Al ingresar por primera vez el sistema le pedirá <b>cambiar la contraseña</b>.</p>
           <p><a href=""{urlLogin}"" style=""background:#0d6efd;color:#fff;padding:10px 16px;border-radius:6px;text-decoration:none"">Ingresar al sistema</a></p>");

    public static string Recuperacion(string nombre, string url, int minutos) => Base(
        "Recuperación de contraseña",
        $@"<p>Hola <b>{WebUtility.HtmlEncode(nombre)}</b>,</p>
           <p>Recibimos una solicitud para restablecer su contraseña. Haga clic en el botón (el enlace vence en {minutos} minutos):</p>
           <p><a href=""{url}"" style=""background:#0d6efd;color:#fff;padding:10px 16px;border-radius:6px;text-decoration:none"">Restablecer contraseña</a></p>
           <p style=""font-size:12px;color:#666"">Si el botón no funciona, copie este enlace: {url}</p>
           <p>Si usted no lo solicitó, ignore este correo.</p>");

    public static string ClaveCambiada(string nombre) => Base(
        "Su contraseña fue cambiada",
        $@"<p>Hola <b>{WebUtility.HtmlEncode(nombre)}</b>, le confirmamos que la contraseña de su cuenta fue cambiada correctamente.</p>
           <p>Si usted no realizó este cambio, comuníquese con el administrador.</p>");
}
