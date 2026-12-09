using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta de la tabla sucursal
public partial class Tablas_Sucursal : Page
{
    const string SQL_LISTA = "SELECT id_sucursal AS id, nombre AS texto FROM sucursal ORDER BY texto";
    const string SQL_CONSULTA = "SELECT id_sucursal AS [ID], nombre AS [Nombre], direccion AS [Dirección], telefono AS [Teléfono], CONVERT(VARCHAR(5),hora_apertura,108) AS [Abre], CONVERT(VARCHAR(5),hora_cierre,108) AS [Cierra] FROM sucursal";
    const string SQL_INSERT = "INSERT INTO sucursal (nombre, direccion, telefono, hora_apertura, hora_cierre) VALUES (@nombre, @direccion, @telefono, @hora_apertura, @hora_cierre)";
    const string SQL_UPDATE = "UPDATE sucursal SET nombre=@nombre, direccion=@direccion, telefono=@telefono, hora_apertura=@hora_apertura, hora_cierre=@hora_cierre WHERE id_sucursal=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de sucursal";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar sucursal";
                pnlSeleccion.Visible = true;
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                Db.LlenarCombo(ddlRegistro, SQL_LISTA);
                break;
            case "baja":
                Mensaje("La tabla Sucursales no permite borrar registros. Tiene empleados y salas asociados: no se borra.", false);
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
                Db.P("@direccion", txtDireccion.Text.Trim()),
                Db.P("@telefono", Db.Nulo(txtTelefono.Text)),
                Db.P("@hora_apertura", txtHoraApertura.Text.Trim()),
                Db.P("@hora_cierre", txtHoraCierre.Text.Trim()),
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
        DataTable dt = Db.Consultar("SELECT * FROM sucursal WHERE id_sucursal=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        txtNombre.Text = Convert.ToString(r["nombre"]);
        txtDireccion.Text = Convert.ToString(r["direccion"]);
        txtTelefono.Text = Convert.ToString(r["telefono"]);
        txtHoraApertura.Text = Db.Hora(r["hora_apertura"]);
        txtHoraCierre.Text = Db.Hora(r["hora_cierre"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        txtNombre.Text = "";
        txtDireccion.Text = "";
        txtTelefono.Text = "";
        txtHoraApertura.Text = "";
        txtHoraCierre.Text = "";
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
