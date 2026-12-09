using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta y baja de la tabla rutina
public partial class Tablas_Rutina : Page
{
    const string SQL_LISTA = "SELECT ru.id_rutina AS id, (SELECT CONCAT(ru.nombre,' - ',s.nombre,' ',s.apellido_paterno) FROM socio s WHERE s.id_socio=ru.id_socio) AS texto FROM rutina ru ORDER BY texto";
    const string SQL_CONSULTA = "SELECT r.id_rutina AS [ID], r.nombre AS [Rutina], CONCAT(s.nombre,' ',s.apellido_paterno) AS [Socio], r.objetivo AS [Objetivo], FORMAT(r.fecha_inicio,'dd/MM/yyyy') AS [Inicio], FORMAT(r.fecha_fin,'dd/MM/yyyy') AS [Fin] FROM rutina r JOIN socio s ON s.id_socio=r.id_socio";
    const string SQL_INSERT = "INSERT INTO rutina (id_socio, nombre, objetivo, fecha_inicio, fecha_fin) VALUES (@id_socio, @nombre, @objetivo, @fecha_inicio, @fecha_fin)";
    const string SQL_UPDATE = "UPDATE rutina SET id_socio=@id_socio, nombre=@nombre, objetivo=@objetivo, fecha_inicio=@fecha_inicio, fecha_fin=@fecha_fin WHERE id_rutina=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de rutina";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar rutina";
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
                Db.P("@nombre", txtNombre.Text.Trim()),
                Db.P("@objetivo", Db.Nulo(txtObjetivo.Text)),
                Db.P("@fecha_inicio", calFechaInicio.SelectedDate),
                Db.P("@fecha_fin", calFechaFin.SelectedDate),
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
        DataTable dt = Db.Consultar("SELECT * FROM rutina WHERE id_rutina=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        Db.Seleccionar(ddlIdSocio, r["id_socio"]);
        txtNombre.Text = Convert.ToString(r["nombre"]);
        txtObjetivo.Text = Convert.ToString(r["objetivo"]);
        Db.PonerFecha(calFechaInicio, r["fecha_inicio"]);
        Db.PonerFecha(calFechaFin, r["fecha_fin"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        if (ddlIdSocio.Items.Count > 0) ddlIdSocio.SelectedIndex = 0;
        txtNombre.Text = "";
        txtObjetivo.Text = "";
        calFechaInicio.SelectedDates.Clear();
        calFechaFin.SelectedDates.Clear();
    }

    // ---------------------------------------------------------------- CONSULTA
    protected void btnBuscar_Click(object sender, EventArgs e) { Buscar(); }

    void Buscar()
    {
        try
        {
            DataTable dt = Db.Consultar(SQL_CONSULTA + " WHERE r.nombre LIKE @b ORDER BY 1",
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
            int n = Db.Ejecutar("DELETE FROM rutina WHERE id_rutina=@id", Db.P("@id", ddlBaja.SelectedValue));
            Mensaje(n > 0 ? "Registro eliminado correctamente." : "No se encontró el registro.", n > 0);
            Db.LlenarCombo(ddlBaja, SQL_LISTA);
        }
        catch (Exception ex) { Mensaje(Db.MensajeError(ex), false); }
    }
}
