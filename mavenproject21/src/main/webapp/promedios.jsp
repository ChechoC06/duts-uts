<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.time.LocalDate"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.mavenproject2.dao.*"%>
<%@page import="com.mycompany.mavenproject2.modelo.*"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<%@page import="com.mycompany.mavenproject2.util.Promedios"%>
<%@page import="com.mycompany.mavenproject2.util.Promedios.Periodo"%>
<%@page import="com.mycompany.mavenproject2.util.Promedios.Fila"%>
<% String titulo = "Promedios de DUTS"; String activo = "cuenta"; %>
<%
    Integer uidObj = (Integer) session.getAttribute("usuarioId");
    if (uidObj == null) {
        response.sendRedirect("login.jsp?sesion=1");
        return;
    }
    int uid = uidObj.intValue();
    String errorDatos = null;
    Promedios.Resultado semana = null, mes = null, semestre = null, anio = null;
    java.math.BigDecimal saldo = java.math.BigDecimal.ZERO;
    try {
        Usuario u = new UsuarioDAO().buscarPorId(uid);
        if (u != null) {
            saldo = u.getSaldo();
        }
        List<Movimiento> movimientos = new MovimientoDAO().listarPorUsuario(uid);
        LocalDate hoy = LocalDate.now();
        semana = Promedios.calcular(movimientos, Periodo.SEMANA, hoy);
        mes = Promedios.calcular(movimientos, Periodo.MES, hoy);
        semestre = Promedios.calcular(movimientos, Periodo.SEMESTRE, hoy);
        anio = Promedios.calcular(movimientos, Periodo.ANIO, hoy);
    } catch (Exception ex) {
        errorDatos = ex.getMessage();
    }
    Promedios.Resultado[] todos = {semana, mes, semestre, anio};
    String[] iconos = {"fa-calendar-week", "fa-calendar-days", "fa-graduation-cap", "fa-calendar"};
%>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item active">Promedios</li></ol></nav>
    <h1><i class="fa-solid fa-chart-simple"></i> DUTS promedio por semana, mes, semestre y año</h1><p>Calculados con todo tu historial de movimientos. Saldo actual: <strong><%= Formato.numero(saldo) %> DUTS</strong>.</p></div>
</div>
<section class="section">
    <div class="container">
        <% if (errorDatos != null) { %><div class="alert alert-danger">No fue posible calcular los promedios: <%= Formato.esc(errorDatos) %></div><% } %>
        <div class="row">
            <% for (int i = 0; i < todos.length; i++) { Promedios.Resultado r = todos[i]; if (r == null) { continue; } %>
            <div class="col-md-6 col-lg-3 mb-4"><div class="stat <%= i % 2 == 0 ? "lime" : "" %>">
                <div class="etq"><i class="fa-solid <%= iconos[i] %>"></i> Promedio por <%= r.getPeriodo().getNombre() %></div>
                <div class="valor"><%= Formato.numero(r.getPromedioIngresos()) %></div>
                <small class="text-muted">DUTS ganados por <%= r.getPeriodo().getNombre() %> · gastas en promedio <%= Formato.numero(r.getPromedioEgresos()) %><br>(<%= r.getCantidadPeriodos() %> periodos)</small>
            </div></div>
            <% } %>
        </div>
        <div class="alert alert-info small">
            <i class="fa-solid fa-circle-info"></i> El promedio es el total de DUTS ganados dividido entre los periodos transcurridos desde tu primer movimiento hasta hoy
            (los periodos sin movimientos cuentan como 0 y el periodo actual cuenta completo). Semana: lunes a domingo · Semestre: ene–jun (I) y jul–dic (II).
        </div>
        <div class="row">
            <% for (int i = 0; i < todos.length; i++) { Promedios.Resultado r = todos[i]; if (r == null) { continue; } %>
            <div class="col-lg-6 mb-4"><div class="card card-uts"><div class="card-body">
                <h3><i class="fa-solid <%= iconos[i] %>"></i> Detalle por <%= r.getPeriodo().getNombre() %></h3>
                <% if (r.getFilas().isEmpty()) { %>
                    <p class="text-muted mb-0">Aún no tienes movimientos para calcular este promedio.</p>
                <% } else { %>
                <div class="table-responsive"><table class="table table-uts table-sm mb-1">
                    <thead><tr><th>Periodo</th><th class="text-right">Ganados</th><th class="text-right">Gastados</th></tr></thead>
                    <tbody>
                    <% for (Fila f : r.getRecientes(12)) { %>
                        <tr><td><%= Formato.esc(f.getEtiqueta()) %></td>
                            <td class="text-right mov-in">+<%= Formato.numero(f.getIngresos()) %></td>
                            <td class="text-right mov-out">−<%= Formato.numero(f.getEgresos()) %></td></tr>
                    <% } %>
                    </tbody></table></div>
                <small class="text-muted">Se muestran los últimos 12 periodos de <%= r.getCantidadPeriodos() %>.</small>
                <% } %>
            </div></div>
            <% } %>
        </div>
        <a href="dashboard.jsp" class="btn btn-outline-uts"><i class="fa-solid fa-arrow-left"></i> Volver al panel</a>
        <a href="duts.jsp" class="btn btn-uts"><i class="fa-solid fa-list"></i> Ver mis movimientos</a>
    </div>
</section>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
