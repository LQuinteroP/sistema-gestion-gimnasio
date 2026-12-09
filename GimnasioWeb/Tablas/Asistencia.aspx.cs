using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta de la tabla asistencia
public partial class Tablas_Asistencia : Page
{
    const string SQL_LISTA = "SELECT a.id_asistencia AS id, (SELECT CONCAT('#',a.id_asistencia,' ',s.nombre,' ',s.apellido_paterno,' ',FORMAT(a.fecha_entrada,'dd/MM/yyyy HH:mm')) FROM socio s WHERE s.id_socio=a.id_socio) AS texto FROM asistencia a ORDER BY texto";
    const string SQL_CONSULTA = "SELECT a.id_asistencia AS [ID], CONCAT(s.nombre,' ',s.apellido_paterno) AS [Socio], FORMAT(a.fecha_entrada,'dd/MM/yyyy HH:mm') AS [Entrada], ISNULL(FORMAT(a.fecha_salida,'dd/MM/yyyy HH:mm'),'(dentro)') AS [Salida] FROM asistencia a JOIN socio s ON s.id_socio=a.id_socio";
    const string SQL_INSERT = "INSERT INTO asistencia (id_socio, fecha_entrada, fecha_salida) VALUES (@id_socio, @fecha_entrada, @fecha_salida)";
    const string SQL_UPDATE = "UPDATE asistencia SET id_socio=@id_socio, fecha_entrada=@fecha_entrada, fecha_salida=@fecha_salida WHERE id_asistencia=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de asistencia";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar asistencia";
                pnlSeleccion.Visible = true;
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                Db.LlenarCombo(ddlRegistro, SQL_LISTA);
                break;
            case "baja":
                Mensaje("La tabla Asistencias no permite borrar registros. Bitácora de accesos: no se borra.", false);
                goto default;
            default:
                lnkConsulta.CssClass = "activo";
                mvPantallas.SetActiveView(vConsulta);
                Buscar();
                break;
        }
    }

    void CargarCombos()
    {
        Db.LlenarCombo(ddlIdSocio, "SELECT id_socio AS id, CONCAT(nombre,' ',apellido_paterno,' ',ISNULL(apellido_materno,'')) AS texto FROM socio ORDER BY texto");
    }

    void Mensaje(string texto, bool ok)
    {
        lblMensaje.Text = Server.HtmlEncode(texto);
        lblMensaje.CssClass = ok ? "msg ok" : "msg mal";
    }

    // ---------------------------------------------------------------- ALTA / CAMBIO
    protected void btnGuardar_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        bool esCambio = Op == "cambio";
        if (esCambio && hfId.Value == "") { Mensaje("Primero seleccione un registro y presione Cargar datos.", false); return; }

        try
        {
            Db.Ejecutar(esCambio ? SQL_UPDATE : SQL_INSERT,
                Db.P("@id_socio", ddlIdSocio.SelectedValue),
                Db.P("@fecha_entrada", txtFechaEntrada.Text.Trim()),
                Db.P("@fecha_salida", Db.Nulo(txtFechaSalida.Text)),
                Db.P("@id", hfId.Value));
            if (esCambio)
            {
                Mensaje("Cambios guardados correctamente.", true);
                Db.LlenarCombo(ddlRegistro, SQL_LISTA);
                Db.Seleccionar(ddlRegistro, hfId.Value);
            }
            else
            {
                Mensaje("Registro dado de alta correctamente.", true);
                Limpiar();
            }
        }
        catch (Exception ex) { Mensaje(Db.MensajeError(ex), false); }
    }

    protected void btnCargar_Click(object sender, EventArgs e)
    {
        if (ddlRegistro.SelectedValue == "") { Mensaje("Seleccione un registro.", false); return; }
        DataTable dt = Db.Consultar("SELECT * FROM asistencia WHERE id_asistencia=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        Db.Seleccionar(ddlIdSocio, r["id_socio"]);
        txtFechaEntrada.Text = Db.FechaHora(r["fecha_entrada"]);
        txtFechaSalida.Text = Db.FechaHora(r["fecha_salida"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        if (ddlIdSocio.Items.Count > 0) ddlIdSocio.SelectedIndex = 0;
        txtFechaEntrada.Text = "";
        txtFechaSalida.Text = "";
    }

    // ---------------------------------------------------------------- CONSULTA
    protected void btnBuscar_Click(object sender, EventArgs e) { Buscar(); }

    void Buscar()
    {
        try
        {
            DataTable dt = Db.Consultar(SQL_CONSULTA + " WHERE CONCAT(s.nombre,' ',s.apellido_paterno) LIKE @b ORDER BY 1",
                Db.P("@b", "%" + txtBuscar.Text.Trim() + "%"));
            gvDatos.DataSource = dt;
            gvDatos.DataBind();
            lblTotal.Text = dt.Rows.Count + " registro(s)";
        }
        catch (Exception ex) { Mensaje(Db.MensajeError(ex), false); }
    }
}
