using System.Security.Cryptography;
using System.Text;

namespace ClinicaDental.Negocio;

/// <summary>
/// Hash de contraseñas con PBKDF2 (SHA-256, 100.000 iteraciones, sal aleatoria de 16 bytes).
/// Formato guardado en Usuario.Clave:  PBKDF2-sha256$100000$&lt;sal base64&gt;$&lt;hash base64&gt;
/// (el prefijo incluye mayúsculas, minúsculas, dígitos y "$", así que siempre cumple el CK_Usuario_Clave del script original)
/// </summary>
public static class HashClave
{
    private const int Iteraciones = 100_000;
    private const int TamSal = 16;
    private const int TamHash = 32;

    public static string Generar(string clave)
    {
        var sal = RandomNumberGenerator.GetBytes(TamSal);
        var hash = Rfc2898DeriveBytes.Pbkdf2(clave, sal, Iteraciones, HashAlgorithmName.SHA256, TamHash);
        return $"PBKDF2-sha256${Iteraciones}${Convert.ToBase64String(sal)}${Convert.ToBase64String(hash)}";
    }

    public static bool Verificar(string clave, string guardado)
    {
        try
        {
            var partes = guardado.Split('$');
            if (partes.Length != 4 || partes[0] != "PBKDF2-sha256") return false;
            var iter = int.Parse(partes[1]);
            var sal = Convert.FromBase64String(partes[2]);
            var esperado = Convert.FromBase64String(partes[3]);
            var hash = Rfc2898DeriveBytes.Pbkdf2(clave, sal, iter, HashAlgorithmName.SHA256, esperado.Length);
            return CryptographicOperations.FixedTimeEquals(hash, esperado);
        }
        catch { return false; }
    }

    /// <summary>SHA-256 en hexadecimal (para guardar tokens de recuperación sin texto plano).</summary>
    public static string Sha256(string texto)
        => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(texto)));
}

/// <summary>
/// Reglas de complejidad de la contraseña (antes eran un CHECK sobre Clave en la tabla Usuario;
/// como ahora se guarda un hash, la validación se hace aquí, en la capa de negocio).
/// </summary>
public static class PoliticaClave
{
    public const string Descripcion = "Mínimo 8 caracteres, con al menos una mayúscula, una minúscula, un número y un carácter especial, sin espacios y distinta al nombre de usuario.";

    public static List<string> Validar(string? clave, string nombreUsuario)
    {
        var errores = new List<string>();
        clave ??= "";
        if (clave.Length < 8) errores.Add("Debe tener al menos 8 caracteres.");
        if (!clave.Any(char.IsUpper)) errores.Add("Debe tener al menos una letra mayúscula.");
        if (!clave.Any(char.IsLower)) errores.Add("Debe tener al menos una letra minúscula.");
        if (!clave.Any(char.IsDigit)) errores.Add("Debe tener al menos un número.");
        if (!clave.Any(c => !char.IsLetterOrDigit(c) && !char.IsWhiteSpace(c))) errores.Add("Debe tener al menos un carácter especial (ej. # $ % & @ !).");
        if (clave.Any(char.IsWhiteSpace)) errores.Add("No debe contener espacios.");
        if (!string.IsNullOrEmpty(nombreUsuario) && clave.Equals(nombreUsuario, StringComparison.OrdinalIgnoreCase))
            errores.Add("No puede ser igual al nombre de usuario.");
        return errores;
    }

    /// <summary>Genera una contraseña temporal aleatoria que cumple la política.</summary>
    public static string GenerarTemporal(int largo = 10)
    {
        const string may = "ABCDEFGHJKLMNPQRSTUVWXYZ", min = "abcdefghijkmnpqrstuvwxyz", num = "23456789", esp = "#$%&@!*?";
        var todos = may + min + num + esp;
        var chars = new List<char>
        {
            may[RandomNumberGenerator.GetInt32(may.Length)], min[RandomNumberGenerator.GetInt32(min.Length)],
            num[RandomNumberGenerator.GetInt32(num.Length)], esp[RandomNumberGenerator.GetInt32(esp.Length)]
        };
        while (chars.Count < largo) chars.Add(todos[RandomNumberGenerator.GetInt32(todos.Length)]);
        return new string(chars.OrderBy(_ => RandomNumberGenerator.GetInt32(1000)).ToArray());
    }

    public static string GenerarToken()
        => Convert.ToBase64String(RandomNumberGenerator.GetBytes(32)).Replace('+', '-').Replace('/', '_').TrimEnd('=');
}
