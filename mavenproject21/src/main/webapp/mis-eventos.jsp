<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.mavenproject2.dao.InscripcionDAO"%>
<%@page import="com.mycompany.mavenproject2.modelo.Inscripcion"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<% String titulo = "Mis inscripciones"; String activo = "eventos"; %>
<%
    Integer uidObj = (Integer) session.getAttribute("usuarioId");
    if (uidObj == null) {
        response.sendRedirect("login.jsp?sesion=1");
        return;
    }
    int uid = uidObj.intValue();
    List<Inscripcion> inscripciones = new java.util.ArrayList<Inscripcion>();
    String errorDatos = null;
    try {
        inscripciones = new InscripcionDAO().listarPorUsuario(uid);
    } catch (Exception ex) {
        errorDatos = ex.getMessage();
    }
%>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item"><a href="eventos.jsp">Eventos</a></li><li class="breadcrumb-item active">Mis inscripciones</li></ol></nav>
    <h1><i class="fa-solid fa-ticket"></i> Mis inscripciones</h1><p>Eventos en los que estás registrado. Puedes darte de baja antes de la fecha.</p></div>
</div>
<section class="section">
    <div class="container">
        <% if (errorDatos != null) { %><div class="alert alert-danger">No fue posible cargar tus inscripciones: <%= Formato.esc(errorDatos) %></div><% } %>
        <div class="card card-uts"><div class="card-body">
            <div class="table-responsive"><table class="table table-uts">
                <thead><tr><th>Evento</th><th>Fecha</th><th>Sede</th><th>DUTS</th><th>Estado</th><th class="text-center">Acciones</th></tr></thead>
                <tbody>
                <% if (inscripciones.isEmpty()) { %>
                    <tr><td colspan="6" class="text-center text-muted">No tienes inscripciones activas. <a href="eventos.jsp">Explora los eventos disponibles</a>.</td></tr>
                <% } %>
                <% for (Inscripcion i : inscripciones) { %>
                    <tr>
                        <td><strong><%= Formato.esc(i.getEventoNombre()) %></strong><br><small class="text-muted"><%= Formato.esc(i.getOrganizador()) %></small></td>
                        <td><%= Formato.fecha(i.getEventoFecha()) %></td>
                        <td><%= Formato.esc(i.getEventoSede()) %></td>
                        <td class="mov-in">+<%= Formato.numero(i.getEventoDuts()) %></td>
                        <td><span class="badge badge-success"><%= Formato.esc(i.getEstado()) %></span></td>
                        <td class="text-center">
                            <% if (i.getEventoFecha() != null && new java.sql.Date(i.getEventoFecha().getTime()).toLocalDate().isBefore(java.time.LocalDate.now())) { %>
                            <span class="badge badge-secondary">Evento realizado</span>
                            <% } else { %>
                            <form action="inscripcion" method="POST" class="d-inline" onsubmit="return confirm('¿Seguro que quieres cancelar tu inscripción? Se descontarán los DUTS abonados por el evento.');"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
                                <input type="hidden" name="accion" value="cancelar">
                                <input type="hidden" name="eventoId" value="<%= i.getEventoId() %>">
                                <button type="submit" class="btn btn-sm btn-uts"><i class="fa-solid fa-user-minus"></i> Darme de baja</button>
                            </form>
                            <% } %>
                        </td>
                    </tr>
                <% } %>
                </tbody></table></div>
            <p class="small text-muted mb-0 mt-2"><i class="fa-solid fa-circle-info"></i> Al inscribirte, los DUTS del evento se abonan automáticamente a tu cuenta. Si cancelas, el abono se reversa para mantener la consistencia del saldo.</p>
        </div></div>
    </div>
</section>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
