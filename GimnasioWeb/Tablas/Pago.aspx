<%@ Page Title="Pagos" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Pago.aspx.cs" Inherits="Tablas_Pago" %>

<asp:Content ID="cTitulo" ContentPlaceHolderID="Titulo" runat="server">Pagos</asp:Content>
<asp:Content ID="cTituloCuerpo" ContentPlaceHolderID="TituloCuerpo" runat="server">Pagos</asp:Content>

<asp:Content ID="cCuerpo" ContentPlaceHolderID="Contenido" runat="server">
  <div class="tabs">
    <asp:HyperLink ID="lnkAlta" runat="server" NavigateUrl="~/Tablas/Pago.aspx?op=alta" Text="Alta" />
    <asp:HyperLink ID="lnkCambio" runat="server" NavigateUrl="~/Tablas/Pago.aspx?op=cambio" Text="Cambio" />
    <asp:HyperLink ID="lnkConsulta" runat="server" NavigateUrl="~/Tablas/Pago.aspx?op=consulta" Text="Consulta" />
    <span class="tab-off" title="Registro contable: no se borra.">Baja no permitida</span>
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
          <label>Membresía <span class="req">*</span></label>
          <asp:DropDownList ID="ddlIdMembresia" runat="server" CssClass="caja">
          </asp:DropDownList>
          <asp:RequiredFieldValidator ID="rfvIdMembresia" runat="server" ControlToValidate="ddlIdMembresia" InitialValue="" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Monto <span class="req">*</span></label>
          <asp:TextBox ID="txtMonto" runat="server" CssClass="caja" />
          <asp:CompareValidator ID="cvMonto" runat="server" ControlToValidate="txtMonto" Operator="DataTypeCheck" Type="Double" ErrorMessage="Valor numérico inválido" CssClass="error" Display="Dynamic" ValidationGroup="form" />
          <asp:RequiredFieldValidator ID="rfvMonto" runat="server" ControlToValidate="txtMonto" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Método de pago <span class="req">*</span></label>
          <asp:DropDownList ID="ddlMetodoPago" runat="server" CssClass="caja">
            <asp:ListItem Text="-- Seleccione --" Value="" />
            <asp:ListItem Text="EFECTIVO" Value="EFECTIVO" />
            <asp:ListItem Text="TARJETA" Value="TARJETA" />
            <asp:ListItem Text="TRANSFERENCIA" Value="TRANSFERENCIA" />
          </asp:DropDownList>
          <asp:RequiredFieldValidator ID="rfvMetodoPago" runat="server" ControlToValidate="ddlMetodoPago" InitialValue="" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Fecha y hora de pago <span class="req">*</span></label>
          <asp:TextBox ID="txtFechaPago" runat="server" CssClass="caja" TextMode="DateTimeLocal" />
          <asp:RequiredFieldValidator ID="rfvFechaPago" runat="server" ControlToValidate="txtFechaPago" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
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
        <h3>Consulta de pagos</h3>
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
