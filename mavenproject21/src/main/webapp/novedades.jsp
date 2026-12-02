<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.mavenproject2.dao.NoticiaDAO"%>
<%@page import="com.mycompany.mavenproject2.modelo.Noticia"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<% String titulo = "Novedades y noticias"; String activo = "eventos";
   List<Noticia> noticias = new java.util.ArrayList<Noticia>();
   String errorDatos = null;
   try { noticias = new NoticiaDAO().listar(); } catch (Exception ex) { errorDatos = ex.getMessage(); } %>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item active">Novedades</li></ol></nav>
    <h1><i class="fa-regular fa-newspaper"></i> Novedades y noticias de las UTS</h1><p>Información institucional, eventos y beneficios de DUTS-Pay.</p></div>
</div>
<section class="section">
    <div class="container">
        <% if (errorDatos != null) { %><div class="alert alert-danger">No fue posible cargar las novedades: <%= Formato.esc(errorDatos) %></div><% } %>
        <% if (noticias.isEmpty()) { %>
            <div class="alert alert-light border text-center">Aún no hay novedades publicadas.</div>
        <% } else { %>
        <div class="row">
            <% for (Noticia n : noticias) { %>
            <div class="col-md-6 col-lg-4 mb-4">
                <div class="card card-uts h-100"><div class="card-body d-flex flex-column">
                    <span class="badge-duts align-self-start"><%= Formato.esc(n.getCategoria()) %></span>
                    <h4 class="mt-2"><%= Formato.esc(n.getTitulo()) %></h4>
                    <p class="small text-muted mb-2"><i class="fa-regular fa-calendar"></i> <%= Formato.fecha(n.getFecha()) %> · <i class="fa-solid fa-user-pen"></i> <%= Formato.esc(n.getAutor()) %></p>
                    <p class="small"><%= Formato.esc(n.getContenido()) %></p>
                </div></div>
            </div>
            <% } %>
        </div>
        <% } %>
    </div>
</section>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
