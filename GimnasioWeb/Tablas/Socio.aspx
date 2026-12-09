<%@ Page Title="Socios" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Socio.aspx.cs" Inherits="Tablas_Socio" %>

<asp:Content ID="cTitulo" ContentPlaceHolderID="Titulo" runat="server">Socios</asp:Content>
<asp:Content ID="cTituloCuerpo" ContentPlaceHolderID="TituloCuerpo" runat="server">Socios</asp:Content>

<asp:Content ID="cCuerpo" ContentPlaceHolderID="Contenido" runat="server">
  <div class="tabs">
    <asp:HyperLink ID="lnkAlta" runat="server" NavigateUrl="~/Tablas/Socio.aspx?op=alta" Text="Alta" />
    <asp:HyperLink ID="lnkCambio" runat="server" NavigateUrl="~/Tablas/Socio.aspx?op=cambio" Text="Cambio" />
    <asp:HyperLink ID="lnkConsulta" runat="server" NavigateUrl="~/Tablas/Socio.aspx?op=consulta" Text="Consulta" />
    <span class="tab-off" title="Baja lógica: cambiar estatus a INACTIVO (sp_dar_baja_socio).">Baja no permitida</span>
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
          <label>Fecha de nacimiento <span class="req">*</span></label>
          <asp:TextBox ID="txtFechaNacimiento" runat="server" CssClass="caja" TextMode="Date" />
          <asp:RequiredFieldValidator ID="rfvFechaNacimiento" runat="server" ControlToValidate="txtFechaNacimiento" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Sexo <span class="req">*</span></label>
          <asp:DropDownList ID="ddlSexo" runat="server" CssClass="caja">
            <asp:ListItem Text="-- Seleccione --" Value="" />
            <asp:ListItem Text="F" Value="F" />
            <asp:ListItem Text="M" Value="M" />
            <asp:ListItem Text="O" Value="O" />
          </asp:DropDownList>
          <asp:RequiredFieldValidator ID="rfvSexo" runat="server" ControlToValidate="ddlSexo" InitialValue="" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Teléfono</label>
          <asp:TextBox ID="txtTelefono" runat="server" CssClass="caja" MaxLength="15" />
        </div>
        <div class="campo">
          <label>Correo</label>
          <asp:TextBox ID="txtEmail" runat="server" CssClass="caja" MaxLength="80" />
        </div>
        <div class="campo">
          <label>Estatus <span class="req">*</span></label>
          <asp:DropDownList ID="ddlEstatus" runat="server" CssClass="caja">
            <asp:ListItem Text="-- Seleccione --" Value="" />
            <asp:ListItem Text="ACTIVO" Value="ACTIVO" />
            <asp:ListItem Text="INACTIVO" Value="INACTIVO" />
            <asp:ListItem Text="SUSPENDIDO" Value="SUSPENDIDO" />
          </asp:DropDownList>
          <asp:RequiredFieldValidator ID="rfvEstatus" runat="server" ControlToValidate="ddlEstatus" InitialValue="" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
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
        <h3>Consulta de socios</h3>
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
