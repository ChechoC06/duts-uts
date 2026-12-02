<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.mavenproject2.dao.*"%>
<%@page import="com.mycompany.mavenproject2.modelo.*"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<%
    Integer uidObj = (Integer) session.getAttribute("usuarioId");
    if (uidObj == null) {
        response.sendRedirect("login.jsp?sesion=1");
        return;
    }
    int uid = uidObj.intValue();
    Usuario u = null;
    List<Movimiento> movimientos = new java.util.ArrayList<Movimiento>();
    BigDecimal ingresos = BigDecimal.ZERO;
    BigDecimal egresos = BigDecimal.ZERO;
    try {
        u = new UsuarioDAO().buscarPorId(uid);
        if (u != null) {
            MovimientoDAO dao = new MovimientoDAO();
            movimientos = dao.listarPorUsuario(uid);
            ingresos = dao.totalIngresos(uid);
            egresos = dao.totalEgresos(uid);
        }
    } catch (Exception ex) {
        // Se reporta más abajo si no fue posible cargar los datos.
    }
    if (u == null) {
        response.sendRedirect("login.jsp?sesion=1");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Extracto DUTS-Pay · <%= Formato.esc(u.getNombreCompleto()) %></title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <style>
        body{font-family:Arial,Helvetica,sans-serif;color:#1F1A1A;margin:28px;font-size:13px}
        .cabecera{display:flex;justify-content:space-between;align-items:center;border-bottom:3px solid #6D100A;padding-bottom:12px;margin-bottom:16px}
        .cabecera img{height:58px}
        h1{color:#6D100A;font-size:22px;margin:0 0 4px}
        h2{color:#6D100A;font-size:16px;margin:22px 0 8px}
        .datos{display:grid;grid-template-columns:1fr 1fr;gap:4px 24px;font-size:12px;margin-bottom:8px}
        .datos strong{color:#6D100A}
        table{width:100%;border-collapse:collapse;margin-top:8px}
        th{background:#6D100A;color:#fff;text-align:left;padding:7px;font-size:12px}
        td{border-bottom:1px solid #e3d6d4;padding:6px 7px;font-size:12px}
        tr:nth-child(even) td{background:#FAF7F6}
        .der{text-align:right}.in{color:#2e7d32;font-weight:bold}.out{color:#6D100A;font-weight:bold}
        .resumen{margin-top:14px;display:flex;gap:30px;font-size:13px}
        .pie{margin-top:28px;border-top:1px solid #ccc;padding-top:10px;font-size:10px;color:#666;text-align:center}
        .acciones{margin-bottom:16px}
        .btn{background:#6D100A;color:#fff;border:0;padding:9px 16px;border-radius:5px;cursor:pointer;font-weight:bold;margin-right:8px}
        .btn-sec{background:#fff;color:#6D100A;border:2px solid #6D100A;text-decoration:none;padding:7px 14px;border-radius:5px;font-weight:bold}
        @media print{.acciones{display:none}body{margin:0}@page{margin:18mm}}
    </style>
</head>
<body>
    <div class="acciones">
        <button class="btn" onclick="window.print()"><i class="fa-solid fa-print"></i> Imprimir / Guardar como PDF</button>
        <a href="duts.jsp" class="btn-sec"><i class="fa-solid fa-arrow-left"></i> Volver a Mis DUTS</a>
    </div>
    <div class="cabecera">
        <div>
            <h1>Extracto de movimientos DUTS-Pay</h1>
            <div>Unidades Tecnológicas de Santander · Plataforma de moneda digital</div>
            <div>Generado el <%= Formato.fechaHora(new java.util.Date()) %></div>
        </div>
        <img src="img/logo-uts.png" alt="Logo UTS">
    </div>
    <div class="datos">
        <div><strong>Estudiante:</strong> <%= Formato.esc(u.getNombreCompleto()) %></div>
        <div><strong>Correo:</strong> <%= Formato.esc(u.getCorreo()) %></div>
        <div><strong>Documento:</strong> <%= Formato.esc(u.getDocumento()) %></div>
        <div><strong>Programa:</strong> <%= Formato.esc(u.getPrograma()) %></div>
        <div><strong>Sede:</strong> <%= Formato.esc(u.getSede()) %></div>
        <div><strong>Saldo actual:</strong> <%= Formato.numero(u.getSaldo()) %> DUTS</div>
    </div>
    <h2>Movimientos</h2>
    <table>
        <thead><tr><th>ID</th><th>Fecha</th><th>Concepto</th><th>Tipo</th><th class="der">Monto (DUTS)</th></tr></thead>
        <tbody>
        <% if (movimientos.isEmpty()) { %>
            <tr><td colspan="5">Sin movimientos registrados.</td></tr>
        <% } %>
        <% for (Movimiento m : movimientos) { %>
            <tr>
                <td><%= m.getId() %></td>
                <td><%= Formato.fecha(m.getFecha()) %></td>
                <td><%= Formato.esc(m.getConcepto()) %></td>
                <td><%= Formato.esc(m.getTipo()) %></td>
                <td class="der <%= m.isIngreso() ? "in" : "out" %>"><%= m.getSigno() %><%= Formato.numero(m.getMonto()) %></td>
            </tr>
        <% } %>
        </tbody>
    </table>
    <div class="resumen">
        <div><strong>Total ingresos:</strong> <span class="in">+<%= Formato.numero(ingresos) %></span></div>
        <div><strong>Total egresos:</strong> <span class="out">−<%= Formato.numero(egresos) %></span></div>
        <div><strong>Saldo actual:</strong> <%= Formato.numero(u.getSaldo()) %> DUTS</div>
    </div>
    <div class="pie">
        DUTS-Pay · Proyecto del curso Java Web · Unidades Tecnológicas de Santander<br>
        Calle de los Estudiantes No. 9-82, Ciudadela Real de Minas, Bucaramanga · PBX (+57) 607 691 7700
    </div>
</body>
</html>
