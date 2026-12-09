using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta y baja de la tabla horario_clase
public partial class Tablas_HorarioClase : Page
{
    const string SQL_LISTA = "SELECT hc.id_horario AS id, (SELECT CONCAT(c.nombre,' ',hc.dia_semana,' ',CONVERT(VARCHAR(5),hc.hora_inicio,108)) FROM clase c WHERE c.id_clase=hc.id_clase) AS texto FROM horario_clase hc ORDER BY texto";
    const string SQL_CONSULTA = "SELECT h.id_horario AS [ID], c.nombre AS [Clase], h.dia_semana AS [Día], CONVERT(VARCHAR(5),h.hora_inicio,108) AS [Inicio], CONVERT(VARCHAR(5),h.hora_fin,108) AS [Fin], CONCAT(en.nombre,' ',en.apellido_paterno) AS [Entrenador], sa.nombre AS [Sala], h.cupo_maximo AS [Cupo] FROM horario_clase h JOIN clase c ON c.id_clase=h.id_clase JOIN entrenador en ON en.id_entrenador=h.id_entrenador JOIN sala sa ON sa.id_sala=h.id_sala";
    const string SQL_INSERT = "INSERT INTO horario_clase (id_clase, id_entrenador, id_sala, dia_semana, hora_inicio, hora_fin, cupo_maximo) VALUES (@id_clase, @id_entrenador, @id_sala, @dia_semana, @hora_inicio, @hora_fin, @cupo_maximo)";
    const string SQL_UPDATE = "UPDATE horario_clase SET id_clase=@id_clase, id_entrenador=@id_entrenador, id_sala=@id_sala, dia_semana=@dia_semana, hora_inicio=@hora_inicio, hora_fin=@hora_fin, cupo_maximo=@cupo_maximo WHERE id_horario=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de horario";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar horario";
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
        Db.LlenarCombo(ddlIdClase, "SELECT id_clase AS id, nombre AS texto FROM clase ORDER BY texto");
        Db.LlenarCombo(ddlIdEntrenador, "SELECT id_entrenador AS id, CONCAT(nombre,' ',apellido_paterno) AS texto FROM entrenador ORDER BY texto");
        Db.LlenarCombo(ddlIdSala, "SELECT sa.id_sala AS id, (SELECT CONCAT(sa.nombre,' - ',su.nombre) FROM sucursal su WHERE su.id_sucursal=sa.id_sucursal) AS texto FROM sala sa ORDER BY texto");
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
                Db.P("@id_clase", ddlIdClase.SelectedValue),
                Db.P("@id_entrenador", ddlIdEntrenador.SelectedValue),
                Db.P("@id_sala", ddlIdSala.SelectedValue),
                Db.P("@dia_semana", ddlDiaSemana.SelectedValue),
                Db.P("@hora_inicio", txtHoraInicio.Text.Trim()),
                Db.P("@hora_fin", txtHoraFin.Text.Trim()),
                Db.P("@cupo_maximo", txtCupoMaximo.Text.Trim()),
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
        DataTable dt = Db.Consultar("SELECT * FROM horario_clase WHERE id_horario=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        Db.Seleccionar(ddlIdClase, r["id_clase"]);
        Db.Seleccionar(ddlIdEntrenador, r["id_entrenador"]);
        Db.Seleccionar(ddlIdSala, r["id_sala"]);
        Db.Seleccionar(ddlDiaSemana, r["dia_semana"]);
        txtHoraInicio.Text = Db.Hora(r["hora_inicio"]);
        txtHoraFin.Text = Db.Hora(r["hora_fin"]);
        txtCupoMaximo.Text = Convert.ToString(r["cupo_maximo"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        if (ddlIdClase.Items.Count > 0) ddlIdClase.SelectedIndex = 0;
        if (ddlIdEntrenador.Items.Count > 0) ddlIdEntrenador.SelectedIndex = 0;
        if (ddlIdSala.Items.Count > 0) ddlIdSala.SelectedIndex = 0;
        if (ddlDiaSemana.Items.Count > 0) ddlDiaSemana.SelectedIndex = 0;
        txtHoraInicio.Text = "";
        txtHoraFin.Text = "";
        txtCupoMaximo.Text = "";
    }

    // ---------------------------------------------------------------- CONSULTA
    protected void btnBuscar_Click(object sender, EventArgs e) { Buscar(); }

    void Buscar()
    {
        try
        {
            DataTable dt = Db.Consultar(SQL_CONSULTA + " WHERE c.nombre LIKE @b ORDER BY 1",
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
            int n = Db.Ejecutar("DELETE FROM horario_clase WHERE id_horario=@id", Db.P("@id", ddlBaja.SelectedValue));
            Mensaje(n > 0 ? "Registro eliminado correctamente." : "No se encontró el registro.", n > 0);
            Db.LlenarCombo(ddlBaja, SQL_LISTA);
        }
        catch (Exception ex) { Mensaje(Db.MensajeError(ex), false); }
    }
}
