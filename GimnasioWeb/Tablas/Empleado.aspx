<%@ Page Title="Empleados" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Empleado.aspx.cs" Inherits="Tablas_Empleado" %>

<asp:Content ID="cTitulo" ContentPlaceHolderID="Titulo" runat="server">Empleados</asp:Content>
<asp:Content ID="cTituloCuerpo" ContentPlaceHolderID="TituloCuerpo" runat="server">Empleados</asp:Content>

<asp:Content ID="cCuerpo" ContentPlaceHolderID="Contenido" runat="server">
  <div class="tabs">
    <asp:HyperLink ID="lnkAlta" runat="server" NavigateUrl="~/Tablas/Empleado.aspx?op=alta" Text="Alta" />
    <asp:HyperLink ID="lnkCambio" runat="server" NavigateUrl="~/Tablas/Empleado.aspx?op=cambio" Text="Cambio" />
    <asp:HyperLink ID="lnkConsulta" runat="server" NavigateUrl="~/Tablas/Empleado.aspx?op=consulta" Text="Consulta" />
    <span class="tab-off" title="Información laboral histórica: no se borra.">Baja no permitida</span>
  </div>

  <asp:Label ID="lblMensaje" runat="server" EnableViewState="false" />

  <asp:MultiView ID="mvPantallas" runat="server">
    <%-- ===================== ALTA / CAMBIO ===================== --%>
    <asp:View ID="vFormulario" runat="server">
      <div class="panel">
        <h3><asp:Literal ID="litSubtitulo" runat="server" /></h3>
        <asp:Panel ID="pnlSeleccion" runat="server" CssClass="seleccion" Visible="false">
          <label>Registro a modificar</label>
          <asp:DropDownList ID="ddlRegistro" runat="server" CssClass="caja ancho" />
          <asp:Button ID="btnCargar" runat="server" Text="Cargar datos" CssClass="btn btn-sec" CausesValidation="false" OnClick="btnCargar_Click" />
        </asp:Panel>
        <asp:HiddenField ID="hfId" runat="server" />
        <div class="formulario">
        <div class="campo">
          <label>Nombre <span class="req">*</span></label>
          <asp:TextBox ID="txtNombre" runat="server" CssClass="caja" MaxLength="50" />
          <asp:RequiredFieldValidator ID="rfvNombre" runat="server" ControlToValidate="txtNombre" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Apellido paterno <span class="req">*</span></label>
          <asp:TextBox ID="txtApellidoPaterno" runat="server" CssClass="caja" MaxLength="50" />
          <asp:RequiredFieldValidator ID="rfvApellidoPaterno" runat="server" ControlToValidate="txtApellidoPaterno" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Apellido materno</label>
          <asp:TextBox ID="txtApellidoMaterno" runat="server" CssClass="caja" MaxLength="50" />
        </div>
        <div class="campo">
          <label>Puesto <span class="req">*</span></label>
          <asp:DropDownList ID="ddlPuesto" runat="server" CssClass="caja">
            <asp:ListItem Text="-- Seleccione --" Value="" />
            <asp:ListItem Text="RECEPCIONISTA" Value="RECEPCIONISTA" />
            <asp:ListItem Text="ADMINISTRADOR" Value="ADMINISTRADOR" />
            <asp:ListItem Text="LIMPIEZA" Value="LIMPIEZA" />
            <asp:ListItem Text="MANTENIMIENTO" Value="MANTENIMIENTO" />
          </asp:DropDownList>
          <asp:RequiredFieldValidator ID="rfvPuesto" runat="server" ControlToValidate="ddlPuesto" InitialValue="" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Salario <span class="req">*</span></label>
          <asp:TextBox ID="txtSalario" runat="server" CssClass="caja" />
          <asp:CompareValidator ID="cvSalario" runat="server" ControlToValidate="txtSalario" Operator="DataTypeCheck" Type="Double" ErrorMessage="Valor numérico inválido" CssClass="error" Display="Dynamic" ValidationGroup="form" />
          <asp:RequiredFieldValidator ID="rfvSalario" runat="server" ControlToValidate="txtSalario" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Fecha de contratación <span class="req">*</span></label>
          <asp:TextBox ID="txtFechaContratacion" runat="server" CssClass="caja" TextMode="Date" />
          <asp:RequiredFieldValidator ID="rfvFechaContratacion" runat="server" ControlToValidate="txtFechaContratacion" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Correo</label>
          <asp:TextBox ID="txtEmail" runat="server" CssClass="caja" MaxLength="80" />
        </div>
        <div class="campo">
          <label>Sucursal <span class="req">*</span></label>
          <asp:DropDownList ID="ddlIdSucursal" runat="server" CssClass="caja">
          </asp:DropDownList>
          <asp:RequiredFieldValidator ID="rfvIdSucursal" runat="server" ControlToValidate="ddlIdSucursal" InitialValue="" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        </div>
        <div class="botones">
          <asp:Button ID="btnGuardar" runat="server" Text="Guardar" CssClass="btn" ValidationGroup="form" OnClick="btnGuardar_Click" />
          <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar" CssClass="btn btn-sec" CausesValidation="false" OnClick="btnLimpiar_Click" />
        </div>
        <p class="ayuda"><span class="req">*</span> Campo obligatorio</p>
      </div>
    </asp:View>

    <%-- ===================== CONSULTA ===================== --%>
    <asp:View ID="vConsulta" runat="server">
      <div class="panel">
        <h3>Consulta de empleados</h3>
        <div class="buscador">
          <asp:TextBox ID="txtBuscar" runat="server" CssClass="caja" placeholder="Buscar..." />
          <asp:Button ID="btnBuscar" runat="server" Text="Buscar" CssClass="btn" CausesValidation="false" OnClick="btnBuscar_Click" />
          <asp:Label ID="lblTotal" runat="server" CssClass="total" />
        </div>
        <div class="tabla-scroll">
          <asp:GridView ID="gvDatos" runat="server" CssClass="grid" AutoGenerateColumns="true" GridLines="None"
              EmptyDataText="No se encontraron registros." AlternatingRowStyle-CssClass="alt" />
        </div>
      </div>
    </asp:View>

  </asp:MultiView>
</asp:Content>
