<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.mycompany.mavenproject2.dao.UsuarioDAO"%>
<%@page import="com.mycompany.mavenproject2.modelo.Usuario"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<% String titulo = "Ingreso de información"; String activo = "cuenta"; %>
<%
    Integer uidObj = (Integer) session.getAttribute("usuarioId");
    if (uidObj == null) {
        response.sendRedirect("login.jsp?sesion=1");
        return;
    }
    Usuario u = null;
    String errorDatos = null;
    try {
        u = new UsuarioDAO().buscarPorId((Integer) uidObj);
    } catch (Exception ex) {
        errorDatos = ex.getMessage();
    }
    if (u == null) {
        response.sendRedirect("login.jsp?sesion=1");
        return;
    }
    com.mycompany.mavenproject2.util.ReglasAcademicas.Nivel nivelPerfil = com.mycompany.mavenproject2.util.ReglasAcademicas.dePrograma(u.getPrograma());
    if (nivelPerfil == null) {
        nivelPerfil = u.getSemestre() >= com.mycompany.mavenproject2.util.ReglasAcademicas.Nivel.INGENIERIA.getMinimo()
                ? com.mycompany.mavenproject2.util.ReglasAcademicas.Nivel.INGENIERIA
                : com.mycompany.mavenproject2.util.ReglasAcademicas.Nivel.TECNOLOGIA;
    }
%>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item"><a href="perfil.jsp">Perfil</a></li><li class="breadcrumb-item active">Ingreso de información</li></ol></nav>
    <h1><i class="fa-solid fa-pen-to-square"></i> Ingreso de información</h1><p>Completa o actualiza tus datos para mantener tu perfil al día.</p></div>
</div>
<section class="section"><div class="container">
    <% if (errorDatos != null) { %><div class="alert alert-danger">No fue posible cargar tus datos: <%= Formato.esc(errorDatos) %></div><% } %>
    <div class="card card-uts mx-auto" style="max-width:860px"><div class="card-body p-4">
    <form action="perfil" method="POST"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
        <input type="hidden" name="accion" value="info">
        <h4><i class="fa-solid fa-address-card"></i> Datos personales</h4><hr>
        <div class="form-row">
            <div class="form-group col-md-6"><label>Nombres</label><input type="text" class="form-control" name="nombres" value="<%= Formato.esc(u.getNombres()) %>" required></div>
            <div class="form-group col-md-6"><label>Apellidos</label><input type="text" class="form-control" name="apellidos" value="<%= Formato.esc(u.getApellidos()) %>" required></div>
            <div class="form-group col-md-6"><label>Correo institucional (no editable)</label><input type="email" class="form-control" value="<%= Formato.esc(u.getCorreo()) %>" disabled></div>
            <div class="form-group col-md-6"><label>Teléfono celular</label><input type="tel" class="form-control" name="telefono" value="<%= Formato.esc(u.getTelefono()) %>" placeholder="Ej. 3001234567"></div>
            <div class="form-group col-md-6"><label>Fecha de nacimiento</label><input type="date" class="form-control" name="nacimiento" value="<%= Formato.fechaIso(u.getNacimiento()) %>"></div>
            <div class="form-group col-md-6"><label>Ciudad de residencia</label><input type="text" class="form-control" name="ciudad" value="<%= Formato.esc(u.getCiudad()) %>" placeholder="Ej. Bucaramanga"></div>
            <div class="form-group col-12"><label>Dirección</label><input type="text" class="form-control" name="direccion" value="<%= Formato.esc(u.getDireccion()) %>" placeholder="Ej. Calle 10 # 20-30"></div>
        </div>
        <h4 class="mt-3"><i class="fa-solid fa-graduation-cap"></i> Información académica</h4><hr>
        <div class="form-row">
            <div class="form-group col-md-4"><label>Código estudiantil</label><input type="text" class="form-control" name="codigo" value="<%= Formato.esc(u.getCodigo()) %>" placeholder="Ej. 2023-0001"></div>
            <div class="form-group col-md-4"><label>Jornada</label><select class="custom-select" name="jornada"><option <%= "Diurna".equals(u.getJornada()) ? "selected" : "" %>>Diurna</option><option <%= "Nocturna".equals(u.getJornada()) ? "selected" : "" %>>Nocturna</option><option <%= "Mixta".equals(u.getJornada()) ? "selected" : "" %>>Mixta</option></select></div>
            <div class="form-group col-md-4"><label>Año de ingreso</label><input type="number" class="form-control" name="ingreso" min="2000" max="2030" value="<%= u.getIngreso() > 0 ? u.getIngreso() : "2024" %>"></div>
            <div class="form-group col-md-4"><label>Semestre actual</label><input type="number" class="form-control" name="semestre" min="<%= nivelPerfil.getMinimo() %>" max="<%= nivelPerfil.getMaximo() %>" value="<%= u.getSemestre() %>" required><small class="form-text text-muted"><%= nivelPerfil.descripcionRango() %></small></div>
            <div class="form-group col-md-8"><label>Programa académico</label><input type="text" class="form-control" value="<%= Formato.esc(u.getPrograma()) %>" disabled></div>
        </div>
        <h4 class="mt-3"><i class="fa-solid fa-heart-pulse"></i> Contacto de emergencia</h4><hr>
        <div class="form-row">
            <div class="form-group col-md-6"><label>Nombre completo</label><input type="text" class="form-control" name="emergNombre" value="<%= Formato.esc(u.getEmergNombre()) %>"></div>
            <div class="form-group col-md-6"><label>Teléfono</label><input type="tel" class="form-control" name="emergTel" value="<%= Formato.esc(u.getEmergTel()) %>"></div>
        </div>
        <a href="perfil.jsp" class="btn btn-outline-uts">Cancelar</a>
        <button type="submit" class="btn btn-uts float-right"><i class="fa-regular fa-floppy-disk"></i> Guardar información</button>
    </form>
    </div></div>
</div></section>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
