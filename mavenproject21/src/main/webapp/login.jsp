<%@page contentType="text/html" pageEncoding="UTF-8"%>
<% String titulo = "Iniciar sesión"; String activo = ""; %>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<%
    String correoLogin = (String) request.getAttribute("correo");
    if (correoLogin == null) {
        correoLogin = request.getParameter("correo");
    }
    if (correoLogin == null) {
        correoLogin = "";
    }
%>
<div class="auth-wrap">
    <div class="container">
        <div class="row auth-card mx-auto" style="max-width:920px">
            <div class="col-md-5 auth-side foto" style="--img:url('img/campus.jpg')">
                <span class="logo-box"><img src="img/logo-uts.png" alt="Logo UTS"></span>
                <h2>Bienvenido a DUTS-Pay</h2>
                <p>Ingresa con tu cuenta institucional para consultar tu saldo, enviar DUTS y participar en los eventos de las UTS.</p>
                <div class="small mt-3" style="color:#f6e3e1">
                    <strong class="text-white">Cuentas de prueba</strong><br>
                    Estudiante: samuel.gonzalez@correo.uts.edu.co · uts2026<br>
                    Administrador: admin@uts.edu.co · admin123
                </div>
            </div>
            <div class="col-md-7 auth-form">
                <h2>Iniciar sesión</h2>
                <p class="text-muted">Ingresa tus datos para continuar.</p>
                <form action="login" method="POST" autocomplete="on"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
                    <div class="form-group">
                        <label for="correo">Correo institucional</label>
                        <div class="input-group"><div class="input-group-prepend"><span class="input-group-text"><i class="fa-solid fa-envelope"></i></span></div>
                        <input type="email" class="form-control" id="correo" name="correo" value="<%= com.mycompany.mavenproject2.util.Formato.esc(correoLogin) %>" placeholder="usuario@correo.uts.edu.co" required></div>
                    </div>
                    <div class="form-group">
                        <label for="clave">Contraseña</label>
                        <div class="input-group"><div class="input-group-prepend"><span class="input-group-text"><i class="fa-solid fa-lock"></i></span></div>
                        <input type="password" class="form-control" id="clave" name="clave" placeholder="Tu contraseña" required></div>
                    </div>
                    <div class="d-flex justify-content-between mb-3">
                        <div class="custom-control custom-checkbox"><input type="checkbox" class="custom-control-input" id="recordar" name="recordar"><label class="custom-control-label" for="recordar">Recordarme</label></div>
                        <a href="recuperar.jsp" class="small">¿Olvidaste tu contraseña?</a>
                    </div>
                    <button type="submit" class="btn btn-uts btn-block btn-lg">Ingresar <i class="fa-solid fa-right-to-bracket"></i></button>
                </form>
                <p class="text-center mt-4 mb-0">¿Aún no tienes cuenta? <a href="registro.jsp"><strong>Regístrate aquí</strong></a></p>
            </div>
        </div>
    </div>
</div>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
