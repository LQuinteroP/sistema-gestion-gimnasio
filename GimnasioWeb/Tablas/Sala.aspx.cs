using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta y baja de la tabla sala
public partial class Tablas_Sala : Page
{
    const string SQL_LISTA = "SELECT sa.id_sala AS id, (SELECT CONCAT(sa.nombre,' - ',su.nombre) FROM sucursal su WHERE su.id_sucursal=sa.id_sucursal) AS texto FROM sala sa ORDER BY texto";
    const string SQL_CONSULTA = "SELECT sa.id_sala AS [ID], sa.nombre AS [Sala], sa.capacidad AS [Capacidad], su.nombre AS [Sucursal] FROM sala sa JOIN sucursal su ON su.id_sucursal=sa.id_sucursal";
    const string SQL_INSERT = "INSERT INTO sala (id_sucursal, nombre, capacidad) VALUES (@id_sucursal, @nombre, @capacidad)";
    const string SQL_UPDATE = "UPDATE sala SET id_sucursal=@id_sucursal, nombre=@nombre, capacidad=@capacidad WHERE id_sala=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de sala";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar sala";
                pnlSeleccion.Visible = true;
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                Db.LlenarCombo(ddlRegistro, SQL_LISTA);
                break;
            case "baja":
                lnkBaja.CssClass = "activo";
                mvPantallas.SetActiveView(vBaja);
                Db.LlenarCombo(ddlBaja, SQL_LISTA);
                break;
            default:
                lnkConsulta.CssClass = "activo";
                mvPantallas.SetActiveView(vConsulta);
                Buscar();
                break;
        }
    }

    void CargarCombos()
    {
        Db.LlenarCombo(ddlIdSucursal, "SELECT id_sucursal AS id, nombre AS texto FROM sucursal ORDER BY texto");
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
                Db.P("@id_sucursal", ddlIdSucursal.SelectedValue),
                Db.P("@nombre", txtNombre.Text.Trim()),
                Db.P("@capacidad", txtCapacidad.Text.Trim()),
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
        DataTable dt = Db.Consultar("SELECT * FROM sala WHERE id_sala=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        Db.Seleccionar(ddlIdSucursal, r["id_sucursal"]);
        txtNombre.Text = Convert.ToString(r["nombre"]);
        txtCapacidad.Text = Convert.ToString(r["capacidad"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        if (ddlIdSucursal.Items.Count > 0) ddlIdSucursal.SelectedIndex = 0;
        txtNombre.Text = "";
        txtCapacidad.Text = "";
    }

    // ---------------------------------------------------------------- CONSULTA
    protected void btnBuscar_Click(object sender, EventArgs e) { Buscar(); }

    void Buscar()
    {
        try
        {
            DataTable dt = Db.Consultar(SQL_CONSULTA + " WHERE sa.nombre LIKE @b ORDER BY 1",
                Db.P("@b", "%" + txtBuscar.Text.Trim() + "%"));
            gvDatos.DataSource = dt;
            gvDatos.DataBind();
            lblTotal.Text = dt.Rows.Count + " registro(s)";
        }
        catch (Exception ex) { Mensaje(Db.MensajeError(ex), false); }
    }

    // ---------------------------------------------------------------- BAJA
    protected void btnEliminar_Click(object sender, EventArgs e)
    {
        if (ddlBaja.SelectedValue == "") { Mensaje("Seleccione un registro.", false); return; }
        try
        {
            int n = Db.Ejecutar("DELETE FROM sala WHERE id_sala=@id", Db.P("@id", ddlBaja.SelectedValue));
            Mensaje(n > 0 ? "Registro eliminado correctamente." : "No se encontró el registro.", n > 0);
            Db.LlenarCombo(ddlBaja, SQL_LISTA);
        }
        catch (Exception ex) { Mensaje(Db.MensajeError(ex), false); }
    }
}
