using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta de la tabla membresia
public partial class Tablas_Membresia : Page
{
    const string SQL_LISTA = "SELECT m.id_membresia AS id, (SELECT CONCAT('#',m.id_membresia,' ',s.nombre,' ',s.apellido_paterno,' - ',m.estatus) FROM socio s WHERE s.id_socio=m.id_socio) AS texto FROM membresia m ORDER BY texto";
    const string SQL_CONSULTA = "SELECT m.id_membresia AS [ID], CONCAT(s.nombre,' ',s.apellido_paterno) AS [Socio], t.nombre AS [Plan], FORMAT(m.fecha_inicio,'dd/MM/yyyy') AS [Inicio], FORMAT(m.fecha_fin,'dd/MM/yyyy') AS [Fin], m.estatus AS [Estatus] FROM membresia m JOIN socio s ON s.id_socio=m.id_socio JOIN tipo_membresia t ON t.id_tipo_membresia=m.id_tipo_membresia";
    const string SQL_INSERT = "INSERT INTO membresia (id_socio, id_tipo_membresia, fecha_inicio, fecha_fin, estatus) VALUES (@id_socio, @id_tipo_membresia, @fecha_inicio, @fecha_fin, @estatus)";
    const string SQL_UPDATE = "UPDATE membresia SET id_socio=@id_socio, id_tipo_membresia=@id_tipo_membresia, fecha_inicio=@fecha_inicio, fecha_fin=@fecha_fin, estatus=@estatus WHERE id_membresia=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de membresía";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar membresía";
                pnlSeleccion.Visible = true;
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                Db.LlenarCombo(ddlRegistro, SQL_LISTA);
                break;
            case "baja":
                Mensaje("La tabla Membresías no permite borrar registros. Documento contable: se cancela, no se borra.", false);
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
        Db.LlenarCombo(ddlIdTipoMembresia, "SELECT id_tipo_membresia AS id, CONCAT(nombre,' ($',precio,')') AS texto FROM tipo_membresia ORDER BY texto");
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
        if (calFechaInicio.SelectedDate == DateTime.MinValue) { Mensaje("Seleccione en el calendario: Fecha de inicio.", false); return; }
        if (calFechaFin.SelectedDate == DateTime.MinValue) { Mensaje("Seleccione en el calendario: Fecha de fin.", false); return; }
        try
        {
            Db.Ejecutar(esCambio ? SQL_UPDATE : SQL_INSERT,
                Db.P("@id_socio", ddlIdSocio.SelectedValue),
                Db.P("@id_tipo_membresia", ddlIdTipoMembresia.SelectedValue),
                Db.P("@fecha_inicio", calFechaInicio.SelectedDate),
                Db.P("@fecha_fin", calFechaFin.SelectedDate),
                Db.P("@estatus", ddlEstatus.SelectedValue),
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
        DataTable dt = Db.Consultar("SELECT * FROM membresia WHERE id_membresia=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        Db.Seleccionar(ddlIdSocio, r["id_socio"]);
        Db.Seleccionar(ddlIdTipoMembresia, r["id_tipo_membresia"]);
        Db.PonerFecha(calFechaInicio, r["fecha_inicio"]);
        Db.PonerFecha(calFechaFin, r["fecha_fin"]);
        Db.Seleccionar(ddlEstatus, r["estatus"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        if (ddlIdSocio.Items.Count > 0) ddlIdSocio.SelectedIndex = 0;
        if (ddlIdTipoMembresia.Items.Count > 0) ddlIdTipoMembresia.SelectedIndex = 0;
        calFechaInicio.SelectedDates.Clear();
        calFechaFin.SelectedDates.Clear();
        if (ddlEstatus.Items.Count > 0) ddlEstatus.SelectedIndex = 0;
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
