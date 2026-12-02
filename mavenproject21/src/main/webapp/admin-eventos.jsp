<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.mavenproject2.dao.*"%>
<%@page import="com.mycompany.mavenproject2.modelo.*"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<% String titulo = "Gestión de eventos"; String activo = "eventos"; %>
<%
    List<Evento> eventos = new java.util.ArrayList<Evento>();
    String errorDatos = null;
    java.util.Map<Integer, Integer> inscritos = new java.util.HashMap<Integer, Integer>();
    try {
        EventoDAO edao = new EventoDAO();
        InscripcionDAO idao = new InscripcionDAO();
        eventos = edao.listar();
        for (Evento e : eventos) {
            inscritos.put(e.getId(), idao.contarPorEvento(e.getId()));
        }
    } catch (Exception ex) {
        errorDatos = ex.getMessage();
    }
    String hoyIso = Formato.fechaIso(new java.util.Date());
%>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item active">Gestión de eventos</li></ol></nav>
    <h1><i class="fa-solid fa-gears"></i> Eventos · CRUD</h1><p>Panel para administradores y Bienestar Universitario.</p></div>
</div>
<section class="section">
    <div class="container">
        <% if (errorDatos != null) { %><div class="alert alert-danger">No fue posible cargar los eventos: <%= Formato.esc(errorDatos) %></div><% } %>
        <div class="card card-uts"><div class="card-body">
            <div class="d-flex justify-content-between align-items-center mb-3"><h3 class="mb-0">Listado de eventos</h3><button class="btn btn-uts" onclick="nuevoEvento()"><i class="fa-solid fa-plus"></i> Nuevo evento</button></div>
            <div class="table-responsive"><table class="table table-uts">
                <thead><tr><th>ID</th><th>Evento</th><th>Categoría</th><th>Fecha</th><th>Sede</th><th>DUTS</th><th>Cupos</th><th>Inscritos</th><th class="text-center">Acciones</th></tr></thead>
                <tbody>
                <% if (eventos.isEmpty()) { %>
                    <tr><td colspan="9" class="text-center text-muted">No hay eventos registrados. Crea el primero.</td></tr>
                <% } %>
                <% for (Evento e : eventos) {
                       int ins = inscritos.get(e.getId()) == null ? 0 : inscritos.get(e.getId());
                %>
                    <tr>
                        <td><%= e.getId() %></td>
                        <td><strong><%= Formato.esc(e.getNombre()) %></strong><br><small class="text-muted"><%= Formato.esc(e.getOrganizador()) %></small></td>
                        <td><%= Formato.esc(e.getCategoria()) %></td>
                        <td><%= Formato.fecha(e.getFecha()) %></td>
                        <td><%= Formato.esc(e.getSede()) %></td>
                        <td class="mov-in">+<%= Formato.numero(e.getDuts()) %></td>
                        <td><%= e.getCupos() %></td>
                        <td><%= ins %></td>
                        <td class="text-center acciones">
                            <button type="button" title="Editar" onclick="editarEvento(this)"
                                    data-id="<%= e.getId() %>"
                                    data-nombre="<%= Formato.esc(e.getNombre()) %>"
                                    data-categoria="<%= Formato.esc(e.getCategoria()) %>"
                                    data-fecha="<%= Formato.fechaIso(e.getFecha()) %>"
                                    data-sede="<%= Formato.esc(e.getSede()) %>"
                                    data-duts="<%= e.getDuts().toPlainString() %>"
                                    data-cupos="<%= e.getCupos() %>"
                                    data-descripcion="<%= Formato.esc(e.getDescripcion()) %>"
                                    data-organizador="<%= Formato.esc(e.getOrganizador()) %>"
                                    data-imagen="<%= Formato.esc(e.getImagen()) %>"><i class="fa-solid fa-pencil"></i></button>
                            <form action="eventos" method="POST" class="d-inline" onsubmit="return confirm('¿Seguro que deseas eliminar este evento? Se cancelarán las inscripciones y se reversarán los DUTS abonados.');"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
                                <input type="hidden" name="accion" value="eliminar">
                                <input type="hidden" name="id" value="<%= e.getId() %>">
                                <button type="submit" title="Eliminar"><i class="fa-solid fa-trash"></i></button>
                            </form>
                        </td>
                    </tr>
                <% } %>
                </tbody></table></div>
        </div></div>
    </div>
</section>
<div class="modal fade" id="modalEvento" tabindex="-1"><div class="modal-dialog modal-lg"><form id="formEvento" class="modal-content" action="eventos" method="POST"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
    <input type="hidden" name="accion" id="evAccion" value="crear">
    <input type="hidden" name="id" id="evId" value="">
    <div class="modal-header"><h4 class="modal-title" id="modalEventoTitulo">Nuevo evento</h4><button type="button" class="close" data-dismiss="modal">&times;</button></div>
    <div class="modal-body"><div class="form-row">
        <div class="form-group col-md-8"><label>Nombre del evento</label><input type="text" class="form-control" name="nombre" id="evNombre" placeholder="Ej. Rally de Observación UTS" required></div>
        <div class="form-group col-md-4"><label>Categoría</label><select class="custom-select" name="categoria" id="evCategoria"><option>Deportivo</option><option>Cultural</option><option>Académico</option><option>Científico</option></select></div>
        <div class="form-group col-md-4"><label>Fecha</label><input type="date" class="form-control" name="fecha" id="evFecha" value="<%= hoyIso %>" required></div>
        <div class="form-group col-md-4"><label>Sede</label><select class="custom-select" name="sede" id="evSede"><option>Bucaramanga</option><option>Barrancabermeja</option><option>Piedecuesta</option><option>Vélez</option><option>Todas las sedes</option></select></div>
        <div class="form-group col-md-2"><label>DUTS</label><input type="number" class="form-control" name="duts" id="evDuts" min="0" step="1" required></div>
        <div class="form-group col-md-2"><label>Cupos</label><input type="number" class="form-control" name="cupos" id="evCupos" min="1" required></div>
        <div class="form-group col-md-6"><label>Organiza</label><input type="text" class="form-control" name="organizador" id="evOrganizador" placeholder="Ej. Bienestar Institucional"></div>
        <div class="form-group col-md-6"><label>Imagen (archivo en /img)</label><input type="text" class="form-control" name="imagen" id="evImagen" value="evento-rally.jpg"></div>
        <div class="form-group col-12 mb-0"><label>Descripción</label><textarea class="form-control" name="descripcion" id="evDescripcion" rows="3" placeholder="Describe el evento"></textarea></div>
    </div></div>
    <div class="modal-footer"><button type="button" class="btn btn-outline-uts" data-dismiss="modal">Cancelar</button><button type="submit" class="btn btn-uts"><i class="fa-regular fa-floppy-disk"></i> Guardar</button></div>
</form></div></div>
<script>
    function nuevoEvento() {
        document.getElementById('formEvento').reset();
        document.getElementById('evAccion').value = 'crear';
        document.getElementById('evId').value = '';
        document.getElementById('evFecha').value = '<%= hoyIso %>';
        document.getElementById('evImagen').value = 'evento-rally.jpg';
        document.getElementById('modalEventoTitulo').textContent = 'Nuevo evento';
        $('#modalEvento').modal('show');
    }
    function editarEvento(btn) {
        var d = btn.dataset;
        document.getElementById('evAccion').value = 'actualizar';
        document.getElementById('evId').value = d.id;
        document.getElementById('evNombre').value = d.nombre;
        document.getElementById('evCategoria').value = d.categoria;
        document.getElementById('evFecha').value = d.fecha;
        document.getElementById('evSede').value = d.sede;
        document.getElementById('evDuts').value = d.duts;
        document.getElementById('evCupos').value = d.cupos;
        document.getElementById('evOrganizador').value = d.organizador;
        document.getElementById('evImagen').value = d.imagen;
        document.getElementById('evDescripcion').value = d.descripcion;
        document.getElementById('modalEventoTitulo').textContent = 'Editar evento #' + d.id;
        $('#modalEvento').modal('show');
    }
</script>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
