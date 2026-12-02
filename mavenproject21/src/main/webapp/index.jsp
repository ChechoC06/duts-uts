<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.mavenproject2.dao.*"%>
<%@page import="com.mycompany.mavenproject2.modelo.*"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<% String titulo = "Inicio"; String activo = "inicio";
   List<Evento> destacados = new java.util.ArrayList<Evento>();
   List<Noticia> noticias = new java.util.ArrayList<Noticia>();
   try {
       destacados = new EventoDAO().listarProximos(3);
       noticias = new NoticiaDAO().ultimas(3);
   } catch (Exception ignored) { }
   Object uidIdx = session.getAttribute("usuarioId"); %>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<header class="hero foto" style="--img:url('img/campus.jpg')">
    <div class="container">
        <span class="tag"><i class="fa-solid fa-coins"></i> MONEDA VIRTUAL UTEÍSTA</span>
        <h1>DUTS-Pay: participa, acumula y avanza hacia tu graduación</h1>
        <p class="lead mt-3">La plataforma financiera de las Unidades Tecnológicas de Santander donde cada evento institucional suma DUTS a tu cuenta.</p>
        <% if (uidIdx == null) { %>
        <a href="registro.jsp" class="btn btn-lime btn-lg mr-2 mt-2"><i class="fa-solid fa-user-plus"></i> Crear mi cuenta</a>
        <a href="login.jsp" class="btn btn-outline-light btn-lg mt-2"><i class="fa-solid fa-right-to-bracket"></i> Ingresar</a>
        <% } else { %>
        <a href="dashboard.jsp" class="btn btn-lime btn-lg mr-2 mt-2"><i class="fa-solid fa-chart-line"></i> Ir a mi panel</a>
        <a href="eventos.jsp" class="btn btn-outline-light btn-lg mt-2"><i class="fa-solid fa-calendar-days"></i> Ver eventos</a>
        <% } %>
    </div>
</header>

<section class="section">
    <div class="container">
        <div class="section-title"><h2>Menú inicial</h2><p>Accede rápidamente a las secciones principales del portal.</p></div>
        <div class="row">
            <div class="col-6 col-md-4 col-lg-2 mb-4"><a href="dashboard.jsp" class="card card-uts text-center p-3"><div class="icon-box mx-auto"><i class="fa-solid fa-wallet"></i></div><h4>Mi cuenta</h4><p class="small mb-0">Saldo y promedios</p></a></div>
            <div class="col-6 col-md-4 col-lg-2 mb-4"><a href="enviar.jsp" class="card card-uts text-center p-3"><div class="icon-box mx-auto"><i class="fa-solid fa-paper-plane"></i></div><h4>Enviar DUTS</h4><p class="small mb-0">Transfiere a otro</p></a></div>
            <div class="col-6 col-md-4 col-lg-2 mb-4"><a href="eventos.jsp" class="card card-uts text-center p-3"><div class="icon-box mx-auto"><i class="fa-solid fa-calendar-days"></i></div><h4>Eventos</h4><p class="small mb-0">Dónde ganar DUTS</p></a></div>
            <div class="col-6 col-md-4 col-lg-2 mb-4"><a href="top12.jsp" class="card card-uts text-center p-3"><div class="icon-box mx-auto"><i class="fa-solid fa-trophy"></i></div><h4>Top 12</h4><p class="small mb-0">Mayor acumulado</p></a></div>
            <div class="col-6 col-md-4 col-lg-2 mb-4"><a href="calculadora.jsp" class="card card-uts text-center p-3"><div class="icon-box mx-auto"><i class="fa-solid fa-calculator"></i></div><h4>Calculadoras</h4><p class="small mb-0">DUTS y notas</p></a></div>
            <div class="col-6 col-md-4 col-lg-2 mb-4"><a href="funcionalidades.jsp" class="card card-uts text-center p-3"><div class="icon-box mx-auto"><i class="fa-solid fa-layer-group"></i></div><h4>Funciones</h4><p class="small mb-0">10 herramientas</p></a></div>
        </div>
    </div>
</section>

<section class="section bg-white">
    <div class="container">
        <div class="row align-items-center">
            <div class="col-lg-6 mb-4">
                <h2>¿Qué es DUTS-Pay?</h2>
                <p>Las UTS realizan actividades como el Rally de Observación, la Semana por la Paz, el Desafío Uteísta y los torneos ASCUN, pero hasta ahora no existía un sistema que reuniera los incentivos que recibe cada estudiante.</p>
                <p>DUTS-Pay resuelve esto con una moneda virtual, el <strong>DUTS</strong>: consulta tu saldo, transfiere a otros estudiantes, inscríbete en eventos y mide tu avance hacia la meta simulada de <strong>70.000 DUTS</strong>.</p>
                <h4 class="mt-4">Tu avance hacia la graduación</h4>
                <div class="baro"><div class="progress-bar" style="width:26.4%">26,4 %</div></div>
                <p class="small text-muted mt-1">Ejemplo: 18.450 de 70.000 DUTS acumulados.</p>
                <a href="funcionalidades.jsp" class="btn btn-outline-uts btn-sm"><i class="fa-solid fa-layer-group"></i> Conoce las 10 funcionalidades</a>
            </div>
            <div class="col-lg-6 mb-4">
                <video controls preload="none" poster="img/campus.jpg">
                    <source src="video/duts-pay.mp4" type="video/mp4">
                    Tu navegador no soporta video HTML5.
                </video>
                <p class="small text-muted mt-2 text-center"><i class="fa-solid fa-film"></i> Video de presentación de DUTS-Pay (archivo <code>video/duts-pay.mp4</code>).</p>
            </div>
        </div>
    </div>
</section>

<section class="section">
    <div class="container">
        <div class="section-title"><h2>Eventos destacados</h2><p>Participa y gana DUTS en la vida universitaria de las UTS.</p></div>
        <div class="row">
            <% if (destacados.isEmpty()) { %>
                <div class="col-12"><div class="alert alert-light border text-center">No hay eventos próximos cargados. <a href="eventos.jsp">Ver todos los eventos</a>.</div></div>
            <% } %>
            <% for (Evento e : destacados) { %>
            <div class="col-md-4 mb-4"><div class="card card-uts h-100">
                <div class="card-foto foto" style="--img:url('img/<%= Formato.esc(e.getImagen() == null ? "campus.jpg" : e.getImagen()) %>')"></div>
                <div class="card-body d-flex flex-column">
                    <span class="badge-duts align-self-start">+<%= Formato.numero(e.getDuts()) %> DUTS</span>
                    <h4 class="mt-2"><%= Formato.esc(e.getNombre()) %></h4>
                    <p class="small"><%= Formato.esc(e.getDescripcion()) %></p>
                    <p class="small text-muted mb-2"><i class="fa-regular fa-calendar"></i> <%= Formato.fecha(e.getFecha()) %> · <i class="fa-solid fa-location-dot"></i> <%= Formato.esc(e.getSede()) %></p>
                    <a href="eventos.jsp" class="btn btn-sm btn-outline-uts mt-auto">Ver evento</a>
                </div></div></div>
            <% } %>
        </div>
    </div>
</section>

<section class="section bg-white">
    <div class="container">
        <div class="section-title"><h2>Novedades y noticias</h2><p>La información más reciente de Bienestar Institucional y DUTS-Pay.</p></div>
        <div class="row">
            <% if (noticias.isEmpty()) { %>
                <div class="col-12"><div class="alert alert-light border text-center">Aún no hay novedades publicadas.</div></div>
            <% } %>
            <% for (Noticia n : noticias) { %>
            <div class="col-md-4 mb-4"><div class="card card-uts h-100"><div class="card-body d-flex flex-column">
                <span class="badge-duts align-self-start"><%= Formato.esc(n.getCategoria()) %></span>
                <h4 class="mt-2"><%= Formato.esc(n.getTitulo()) %></h4>
                <p class="small text-muted"><i class="fa-regular fa-calendar"></i> <%= Formato.fecha(n.getFecha()) %></p>
                <p class="small"><%= Formato.esc(n.getResumen(150)) %></p>
                <a href="novedades.jsp" class="btn btn-sm btn-outline-uts mt-auto">Leer más</a>
            </div></div></div>
            <% } %>
        </div>
        <div class="text-center mt-2"><a href="novedades.jsp" class="btn btn-uts"><i class="fa-regular fa-newspaper"></i> Ver todas las novedades</a></div>
    </div>
</section>

<section class="section">
    <div class="container">
        <div class="section-title"><h2>Nuestras sedes</h2><p>DUTS-Pay está disponible para estudiantes de todas las sedes de las UTS.</p></div>
        <div class="row text-center">
            <div class="col-6 col-md-3 mb-3"><div class="icon-box mx-auto"><i class="fa-solid fa-building-columns"></i></div><h4>Bucaramanga</h4><p class="small">Sede principal<br>Ciudadela Real de Minas</p></div>
            <div class="col-6 col-md-3 mb-3"><div class="icon-box mx-auto"><i class="fa-solid fa-building-columns"></i></div><h4>Barrancabermeja</h4><p class="small">Carrera 36D # 65-20<br>Barrio La Esperanza</p></div>
            <div class="col-6 col-md-3 mb-3"><div class="icon-box mx-auto"><i class="fa-solid fa-building-columns"></i></div><h4>Piedecuesta</h4><p class="small">Kilómetro 2<br>vía Guatiguará</p></div>
            <div class="col-6 col-md-3 mb-3"><div class="icon-box mx-auto"><i class="fa-solid fa-building-columns"></i></div><h4>Vélez</h4><p class="small">Calle 12 # 5-33<br>Barrio La Esperanza</p></div>
        </div>
    </div>
</section>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
