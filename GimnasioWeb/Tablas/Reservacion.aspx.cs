using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta y baja de la tabla reservacion
public partial class Tablas_Reservacion : Page
{
    const string SQL_LISTA = "SELECT r.id_reservacion AS id, (SELECT CONCAT('#',r.id_reservacion,' ',s.nombre,' ',s.apellido_paterno,' ',FORMAT(r.fecha_clase,'dd/MM/yyyy')) FROM socio s WHERE s.id_socio=r.id_socio) AS texto FROM reservacion r ORDER BY texto";
    const string SQL_CONSULTA = "SELECT r.id_reservacion AS [ID], CONCAT(s.nombre,' ',s.apellido_paterno) AS [Socio], c.nombre AS [Clase], h.dia_semana AS [Día], FORMAT(r.fecha_clase,'dd/MM/yyyy') AS [Fecha], r.estatus AS [Estatus] FROM reservacion r JOIN socio s ON s.id_socio=r.id_socio JOIN horario_clase h ON h.id_horario=r.id_horario JOIN clase c ON c.id_clase=h.id_clase";
    const string SQL_INSERT = "INSERT INTO reservacion (id_socio, id_horario, fecha_clase, estatus) VALUES (@id_socio, @id_horario, @fecha_clase, @estatus)";
    const string SQL_UPDATE = "UPDATE reservacion SET id_socio=@id_socio, id_horario=@id_horario, fecha_clase=@fecha_clase, estatus=@estatus WHERE id_reservacion=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de reservación";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar reservación";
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
        Db.LlenarCombo(ddlIdSocio, "SELECT id_socio AS id, CONCAT(nombre,' ',apellido_paterno,' ',ISNULL(apellido_materno,'')) AS texto FROM socio ORDER BY texto");
        Db.LlenarCombo(ddlIdHorario, "SELECT hc.id_horario AS id, (SELECT CONCAT(c.nombre,' ',hc.dia_semana,' ',CONVERT(VARCHAR(5),hc.hora_inicio,108)) FROM clase c WHERE c.id_clase=hc.id_clase) AS texto FROM horario_clase hc ORDER BY texto");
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
        if (calFechaClase.SelectedDate == DateTime.MinValue) { Mensaje("Seleccione en el calendario: Fecha de la clase.", false); return; }
        try
        {
            Db.Ejecutar(esCambio ? SQL_UPDATE : SQL_INSERT,
                Db.P("@id_socio", ddlIdSocio.SelectedValue),
                Db.P("@id_horario", ddlIdHorario.SelectedValue),
                Db.P("@fecha_clase", calFechaClase.SelectedDate),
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
        DataTable dt = Db.Consultar("SELECT * FROM reservacion WHERE id_reservacion=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        Db.Seleccionar(ddlIdSocio, r["id_socio"]);
        Db.Seleccionar(ddlIdHorario, r["id_horario"]);
        Db.PonerFecha(calFechaClase, r["fecha_clase"]);
        Db.Seleccionar(ddlEstatus, r["estatus"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        if (ddlIdSocio.Items.Count > 0) ddlIdSocio.SelectedIndex = 0;
        if (ddlIdHorario.Items.Count > 0) ddlIdHorario.SelectedIndex = 0;
        calFechaClase.SelectedDates.Clear();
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

    // ---------------------------------------------------------------- BAJA
    protected void btnEliminar_Click(object sender, EventArgs e)
    {
        if (ddlBaja.SelectedValue == "") { Mensaje("Seleccione un registro.", false); return; }
        try
        {
            int n = Db.Ejecutar("DELETE FROM reservacion WHERE id_reservacion=@id", Db.P("@id", ddlBaja.SelectedValue));
            Mensaje(n > 0 ? "Registro eliminado correctamente." : "No se encontró el registro.", n > 0);
            Db.LlenarCombo(ddlBaja, SQL_LISTA);
        }
        catch (Exception ex) { Mensaje(Db.MensajeError(ex), false); }
    }
}
