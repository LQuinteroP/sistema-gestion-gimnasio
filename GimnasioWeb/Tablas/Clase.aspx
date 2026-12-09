<%@ Page Title="Clases" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Clase.aspx.cs" Inherits="Tablas_Clase" %>

<asp:Content ID="cTitulo" ContentPlaceHolderID="Titulo" runat="server">Clases</asp:Content>
<asp:Content ID="cTituloCuerpo" ContentPlaceHolderID="TituloCuerpo" runat="server">Clases</asp:Content>

<asp:Content ID="cCuerpo" ContentPlaceHolderID="Contenido" runat="server">
  <div class="tabs">
    <asp:HyperLink ID="lnkAlta" runat="server" NavigateUrl="~/Tablas/Clase.aspx?op=alta" Text="Alta" />
    <asp:HyperLink ID="lnkCambio" runat="server" NavigateUrl="~/Tablas/Clase.aspx?op=cambio" Text="Cambio" />
    <asp:HyperLink ID="lnkConsulta" runat="server" NavigateUrl="~/Tablas/Clase.aspx?op=consulta" Text="Consulta" />
    <asp:HyperLink ID="lnkBaja" runat="server" NavigateUrl="~/Tablas/Clase.aspx?op=baja" Text="Baja" />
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
          <label>Descripción</label>
          <asp:TextBox ID="txtDescripcion" runat="server" CssClass="caja" MaxLength="150" />
        </div>
        <div class="campo">
          <label>Duración (min) <span class="req">*</span></label>
          <asp:TextBox ID="txtDuracionMin" runat="server" CssClass="caja" TextMode="Number" />
          <asp:CompareValidator ID="cvDuracionMin" runat="server" ControlToValidate="txtDuracionMin" Operator="DataTypeCheck" Type="Integer" ErrorMessage="Valor numérico inválido" CssClass="error" Display="Dynamic" ValidationGroup="form" />
          <asp:RequiredFieldValidator ID="rfvDuracionMin" runat="server" ControlToValidate="txtDuracionMin" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Nivel <span class="req">*</span></label>
          <asp:DropDownList ID="ddlNivel" runat="server" CssClass="caja">
            <asp:ListItem Text="-- Seleccione --" Value="" />
            <asp:ListItem Text="BASICO" Value="BASICO" />
            <asp:ListItem Text="INTERMEDIO" Value="INTERMEDIO" />
            <asp:ListItem Text="AVANZADO" Value="AVANZADO" />
          </asp:DropDownList>
          <asp:RequiredFieldValidator ID="rfvNivel" runat="server" ControlToValidate="ddlNivel" InitialValue="" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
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
        <h3>Consulta de clases</h3>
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

    <%-- ===================== BAJA ===================== --%>
    <asp:View ID="vBaja" runat="server">
      <div class="panel">
        <h3>Eliminar clase</h3>
        <p class="ayuda">Seleccione el registro a eliminar. Si tiene datos relacionados la base de datos no permitirá borrarlo.</p>
        <div class="campo">
          <label>Registro</label>
          <asp:DropDownList ID="ddlBaja" runat="server" CssClass="caja ancho" />
        </div>
        <div class="botones">
          <asp:Button ID="btnEliminar" runat="server" Text="Eliminar" CssClass="btn btn-peligro" CausesValidation="false"
              OnClick="btnEliminar_Click" OnClientClick="return confirm('¿Seguro que desea eliminar el registro seleccionado?');" />
        </div>
      </div>
    </asp:View>
  </asp:MultiView>
</asp:Content>
