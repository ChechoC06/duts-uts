<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.mavenproject2.dao.NoticiaDAO"%>
<%@page import="com.mycompany.mavenproject2.modelo.Noticia"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<% String titulo = "CRUD de novedades"; String activo = "extras"; %>
<%
    List<Noticia> noticias = new java.util.ArrayList<Noticia>();
    String errorDatos = null;
    try {
        noticias = new NoticiaDAO().listar();
    } catch (Exception ex) {
        errorDatos = ex.getMessage();
    }
    String hoyIso = Formato.fechaIso(new java.util.Date());
%>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item active">CRUD de novedades</li></ol></nav>
    <h1><i class="fa-solid fa-bullhorn"></i> Novedades y noticias · CRUD</h1><p>Publica, edita y elimina la información institucional del portal.</p></div>
</div>
<section class="section">
    <div class="container">
        <% if (errorDatos != null) { %><div class="alert alert-danger">No fue posible cargar las novedades: <%= Formato.esc(errorDatos) %></div><% } %>
        <div class="card card-uts"><div class="card-body">
            <div class="d-flex justify-content-between align-items-center mb-3"><h3 class="mb-0">Listado de novedades</h3><button class="btn btn-uts" onclick="nuevaNoticia()"><i class="fa-solid fa-plus"></i> Nueva novedad</button></div>
            <div class="table-responsive"><table class="table table-uts">
                <thead><tr><th>ID</th><th>Título</th><th>Categoría</th><th>Fecha</th><th>Autor</th><th class="text-center">Acciones</th></tr></thead>
                <tbody>
                <% if (noticias.isEmpty()) { %>
                    <tr><td colspan="6" class="text-center text-muted">No hay novedades publicadas.</td></tr>
                <% } %>
                <% for (Noticia n : noticias) { %>
                    <tr>
                        <td><%= n.getId() %></td>
                        <td><strong><%= Formato.esc(n.getTitulo()) %></strong><br><small class="text-muted"><%= Formato.esc(n.getResumen(90)) %></small></td>
                        <td><%= Formato.esc(n.getCategoria()) %></td>
                        <td><%= Formato.fecha(n.getFecha()) %></td>
                        <td><%= Formato.esc(n.getAutor()) %></td>
                        <td class="text-center acciones">
                            <button type="button" title="Editar" onclick="editarNoticia(this)"
                                    data-id="<%= n.getId() %>"
                                    data-titulo="<%= Formato.esc(n.getTitulo()) %>"
                                    data-contenido="<%= Formato.esc(n.getContenido()) %>"
                                    data-categoria="<%= Formato.esc(n.getCategoria()) %>"
                                    data-autor="<%= Formato.esc(n.getAutor()) %>"
                                    data-fecha="<%= Formato.fechaIso(n.getFecha()) %>"><i class="fa-solid fa-pencil"></i></button>
                            <form action="noticias" method="POST" class="d-inline" onsubmit="return confirm('¿Seguro que deseas eliminar esta novedad?');"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
                                <input type="hidden" name="accion" value="eliminar">
                                <input type="hidden" name="id" value="<%= n.getId() %>">
                                <button type="submit" title="Eliminar"><i class="fa-solid fa-trash"></i></button>
                            </form>
                        </td>
                    </tr>
                <% } %>
                </tbody></table></div>
        </div></div>
    </div>
</section>
<div class="modal fade" id="modalNoticia" tabindex="-1"><div class="modal-dialog modal-lg"><form id="formNoticia" class="modal-content" action="noticias" method="POST"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
    <input type="hidden" name="accion" id="noAccion" value="crear">
    <input type="hidden" name="id" id="noId" value="">
    <div class="modal-header"><h4 class="modal-title" id="modalNoticiaTitulo">Nueva novedad</h4><button type="button" class="close" data-dismiss="modal">&times;</button></div>
    <div class="modal-body"><div class="form-row">
        <div class="form-group col-md-8"><label>Título</label><input type="text" class="form-control" name="titulo" id="noTitulo" required></div>
        <div class="form-group col-md-4"><label>Categoría</label><select class="custom-select" name="categoria" id="noCategoria"><option>Institucional</option><option>Eventos</option><option>Beneficios</option><option>Académico</option><option>Bienestar</option></select></div>
        <div class="form-group col-md-6"><label>Autor</label><input type="text" class="form-control" name="autor" id="noAutor" value="Bienestar Institucional"></div>
        <div class="form-group col-md-6"><label>Fecha</label><input type="date" class="form-control" name="fecha" id="noFecha" value="<%= hoyIso %>" required></div>
        <div class="form-group col-12 mb-0"><label>Contenido</label><textarea class="form-control" name="contenido" id="noContenido" rows="6" placeholder="Escribe la novedad completa" required></textarea></div>
    </div></div>
    <div class="modal-footer"><button type="button" class="btn btn-outline-uts" data-dismiss="modal">Cancelar</button><button type="submit" class="btn btn-uts"><i class="fa-regular fa-floppy-disk"></i> Guardar</button></div>
</form></div></div>
<script>
    function nuevaNoticia() {
        document.getElementById('formNoticia').reset();
        document.getElementById('noAccion').value = 'crear';
        document.getElementById('noId').value = '';
        document.getElementById('noFecha').value = '<%= hoyIso %>';
        document.getElementById('noAutor').value = 'Bienestar Institucional';
        document.getElementById('modalNoticiaTitulo').textContent = 'Nueva novedad';
        $('#modalNoticia').modal('show');
    }
    function editarNoticia(btn) {
        var d = btn.dataset;
        document.getElementById('noAccion').value = 'actualizar';
        document.getElementById('noId').value = d.id;
        document.getElementById('noTitulo').value = d.titulo;
        document.getElementById('noContenido').value = d.contenido;
        document.getElementById('noCategoria').value = d.categoria;
        document.getElementById('noAutor').value = d.autor;
        document.getElementById('noFecha').value = d.fecha;
        document.getElementById('modalNoticiaTitulo').textContent = 'Editar novedad #' + d.id;
        $('#modalNoticia').modal('show');
    }
</script>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
