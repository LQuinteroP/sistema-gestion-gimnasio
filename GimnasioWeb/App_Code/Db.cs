using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

/// <summary>
/// Clase de acceso a datos: abre la conexión a SQL Server, ejecuta consultas
/// parametrizadas y llena controles DropDownList.
/// </summary>
public static class Db
{
    static string Cadena
    {
        get { return ConfigurationManager.ConnectionStrings["gimnasio"].ConnectionString; }
    }

    public static DataTable Consultar(string sql, params SqlParameter[] parametros)
    {
        using (SqlConnection cn = new SqlConnection(Cadena))
        using (SqlCommand cmd = new SqlCommand(sql, cn))
        {
            cmd.Parameters.AddRange(parametros);
            DataTable dt = new DataTable();
            new SqlDataAdapter(cmd).Fill(dt);
            return dt;
        }
    }

    public static int Ejecutar(string sql, params SqlParameter[] parametros)
    {
        using (SqlConnection cn = new SqlConnection(Cadena))
        using (SqlCommand cmd = new SqlCommand(sql, cn))
        {
            cmd.Parameters.AddRange(parametros);
            cn.Open();
            return cmd.ExecuteNonQuery();
        }
    }

    /// <summary>Ejecuta un procedimiento almacenado y devuelve su resultado.</summary>
    public static DataTable Procedimiento(string nombre, params SqlParameter[] parametros)
    {
        using (SqlConnection cn = new SqlConnection(Cadena))
        using (SqlCommand cmd = new SqlCommand(nombre, cn))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddRange(parametros);
            DataTable dt = new DataTable();
            new SqlDataAdapter(cmd).Fill(dt);
            return dt;
        }
    }

    public static SqlParameter P(string nombre, object valor)
    {
        return new SqlParameter(nombre, valor ?? DBNull.Value);
    }

    /// <summary>Convierte texto vacío en NULL.</summary>
    public static object Nulo(string texto)
    {
        return string.IsNullOrWhiteSpace(texto) ? (object)DBNull.Value : texto.Trim();
    }

    /// <summary>Llena un DropDownList con una consulta que devuelve las columnas id y texto.</summary>
    public static void LlenarCombo(DropDownList ddl, string sql)
    {
        ddl.Items.Clear();
        ddl.DataSource = Consultar(sql);
        ddl.DataValueField = "id";
        ddl.DataTextField = "texto";
        ddl.DataBind();
        ddl.Items.Insert(0, new ListItem("-- Seleccione --", ""));
    }

    public static void Seleccionar(DropDownList ddl, object valor)
    {
        string v = Convert.ToString(valor);
        ListItem item = ddl.Items.FindByValue(v);
        ddl.ClearSelection();
        if (item != null) item.Selected = true;
    }

    public static string Fecha(object v)
    {
        return v == null || v == DBNull.Value ? "" : Convert.ToDateTime(v).ToString("yyyy-MM-dd");
    }

    public static string FechaHora(object v)
    {
        return v == null || v == DBNull.Value ? "" : Convert.ToDateTime(v).ToString("yyyy-MM-dd'T'HH:mm");
    }

    public static string Hora(object v)
    {
        if (v == null || v == DBNull.Value) return "";
        if (v is TimeSpan) return ((TimeSpan)v).ToString(@"hh\:mm");
        return Convert.ToDateTime(v).ToString("HH:mm");
    }

    public static void PonerFecha(Calendar cal, object v)
    {
        cal.SelectedDates.Clear();
        if (v == null || v == DBNull.Value) return;
        DateTime f = Convert.ToDateTime(v);
        cal.SelectedDate = f;
        cal.VisibleDate = f;
    }

    /// <summary>Traduce los errores de SQL Server a mensajes claros para el usuario.</summary>
    public static string MensajeError(Exception ex)
    {
        SqlException sq = ex as SqlException;
        if (sq != null)
        {
            string m = sq.Message.ToUpper();
            switch (sq.Number)
            {
                case 547:
                    if (m.Contains("REFERENCE")) return "No se puede borrar ni cambiar: el registro tiene información relacionada en otras tablas.";
                    if (m.Contains("FOREIGN KEY")) return "El valor seleccionado de la llave foránea no existe.";
                    return "Algún valor no cumple las reglas de la tabla (por ejemplo, fechas u horas invertidas o cantidades negativas).";
                case 2627:
                case 2601: return "Ya existe un registro con ese valor (dato único repetido).";
                case 50001: return sq.Message; // mensajes THROW de los procedimientos
                case 241:
                case 245:
                case 8114: return "Algún dato no tiene el formato correcto (número, fecha u hora).";
                case 8152:
                case 2628: return "Algún texto es demasiado largo.";
                case -1:
                case 2:
                case 53:
                case 4060:
                case 18456: return "No hay conexión con SQL Server. Revise la cadena de conexión en Web.config (Data Source).";
            }
        }
        return "Error: " + ex.Message;
    }
}
