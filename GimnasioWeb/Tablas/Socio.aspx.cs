using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta de la tabla socio
public partial class Tablas_Socio : Page
{
    const string SQL_LISTA = "SELECT id_socio AS id, CONCAT(nombre,' ',apellido_paterno,' ',ISNULL(apellido_materno,'')) AS texto FROM socio ORDER BY texto";
    const string SQL_CONSULTA = "SELECT id_socio AS [ID], CONCAT(nombre,' ',apellido_paterno,' ',ISNULL(apellido_materno,'')) AS [Socio], FORMAT(fecha_nacimiento,'dd/MM/yyyy') AS [Nacimiento], sexo AS [Sexo], telefono AS [Teléfono], email AS [Correo], estatus AS [Estatus] FROM socio";
    const string SQL_INSERT = "INSERT INTO socio (nombre, apellido_paterno, apellido_materno, fecha_nacimiento, sexo, telefono, email, estatus) VALUES (@nombre, @apellido_paterno, @apellido_materno, @fecha_nacimiento, @sexo, @telefono, @email, @estatus)";
    const string SQL_UPDATE = "UPDATE socio SET nombre=@nombre, apellido_paterno=@apellido_paterno, apellido_materno=@apellido_materno, fecha_nacimiento=@fecha_nacimiento, sexo=@sexo, telefono=@telefono, email=@email, estatus=@estatus WHERE id_socio=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de socio";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar socio";
                pnlSeleccion.Visible = true;
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                Db.LlenarCombo(ddlRegistro, SQL_LISTA);
                break;
            case "baja":
                Mensaje("La tabla Socios no permite borrar registros. Baja lógica: cambiar estatus a INACTIVO (sp_dar_baja_socio).", false);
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
                Db.P("@apellido_paterno", txtApellidoPaterno.Text.Trim()),
                Db.P("@apellido_materno", Db.Nulo(txtApellidoMaterno.Text)),
                Db.P("@fecha_nacimiento", txtFechaNacimiento.Text.Trim()),
                Db.P("@sexo", ddlSexo.SelectedValue),
                Db.P("@telefono", Db.Nulo(txtTelefono.Text)),
                Db.P("@email", Db.Nulo(txtEmail.Text)),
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
        DataTable dt = Db.Consultar("SELECT * FROM socio WHERE id_socio=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        txtNombre.Text = Convert.ToString(r["nombre"]);
        txtApellidoPaterno.Text = Convert.ToString(r["apellido_paterno"]);
        txtApellidoMaterno.Text = Convert.ToString(r["apellido_materno"]);
        txtFechaNacimiento.Text = Db.Fecha(r["fecha_nacimiento"]);
        Db.Seleccionar(ddlSexo, r["sexo"]);
        txtTelefono.Text = Convert.ToString(r["telefono"]);
        txtEmail.Text = Convert.ToString(r["email"]);
        Db.Seleccionar(ddlEstatus, r["estatus"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        txtNombre.Text = "";
        txtApellidoPaterno.Text = "";
        txtApellidoMaterno.Text = "";
        txtFechaNacimiento.Text = "";
        if (ddlSexo.Items.Count > 0) ddlSexo.SelectedIndex = 0;
        txtTelefono.Text = "";
        txtEmail.Text = "";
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
}
