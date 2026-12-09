<%@ Page Title="Reportes y gráficas" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Graficas.aspx.cs" Inherits="Reportes_Graficas" %>
<%@ Register Assembly="System.Web.DataVisualization, Version=4.0.0.0, Culture=neutral, PublicKeyToken=31bf3856ad364e35" Namespace="System.Web.UI.DataVisualization.Charting" TagPrefix="asp" %>

<asp:Content ID="cTitulo" ContentPlaceHolderID="Titulo" runat="server">Reportes y gráficas</asp:Content>
<asp:Content ID="cTituloCuerpo" ContentPlaceHolderID="TituloCuerpo" runat="server">Reportes por intervalo de fechas</asp:Content>

<asp:Content ID="cCuerpo" ContentPlaceHolderID="Contenido" runat="server">
  <asp:Label ID="lblMensaje" runat="server" EnableViewState="false" />

  <div class="panel panel-top">
    <h3>1. Elija el reporte y el intervalo de fechas</h3>
    <div class="formulario">
      <div class="campo">
        <label>Reporte (dato agrupado)</label>
        <asp:DropDownList ID="ddlReporte" runat="server" CssClass="caja">
          <asp:ListItem Value="plan" Text="Ingresos por tipo de membresía" />
          <asp:ListItem Value="metodo" Text="Ingresos por método de pago" />
          <asp:ListItem Value="mes" Text="Ingresos por mes" />
          <asp:ListItem Value="visitas" Text="Visitas por socio" />
          <asp:ListItem Value="clases" Text="Reservaciones por clase" />
        </asp:DropDownList>
      </div>
      <div class="campo">
        <label>Tipo de gráfica</label>
        <asp:DropDownList ID="ddlTipo" runat="server" CssClass="caja">
          <asp:ListItem Value="Column" Text="Columnas" />
          <asp:ListItem Value="Bar" Text="Barras horizontales" />
          <asp:ListItem Value="Pie" Text="Pastel" />
          <asp:ListItem Value="Line" Text="Líneas" />
        </asp:DropDownList>
      </div>
    </div>
    <div class="intervalo">
      <div class="campo campo-cal">
        <label>Fecha inicial (desde) <span class="req">*</span></label>
        <asp:Calendar ID="calInicio" runat="server" CssClass="calendario" DayNameFormat="Shortest" FirstDayOfWeek="Monday" NextPrevFormat="ShortMonth" OnSelectionChanged="calFecha_SelectionChanged">
          <TitleStyle CssClass="cal-titulo" /><DayHeaderStyle CssClass="cal-dia" /><NextPrevStyle CssClass="cal-nav" />
          <SelectedDayStyle CssClass="cal-sel" /><TodayDayStyle CssClass="cal-hoy" /><OtherMonthDayStyle CssClass="cal-otro" />
        </asp:Calendar>
      </div>
      <div class="campo campo-cal">
        <label>Fecha final (hasta) <span class="req">*</span></label>
        <asp:Calendar ID="calFin" runat="server" CssClass="calendario" DayNameFormat="Shortest" FirstDayOfWeek="Monday" NextPrevFormat="ShortMonth" OnSelectionChanged="calFecha_SelectionChanged">
          <TitleStyle CssClass="cal-titulo" /><DayHeaderStyle CssClass="cal-dia" /><NextPrevStyle CssClass="cal-nav" />
          <SelectedDayStyle CssClass="cal-sel" /><TodayDayStyle CssClass="cal-hoy" /><OtherMonthDayStyle CssClass="cal-otro" />
        </asp:Calendar>
      </div>
      <div class="rango">
        <span>Intervalo seleccionado</span>
        <asp:Label ID="lblRango" runat="server" CssClass="rango-texto" />
        <asp:Button ID="btnGenerar" runat="server" Text="Generar gráfica" CssClass="btn" OnClick="btnGenerar_Click" />
      </div>
    </div>
  </div>

  <asp:Panel ID="pnlResultado" runat="server" CssClass="panel panel-top" Visible="false">
    <h3>2. Resultado</h3>
    <div class="resultado">
      <asp:Chart ID="chGrafica" runat="server" Width="700px" Height="380px" BackColor="White" AntiAliasing="All" TextAntiAliasingQuality="High">
        <Titles><asp:Title Name="Titulo" Font="Segoe UI, 12pt, style=Bold" ForeColor="#1E3A5F" /></Titles>
        <Legends><asp:Legend Name="Leyenda" Enabled="false" Docking="Right" Font="Segoe UI, 9pt" /></Legends>
        <Series>
          <asp:Series Name="Datos" ChartType="Column" XValueMember="grupo" YValueMembers="valor" IsValueShownAsLabel="true"
              Color="#007ACC" Font="Segoe UI, 9pt" Legend="Leyenda" LegendText="#VALX" />
        </Series>
        <ChartAreas>
          <asp:ChartArea Name="Area">
            <AxisX Interval="1" LineColor="#808080"><MajorGrid Enabled="false" /><LabelStyle Font="Segoe UI, 9pt" /></AxisX>
            <AxisY LineColor="#808080"><MajorGrid LineColor="#E2E2E2" /><LabelStyle Font="Segoe UI, 9pt" /></AxisY>
          </asp:ChartArea>
        </ChartAreas>
      </asp:Chart>
      <div class="tabla-resumen">
        <asp:GridView ID="gvResumen" runat="server" CssClass="grid" AutoGenerateColumns="false" GridLines="None" AlternatingRowStyle-CssClass="alt">
          <Columns>
            <asp:BoundField DataField="grupo" HeaderText="Grupo" />
            <asp:BoundField DataField="valor_texto" HeaderText="Valor" ItemStyle-CssClass="num" />
            <asp:BoundField DataField="porcentaje" HeaderText="%" DataFormatString="{0:N1} %" ItemStyle-CssClass="num" />
          </Columns>
        </asp:GridView>
        <asp:Label ID="lblTotal" runat="server" CssClass="total-reporte" />
      </div>
    </div>
  </asp:Panel>
</asp:Content>
