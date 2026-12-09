using System;
using System.Data;
using System.Drawing;
using System.Web.UI;
using System.Web.UI.DataVisualization.Charting;

// Reportes por intervalo de fechas: consulta agrupada (GROUP BY) entre dos fechas
// elegidas con controles Calendar y su gráfica con el control Chart.
public partial class Reportes_Graficas : Page
{
    static string Consulta(string reporte)
    {
        switch (reporte)
        {
            case "plan": return "SELECT t.nombre AS grupo, SUM(p.monto) AS valor FROM pago p JOIN membresia m ON m.id_membresia = p.id_membresia JOIN tipo_membresia t ON t.id_tipo_membresia = m.id_tipo_membresia WHERE CAST(p.fecha_pago AS DATE) BETWEEN @inicio AND @fin GROUP BY t.nombre ORDER BY valor DESC";
            case "metodo": return "SELECT p.metodo_pago AS grupo, SUM(p.monto) AS valor FROM pago p WHERE CAST(p.fecha_pago AS DATE) BETWEEN @inicio AND @fin GROUP BY p.metodo_pago ORDER BY valor DESC";
            case "mes": return "SELECT FORMAT(p.fecha_pago, 'yyyy-MM') AS grupo, SUM(p.monto) AS valor FROM pago p WHERE CAST(p.fecha_pago AS DATE) BETWEEN @inicio AND @fin GROUP BY FORMAT(p.fecha_pago, 'yyyy-MM') ORDER BY grupo";
            case "visitas": return "SELECT CONCAT(s.nombre, ' ', s.apellido_paterno) AS grupo, COUNT(*) AS valor FROM asistencia a JOIN socio s ON s.id_socio = a.id_socio WHERE CAST(a.fecha_entrada AS DATE) BETWEEN @inicio AND @fin GROUP BY s.id_socio, s.nombre, s.apellido_paterno ORDER BY valor DESC";
            case "clases": return "SELECT c.nombre AS grupo, COUNT(*) AS valor FROM reservacion r JOIN horario_clase h ON h.id_horario = r.id_horario JOIN clase c ON c.id_clase = h.id_clase WHERE r.fecha_clase BETWEEN @inicio AND @fin AND r.estatus <> 'CANCELADA' GROUP BY c.nombre ORDER BY valor DESC";
        }
        return null;
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        // Intervalo por defecto: del 1 de enero del año actual a hoy
        DateTime hoy = DateTime.Today;
        calInicio.SelectedDate = new DateTime(hoy.Year, 1, 1);
        calInicio.VisibleDate = calInicio.SelectedDate;
        calFin.SelectedDate = hoy;
        calFin.VisibleDate = hoy;
        MostrarRango();
        Generar();
    }

    protected void calFecha_SelectionChanged(object sender, EventArgs e) { MostrarRango(); }

    protected void btnGenerar_Click(object sender, EventArgs e) { Generar(); }

    void MostrarRango()
    {
        lblRango.Text = calInicio.SelectedDate.ToString("dd/MM/yyyy") + "  al  " + calFin.SelectedDate.ToString("dd/MM/yyyy");
    }

    void Mensaje(string texto, bool ok)
    {
        lblMensaje.Text = Server.HtmlEncode(texto);
        lblMensaje.CssClass = ok ? "msg ok" : "msg mal";
    }

    void Generar()
    {
        pnlResultado.Visible = false;
        DateTime inicio = calInicio.SelectedDate, fin = calFin.SelectedDate;
        if (inicio == DateTime.MinValue || fin == DateTime.MinValue) { Mensaje("Seleccione la fecha inicial y la fecha final.", false); return; }
        if (inicio > fin) { Mensaje("La fecha inicial no puede ser mayor que la fecha final.", false); return; }

        string reporte = ddlReporte.SelectedValue;
        bool dinero = reporte == "plan" || reporte == "metodo" || reporte == "mes";
        DataTable dt;
        try
        {
            dt = Db.Consultar(Consulta(reporte), Db.P("@inicio", inicio), Db.P("@fin", fin));
        }
        catch (Exception ex) { Mensaje(Db.MensajeError(ex), false); return; }

        if (dt.Rows.Count == 0) { Mensaje("No hay datos en el intervalo seleccionado.", false); return; }

        // Totales y porcentajes para la tabla resumen
        decimal total = 0;
        foreach (DataRow r in dt.Rows) total += Convert.ToDecimal(r["valor"]);
        dt.Columns.Add("valor_texto", typeof(string));
        dt.Columns.Add("porcentaje", typeof(decimal));
        foreach (DataRow r in dt.Rows)
        {
            decimal v = Convert.ToDecimal(r["valor"]);
            r["valor_texto"] = dinero ? v.ToString("C2") : v.ToString("N0");
            r["porcentaje"] = total == 0 ? 0 : v * 100 / total;
        }

        // Gráfica
        Series s = chGrafica.Series["Datos"];
        s.ChartType = (SeriesChartType)Enum.Parse(typeof(SeriesChartType), ddlTipo.SelectedValue);
        s.LabelFormat = dinero ? "C0" : "N0";
        bool pastel = s.ChartType == SeriesChartType.Pie;
        chGrafica.Legends["Leyenda"].Enabled = pastel;
        chGrafica.Palette = pastel ? ChartColorPalette.BrightPastel : ChartColorPalette.None;
        s.Color = pastel ? Color.Empty : ColorTranslator.FromHtml("#007ACC");
        if (s.ChartType == SeriesChartType.Line) { s.BorderWidth = 3; s.MarkerStyle = MarkerStyle.Circle; s.MarkerSize = 8; }
        chGrafica.Titles["Titulo"].Text = ddlReporte.SelectedItem.Text + "  (" + inicio.ToString("dd/MM/yyyy") + " - " + fin.ToString("dd/MM/yyyy") + ")";
        chGrafica.DataSource = dt;
        chGrafica.DataBind();

        gvResumen.DataSource = dt;
        gvResumen.DataBind();
        gvResumen.HeaderRow.Cells[0].Text = ddlReporte.SelectedValue == "mes" ? "Mes" : "Grupo";
        lblTotal.Text = "Total: " + (dinero ? total.ToString("C2") : total.ToString("N0")) + "  ·  " + dt.Rows.Count + " grupo(s)";
        pnlResultado.Visible = true;
    }
}
