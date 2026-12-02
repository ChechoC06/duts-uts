<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page isErrorPage="true"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<% String titulo = "Página no disponible"; String activo = ""; %>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%
    Object uriError = request.getAttribute("javax.servlet.error.request_uri");
    if (exception != null) {
        application.log("DUTS-Pay: error en " + (uriError == null ? "ruta desconocida" : uriError), exception);
    }
%>
<section class="section">
    <div class="container text-center">
        <div class="card card-uts mx-auto" style="max-width:680px"><div class="card-body p-5">
            <div class="icon-box mx-auto"><i class="fa-solid fa-triangle-exclamation"></i></div>
            <h1 class="mt-2">No pudimos mostrar esta página</h1>
            <% Object estado = request.getAttribute("javax.servlet.error.status_code"); %>
            <% if (estado != null && "403".equals(String.valueOf(estado))) { %>
            <p class="text-muted">Tu sesión expiró o el formulario ya no es válido. Vuelve a cargar la página e inténtalo de nuevo.</p>
            <% } else { %>
            <p class="text-muted">El recurso solicitado no existe o ocurrió un error interno. Puedes volver al inicio e intentarlo de nuevo.</p>
            <% } %>
            <p class="small text-muted">Código de estado: <strong><%= request.getAttribute("javax.servlet.error.status_code") %></strong></p>
            <% if (uriError != null) { %><p class="small text-muted">Ruta: <code><%= Formato.esc(String.valueOf(uriError)) %></code></p><% } %>
            <% if (exception != null) { %>
            <p class="small text-muted">Detalle técnico: <code><%= Formato.esc(exception.toString()) %></code></p>
            <details class="text-left small"><summary>Ver traza completa</summary><pre class="bg-light p-2 mt-2" style="white-space:pre-wrap"><% java.io.StringWriter sw = new java.io.StringWriter(); exception.printStackTrace(new java.io.PrintWriter(sw)); out.print(Formato.esc(sw.toString())); %></pre></details>
            <% } %>
            <a href="index.jsp" class="btn btn-uts mt-3"><i class="fa-solid fa-house"></i> Volver al inicio</a>
        </div></div>
    </div>
</section>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
