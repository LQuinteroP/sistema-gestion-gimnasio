<%@ Page Title="Mantenimiento de equipo" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="MantenimientoEquipo.aspx.cs" Inherits="Tablas_MantenimientoEquipo" %>

<asp:Content ID="cTitulo" ContentPlaceHolderID="Titulo" runat="server">Mantenimiento de equipo</asp:Content>
<asp:Content ID="cTituloCuerpo" ContentPlaceHolderID="TituloCuerpo" runat="server">Mantenimiento de equipo</asp:Content>

<asp:Content ID="cCuerpo" ContentPlaceHolderID="Contenido" runat="server">
  <div class="tabs">
    <asp:HyperLink ID="lnkAlta" runat="server" NavigateUrl="~/Tablas/MantenimientoEquipo.aspx?op=alta" Text="Alta" />
    <asp:HyperLink ID="lnkCambio" runat="server" NavigateUrl="~/Tablas/MantenimientoEquipo.aspx?op=cambio" Text="Cambio" />
    <asp:HyperLink ID="lnkConsulta" runat="server" NavigateUrl="~/Tablas/MantenimientoEquipo.aspx?op=consulta" Text="Consulta" />
    <span class="tab-off" title="Historial de gastos: no se borra.">Baja no permitida</span>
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
          <label>Equipo <span class="req">*</span></label>
          <asp:DropDownList ID="ddlIdEquipo" runat="server" CssClass="caja">
          </asp:DropDownList>
          <asp:RequiredFieldValidator ID="rfvIdEquipo" runat="server" ControlToValidate="ddlIdEquipo" InitialValue="" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo campo-cal">
          <label>Fecha <span class="req">*</span></label>
          <asp:Calendar ID="calFecha" runat="server" CssClass="calendario" DayNameFormat="Shortest" FirstDayOfWeek="Monday" NextPrevFormat="ShortMonth">
            <TitleStyle CssClass="cal-titulo" /><DayHeaderStyle CssClass="cal-dia" /><NextPrevStyle CssClass="cal-nav" />
            <SelectedDayStyle CssClass="cal-sel" /><TodayDayStyle CssClass="cal-hoy" /><OtherMonthDayStyle CssClass="cal-otro" />
          </asp:Calendar>
        </div>
        <div class="campo">
          <label>Descripción <span class="req">*</span></label>
          <asp:TextBox ID="txtDescripcion" runat="server" CssClass="caja" MaxLength="150" />
          <asp:RequiredFieldValidator ID="rfvDescripcion" runat="server" ControlToValidate="txtDescripcion" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Técnico <span class="req">*</span></label>
          <asp:TextBox ID="txtTecnico" runat="server" CssClass="caja" MaxLength="80" />
          <asp:RequiredFieldValidator ID="rfvTecnico" runat="server" ControlToValidate="txtTecnico" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Costo <span class="req">*</span></label>
          <asp:TextBox ID="txtCosto" runat="server" CssClass="caja" />
          <asp:CompareValidator ID="cvCosto" runat="server" ControlToValidate="txtCosto" Operator="DataTypeCheck" Type="Double" ErrorMessage="Valor numérico inválido" CssClass="error" Display="Dynamic" ValidationGroup="form" />
          <asp:RequiredFieldValidator ID="rfvCosto" runat="server" ControlToValidate="txtCosto" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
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
        <h3>Consulta de mantenimiento de equipo</h3>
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
