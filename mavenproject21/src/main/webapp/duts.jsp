<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.time.LocalDate"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.mavenproject2.dao.*"%>
<%@page import="com.mycompany.mavenproject2.modelo.*"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<% String titulo = "Dinero digital DUTS"; String activo = "cuenta"; %>
<%
    Integer uidObj = (Integer) session.getAttribute("usuarioId");
    if (uidObj == null) {
        response.sendRedirect("login.jsp?sesion=1");
        return;
    }
    int uid = uidObj.intValue();
    List<Movimiento> movimientos = new java.util.ArrayList<Movimiento>();
    Movimiento editar = null;
    BigDecimal saldo = BigDecimal.ZERO;
    BigDecimal ingMes = BigDecimal.ZERO;
    BigDecimal egrMes = BigDecimal.ZERO;
    String errorDatos = null;
    try {
        Usuario u = new UsuarioDAO().buscarPorId(uid);
        if (u != null) {
            saldo = u.getSaldo();
        }
        MovimientoDAO mdao = new MovimientoDAO();
        movimientos = mdao.listarPorUsuario(uid);
        LocalDate hoy = LocalDate.now();
        ingMes = mdao.ingresosEntre(uid, java.sql.Date.valueOf(hoy.withDayOfMonth(1)), java.sql.Date.valueOf(hoy));
        egrMes = mdao.egresosEntre(uid, java.sql.Date.valueOf(hoy.withDayOfMonth(1)), java.sql.Date.valueOf(hoy));
        String editarTxt = request.getParameter("editar");
        if (editarTxt != null && !editarTxt.trim().isEmpty()) {
            editar = mdao.buscar(Formato.entero(editarTxt, 0), uid);
        }
    } catch (Exception ex) {
        errorDatos = ex.getMessage();
    }
    String hoyIso = Formato.fechaIso(new java.util.Date());
%>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item active">Mis DUTS</li></ol></nav>
    <h1><i class="fa-solid fa-coins"></i> Dinero digital DUTS · CRUD</h1><p>Registra tus egresos y canjes y consulta tu historial. Los ingresos de DUTS los generan los eventos y las transferencias.</p></div>
</div>
<section class="section">
    <div class="container">
        <% if (errorDatos != null) { %><div class="alert alert-danger">No fue posible cargar los movimientos: <%= Formato.esc(errorDatos) %></div><% } %>
        <div class="row mb-4">
            <div class="col-md-4 mb-3"><div class="stat"><div class="etq">Saldo actual</div><div class="valor"><%= Formato.numero(saldo) %></div></div></div>
            <div class="col-md-4 mb-3"><div class="stat lime"><div class="etq">Ingresos del mes</div><div class="valor mov-in">+<%= Formato.numero(ingMes) %></div></div></div>
            <div class="col-md-4 mb-3"><div class="stat"><div class="etq">Egresos del mes</div><div class="valor mov-out">−<%= Formato.numero(egrMes) %></div></div></div>
        </div>

        <% if (editar != null) { %>
        <div class="card card-uts mb-4 border-left border-danger"><div class="card-body">
            <h3><i class="fa-solid fa-pencil"></i> Editar movimiento #<%= editar.getId() %></h3>
            <form action="duts" method="POST"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
                <input type="hidden" name="accion" value="actualizar">
                <input type="hidden" name="id" value="<%= editar.getId() %>">
                <div class="form-row">
                    <div class="form-group col-md-5"><label>Concepto</label><input type="text" class="form-control" name="concepto" value="<%= Formato.esc(editar.getConcepto()) %>" required></div>
                    <div class="form-group col-md-2"><label>Tipo</label><select class="custom-select" name="tipo">
                        <% if (esAdmin) { %>
                        <option <%= "Ingreso".equals(editar.getTipo()) ? "selected" : "" %>>Ingreso</option>
                        <option <%= "Evento".equals(editar.getTipo()) ? "selected" : "" %>>Evento</option>
                        <option <%= "Recibido".equals(editar.getTipo()) ? "selected" : "" %>>Recibido</option>
                        <% } %>
                        <option <%= "Egreso".equals(editar.getTipo()) ? "selected" : "" %>>Egreso</option>
                        <option <%= "Canje".equals(editar.getTipo()) ? "selected" : "" %>>Canje</option>
                    </select></div>
                    <div class="form-group col-md-2"><label>Monto</label><input type="number" class="form-control" name="monto" min="1" step="1" value="<%= editar.getMonto().toPlainString() %>" required></div>
                    <div class="form-group col-md-3"><label>Fecha</label><input type="date" class="form-control" name="fecha" value="<%= Formato.fechaIso(editar.getFecha()) %>" required></div>
                </div>
                <a href="duts.jsp" class="btn btn-outline-uts">Cancelar</a>
                <button type="submit" class="btn btn-uts float-right"><i class="fa-regular fa-floppy-disk"></i> Guardar cambios</button>
            </form>
        </div></div>
        <% } %>

        <div class="card card-uts"><div class="card-body">
            <div class="d-flex flex-wrap justify-content-between align-items-center mb-3">
                <h3 class="mb-0">Movimientos</h3>
                <div class="d-flex flex-wrap align-items-center">
                    <input type="search" id="buscarMov" class="form-control form-control-sm mr-2 mb-2" style="max-width:240px" placeholder="Buscar movimiento">
                    <a href="reporte.jsp" target="_blank" class="btn btn-sm btn-outline-uts mr-2 mb-2"><i class="fa-solid fa-file-pdf"></i> PDF</a>
                    <a href="exportar" class="btn btn-sm btn-outline-uts mr-2 mb-2"><i class="fa-solid fa-file-csv"></i> CSV</a>
                    <button class="btn btn-uts mb-2" data-toggle="modal" data-target="#modalDuts"><i class="fa-solid fa-plus"></i> Nuevo movimiento</button>
                </div>
            </div>
            <div class="table-responsive"><table class="table table-uts" id="tablaMovimientos">
                <thead><tr><th>ID</th><th>Fecha</th><th>Concepto</th><th>Tipo</th><th class="text-right">DUTS</th><th class="text-center">Acciones</th></tr></thead>
                <tbody>
                <% if (movimientos.isEmpty()) { %>
                    <tr><td colspan="6" class="text-center text-muted">Aún no tienes movimientos. Crea el primero con el botón «Nuevo movimiento».</td></tr>
                <% } %>
                <% for (Movimiento mov : movimientos) { %>
                    <tr class="fila-mov">
                        <td><%= mov.getId() %></td>
                        <td><%= Formato.fecha(mov.getFecha()) %></td>
                        <td class="concepto-mov"><%= Formato.esc(mov.getConcepto()) %></td>
                        <td><%= Formato.esc(mov.getTipo()) %></td>
                        <td class="text-right <%= mov.isIngreso() ? "mov-in" : "mov-out" %>"><%= mov.getSigno() %><%= Formato.numero(mov.getMonto()) %></td>
                        <td class="text-center acciones">
                            <% boolean editable = esAdmin || (mov.getEventoId() == null && ("Egreso".equals(mov.getTipo()) || "Canje".equals(mov.getTipo()))); %>
                            <% if (!editable) { %><span class="text-muted" title="Generado por el sistema"><i class="fa-solid fa-lock"></i></span><% } else { %>
                            <a href="duts.jsp?editar=<%= mov.getId() %>" title="Editar"><i class="fa-solid fa-pencil"></i></a>
                            <form action="duts" method="POST" class="d-inline" onsubmit="return confirm('¿Seguro que deseas eliminar este movimiento? El saldo se actualizará.');"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
                                <input type="hidden" name="accion" value="eliminar">
                                <input type="hidden" name="id" value="<%= mov.getId() %>">
                                <button type="submit" title="Eliminar"><i class="fa-solid fa-trash"></i></button>
                            </form>
                            <% } %>
                        </td>
                    </tr>
                <% } %>
                </tbody></table></div>
            <div id="paginacionMov" class="mt-2"></div>
        </div></div>
    </div>
</section>
<div class="modal fade" id="modalDuts" tabindex="-1"><div class="modal-dialog"><form class="modal-content" action="duts" method="POST"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
    <input type="hidden" name="accion" value="crear">
    <div class="modal-header"><h4 class="modal-title">Nuevo movimiento de DUTS</h4><button type="button" class="close" data-dismiss="modal">&times;</button></div>
    <div class="modal-body">
        <div class="form-group"><label>Concepto</label><input type="text" class="form-control" name="concepto" placeholder="Ej. Asistencia a evento" required></div>
        <div class="form-row"><div class="form-group col-6"><label>Tipo</label><select class="custom-select" name="tipo"><% if (esAdmin) { %><option>Ingreso</option><option>Evento</option><option>Recibido</option><% } %><option>Egreso</option><option>Canje</option></select></div>
        <div class="form-group col-6"><label>Monto (DUTS)</label><input type="number" class="form-control" name="monto" min="1" step="1" placeholder="0" required></div></div>
        <div class="form-group mb-0"><label>Fecha</label><input type="date" class="form-control" name="fecha" value="<%= hoyIso %>" required></div>
    </div>
    <div class="modal-footer"><button type="button" class="btn btn-outline-uts" data-dismiss="modal">Cancelar</button><button type="submit" class="btn btn-uts"><i class="fa-regular fa-floppy-disk"></i> Guardar</button></div>
</form></div></div>
<script>
    // Búsqueda + paginación (10 movimientos por página) sobre la tabla ya cargada.
    (function () {
        var input = document.getElementById('buscarMov');
        var filas = Array.prototype.slice.call(document.querySelectorAll('#tablaMovimientos tbody tr.fila-mov'));
        var nav = document.getElementById('paginacionMov');
        var POR_PAGINA = 10, pagina = 1;
        if (!filas.length) { return; }
        function pintar() {
            var texto = input ? input.value.toLowerCase() : '';
            var visibles = filas.filter(function (f) { return f.textContent.toLowerCase().indexOf(texto) > -1; });
            var paginas = Math.max(1, Math.ceil(visibles.length / POR_PAGINA));
            if (pagina > paginas) { pagina = paginas; }
            filas.forEach(function (f) { f.style.display = 'none'; });
            visibles.slice((pagina - 1) * POR_PAGINA, pagina * POR_PAGINA).forEach(function (f) { f.style.display = ''; });
            if (!nav) { return; }
            nav.innerHTML = '';
            if (paginas > 1) {
                for (var p = 1; p <= paginas; p++) {
                    var b = document.createElement('button');
                    b.type = 'button';
                    b.className = 'btn btn-sm mr-1 ' + (p === pagina ? 'btn-uts' : 'btn-outline-uts');
                    b.textContent = p;
                    b.onclick = (function (n) { return function () { pagina = n; pintar(); }; })(p);
                    nav.appendChild(b);
                }
            }
        }
        if (input) { input.addEventListener('keyup', function () { pagina = 1; pintar(); }); }
        pintar();
    })();
</script>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
