<%@ Page Title="Tipos de membresía" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="TipoMembresia.aspx.cs" Inherits="Tablas_TipoMembresia" %>

<asp:Content ID="cTitulo" ContentPlaceHolderID="Titulo" runat="server">Tipos de membresía</asp:Content>
<asp:Content ID="cTituloCuerpo" ContentPlaceHolderID="TituloCuerpo" runat="server">Tipos de membresía</asp:Content>

<asp:Content ID="cCuerpo" ContentPlaceHolderID="Contenido" runat="server">
  <div class="tabs">
    <asp:HyperLink ID="lnkAlta" runat="server" NavigateUrl="~/Tablas/TipoMembresia.aspx?op=alta" Text="Alta" />
    <asp:HyperLink ID="lnkCambio" runat="server" NavigateUrl="~/Tablas/TipoMembresia.aspx?op=cambio" Text="Cambio" />
    <asp:HyperLink ID="lnkConsulta" runat="server" NavigateUrl="~/Tablas/TipoMembresia.aspx?op=consulta" Text="Consulta" />
    <span class="tab-off" title="Catálogo usado por membresías vendidas: no se borra.">Baja no permitida</span>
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
          <asp:TextBox ID="txtNombre" runat="server" CssClass="caja" MaxLength="40" />
          <asp:RequiredFieldValidator ID="rfvNombre" runat="server" ControlToValidate="txtNombre" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Duración (días) <span class="req">*</span></label>
          <asp:TextBox ID="txtDuracionDias" runat="server" CssClass="caja" TextMode="Number" />
          <asp:CompareValidator ID="cvDuracionDias" runat="server" ControlToValidate="txtDuracionDias" Operator="DataTypeCheck" Type="Integer" ErrorMessage="Valor numérico inválido" CssClass="error" Display="Dynamic" ValidationGroup="form" />
          <asp:RequiredFieldValidator ID="rfvDuracionDias" runat="server" ControlToValidate="txtDuracionDias" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Precio <span class="req">*</span></label>
          <asp:TextBox ID="txtPrecio" runat="server" CssClass="caja" />
          <asp:CompareValidator ID="cvPrecio" runat="server" ControlToValidate="txtPrecio" Operator="DataTypeCheck" Type="Double" ErrorMessage="Valor numérico inválido" CssClass="error" Display="Dynamic" ValidationGroup="form" />
          <asp:RequiredFieldValidator ID="rfvPrecio" runat="server" ControlToValidate="txtPrecio" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Incluye clases</label>
          <asp:CheckBox ID="chkIncluyeClases" runat="server" Text=" Sí" CssClass="check" />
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
        <h3>Consulta de tipos de membresía</h3>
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
