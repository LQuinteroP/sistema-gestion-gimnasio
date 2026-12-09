using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta y baja de la tabla rutina_ejercicio
public partial class Tablas_RutinaEjercicio : Page
{
    const string SQL_LISTA = "SELECT re.id_rutina_ejercicio AS id, (SELECT CONCAT('#',re.id_rutina_ejercicio,' ',ru.nombre,' / ',e.nombre) FROM rutina ru, ejercicio e WHERE ru.id_rutina=re.id_rutina AND e.id_ejercicio=re.id_ejercicio) AS texto FROM rutina_ejercicio re ORDER BY texto";
    const string SQL_CONSULTA = "SELECT re.id_rutina_ejercicio AS [ID], r.nombre AS [Rutina], e.nombre AS [Ejercicio], re.series AS [Series], re.repeticiones AS [Repeticiones], re.dia AS [Día] FROM rutina_ejercicio re JOIN rutina r ON r.id_rutina=re.id_rutina JOIN ejercicio e ON e.id_ejercicio=re.id_ejercicio";
    const string SQL_INSERT = "INSERT INTO rutina_ejercicio (id_rutina, id_ejercicio, series, repeticiones, dia) VALUES (@id_rutina, @id_ejercicio, @series, @repeticiones, @dia)";
    const string SQL_UPDATE = "UPDATE rutina_ejercicio SET id_rutina=@id_rutina, id_ejercicio=@id_ejercicio, series=@series, repeticiones=@repeticiones, dia=@dia WHERE id_rutina_ejercicio=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de ejercicio de rutina";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar ejercicio de rutina";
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
        Db.LlenarCombo(ddlIdRutina, "SELECT ru.id_rutina AS id, (SELECT CONCAT(ru.nombre,' - ',s.nombre,' ',s.apellido_paterno) FROM socio s WHERE s.id_socio=ru.id_socio) AS texto FROM rutina ru ORDER BY texto");
        Db.LlenarCombo(ddlIdEjercicio, "SELECT id_ejercicio AS id, nombre AS texto FROM ejercicio ORDER BY texto");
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
                Db.P("@id_rutina", ddlIdRutina.SelectedValue),
                Db.P("@id_ejercicio", ddlIdEjercicio.SelectedValue),
                Db.P("@series", txtSeries.Text.Trim()),
                Db.P("@repeticiones", txtRepeticiones.Text.Trim()),
                Db.P("@dia", ddlDia.SelectedValue),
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
        DataTable dt = Db.Consultar("SELECT * FROM rutina_ejercicio WHERE id_rutina_ejercicio=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        Db.Seleccionar(ddlIdRutina, r["id_rutina"]);
        Db.Seleccionar(ddlIdEjercicio, r["id_ejercicio"]);
        txtSeries.Text = Convert.ToString(r["series"]);
        txtRepeticiones.Text = Convert.ToString(r["repeticiones"]);
        Db.Seleccionar(ddlDia, r["dia"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        if (ddlIdRutina.Items.Count > 0) ddlIdRutina.SelectedIndex = 0;
        if (ddlIdEjercicio.Items.Count > 0) ddlIdEjercicio.SelectedIndex = 0;
        txtSeries.Text = "";
        txtRepeticiones.Text = "";
        if (ddlDia.Items.Count > 0) ddlDia.SelectedIndex = 0;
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
            int n = Db.Ejecutar("DELETE FROM rutina_ejercicio WHERE id_rutina_ejercicio=@id", Db.P("@id", ddlBaja.SelectedValue));
            Mensaje(n > 0 ? "Registro eliminado correctamente." : "No se encontró el registro.", n > 0);
            Db.LlenarCombo(ddlBaja, SQL_LISTA);
        }
        catch (Exception ex) { Mensaje(Db.MensajeError(ex), false); }
    }
}
