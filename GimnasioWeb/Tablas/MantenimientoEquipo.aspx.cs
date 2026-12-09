using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta de la tabla mantenimiento_equipo
public partial class Tablas_MantenimientoEquipo : Page
{
    const string SQL_LISTA = "SELECT id_mantenimiento AS id, CONCAT('#',id_mantenimiento,' ',FORMAT(fecha,'dd/MM/yyyy'),' - ',descripcion) AS texto FROM mantenimiento_equipo ORDER BY texto";
    const string SQL_CONSULTA = "SELECT m.id_mantenimiento AS [ID], eq.nombre AS [Equipo], FORMAT(m.fecha,'dd/MM/yyyy') AS [Fecha], m.descripcion AS [Descripción], m.tecnico AS [Técnico], m.costo AS [Costo] FROM mantenimiento_equipo m JOIN equipo eq ON eq.id_equipo=m.id_equipo";
    const string SQL_INSERT = "INSERT INTO mantenimiento_equipo (id_equipo, fecha, descripcion, tecnico, costo) VALUES (@id_equipo, @fecha, @descripcion, @tecnico, @costo)";
    const string SQL_UPDATE = "UPDATE mantenimiento_equipo SET id_equipo=@id_equipo, fecha=@fecha, descripcion=@descripcion, tecnico=@tecnico, costo=@costo WHERE id_mantenimiento=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de mantenimiento";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar mantenimiento";
                pnlSeleccion.Visible = true;
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                Db.LlenarCombo(ddlRegistro, SQL_LISTA);
                break;
            case "baja":
                Mensaje("La tabla Mantenimiento de equipo no permite borrar registros. Historial de gastos: no se borra.", false);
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
        Db.LlenarCombo(ddlIdEquipo, "SELECT id_equipo AS id, CONCAT(nombre,' #',id_equipo) AS texto FROM equipo ORDER BY texto");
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
        if (calFecha.SelectedDate == DateTime.MinValue) { Mensaje("Seleccione en el calendario: Fecha.", false); return; }
        try
        {
            Db.Ejecutar(esCambio ? SQL_UPDATE : SQL_INSERT,
                Db.P("@id_equipo", ddlIdEquipo.SelectedValue),
                Db.P("@fecha", calFecha.SelectedDate),
                Db.P("@descripcion", txtDescripcion.Text.Trim()),
                Db.P("@tecnico", txtTecnico.Text.Trim()),
                Db.P("@costo", txtCosto.Text.Trim()),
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
        DataTable dt = Db.Consultar("SELECT * FROM mantenimiento_equipo WHERE id_mantenimiento=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        Db.Seleccionar(ddlIdEquipo, r["id_equipo"]);
        Db.PonerFecha(calFecha, r["fecha"]);
        txtDescripcion.Text = Convert.ToString(r["descripcion"]);
        txtTecnico.Text = Convert.ToString(r["tecnico"]);
        txtCosto.Text = Convert.ToString(r["costo"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        if (ddlIdEquipo.Items.Count > 0) ddlIdEquipo.SelectedIndex = 0;
        calFecha.SelectedDates.Clear();
        txtDescripcion.Text = "";
        txtTecnico.Text = "";
        txtCosto.Text = "";
    }

    // ---------------------------------------------------------------- CONSULTA
    protected void btnBuscar_Click(object sender, EventArgs e) { Buscar(); }

    void Buscar()
    {
        try
        {
            DataTable dt = Db.Consultar(SQL_CONSULTA + " WHERE eq.nombre LIKE @b ORDER BY 1",
                Db.P("@b", "%" + txtBuscar.Text.Trim() + "%"));
            gvDatos.DataSource = dt;
            gvDatos.DataBind();
            lblTotal.Text = dt.Rows.Count + " registro(s)";
        }
        catch (Exception ex) { Mensaje(Db.MensajeError(ex), false); }
    }
}
