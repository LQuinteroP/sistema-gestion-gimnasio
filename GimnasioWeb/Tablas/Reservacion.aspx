<%@ Page Title="Reservaciones" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Reservacion.aspx.cs" Inherits="Tablas_Reservacion" %>

<asp:Content ID="cTitulo" ContentPlaceHolderID="Titulo" runat="server">Reservaciones</asp:Content>
<asp:Content ID="cTituloCuerpo" ContentPlaceHolderID="TituloCuerpo" runat="server">Reservaciones</asp:Content>

<asp:Content ID="cCuerpo" ContentPlaceHolderID="Contenido" runat="server">
  <div class="tabs">
    <asp:HyperLink ID="lnkAlta" runat="server" NavigateUrl="~/Tablas/Reservacion.aspx?op=alta" Text="Alta" />
    <asp:HyperLink ID="lnkCambio" runat="server" NavigateUrl="~/Tablas/Reservacion.aspx?op=cambio" Text="Cambio" />
    <asp:HyperLink ID="lnkConsulta" runat="server" NavigateUrl="~/Tablas/Reservacion.aspx?op=consulta" Text="Consulta" />
    <asp:HyperLink ID="lnkBaja" runat="server" NavigateUrl="~/Tablas/Reservacion.aspx?op=baja" Text="Baja" />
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
          <label>Socio <span class="req">*</span></label>
          <asp:DropDownList ID="ddlIdSocio" runat="server" CssClass="caja">
          </asp:DropDownList>
          <asp:RequiredFieldValidator ID="rfvIdSocio" runat="server" ControlToValidate="ddlIdSocio" InitialValue="" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo">
          <label>Horario <span class="req">*</span></label>
          <asp:DropDownList ID="ddlIdHorario" runat="server" CssClass="caja">
          </asp:DropDownList>
          <asp:RequiredFieldValidator ID="rfvIdHorario" runat="server" ControlToValidate="ddlIdHorario" InitialValue="" ErrorMessage="Campo obligatorio" CssClass="error" Display="Dynamic" ValidationGroup="form" />
        </div>
        <div class="campo campo-cal">
          <label>Fecha de la clase <span class="req">*</span></label>
          <asp:Calendar ID="calFechaClase" runat="server" CssClass="calendario" DayNameFormat="Shortest" FirstDayOfWeek="Monday" NextPrevFormat="ShortMonth">
            <TitleStyle CssClass="cal-titulo" /><DayHeaderStyle CssClass="cal-dia" /><NextPrevStyle CssClass="cal-nav" />
            <SelectedDayStyle CssClass="cal-sel" /><TodayDayStyle CssClass="cal-hoy" /><OtherMonthDayStyle CssClass="cal-otro" />
          </asp:Calendar>
        </div>
        <div class="campo">
          <label>Estatus <span class="req">*</span></label>
          <asp:DropDownList ID="ddlEstatus" runat="server" CssClass="caja">
            <asp:ListItem Text="-- Seleccione --" Value="" />
            <asp:ListItem Text="RESERVADA" Value="RESERVADA" />
            <asp:ListItem Text="ASISTIO" Value="ASISTIO" />
            <asp:ListItem Text="CANCELADA" Value="CANCELADA" />
            <asp:ListItem Text="NO_ASISTIO" Value="NO_ASISTIO" />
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
        <h3>Consulta de reservaciones</h3>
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
        <h3>Eliminar reservación</h3>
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
