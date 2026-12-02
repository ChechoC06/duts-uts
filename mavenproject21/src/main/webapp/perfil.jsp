<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="com.mycompany.mavenproject2.dao.*"%>
<%@page import="com.mycompany.mavenproject2.modelo.*"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<% String titulo = "Perfil del usuario"; String activo = "cuenta"; %>
<%
    Integer uidObj = (Integer) session.getAttribute("usuarioId");
    if (uidObj == null) {
        response.sendRedirect("login.jsp?sesion=1");
        return;
    }
    int uid = uidObj.intValue();
    Usuario u = null;
    int eventosAsistidos = 0;
    int totalMovimientos = 0;
    String errorDatos = null;
    int meta = 70000;
    try {
        Object m = application.getAttribute("metaDuts");
        if (m instanceof Integer) {
            meta = (Integer) m;
        }
        u = new UsuarioDAO().buscarPorId(uid);
        MovimientoDAO mdao = new MovimientoDAO();
        eventosAsistidos = mdao.contarPorTipo(uid, "Evento");
        totalMovimientos = mdao.listarPorUsuario(uid).size();
    } catch (Exception ex) {
        errorDatos = ex.getMessage();
    }
    if (u == null) {
        session.invalidate();
        response.sendRedirect("login.jsp?sesion=1");
        return;
    }
    BigDecimal saldo = u.getSaldo();
    double avance = meta > 0 ? saldo.doubleValue() * 100.0 / meta : 0;
    if (avance > 100) {
        avance = 100;
    }
    String sinDato = "<span class=\"text-muted\">Sin registrar</span>";
%>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item active">Perfil</li></ol></nav>
    <h1><i class="fa-solid fa-user"></i> Perfil del usuario</h1><p>Consulta y actualiza tus datos personales y académicos.</p></div>
</div>
<section class="section">
    <div class="container">
        <% if (errorDatos != null) { %><div class="alert alert-danger">No fue posible cargar todo el perfil: <%= Formato.esc(errorDatos) %></div><% } %>
        <div class="row">
            <div class="col-lg-4 mb-4"><div class="card card-uts text-center"><div class="card-body">
                <div class="avatar mb-3"><i class="fa-solid fa-user"></i></div>
                <h3><%= Formato.esc(u.getNombreCompleto()) %></h3>
                <p class="text-muted mb-1"><%= u.isAdministrador() ? "Administrador DUTS-Pay" : "Estudiante activo de pregrado" %></p>
                <span class="badge-duts"><%= Formato.numero(saldo) %> DUTS</span>
                <% if (u.isAdministrador()) { %><span class="badge badge-dark ml-1">ADMIN</span><% } %>
                <hr>
                <a href="ingreso-informacion.jsp" class="btn btn-uts btn-block"><i class="fa-solid fa-pen"></i> Editar información</a>
                <button class="btn btn-outline-uts btn-block" data-toggle="modal" data-target="#modalClave"><i class="fa-solid fa-key"></i> Cambiar contraseña</button>
                <a href="logout" class="btn btn-outline-uts btn-block"><i class="fa-solid fa-right-from-bracket"></i> Cerrar sesión</a>
            </div></div></div>
            <div class="col-lg-8 mb-4">
                <div class="card card-uts mb-4"><div class="card-body">
                    <h3>Información personal y académica</h3>
                    <dl class="row mb-0">
                        <dt class="col-sm-4">Correo institucional</dt><dd class="col-sm-8"><%= Formato.esc(u.getCorreo()) %></dd>
                        <dt class="col-sm-4">Documento</dt><dd class="col-sm-8"><%= u.getTipoDoc() == null ? sinDato : Formato.esc(u.getTipoDoc()) + " · " + Formato.esc(u.getDocumento()) %></dd>
                        <dt class="col-sm-4">Teléfono</dt><dd class="col-sm-8"><%= u.getTelefono() == null || u.getTelefono().isEmpty() ? sinDato : Formato.esc(u.getTelefono()) %></dd>
                        <dt class="col-sm-4">Facultad</dt><dd class="col-sm-8"><%= u.getFacultad() == null ? sinDato : Formato.esc(u.getFacultad()) %></dd>
                        <dt class="col-sm-4">Programa</dt><dd class="col-sm-8"><%= u.getPrograma() == null ? sinDato : Formato.esc(u.getPrograma()) %></dd>
                        <dt class="col-sm-4">Sede</dt><dd class="col-sm-8"><%= u.getSede() == null ? sinDato : Formato.esc(u.getSede()) %></dd>
                        <dt class="col-sm-4">Semestre</dt><dd class="col-sm-8"><%= u.getSemestre() %></dd>
                        <dt class="col-sm-4">Código estudiantil</dt><dd class="col-sm-8"><%= u.getCodigo() == null || u.getCodigo().isEmpty() ? sinDato : Formato.esc(u.getCodigo()) %></dd>
                        <dt class="col-sm-4">Jornada</dt><dd class="col-sm-8"><%= u.getJornada() == null || u.getJornada().isEmpty() ? sinDato : Formato.esc(u.getJornada()) %></dd>
                        <dt class="col-sm-4">Ciudad / dirección</dt><dd class="col-sm-8"><%= (u.getCiudad() == null || u.getCiudad().isEmpty()) ? sinDato : Formato.esc(u.getCiudad()) + " · " + Formato.esc(u.getDireccion() == null ? "" : u.getDireccion()) %></dd>
                        <dt class="col-sm-4">Contacto de emergencia</dt><dd class="col-sm-8"><%= (u.getEmergNombre() == null || u.getEmergNombre().isEmpty()) ? sinDato : Formato.esc(u.getEmergNombre()) + " · " + Formato.esc(u.getEmergTel() == null ? "" : u.getEmergTel()) %></dd>
                        <dt class="col-sm-4">Eventos asistidos</dt><dd class="col-sm-8"><%= eventosAsistidos %> · <%= totalMovimientos %> movimientos registrados</dd>
                    </dl>
                </div></div>
                <div class="card card-uts"><div class="card-body">
                    <h3>Progreso de graduación</h3>
                    <div class="baro mb-2"><div class="progress-bar" style="width:<%= String.format(java.util.Locale.US, "%.1f", avance) %>%"><%= String.format(java.util.Locale.US, "%.1f", avance) %> %</div></div>
                    <small class="text-muted"><%= Formato.numero(saldo) %> / <%= Formato.numero(meta) %> DUTS</small>
                    <h4 class="mt-4">Actividad de la cuenta</h4>
                    <ul class="timeline mb-0">
                        <li><strong>Último acceso:</strong> <%= Formato.fechaHora(u.getUltimoAcceso()) %></li>
                        <li><strong>Registro en la plataforma:</strong> <%= Formato.fecha(u.getCreadoEn()) %></li>
                        <li><strong>Rol:</strong> <%= u.isAdministrador() ? "Administrador" : "Estudiante" %></li>
                    </ul>
                </div></div>
            </div>
        </div>
    </div>
</section>
<div class="modal fade" id="modalClave" tabindex="-1"><div class="modal-dialog"><form class="modal-content" action="perfil" method="POST"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
    <input type="hidden" name="accion" value="clave">
    <div class="modal-header"><h4 class="modal-title">Cambiar contraseña</h4><button type="button" class="close" data-dismiss="modal">&times;</button></div>
    <div class="modal-body">
        <div class="form-group"><label>Contraseña actual</label><input type="password" class="form-control" name="actual" required></div>
        <div class="form-group"><label>Nueva contraseña</label><input type="password" class="form-control" name="nueva" minlength="8" placeholder="Mínimo 8 caracteres" required></div>
        <div class="form-group mb-0"><label>Confirmar nueva contraseña</label><input type="password" class="form-control" name="confirmar" required></div>
    </div>
    <div class="modal-footer"><button type="button" class="btn btn-outline-uts" data-dismiss="modal">Cancelar</button><button type="submit" class="btn btn-uts"><i class="fa-solid fa-key"></i> Actualizar contraseña</button></div>
</form></div></div>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
