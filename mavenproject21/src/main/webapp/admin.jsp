<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.mavenproject2.dao.*"%>
<%@page import="com.mycompany.mavenproject2.modelo.*"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<% String titulo = "Panel de administración"; String activo = "extras"; %>
<%
    int usuarios = 0;
    int estudiantes = 0;
    BigDecimal circulante = BigDecimal.ZERO;
    int eventosActivos = 0;
    int totalInscripciones = 0;
    int meta = 70000;
    List<Usuario> aptos = new java.util.ArrayList<Usuario>();
    List<Object[]> afluencia = new java.util.ArrayList<Object[]>();
    List<Object[]> facultades = new java.util.ArrayList<Object[]>();
    String errorDatos = null;
    try {
        Object m = application.getAttribute("metaDuts");
        if (m instanceof Integer) {
            meta = (Integer) m;
        }
        UsuarioDAO udao = new UsuarioDAO();
        EventoDAO edao = new EventoDAO();
        InscripcionDAO idao = new InscripcionDAO();
        usuarios = udao.contar();
        estudiantes = udao.contarPorRol("ESTUDIANTE");
        circulante = udao.sumarSaldos();
        eventosActivos = edao.contarActivos();
        totalInscripciones = idao.contarTotal();
        aptos = udao.aptosParaGraduacion(BigDecimal.valueOf(meta));
        afluencia = edao.afluencia(5);
        facultades = udao.promedioPorFacultad();
    } catch (Exception ex) {
        errorDatos = ex.getMessage();
    }
    int maxAfluencia = 1;
    for (Object[] a : afluencia) {
        int n = ((Integer) a[1]).intValue();
        if (n > maxAfluencia) {
            maxAfluencia = n;
        }
    }
%>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item active">Panel de administración</li></ol></nav>
    <h1><i class="fa-solid fa-chart-pie"></i> Analítica y reportes · Bienestar Universitario</h1><p>Indicadores reales calculados desde la base de datos MySQL.</p></div>
</div>
<section class="section"><div class="container">
    <% if (errorDatos != null) { %><div class="alert alert-danger">No fue posible calcular los indicadores: <%= Formato.esc(errorDatos) %></div><% } %>
    <div class="row mb-2">
        <div class="col-md-3 mb-3"><div class="stat"><div class="etq">DUTS circulantes</div><div class="valor"><%= Formato.numero(circulante) %></div></div></div>
        <div class="col-md-3 mb-3"><div class="stat lime"><div class="etq">Usuarios registrados</div><div class="valor"><%= Formato.numero(usuarios) %></div><small class="text-muted"><%= estudiantes %> estudiantes</small></div></div>
        <div class="col-md-3 mb-3"><div class="stat"><div class="etq">Eventos activos</div><div class="valor"><%= eventosActivos %></div></div></div>
        <div class="col-md-3 mb-3"><div class="stat lime"><div class="etq">Aptos para graduación</div><div class="valor"><%= aptos.size() %></div><small class="text-muted">≥ <%= Formato.numero(meta) %> DUTS</small></div></div>
    </div>
    <div class="row">
        <div class="col-lg-6 mb-4"><div class="card card-uts"><div class="card-body"><h3>Eventos con mayor afluencia</h3>
            <% if (afluencia.isEmpty()) { %><p class="small text-muted mb-0">Aún no hay inscripciones registradas.</p><% } %>
            <% for (Object[] a : afluencia) { int n = (Integer) a[1]; int ancho = (int) Math.round(n * 100.0 / maxAfluencia); %>
                <div class="small mb-1"><%= Formato.esc((String) a[0]) %> · <%= n %> inscritos</div><div class="bar-h mb-2" style="width:<%= ancho %>%"><%= ancho %> %</div>
            <% } %>
            <p class="small text-muted mb-0">Total de inscripciones: <strong><%= totalInscripciones %></strong></p>
        </div></div></div>
        <div class="col-lg-6 mb-4"><div class="card card-uts"><div class="card-body"><h3>Promedio de DUTS por facultad</h3>
            <% if (facultades.isEmpty()) { %><p class="small text-muted mb-0">Sin datos por facultad.</p><% } %>
            <% for (Object[] f : facultades) {
                   BigDecimal promedio = (BigDecimal) f[2];
                   int ancho = meta > 0 ? (int) Math.round(promedio.doubleValue() * 100.0 / meta) : 0;
                   if (ancho > 100) { ancho = 100; }
            %>
                <div class="small mb-1"><%= Formato.esc((String) f[0]) %> · <%= f[1] %> estudiantes</div>
                <div class="bar-h mb-2" style="width:<%= Math.max(ancho, 4) %>%"><%= Formato.numero(promedio) %></div>
            <% } %>
        </div></div></div>
    </div>
    <div class="card card-uts"><div class="card-body">
        <div class="d-flex justify-content-between mb-3"><h3 class="mb-0">Estudiantes aptos para graduación (≥ <%= Formato.numero(meta) %> DUTS)</h3></div>
        <div class="table-responsive"><table class="table table-uts"><thead><tr><th>Estudiante</th><th>Programa</th><th>Facultad</th><th class="text-right">DUTS</th></tr></thead>
        <tbody>
        <% if (aptos.isEmpty()) { %>
            <tr><td colspan="4" class="text-center text-muted">Todavía no hay estudiantes que alcancen la meta de graduación.</td></tr>
        <% } %>
        <% for (Usuario u : aptos) { %>
            <tr><td><%= Formato.esc(u.getNombreCompleto()) %></td><td><%= Formato.esc(u.getPrograma()) %></td><td><%= Formato.esc(u.getFacultad()) %></td><td class="text-right mov-in"><%= Formato.numero(u.getSaldo()) %></td></tr>
        <% } %>
        </tbody></table></div>
    </div></div>
</div></section>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
