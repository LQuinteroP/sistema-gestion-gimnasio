using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta y baja de la tabla entrenador
public partial class Tablas_Entrenador : Page
{
    const string SQL_LISTA = "SELECT id_entrenador AS id, CONCAT(nombre,' ',apellido_paterno) AS texto FROM entrenador ORDER BY texto";
    const string SQL_CONSULTA = "SELECT id_entrenador AS [ID], CONCAT(nombre,' ',apellido_paterno) AS [Entrenador], especialidad AS [Especialidad], certificacion AS [Certificación], telefono AS [Teléfono], estatus AS [Estatus] FROM entrenador";
    const string SQL_INSERT = "INSERT INTO entrenador (nombre, apellido_paterno, apellido_materno, telefono, email, especialidad, certificacion, estatus) VALUES (@nombre, @apellido_paterno, @apellido_materno, @telefono, @email, @especialidad, @certificacion, @estatus)";
    const string SQL_UPDATE = "UPDATE entrenador SET nombre=@nombre, apellido_paterno=@apellido_paterno, apellido_materno=@apellido_materno, telefono=@telefono, email=@email, especialidad=@especialidad, certificacion=@certificacion, estatus=@estatus WHERE id_entrenador=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de entrenador";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar entrenador";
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
                Db.P("@apellido_paterno", txtApellidoPaterno.Text.Trim()),
                Db.P("@apellido_materno", Db.Nulo(txtApellidoMaterno.Text)),
                Db.P("@telefono", Db.Nulo(txtTelefono.Text)),
                Db.P("@email", Db.Nulo(txtEmail.Text)),
                Db.P("@especialidad", txtEspecialidad.Text.Trim()),
                Db.P("@certificacion", Db.Nulo(txtCertificacion.Text)),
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
        DataTable dt = Db.Consultar("SELECT * FROM entrenador WHERE id_entrenador=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        txtNombre.Text = Convert.ToString(r["nombre"]);
        txtApellidoPaterno.Text = Convert.ToString(r["apellido_paterno"]);
        txtApellidoMaterno.Text = Convert.ToString(r["apellido_materno"]);
        txtTelefono.Text = Convert.ToString(r["telefono"]);
        txtEmail.Text = Convert.ToString(r["email"]);
        txtEspecialidad.Text = Convert.ToString(r["especialidad"]);
        txtCertificacion.Text = Convert.ToString(r["certificacion"]);
        Db.Seleccionar(ddlEstatus, r["estatus"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        txtNombre.Text = "";
        txtApellidoPaterno.Text = "";
        txtApellidoMaterno.Text = "";
        txtTelefono.Text = "";
        txtEmail.Text = "";
        txtEspecialidad.Text = "";
        txtCertificacion.Text = "";
        if (ddlEstatus.Items.Count > 0) ddlEstatus.SelectedIndex = 0;
    }

    // ---------------------------------------------------------------- CONSULTA
    protected void btnBuscar_Click(object sender, EventArgs e) { Buscar(); }

    void Buscar()
    {
        try
        {
            DataTable dt = Db.Consultar(SQL_CONSULTA + " WHERE CONCAT(nombre,' ',apellido_paterno) LIKE @b ORDER BY 1",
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
            int n = Db.Ejecutar("DELETE FROM entrenador WHERE id_entrenador=@id", Db.P("@id", ddlBaja.SelectedValue));
            Mensaje(n > 0 ? "Registro eliminado correctamente." : "No se encontró el registro.", n > 0);
            Db.LlenarCombo(ddlBaja, SQL_LISTA);
        }
        catch (Exception ex) { Mensaje(Db.MensajeError(ex), false); }
    }
}
