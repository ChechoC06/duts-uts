<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.mavenproject2.dao.UsuarioDAO"%>
<%@page import="com.mycompany.mavenproject2.modelo.Usuario"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<% String titulo = "Top 12 Uteístas"; String activo = "extras";
   List<Usuario> top = new java.util.ArrayList<Usuario>();
   String errorDatos = null;
   try { top = new UsuarioDAO().top(12); } catch (Exception ex) { errorDatos = ex.getMessage(); } %>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item active">Top 12</li></ol></nav>
    <h1><i class="fa-solid fa-trophy"></i> Top 12 · Estudiantes con mayor DUTS</h1><p>Ranking institucional «Top Uteísta» calculado en tiempo real.</p></div>
</div>
<section class="section"><div class="container">
    <% if (errorDatos != null) { %><div class="alert alert-danger">No fue posible cargar el ranking: <%= Formato.esc(errorDatos) %></div><% } %>
    <% if (top.isEmpty()) { %>
        <div class="alert alert-light border text-center">Aún no hay estudiantes en el ranking.</div>
    <% } else { %>
    <div class="row mb-4">
        <% int[] orden = {1, 0, 2}; String[] clases = {"plata", "oro", "bronce"};
           for (int k = 0; k < 3 && k < top.size(); k++) {
               int idx = orden[k];
               if (idx >= top.size()) { continue; }
               Usuario p = top.get(idx);
        %>
        <div class="col-md-4 mb-3 <%= k == 1 ? "order-md-2" : (k == 0 ? "order-md-1" : "order-md-3") %>"><div class="podio" <%= k == 1 ? "style=\"padding-top:2.2rem;padding-bottom:2.2rem\"" : "" %>>
            <i class="fa-solid fa-crown"></i><div class="mt-1"><span class="rank-n <%= clases[k] %>"><%= idx + 1 %></span></div>
            <h4 class="mt-2 mb-0"><%= Formato.esc(p.getNombreCompleto()) %></h4><small class="text-muted"><%= Formato.esc(p.getFacultad()) %></small>
            <div class="stat mt-2 border-0 shadow-none p-0"><div class="valor"><%= Formato.numero(p.getSaldo()) %></div><div class="etq">DUTS</div></div>
        </div></div>
        <% } %>
    </div>
    <div class="card card-uts"><div class="card-body">
        <div class="d-flex flex-wrap justify-content-between mb-3"><h3>Clasificación general</h3><span class="badge-duts"><%= top.size() %> estudiantes</span></div>
        <div class="table-responsive"><table class="table table-uts">
            <thead><tr><th>#</th><th>Estudiante</th><th>Programa</th><th>Facultad</th><th style="min-width:180px">DUTS</th></tr></thead>
            <tbody>
            <% for (int i = 0; i < top.size(); i++) { Usuario p = top.get(i); int w = 100 - i * 4; if (w < 12) { w = 12; } %>
                <tr><td><span class="rank-n"><%= i + 1 %></span></td><td><strong><%= Formato.esc(p.getNombreCompleto()) %></strong></td><td><%= Formato.esc(p.getPrograma()) %></td><td><%= Formato.esc(p.getFacultad()) %></td><td><div class="bar-h" style="width:<%= w %>%"><%= Formato.numero(p.getSaldo()) %></div></td></tr>
            <% } %>
            </tbody></table></div>
    </div></div>
    <% } %>
</div></section>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
