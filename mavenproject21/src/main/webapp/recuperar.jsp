<%@page contentType="text/html" pageEncoding="UTF-8"%>
<% String titulo = "Recuperar contraseña"; String activo = ""; %>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item"><a href="login.jsp">Ingresar</a></li><li class="breadcrumb-item active">Recuperar contraseña</li></ol></nav>
    <h1><i class="fa-solid fa-key"></i> Recuperación de contraseña</h1><p>Valida tu identidad y recibe una contraseña temporal.</p></div>
</div>
<section class="section">
    <div class="container">
        <div class="row">
            <div class="col-lg-6 mb-4">
                <div class="card card-uts"><div class="card-body p-4">
                    <h3>Valida tus datos</h3>
                    <p class="small text-muted">Por seguridad solicitamos tu correo institucional y el número de documento registrado.</p>
                    <form action="recuperar" method="POST"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
                        <div class="form-group"><label for="correo">Correo institucional</label>
                            <input type="email" class="form-control" id="correo" name="correo" value="<%= com.mycompany.mavenproject2.util.Formato.esc(request.getParameter("correo")) %>" placeholder="usuario@correo.uts.edu.co" required></div>
                        <div class="form-group"><label for="documento">Número de documento</label>
                            <input type="text" class="form-control" id="documento" name="documento" placeholder="Sin puntos ni espacios" required></div>
                        <a href="login.jsp" class="btn btn-outline-uts">Volver</a>
                        <button type="submit" class="btn btn-uts float-right"><i class="fa-solid fa-unlock-keyhole"></i> Generar contraseña temporal</button>
                    </form>
                </div></div>
            </div>
            <div class="col-lg-6 mb-4">
                <div class="card card-uts"><div class="card-body">
                    <h3><i class="fa-solid fa-shield-halved"></i> ¿Cómo funciona?</h3>
                    <ol class="small">
                        <li>Ingresa el correo institucional con el que te registraste.</li>
                        <li>Confirma tu número de documento de identidad.</li>
                        <li>El sistema genera una contraseña temporal y la muestra en pantalla.</li>
                        <li>Inicia sesión con esa clave y cámbiala desde tu perfil.</li>
                    </ol>
                    <div class="alert alert-light border mb-0 small"><i class="fa-solid fa-circle-info text-danger"></i> En un entorno productivo este código se enviaría al correo institucional; en el prototipo se muestra directamente para facilitar las pruebas académicas.</div>
                </div></div>
            </div>
        </div>
        <%
            String temporal = (String) request.getAttribute("temporal");
            String correoRec = (String) request.getAttribute("correoRecuperado");
            if (temporal != null) {
        %>
        <div class="card card-uts mx-auto" style="max-width:720px"><div class="card-body text-center p-4">
            <h3 class="text-success"><i class="fa-solid fa-circle-check"></i> Contraseña temporal generada</h3>
            <p class="mb-2">Para la cuenta <strong><%= com.mycompany.mavenproject2.util.Formato.esc(correoRec) %></strong> usa esta clave:</p>
            <div class="mock mb-3" style="font-size:1.75rem;font-weight:800;letter-spacing:.15em;color:var(--uts-red)"><%= temporal %></div>
            <a href="login.jsp" class="btn btn-uts"><i class="fa-solid fa-right-to-bracket"></i> Ir a iniciar sesión</a>
            <p class="small text-muted mt-3 mb-0">Recuerda cambiarla en <strong>Mi perfil → Cambiar contraseña</strong>.</p>
        </div></div>
        <% } %>
    </div>
</section>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
