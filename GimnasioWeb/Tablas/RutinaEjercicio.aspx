<%@ Page Title="Ejercicios por rutina" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="RutinaEjercicio.aspx.cs" Inherits="Tablas_RutinaEjercicio" %>

<asp:Content ID="cTitulo" ContentPlaceHolderID="Titulo" runat="server">Ejercicios por rutina</asp:Content>
<asp:Content ID="cTituloCuerpo" ContentPlaceHolderID="TituloCuerpo" runat="server">Ejercicios por rutina</asp:Content>

<asp:Content ID="cCuerpo" ContentPlaceHolderID="Contenido" runat="server">
  <div class="tabs">
    <asp:HyperLink ID="lnkAlta" runat="server" NavigateUrl="~/Tablas/RutinaEjercicio.aspx?op=alta" Text="Alta" />
    <asp:HyperLink ID="lnkCambio" runat="server" NavigateUrl="~/Tablas/RutinaEjercicio.aspx?op=cambio" Text="Cambio" />
    <asp:HyperLink ID="lnkConsulta" runat="server" NavigateUrl="~/Tablas/RutinaEjercicio.aspx?op=consulta" Text="Consulta" />
    <asp:HyperLink ID="lnkBaja" runat="server" NavigateUrl="~/Tablas/RutinaEjercicio.aspx?op=baja" Text="Baja" />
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
          <label>Rutina <span class="req">*</span></label>
          <asp:DropDownList ID="ddlIdRutina" runat="server" CssClass="caja">
          </asp:DropDownList>
          <asp:RequiredFieldValidator ID="rfvIdRutina" runat="server" ControlToValidate="ddlIdRutina" InitialValue="" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Ejercicio <span class="req">*</span></label>
          <asp:DropDownList ID="ddlIdEjercicio" runat="server" CssClass="caja">
          </asp:DropDownList>
          <asp:RequiredFieldValidator ID="rfvIdEjercicio" runat="server" ControlToValidate="ddlIdEjercicio" InitialValue="" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Series <span class="req">*</span></label>
          <asp:TextBox ID="txtSeries" runat="server" CssClass="caja" TextMode="Number" />
          <asp:CompareValidator ID="cvSeries" runat="server" ControlToValidate="txtSeries" Operator="DataTypeCheck" Type="Integer" ErrorMessage="Valor numérico inválido" CssClass="error" Display="Dynamic" ValidationGroup="form" />
          <asp:RequiredFieldValidator ID="rfvSeries" runat="server" ControlToValidate="txtSeries" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Repeticiones <span class="req">*</span></label>
          <asp:TextBox ID="txtRepeticiones" runat="server" CssClass="caja" TextMode="Number" />
          <asp:CompareValidator ID="cvRepeticiones" runat="server" ControlToValidate="txtRepeticiones" Operator="DataTypeCheck" Type="Integer" ErrorMessage="Valor numérico inválido" CssClass="error" Display="Dynamic" ValidationGroup="form" />
          <asp:RequiredFieldValidator ID="rfvRepeticiones" runat="server" ControlToValidate="txtRepeticiones" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Día <span class="req">*</span></label>
          <asp:DropDownList ID="ddlDia" runat="server" CssClass="caja">
            <asp:ListItem Text="-- Seleccione --" Value="" />
            <asp:ListItem Text="LUNES" Value="LUNES" />
            <asp:ListItem Text="MARTES" Value="MARTES" />
            <asp:ListItem Text="MIERCOLES" Value="MIERCOLES" />
            <asp:ListItem Text="JUEVES" Value="JUEVES" />
            <asp:ListItem Text="VIERNES" Value="VIERNES" />
            <asp:ListItem Text="SABADO" Value="SABADO" />
            <asp:ListItem Text="DOMINGO" Value="DOMINGO" />
          </asp:DropDownList>
          <asp:RequiredFieldValidator ID="rfvDia" runat="server" ControlToValidate="ddlDia" InitialValue="" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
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
        <h3>Consulta de ejercicios por rutina</h3>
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
        <h3>Eliminar ejercicio de rutina</h3>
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
