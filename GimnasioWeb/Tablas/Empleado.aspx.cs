using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta de la tabla empleado
public partial class Tablas_Empleado : Page
{
    const string SQL_LISTA = "SELECT id_empleado AS id, CONCAT(nombre,' ',apellido_paterno,' (',puesto,')') AS texto FROM empleado ORDER BY texto";
    const string SQL_CONSULTA = "SELECT e.id_empleado AS [ID], CONCAT(e.nombre,' ',e.apellido_paterno,' ',ISNULL(e.apellido_materno,'')) AS [Empleado], e.puesto AS [Puesto], e.salario AS [Salario], FORMAT(e.fecha_contratacion,'dd/MM/yyyy') AS [Contratación], s.nombre AS [Sucursal] FROM empleado e JOIN sucursal s ON s.id_sucursal=e.id_sucursal";
    const string SQL_INSERT = "INSERT INTO empleado (nombre, apellido_paterno, apellido_materno, puesto, salario, fecha_contratacion, email, id_sucursal) VALUES (@nombre, @apellido_paterno, @apellido_materno, @puesto, @salario, @fecha_contratacion, @email, @id_sucursal)";
    const string SQL_UPDATE = "UPDATE empleado SET nombre=@nombre, apellido_paterno=@apellido_paterno, apellido_materno=@apellido_materno, puesto=@puesto, salario=@salario, fecha_contratacion=@fecha_contratacion, email=@email, id_sucursal=@id_sucursal WHERE id_empleado=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de empleado";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar empleado";
                pnlSeleccion.Visible = true;
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                Db.LlenarCombo(ddlRegistro, SQL_LISTA);
                break;
            case "baja":
                Mensaje("La tabla Empleados no permite borrar registros. Información laboral histórica: no se borra.", false);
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
        Db.LlenarCombo(ddlIdSucursal, "SELECT id_sucursal AS id, nombre AS texto FROM sucursal ORDER BY texto");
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
                Db.P("@puesto", ddlPuesto.SelectedValue),
                Db.P("@salario", txtSalario.Text.Trim()),
                Db.P("@fecha_contratacion", txtFechaContratacion.Text.Trim()),
                Db.P("@email", Db.Nulo(txtEmail.Text)),
                Db.P("@id_sucursal", ddlIdSucursal.SelectedValue),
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
        DataTable dt = Db.Consultar("SELECT * FROM empleado WHERE id_empleado=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        txtNombre.Text = Convert.ToString(r["nombre"]);
        txtApellidoPaterno.Text = Convert.ToString(r["apellido_paterno"]);
        txtApellidoMaterno.Text = Convert.ToString(r["apellido_materno"]);
        Db.Seleccionar(ddlPuesto, r["puesto"]);
        txtSalario.Text = Convert.ToString(r["salario"]);
        txtFechaContratacion.Text = Db.Fecha(r["fecha_contratacion"]);
        txtEmail.Text = Convert.ToString(r["email"]);
        Db.Seleccionar(ddlIdSucursal, r["id_sucursal"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        txtNombre.Text = "";
        txtApellidoPaterno.Text = "";
        txtApellidoMaterno.Text = "";
        if (ddlPuesto.Items.Count > 0) ddlPuesto.SelectedIndex = 0;
        txtSalario.Text = "";
        txtFechaContratacion.Text = "";
        txtEmail.Text = "";
        if (ddlIdSucursal.Items.Count > 0) ddlIdSucursal.SelectedIndex = 0;
    }

    // ---------------------------------------------------------------- CONSULTA
    protected void btnBuscar_Click(object sender, EventArgs e) { Buscar(); }

    void Buscar()
    {
        try
        {
            DataTable dt = Db.Consultar(SQL_CONSULTA + " WHERE CONCAT(e.nombre,' ',e.apellido_paterno) LIKE @b ORDER BY 1",
                Db.P("@b", "%" + txtBuscar.Text.Trim() + "%"));
            gvDatos.DataSource = dt;
            gvDatos.DataBind();
            lblTotal.Text = dt.Rows.Count + " registro(s)";
        }
        catch (Exception ex) { Mensaje(Db.MensajeError(ex), false); }
    }
}
