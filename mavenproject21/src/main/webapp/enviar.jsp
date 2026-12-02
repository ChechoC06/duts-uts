<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.mavenproject2.dao.*"%>
<%@page import="com.mycompany.mavenproject2.modelo.*"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<% String titulo = "Enviar DUTS"; String activo = "cuenta"; %>
<%
    Integer uidObj = (Integer) session.getAttribute("usuarioId");
    if (uidObj == null) {
        response.sendRedirect("login.jsp?sesion=1");
        return;
    }
    int uid = uidObj.intValue();
    BigDecimal saldo = BigDecimal.ZERO;
    List<Movimiento> envios = new java.util.ArrayList<Movimiento>();
    String errorDatos = null;
    try {
        Usuario u = new UsuarioDAO().buscarPorId(uid);
        if (u != null) {
            saldo = u.getSaldo();
        }
        List<Movimiento> todos = new MovimientoDAO().listarPorUsuario(uid);
        for (Movimiento mov : todos) {
            if (mov.getTipo().equalsIgnoreCase("Egreso") && mov.getConcepto().toLowerCase().startsWith("transferencia enviada")) {
                envios.add(mov);
                if (envios.size() >= 5) {
                    break;
                }
            }
        }
    } catch (Exception ex) {
        errorDatos = ex.getMessage();
    }
    long maxEnvio = saldo.longValue();
    if (maxEnvio < 1) {
        maxEnvio = 1;
    }
%>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item active">Enviar DUTS</li></ol></nav>
    <h1><i class="fa-solid fa-paper-plane"></i> Enviar DUTS a otro estudiante</h1><p>Transfiere saldo en tiempo real a otro usuario registrado.</p></div>
</div>
<section class="section">
    <div class="container">
        <% if (errorDatos != null) { %><div class="alert alert-danger">No fue posible cargar tu saldo: <%= Formato.esc(errorDatos) %></div><% } %>
        <div class="row">
        <div class="col-lg-7 mb-4"><div class="card card-uts"><div class="card-body p-4">
            <form action="transferir" method="POST"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
                <div class="form-group"><label for="destino">Correo institucional del destinatario</label>
                    <div class="input-group"><div class="input-group-prepend"><span class="input-group-text"><i class="fa-solid fa-user"></i></span></div><input type="email" class="form-control" id="destino" name="destino" placeholder="destinatario@correo.uts.edu.co" required></div></div>
                <div class="form-group"><label for="monto">Monto a enviar (DUTS)</label>
                    <div class="input-group"><div class="input-group-prepend"><span class="input-group-text"><i class="fa-solid fa-coins"></i></span></div><input type="number" class="form-control" id="monto" name="monto" min="1" max="<%= maxEnvio %>" step="1" placeholder="0" required></div>
                    <small class="text-muted">Tu saldo disponible es de <strong><%= Formato.numero(saldo) %> DUTS</strong>.</small></div>
                <div class="form-group"><label for="mensaje">Mensaje (opcional)</label><textarea class="form-control" id="mensaje" name="mensaje" rows="3" maxlength="140" placeholder="Ej. Pago de mi parte del proyecto"></textarea></div>
                <button type="submit" class="btn btn-uts btn-lg"><i class="fa-solid fa-paper-plane"></i> Enviar DUTS</button>
            </form>
        </div></div></div>
        <div class="col-lg-5 mb-4"><div class="card card-uts"><div class="card-body">
            <h3>Últimos envíos</h3>
            <% if (envios.isEmpty()) { %><p class="small text-muted">Todavía no has enviado DUTS a otros estudiantes.</p><% } %>
            <ul class="list-unstyled mb-0">
                <% for (Movimiento mov : envios) { %>
                <li class="d-flex justify-content-between border-bottom py-2"><span><%= Formato.fecha(mov.getFecha()) %> · <%= Formato.esc(mov.getConcepto()) %></span><span class="mov-out">−<%= Formato.numero(mov.getMonto()) %></span></li>
                <% } %>
            </ul>
            <div class="alert alert-light border mt-3 mb-0 small"><i class="fa-solid fa-shield-halved text-danger"></i> Por tu seguridad no se permiten saldos negativos ni transferencias a cuentas inexistentes. La operación se registra en una transacción JDBC.</div>
        </div></div></div>
    </div></div>
</section>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
