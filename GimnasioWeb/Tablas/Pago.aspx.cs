using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta de la tabla pago
public partial class Tablas_Pago : Page
{
    const string SQL_LISTA = "SELECT id_pago AS id, CONCAT('#',id_pago,' $',monto,' ',FORMAT(fecha_pago,'dd/MM/yyyy')) AS texto FROM pago ORDER BY texto";
    const string SQL_CONSULTA = "SELECT p.id_pago AS [ID], CONCAT(s.nombre,' ',s.apellido_paterno) AS [Socio], t.nombre AS [Plan], p.monto AS [Monto], p.metodo_pago AS [Método], FORMAT(p.fecha_pago,'dd/MM/yyyy HH:mm') AS [Fecha] FROM pago p JOIN membresia m ON m.id_membresia=p.id_membresia JOIN socio s ON s.id_socio=m.id_socio JOIN tipo_membresia t ON t.id_tipo_membresia=m.id_tipo_membresia";
    const string SQL_INSERT = "INSERT INTO pago (id_membresia, monto, metodo_pago, fecha_pago) VALUES (@id_membresia, @monto, @metodo_pago, @fecha_pago)";
    const string SQL_UPDATE = "UPDATE pago SET id_membresia=@id_membresia, monto=@monto, metodo_pago=@metodo_pago, fecha_pago=@fecha_pago WHERE id_pago=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de pago";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar pago";
                pnlSeleccion.Visible = true;
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                Db.LlenarCombo(ddlRegistro, SQL_LISTA);
                break;
            case "baja":
                Mensaje("La tabla Pagos no permite borrar registros. Registro contable: no se borra.", false);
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
        Db.LlenarCombo(ddlIdMembresia, "SELECT m.id_membresia AS id, (SELECT CONCAT('#',m.id_membresia,' ',s.nombre,' ',s.apellido_paterno,' - ',m.estatus) FROM socio s WHERE s.id_socio=m.id_socio) AS texto FROM membresia m ORDER BY texto");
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
                Db.P("@id_membresia", ddlIdMembresia.SelectedValue),
                Db.P("@monto", txtMonto.Text.Trim()),
                Db.P("@metodo_pago", ddlMetodoPago.SelectedValue),
                Db.P("@fecha_pago", txtFechaPago.Text.Trim()),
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
        DataTable dt = Db.Consultar("SELECT * FROM pago WHERE id_pago=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        Db.Seleccionar(ddlIdMembresia, r["id_membresia"]);
        txtMonto.Text = Convert.ToString(r["monto"]);
        Db.Seleccionar(ddlMetodoPago, r["metodo_pago"]);
        txtFechaPago.Text = Db.FechaHora(r["fecha_pago"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        if (ddlIdMembresia.Items.Count > 0) ddlIdMembresia.SelectedIndex = 0;
        txtMonto.Text = "";
        if (ddlMetodoPago.Items.Count > 0) ddlMetodoPago.SelectedIndex = 0;
        txtFechaPago.Text = "";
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
