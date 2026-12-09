using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

// Pantallas de alta, cambio, consulta de la tabla equipo
public partial class Tablas_Equipo : Page
{
    const string SQL_LISTA = "SELECT id_equipo AS id, CONCAT(nombre,' #',id_equipo) AS texto FROM equipo ORDER BY texto";
    const string SQL_CONSULTA = "SELECT eq.id_equipo AS [ID], eq.nombre AS [Equipo], eq.marca AS [Marca], FORMAT(eq.fecha_adquisicion,'dd/MM/yyyy') AS [Adquisición], eq.costo AS [Costo], eq.estado AS [Estado], sa.nombre AS [Sala] FROM equipo eq JOIN sala sa ON sa.id_sala=eq.id_sala";
    const string SQL_INSERT = "INSERT INTO equipo (id_sala, nombre, marca, fecha_adquisicion, costo, estado) VALUES (@id_sala, @nombre, @marca, @fecha_adquisicion, @costo, @estado)";
    const string SQL_UPDATE = "UPDATE equipo SET id_sala=@id_sala, nombre=@nombre, marca=@marca, fecha_adquisicion=@fecha_adquisicion, costo=@costo, estado=@estado WHERE id_equipo=@id";

    string Op { get { return (Request.QueryString["op"] ?? "consulta").ToLower(); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Op)
        {
            case "alta":
                lnkAlta.CssClass = "activo";
                litSubtitulo.Text = "Alta de equipo";
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                break;
            case "cambio":
                lnkCambio.CssClass = "activo";
                litSubtitulo.Text = "Modificar equipo";
                pnlSeleccion.Visible = true;
                mvPantallas.SetActiveView(vFormulario);
                CargarCombos();
                Db.LlenarCombo(ddlRegistro, SQL_LISTA);
                break;
            case "baja":
                Mensaje("La tabla Equipo no permite borrar registros. Activo fijo: se da de baja cambiando su estado a BAJA.", false);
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
        if (calFechaAdquisicion.SelectedDate == DateTime.MinValue) { Mensaje("Seleccione en el calendario: Fecha de adquisición.", false); return; }
        try
        {
            Db.Ejecutar(esCambio ? SQL_UPDATE : SQL_INSERT,
                Db.P("@id_sala", ddlIdSala.SelectedValue),
                Db.P("@nombre", txtNombre.Text.Trim()),
                Db.P("@marca", Db.Nulo(txtMarca.Text)),
                Db.P("@fecha_adquisicion", calFechaAdquisicion.SelectedDate),
                Db.P("@costo", txtCosto.Text.Trim()),
                Db.P("@estado", ddlEstado.SelectedValue),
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
        DataTable dt = Db.Consultar("SELECT * FROM equipo WHERE id_equipo=@id", Db.P("@id", ddlRegistro.SelectedValue));
        if (dt.Rows.Count == 0) { Mensaje("No se encontró el registro.", false); return; }
        DataRow r = dt.Rows[0];
        hfId.Value = ddlRegistro.SelectedValue;
        Db.Seleccionar(ddlIdSala, r["id_sala"]);
        txtNombre.Text = Convert.ToString(r["nombre"]);
        txtMarca.Text = Convert.ToString(r["marca"]);
        Db.PonerFecha(calFechaAdquisicion, r["fecha_adquisicion"]);
        txtCosto.Text = Convert.ToString(r["costo"]);
        Db.Seleccionar(ddlEstado, r["estado"]);
    }

    protected void btnLimpiar_Click(object sender, EventArgs e) { Limpiar(); }

    void Limpiar()
    {
        hfId.Value = "";
        if (ddlIdSala.Items.Count > 0) ddlIdSala.SelectedIndex = 0;
        txtNombre.Text = "";
        txtMarca.Text = "";
        calFechaAdquisicion.SelectedDates.Clear();
        txtCosto.Text = "";
        if (ddlEstado.Items.Count > 0) ddlEstado.SelectedIndex = 0;
    }

    // ---------------------------------------------------------------- CONSULTA
    protected void btnBuscar_Click(object sender, EventArgs e) { Buscar(); }

    void Buscar()
    {
        try
        {
            DataTable dt = Db.Consultar(SQL_CONSULTA + " WHERE eq.nombre LIKE @b ORDER BY 1",
                Db.P("@b", "%" + txtBuscar.Text.Trim() + "%"));
            gvDatos.DataSource = dt;
            gvDatos.DataBind();
            lblTotal.Text = dt.Rows.Count + " registro(s)";
        }
        catch (Exception ex) { Mensaje(Db.MensajeError(ex), false); }
    }
}
