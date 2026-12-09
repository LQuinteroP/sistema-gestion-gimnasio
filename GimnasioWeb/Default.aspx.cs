using System;
using System.Data;
using System.Web.UI;

public partial class _Default : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        try
        {
            DataTable dt = Db.Consultar(
                "SELECT (SELECT COUNT(*) FROM socio WHERE estatus='ACTIVO') AS socios, " +
                "(SELECT COUNT(*) FROM membresia WHERE estatus='VIGENTE') AS membresias, " +
                "(SELECT COUNT(*) FROM horario_clase) AS horarios, " +
                "(SELECT ISNULL(SUM(monto),0) FROM pago WHERE YEAR(fecha_pago)=YEAR(GETDATE()) " +
                " AND MONTH(fecha_pago)=MONTH(GETDATE())) AS ingresos");
            DataRow r = dt.Rows[0];
            lblSocios.Text = Convert.ToString(r["socios"]);
            lblMembresias.Text = Convert.ToString(r["membresias"]);
            lblHorarios.Text = Convert.ToString(r["horarios"]);
            lblIngresos.Text = Convert.ToDecimal(r["ingresos"]).ToString("C");
        }
        catch (Exception ex)
        {
            lblMensaje.Text = Server.HtmlEncode(Db.MensajeError(ex));
            lblMensaje.CssClass = "msg mal";
        }
    }
}
