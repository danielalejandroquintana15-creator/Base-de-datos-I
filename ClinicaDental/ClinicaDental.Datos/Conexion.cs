using System.Data;
using System.Reflection;
using Microsoft.Data.SqlClient;

namespace ClinicaDental.Datos;

/// <summary>
/// Acceso a datos con ADO.NET. Todas las operaciones llaman a procedimientos almacenados
/// (CommandType.StoredProcedure); no hay SQL embebido en la aplicación.
/// </summary>
public class Conexion
{
    private readonly string _cadena;
    public Conexion(string cadenaConexion) => _cadena = cadenaConexion;

    private SqlCommand CrearComando(SqlConnection cn, string sp, object? parametros)
    {
        var cmd = new SqlCommand(sp, cn) { CommandType = CommandType.StoredProcedure, CommandTimeout = 30 };
        if (parametros != null)
        {
            foreach (var p in parametros.GetType().GetProperties())
            {
                var valor = p.GetValue(parametros);
                if (valor is TimeSpan ts)
                    cmd.Parameters.Add(new SqlParameter("@" + p.Name, SqlDbType.Time) { Value = ts });
                else if (valor is DateOnly d)
                    cmd.Parameters.Add(new SqlParameter("@" + p.Name, SqlDbType.Date) { Value = d.ToDateTime(TimeOnly.MinValue) });
                else
                    cmd.Parameters.AddWithValue("@" + p.Name, valor ?? DBNull.Value);
            }
        }
        return cmd;
    }

    public List<T> Listar<T>(string sp, object? parametros = null) where T : new()
    {
        using var cn = new SqlConnection(_cadena);
        using var cmd = CrearComando(cn, sp, parametros);
        cn.Open();
        using var dr = cmd.ExecuteReader();
        return Mapear<T>(dr);
    }

    public T? Obtener<T>(string sp, object? parametros = null) where T : class, new()
        => Listar<T>(sp, parametros).FirstOrDefault();

    /// <summary>Ejecuta un SP que devuelve varios conjuntos de resultados.</summary>
    public void LeerVarios(string sp, object? parametros, Action<SqlDataReader> lector)
    {
        using var cn = new SqlConnection(_cadena);
        using var cmd = CrearComando(cn, sp, parametros);
        cn.Open();
        using var dr = cmd.ExecuteReader();
        lector(dr);
    }

    public object? Escalar(string sp, object? parametros = null)
    {
        using var cn = new SqlConnection(_cadena);
        using var cmd = CrearComando(cn, sp, parametros);
        cn.Open();
        var r = cmd.ExecuteScalar();
        return r == DBNull.Value ? null : r;
    }

    public int EscalarEntero(string sp, object? parametros = null)
        => Convert.ToInt32(Escalar(sp, parametros) ?? 0);

    public void Ejecutar(string sp, object? parametros = null)
    {
        using var cn = new SqlConnection(_cadena);
        using var cmd = CrearComando(cn, sp, parametros);
        cn.Open();
        cmd.ExecuteNonQuery();
    }

    /// <summary>Convierte las filas del DataReader en objetos (columna = propiedad con el mismo nombre).</summary>
    public static List<T> Mapear<T>(SqlDataReader dr) where T : new()
    {
        var lista = new List<T>();
        var props = typeof(T).GetProperties(BindingFlags.Public | BindingFlags.Instance)
                             .Where(p => p.CanWrite)
                             .ToDictionary(p => p.Name, StringComparer.OrdinalIgnoreCase);
        var columnas = Enumerable.Range(0, dr.FieldCount)
                                 .Select(i => (i, prop: props.GetValueOrDefault(dr.GetName(i))))
                                 .Where(x => x.prop != null).ToList();
        while (dr.Read())
        {
            var obj = new T();
            foreach (var (i, prop) in columnas)
            {
                if (dr.IsDBNull(i)) continue;
                var valor = dr.GetValue(i);
                var tipo = Nullable.GetUnderlyingType(prop!.PropertyType) ?? prop.PropertyType;
                if (tipo == typeof(TimeSpan) && valor is TimeSpan) { prop.SetValue(obj, valor); continue; }
                prop.SetValue(obj, Convert.ChangeType(valor, tipo));
            }
            lista.Add(obj);
        }
        return lista;
    }
}

/// <summary>Error de negocio lanzado desde un SP con THROW 50000+.</summary>
public static class ErroresSql
{
    public static bool EsErrorDeNegocio(SqlException ex) => ex.Number >= 50000;

    public static string Traducir(SqlException ex)
    {
        // Si el SP lanzó un THROW de negocio (aunque venga anidado en otro SP), se muestra solo ese mensaje.
        foreach (SqlError e in ex.Errors)
            if (e.Number >= 50000) return e.Message;
        return ex.Number switch
        {
            2627 or 2601 => "Ya existe un registro con esos datos (valor duplicado o el horario acaba de ser ocupado).",
            547 => "La operación viola una restricción de la base de datos (datos relacionados o valor no permitido).",
            _ => "Error de base de datos: " + ex.Message
        };
    }
}
