<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.mavenproject2.dao.*"%>
<%@page import="com.mycompany.mavenproject2.modelo.*"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<% String titulo = "Eventos UTS"; String activo = "eventos";
   String categoria = request.getParameter("categoria");
   if (categoria == null || categoria.trim().isEmpty()) {
       categoria = "Todos";
   }
   List<Evento> eventos = new java.util.ArrayList<Evento>();
   String errorDatos = null;
   try { eventos = new EventoDAO().listarPorCategoria(categoria); } catch (Exception ex) { errorDatos = ex.getMessage(); }
   Object uidObj = session.getAttribute("usuarioId");
   int uid = uidObj instanceof Integer ? (Integer) uidObj : -1;
   InscripcionDAO inscripcionDAO = new InscripcionDAO(); %>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item active">Eventos</li></ol></nav>
    <h1><i class="fa-solid fa-calendar-days"></i> Eventos UTS</h1><p>Conoce los eventos institucionales e inscríbete para obtener DUTS.</p></div>
</div>
<section class="section">
    <div class="container">
        <% if (errorDatos != null) { %><div class="alert alert-danger">No fue posible cargar los eventos: <%= Formato.esc(errorDatos) %></div><% } %>
        <div class="d-flex flex-wrap justify-content-between mb-4">
            <div class="btn-group mb-2">
                <a href="eventos.jsp?categoria=Todos" class="btn <%= "Todos".equals(categoria) ? "btn-uts" : "btn-outline-uts" %>">Todos</a>
                <a href="eventos.jsp?categoria=Deportivo" class="btn <%= "Deportivo".equals(categoria) ? "btn-uts" : "btn-outline-uts" %>">Deportivos</a>
                <a href="eventos.jsp?categoria=Cultural" class="btn <%= "Cultural".equals(categoria) ? "btn-uts" : "btn-outline-uts" %>">Culturales</a>
                <a href="eventos.jsp?categoria=Académico" class="btn <%= "Académico".equals(categoria) ? "btn-uts" : "btn-outline-uts" %>">Académicos</a>
            </div>
            <input type="search" id="buscarEvento" class="form-control mb-2" style="max-width:280px" placeholder="Buscar evento">
        </div>
        <div class="row" id="contenedorEventos">
        <% if (eventos.isEmpty()) { %>
            <div class="col-12"><div class="alert alert-light border text-center">No hay eventos para esta categoría.</div></div>
        <% } %>
        <% for (Evento e : eventos) {
               int inscritos = 0;
               boolean yaInscrito = false;
               String cuposTexto = "Cupos ilimitados";
               try {
                   inscritos = inscripcionDAO.contarPorEvento(e.getId());
                   if (uid > 0) {
                       yaInscrito = inscripcionDAO.existe(uid, e.getId());
                   }
                   if (e.getCupos() > 0) {
                       cuposTexto = (e.getCupos() - inscritos) + " de " + e.getCupos() + " cupos disponibles";
                   }
               } catch (Exception ignored) { }
               boolean pasado = e.getFecha() != null
                       && new java.sql.Date(e.getFecha().getTime()).toLocalDate().isBefore(java.time.LocalDate.now());
               boolean lleno = e.getCupos() > 0 && inscritos >= e.getCupos();
        %>
            <div class="col-md-6 col-lg-3 mb-4 tarjeta-evento">
                <div class="card card-uts h-100">
                    <div class="card-foto foto" style="--img:url('img/<%= Formato.esc(e.getImagen() == null ? "campus.jpg" : e.getImagen()) %>')"></div>
                    <div class="card-body d-flex flex-column">
                        <span class="badge-duts align-self-start">+<%= Formato.numero(e.getDuts()) %> DUTS</span>
                        <h4 class="mt-2"><%= Formato.esc(e.getNombre()) %></h4>
                        <p class="small"><%= Formato.esc(e.getDescripcion()) %></p>
                        <ul class="list-unstyled small text-muted">
                            <li><i class="fa-regular fa-calendar"></i> <%= Formato.fecha(e.getFecha()) %></li>
                            <li><i class="fa-solid fa-location-dot"></i> <%= Formato.esc(e.getSede()) %></li>
                            <li><i class="fa-solid fa-user-group"></i> <%= Formato.esc(cuposTexto) %></li>
                            <li><i class="fa-solid fa-building"></i> <%= Formato.esc(e.getOrganizador()) %></li>
                        </ul>
                        <% if (uid <= 0) { %>
                            <a href="login.jsp?sesion=1" class="btn btn-uts btn-sm mt-auto"><i class="fa-solid fa-right-to-bracket"></i> Ingresa para inscribirte</a>
                        <% } else if (yaInscrito) { %>
                            <span class="badge badge-success align-self-start mt-auto"><i class="fa-solid fa-circle-check"></i> Ya estás inscrito</span>
                        <% } else if (pasado) { %>
                            <span class="badge badge-secondary align-self-start mt-auto"><i class="fa-solid fa-clock-rotate-left"></i> Evento finalizado</span>
                        <% } else if (lleno) { %>
                            <span class="badge badge-warning align-self-start mt-auto"><i class="fa-solid fa-user-slash"></i> Sin cupos disponibles</span>
                        <% } else { %>
                            <form action="inscripcion" method="POST" class="mt-auto"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
                                <input type="hidden" name="accion" value="inscribir">
                                <input type="hidden" name="eventoId" value="<%= e.getId() %>">
                                <button type="submit" class="btn btn-uts btn-sm w-100"><i class="fa-solid fa-user-check"></i> Inscribirme</button>
                            </form>
                        <% } %>
                    </div>
                </div>
            </div>
        <% } %>
        </div>
    </div>
</section>
<section class="section bg-white" id="duts">
    <div class="container">
        <div class="section-title"><h2>Eventos con DUTS: ¿dónde puedo obtenerlos?</h2><p>Compara cuánto paga cada evento y quién lo organiza.</p></div>
        <div class="table-responsive"><table class="table table-uts">
            <thead><tr><th>Evento</th><th>Categoría</th><th>Organiza</th><th>Fecha</th><th>Sede</th><th class="text-right">DUTS que otorga</th></tr></thead>
            <tbody>
            <% for (Evento e : eventos) { %>
                <tr><td><strong><%= Formato.esc(e.getNombre()) %></strong></td><td><%= Formato.esc(e.getCategoria()) %></td><td><%= Formato.esc(e.getOrganizador()) %></td><td><%= Formato.fecha(e.getFecha()) %></td><td><%= Formato.esc(e.getSede()) %></td><td class="text-right mov-in">+<%= Formato.numero(e.getDuts()) %></td></tr>
            <% } %>
            </tbody></table></div>
    </div>
</section>
<script>
    (function () {
        var input = document.getElementById('buscarEvento');
        if (!input) { return; }
        input.addEventListener('keyup', function () {
            var texto = input.value.toLowerCase();
            var tarjetas = document.querySelectorAll('.tarjeta-evento');
            for (var i = 0; i < tarjetas.length; i++) {
                tarjetas[i].style.display = tarjetas[i].textContent.toLowerCase().indexOf(texto) > -1 ? '' : 'none';
            }
        });
    })();
</script>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
