using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta de la tabla tipo_membresia
public partial class Tablas_TipoMembresia : Page
{
    const string SQL_LISTA = "SELECT id_tipo_membresia AS id, CONCAT(nombre,' ($',precio,')') AS texto FROM tipo_membresia ORDER BY texto";
    const string SQL_CONSULTA = "SELECT id_tipo_membresia AS [ID], nombre AS [Plan], duracion_dias AS [Días], precio AS [Precio], IIF(incluye_clases=1,N'Sí','No') AS [Clases] FROM tipo_membresia";
    const string SQL_INSERT = "INSERT INTO tipo_membresia (nombre, duracion_dias, precio, incluye_clases) VALUES (@nombre, @duracion_dias, @precio, @incluye_clases)";
    const string SQL_UPDATE = "UPDATE tipo_membresia SET nombre=@nombre, duracion_dias=@duracion_dias, precio=@precio, incluye_clases=@incluye_clases WHERE id_tipo_membresia=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de tipo de membresía";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar tipo de membresía";
                pnlSeleccion.Visible = true;
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                Db.LlenarCombo(ddlRegistro, SQL_LISTA);
                break;
            case "baja":
                Mensaje("La tabla Tipos de membresía no permite borrar registros. Catálogo usado por membresías vendidas: no se borra.", false);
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
        // Esta tabla no tiene llaves foráneas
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
                Db.P("@nombre", txtNombre.Text.Trim()),
                Db.P("@duracion_dias", txtDuracionDias.Text.Trim()),
                Db.P("@precio", txtPrecio.Text.Trim()),
                Db.P("@incluye_clases", chkIncluyeClases.Checked),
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
        DataTable dt = Db.Consultar("SELECT * FROM tipo_membresia WHERE id_tipo_membresia=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        txtNombre.Text = Convert.ToString(r["nombre"]);
        txtDuracionDias.Text = Convert.ToString(r["duracion_dias"]);
        txtPrecio.Text = Convert.ToString(r["precio"]);
        chkIncluyeClases.Checked = r["incluye_clases"] != DBNull.Value && Convert.ToBoolean(r["incluye_clases"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        txtNombre.Text = "";
        txtDuracionDias.Text = "";
        txtPrecio.Text = "";
        chkIncluyeClases.Checked = false;
    }

    // ---------------------------------------------------------------- CONSULTA
    protected void btnBuscar_Click(object sender, EventArgs e) { Buscar(); }

    void Buscar()
    {
        try
        {
            DataTable dt = Db.Consultar(SQL_CONSULTA + " WHERE nombre LIKE @b ORDER BY 1",
                Db.P("@b", "%" + txtBuscar.Text.Trim() + "%"));
            gvDatos.DataSource = dt;
            gvDatos.DataBind();
            lblTotal.Text = dt.Rows.Count + " registro(s)";
        }
        catch (Exception ex) { Mensaje(Db.MensajeError(ex), false); }
    }
}
