<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.math.RoundingMode"%>
<%@page import="java.time.LocalDate"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.mavenproject2.dao.*"%>
<%@page import="com.mycompany.mavenproject2.modelo.*"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<%@page import="com.mycompany.mavenproject2.util.Promedios"%>
<%!
    private BigDecimal div(BigDecimal valor, int partes) {
        if (valor == null) {
            return BigDecimal.ZERO;
        }
        return valor.divide(BigDecimal.valueOf(partes), 0, RoundingMode.HALF_UP);
    }
%>
<% String titulo = "Mi cuenta"; String activo = "cuenta"; %>
<%
    Integer uidObj = (Integer) session.getAttribute("usuarioId");
    if (uidObj == null) {
        response.sendRedirect("login.jsp?sesion=1");
        return;
    }
    int uid = uidObj.intValue();
    Usuario usuarioActual = null;
    BigDecimal saldo = BigDecimal.ZERO;
    BigDecimal ingMes = BigDecimal.ZERO;
    BigDecimal egrMes = BigDecimal.ZERO;
    BigDecimal promSemana = BigDecimal.ZERO;
    BigDecimal promMes = BigDecimal.ZERO;
    BigDecimal promSemestre = BigDecimal.ZERO;
    BigDecimal promAno = BigDecimal.ZERO;
    int eventosAsistidos = 0;
    List<Movimiento> ultimos = new java.util.ArrayList<Movimiento>();
    List<Evento> proximos = new java.util.ArrayList<Evento>();
    List<Object[]> resumen = new java.util.ArrayList<Object[]>();
    String errorDatos = null;
    int meta = 70000;
    boolean esAdminDash = "ADMIN".equalsIgnoreCase(String.valueOf(session.getAttribute("rol")));
    List<Movimiento> historial = new java.util.ArrayList<Movimiento>();
    List<Evento> proximosTodos = new java.util.ArrayList<Evento>();
    List<Usuario> topRanking = new java.util.ArrayList<Usuario>();
    int posicion = 0;
    List<Object[]> cobrosPendientes = new java.util.ArrayList<Object[]>();
    int cobrosEnviados = 0;
    int totalEstudiantes = 0;
    int totalAptos = 0;
    BigDecimal circulante = BigDecimal.ZERO;
    List<Object[]> afluencia = new java.util.ArrayList<Object[]>();
    String errorExtras = null;
    try {
        Object m = application.getAttribute("metaDuts");
        if (m instanceof Integer) {
            meta = (Integer) m;
        }
        UsuarioDAO udao = new UsuarioDAO();
        usuarioActual = udao.buscarPorId(uid);
        if (usuarioActual == null) {
            session.invalidate();
            response.sendRedirect("login.jsp?sesion=1");
            return;
        }
        saldo = usuarioActual.getSaldo();
        MovimientoDAO mdao = new MovimientoDAO();
        LocalDate hoy = LocalDate.now();
        ingMes = mdao.ingresosEntre(uid, java.sql.Date.valueOf(hoy.withDayOfMonth(1)), java.sql.Date.valueOf(hoy));
        egrMes = mdao.egresosEntre(uid, java.sql.Date.valueOf(hoy.withDayOfMonth(1)), java.sql.Date.valueOf(hoy));
        historial = mdao.listarPorUsuario(uid);
        promSemana = Promedios.calcular(historial, Promedios.Periodo.SEMANA, hoy).getPromedioIngresos();
        promMes = Promedios.calcular(historial, Promedios.Periodo.MES, hoy).getPromedioIngresos();
        promSemestre = Promedios.calcular(historial, Promedios.Periodo.SEMESTRE, hoy).getPromedioIngresos();
        promAno = Promedios.calcular(historial, Promedios.Periodo.ANIO, hoy).getPromedioIngresos();
        eventosAsistidos = mdao.contarPorTipo(uid, "Evento");
        ultimos = mdao.listarUltimos(uid, 6);
        resumen = mdao.resumenMensual(uid, 6);
        proximosTodos = new EventoDAO().listarProximos(8);
        proximos = proximosTodos.size() > 3 ? new java.util.ArrayList<Evento>(proximosTodos.subList(0, 3)) : proximosTodos;
    } catch (Exception ex) {
        errorDatos = ex.getMessage();
    }
    // Datos de las funcionalidades 3-10: en un bloque aparte para que un fallo no oculte los indicadores principales.
    try {
        UsuarioDAO udaoX = new UsuarioDAO();
        topRanking = udaoX.top(5);
        posicion = udaoX.posicionRanking(uid);
        CobroDAO cdao = new CobroDAO();
        cobrosPendientes = cdao.pendientesPara(uid);
        cobrosEnviados = cdao.contarEnviadasPendientes(uid);
        if (esAdminDash) {
            totalEstudiantes = udaoX.contarPorRol("ESTUDIANTE");
            circulante = udaoX.sumarSaldos();
            totalAptos = udaoX.aptosParaGraduacion(BigDecimal.valueOf(meta)).size();
            afluencia = new EventoDAO().afluencia(5);
        }
    } catch (Exception ex) {
        errorExtras = ex.getMessage();
    }
    double avance = meta > 0 ? saldo.doubleValue() * 100.0 / meta : 0;
    if (avance > 100) {
        avance = 100;
    }
    BigDecimal falta = BigDecimal.valueOf(meta).subtract(saldo);
    if (falta.compareTo(BigDecimal.ZERO) < 0) {
        falta = BigDecimal.ZERO;
    }
    // Proyección del barómetro (funcionalidad 2)
    BigDecimal sumaEventos = BigDecimal.ZERO;
    int nEventos = 0;
    for (Movimiento mv : historial) {
        if ("Evento".equalsIgnoreCase(mv.getTipo())) {
            sumaEventos = sumaEventos.add(mv.getMonto());
            nEventos++;
        }
    }
    long promEvento = nEventos > 0 ? sumaEventos.divide(BigDecimal.valueOf(nEventos), 0, RoundingMode.HALF_UP).longValue() : 0;
    long faltaL = falta.longValue();
    long eventosRestantes = (promEvento > 0 && faltaL > 0) ? (faltaL + promEvento - 1) / promEvento : 0;
    long promSemL = promSemestre.longValue();
    long semestresRestantes = (promSemL > 0 && faltaL > 0) ? (faltaL + promSemL - 1) / promSemL : 0;

    // Centro de notificaciones (funcionalidad 4): {icono, clase, texto}
    List<String[]> notificaciones = new java.util.ArrayList<String[]>();
    for (Object[] c : cobrosPendientes) {
        notificaciones.add(new String[]{"fa-hand-holding-dollar", "text-danger",
            Formato.esc(String.valueOf(c[1])) + " te solicita " + Formato.numero((BigDecimal) c[2]) + " DUTS."});
    }
    LocalDate hoyN = LocalDate.now();
    for (Evento e : proximosTodos) {
        long dias = java.time.temporal.ChronoUnit.DAYS.between(hoyN, new java.sql.Date(e.getFecha().getTime()).toLocalDate());
        if (dias >= 0 && dias <= 14) {
            notificaciones.add(new String[]{"fa-clock", "text-danger",
                Formato.esc(e.getNombre()) + (dias == 0 ? " es hoy." : " es en " + dias + (dias == 1 ? " día." : " días."))});
        }
    }
    for (Movimiento mv : ultimos) {
        String t = mv.getTipo();
        String txt;
        String icono = "fa-circle-arrow-down";
        if ("Recibido".equalsIgnoreCase(t)) {
            txt = "Recibiste " + Formato.numero(mv.getMonto()) + " DUTS.";
        } else if ("Evento".equalsIgnoreCase(t)) {
            txt = "Ganaste " + Formato.numero(mv.getMonto()) + " DUTS: " + Formato.esc(mv.getConcepto());
            icono = "fa-circle-check";
        } else if ("Canje".equalsIgnoreCase(t)) {
            txt = "Canjeaste " + Formato.numero(mv.getMonto()) + " DUTS: " + Formato.esc(mv.getConcepto());
            icono = "fa-gift";
        } else {
            continue;
        }
        notificaciones.add(new String[]{icono, "text-success", txt});
        if (notificaciones.size() >= 6) {
            break;
        }
    }

    // Datos del historial para filtrar en el navegador (funcionalidad 1)
    StringBuilder histJs = new StringBuilder();
    int limiteHist = Math.min(historial.size(), 300);
    for (int i = 0; i < limiteHist; i++) {
        Movimiento mv = historial.get(i);
        if (i > 0) {
            histJs.append(",");
        }
        String tipoSeguro = String.valueOf(mv.getTipo()).replaceAll("[^A-Za-z]", "");
        histJs.append("['").append(Formato.fechaIso(mv.getFecha())).append("','").append(tipoSeguro).append("',")
                .append(mv.isIngreso() ? "" : "-").append(mv.getMonto().toPlainString()).append("]");
    }
    String qrTexto = "DUTS-PAY|" + uid + "|" + (usuarioActual == null ? "" : usuarioActual.getCorreo());
    String agente = request.getHeader("User-Agent");
    if (agente == null) {
        agente = "No disponible";
    } else if (agente.length() > 70) {
        agente = agente.substring(0, 70) + "…";
    }
    StringBuilder etiquetas = new StringBuilder();
    StringBuilder ingresosJs = new StringBuilder();
    StringBuilder egresosJs = new StringBuilder();
    for (int i = 0; i < resumen.size(); i++) {
        Object[] fila = resumen.get(i);
        if (i > 0) {
            etiquetas.append(",");
            ingresosJs.append(",");
            egresosJs.append(",");
        }
        etiquetas.append("'").append(fila[0]).append("'");
        ingresosJs.append(((BigDecimal) fila[1]).toPlainString());
        egresosJs.append(((BigDecimal) fila[2]).toPlainString());
    }
%>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item active">Mi cuenta</li></ol></nav>
    <h1><i class="fa-solid fa-chart-line"></i> Hola, <%= usuarioActual == null ? "estudiante" : Formato.esc(usuarioActual.getNombres()) %></h1><p>Resumen de tu cuenta DUTS-Pay y de tu avance hacia la graduación.</p></div>
</div>
<section class="section">
    <div class="container">
        <div class="mb-4 small" id="indice-funcionalidades">
            <strong><i class="fa-solid fa-layer-group"></i> 10 funcionalidades:</strong>
            <a href="#historial">1 Historial</a> · <a href="#barometro">2 Barómetro</a> · <a href="#store">3 Store</a> · <a href="#notificaciones">4 Notificaciones</a> · <a href="#simulador">5 Simulador</a> · <a href="#ranking">6 Ranking</a> · <a href="#qr">7 QR</a> · <a href="#cobros">8 Cobros</a> · <a href="#auditoria">9 Auditoría</a> · <a href="#admin">10 Administración</a>
        </div>
        <% if (errorExtras != null) { %><div class="alert alert-warning">Algunas funcionalidades no pudieron cargar sus datos: <%= Formato.esc(errorExtras) %></div><% } %>
        <% if (errorDatos != null) { %><div class="alert alert-danger">No fue posible cargar todos los indicadores: <%= Formato.esc(errorDatos) %></div><% } %>
        <div class="row">
            <div class="col-md-6 col-lg-3 mb-4"><div class="stat"><div class="etq">DUTS actuales</div><div class="valor"><%= Formato.numero(saldo) %></div><small class="text-muted">Saldo disponible</small></div></div>
            <div class="col-md-6 col-lg-3 mb-4"><div class="stat lime"><div class="etq">Promedio semanal</div><div class="valor"><%= Formato.numero(promSemana) %></div><small class="text-muted">DUTS ganados por semana</small></div></div>
            <div class="col-md-6 col-lg-3 mb-4"><div class="stat"><div class="etq">Promedio mensual</div><div class="valor"><%= Formato.numero(promMes) %></div><small class="text-muted">DUTS ganados por mes</small></div></div>
            <div class="col-md-6 col-lg-3 mb-4"><div class="stat lime"><div class="etq">Promedio anual</div><div class="valor"><%= Formato.numero(promAno) %></div><small class="text-muted">DUTS ganados por año</small></div></div>
        </div>
        <div class="row">
            <div class="col-lg-7 mb-4">
                <div class="card card-uts"><div class="card-body">
                    <h3 id="barometro"><i class="fa-solid fa-flag-checkered"></i> 2. Barómetro de graduación</h3>
                    <div class="baro mb-2"><div class="progress-bar" style="width:<%= String.format(java.util.Locale.US, "%.1f", avance) %>%"><%= String.format(java.util.Locale.US, "%.1f", avance) %> %</div></div>
                    <p class="mb-1">Llevas <strong><%= Formato.numero(saldo) %></strong> de <strong><%= Formato.numero(meta) %> DUTS</strong>. Te faltan <strong><%= Formato.numero(falta) %> DUTS</strong>.</p>
                    <p class="small text-muted mb-0">Has participado en <strong><%= eventosAsistidos %></strong> eventos que otorgan DUTS. Con tu promedio semestral de <%= Formato.numero(promSemestre) %> DUTS avanzas hacia la meta de graduación.</p>
                    <p class="small mb-0 mt-2"><i class="fa-solid fa-route"></i> <strong>Proyección:</strong>
                        <% if (falta.signum() == 0) { %>¡ya alcanzaste la meta!<% } else { %>
                        <%= semestresRestantes > 0 ? "~" + semestresRestantes + (semestresRestantes == 1 ? " semestre" : " semestres") : "sin datos de semestre" %> ·
                        <%= eventosRestantes > 0 ? "~" + eventosRestantes + " eventos restantes (promedio " + Formato.numero(promEvento) + " DUTS)" : "aún no hay eventos para estimar" %><% } %>.</small>
                </div></div>
            </div>
            <div class="col-lg-5 mb-4">
                <div class="card card-uts"><div class="card-body">
                    <h3><i class="fa-solid fa-calendar"></i> Promedio semestral</h3>
                    <div class="stat mb-2"><div class="etq">Por semestre académico</div><div class="valor"><%= Formato.numero(promSemestre) %> DUTS</div></div>
                    <p class="small text-muted mb-0">Total de DUTS ganados dividido entre los semestres transcurridos (ene–jun y jul–dic) desde tu primer movimiento.</p>
                    <a href="promedios.jsp" class="btn btn-sm btn-uts mt-3"><i class="fa-solid fa-chart-simple"></i> Ver todos los promedios</a> <a href="duts.jsp" class="btn btn-sm btn-outline-uts mt-3"><i class="fa-solid fa-list"></i> Historial</a>
                </div></div>
            </div>
        </div>
        <div class="row">
            <div class="col-lg-7 mb-4">
                <div class="card card-uts"><div class="card-body">
                    <div class="d-flex justify-content-between align-items-center mb-2"><h3 class="mb-0"><i class="fa-solid fa-chart-column"></i> Comportamiento de DUTS</h3><span class="badge-duts">Últimos 6 meses</span></div>
                    <canvas id="graficaDuts" height="150"></canvas>
                </div></div>
            </div>
            <div class="col-lg-5 mb-4">
                <div class="card card-uts"><div class="card-body">
                    <div class="d-flex justify-content-between align-items-center mb-2"><h3 class="mb-0"><i class="fa-solid fa-calendar-check"></i> Próximos eventos</h3><a href="eventos.jsp" class="btn btn-sm btn-outline-uts">Ver todos</a></div>
                    <% if (proximos.isEmpty()) { %><p class="small text-muted mb-0">No hay eventos próximos registrados.</p><% } %>
                    <% for (Evento e : proximos) { %>
                    <div class="border-bottom py-2">
                        <div class="d-flex justify-content-between"><strong><%= Formato.esc(e.getNombre()) %></strong><span class="badge-duts">+<%= Formato.numero(e.getDuts()) %></span></div>
                        <div class="small text-muted"><i class="fa-regular fa-calendar"></i> <%= Formato.fecha(e.getFecha()) %> · <i class="fa-solid fa-location-dot"></i> <%= Formato.esc(e.getSede()) %></div>
                    </div>
                    <% } %>
                </div></div>
            </div>
        </div>
        <div class="row mb-4">
            <div class="col-md-4 mb-3"><div class="stat"><div class="etq">Ingresos del mes</div><div class="valor mov-in">+<%= Formato.numero(ingMes) %></div></div></div>
            <div class="col-md-4 mb-3"><div class="stat"><div class="etq">Egresos del mes</div><div class="valor mov-out">−<%= Formato.numero(egrMes) %></div></div></div>
            <div class="col-md-4 mb-3"><div class="stat lime"><div class="etq">Eventos asistidos</div><div class="valor"><%= eventosAsistidos %></div></div></div>
        </div>
        <div class="card card-uts"><div class="card-body">
            <div class="d-flex justify-content-between align-items-center mb-3"><h3 class="mb-0"><i class="fa-solid fa-clock-rotate-left"></i> Últimos movimientos</h3><a href="duts.jsp" class="btn btn-sm btn-outline-uts">Ver todos</a></div>
            <div class="table-responsive"><table class="table table-uts">
                <thead><tr><th>Fecha</th><th>Concepto</th><th>Tipo</th><th class="text-right">DUTS</th></tr></thead>
                <tbody>
                <% if (ultimos.isEmpty()) { %>
                    <tr><td colspan="4" class="text-center text-muted">Todavía no tienes movimientos registrados.</td></tr>
                <% } %>
                <% for (Movimiento mov : ultimos) { %>
                    <tr><td><%= Formato.fecha(mov.getFecha()) %></td><td><%= Formato.esc(mov.getConcepto()) %></td><td><%= Formato.esc(mov.getTipo()) %></td><td class="text-right <%= mov.isIngreso() ? "mov-in" : "mov-out" %>"><%= mov.getSigno() %><%= Formato.numero(mov.getMonto()) %></td></tr>
                <% } %>
                </tbody></table></div>
        </div></div>

        <h2 class="mt-5 mb-3"><i class="fa-solid fa-layer-group"></i> Herramientas DUTS-Pay</h2>
        <div class="row">

            <%-- 1. Historial con filtros y exportación --%>
            <div class="col-lg-6 mb-4" id="historial"><div class="card card-uts h-100"><div class="card-body">
                <div class="icon-box"><i class="fa-solid fa-file-invoice"></i></div><h3>1. Historial con filtros y exportación</h3>
                <p class="small text-muted">Filtra por tipo y fechas y descarga tu extracto.</p>
                <div class="form-row mb-2">
                    <div class="col"><select id="fTipo" class="custom-select custom-select-sm" aria-label="Tipo de movimiento"><option value="">Todos los tipos</option><option value="Evento">Eventos</option><option value="Recibido">Recibidos</option><option value="Egreso">Egresos / enviados</option><option value="Canje">Canjes</option><option value="Ingreso">Ingresos</option></select></div>
                    <div class="col"><input type="date" id="fDesde" class="form-control form-control-sm" aria-label="Desde"></div>
                    <div class="col"><input type="date" id="fHasta" class="form-control form-control-sm" aria-label="Hasta"></div>
                </div>
                <div class="mock small mb-2" id="resHistorial">Sin filtros: <%= historial.size() %> movimientos.</div>
                <a href="reporte.jsp" target="_blank" class="btn btn-sm btn-uts"><i class="fa-solid fa-file-pdf"></i> PDF (todo el historial)</a>
                <a id="btnCsv" href="exportar" class="btn btn-sm btn-outline-uts"><i class="fa-solid fa-file-csv"></i> CSV (con filtros)</a>
            </div></div></div>

            <%-- 3. DUTS Store --%>
            <div class="col-lg-6 mb-4" id="store"><div class="card card-uts h-100"><div class="card-body">
                <div class="icon-box"><i class="fa-solid fa-store"></i></div><h3>3. DUTS Store · Canje de incentivos</h3>
                <p class="small text-muted">Canjea tus DUTS (saldo: <strong><%= Formato.numero(saldo) %></strong>) por beneficios institucionales.</p>
                <%
                    String[][] catalogo = {
                        {"parqueadero", "Desprendible de parqueadero", "500", "fa-square-parking"},
                        {"souvenir", "Souvenir UTS", "800", "fa-shirt"},
                        {"cafeteria", "Bono de cafetería", "300", "fa-mug-hot"}};
                %>
                <div class="row text-center small">
                    <% for (String[] it : catalogo) { boolean alcanza = saldo.compareTo(new BigDecimal(it[2])) >= 0; %>
                    <div class="col-4"><div class="mock h-100 d-flex flex-column justify-content-between">
                        <div><i class="fa-solid <%= it[3] %> fa-2x text-danger"></i><br><%= it[1] %><br><strong><%= it[2] %> DUTS</strong></div>
                        <form action="canjear" method="POST" class="mt-2" onsubmit="return confirm('¿Canjear <%= it[2] %> DUTS por: <%= it[1] %>?');"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>"><input type="hidden" name="item" value="<%= it[0] %>">
                            <button type="submit" class="btn btn-sm btn-uts btn-block" <%= alcanza ? "" : "disabled title=\"Saldo insuficiente\"" %>>Canjear</button></form>
                    </div></div>
                    <% } %>
                </div>
            </div></div></div>

            <%-- 4. Notificaciones --%>
            <div class="col-lg-6 mb-4" id="notificaciones"><div class="card card-uts h-100"><div class="card-body">
                <div class="icon-box"><i class="fa-solid fa-bell"></i></div><h3>4. Centro de notificaciones <span class="badge badge-danger"><%= notificaciones.size() %></span></h3>
                <% if (notificaciones.isEmpty()) { %><p class="small text-muted mb-0">No tienes notificaciones por ahora.</p><% } %>
                <ul class="list-unstyled small mb-0">
                    <% for (String[] n : notificaciones) { %>
                    <li class="border-bottom py-2"><i class="fa-solid <%= n[0] %> <%= n[1] %>"></i> <%= n[2] %></li>
                    <% } %>
                </ul>
            </div></div></div>

            <%-- 5. Simulador --%>
            <div class="col-lg-6 mb-4" id="simulador"><div class="card card-uts h-100"><div class="card-body">
                <div class="icon-box"><i class="fa-solid fa-calculator"></i></div><h3>5. Simulador de proyección</h3>
                <p class="small text-muted">Marca los eventos a los que asistirías y mira cuánto ganarías.</p>
                <% if (proximosTodos.isEmpty()) { %><p class="small text-muted mb-0">No hay eventos próximos para simular.</p><% } %>
                <% for (Evento e : proximosTodos) { %>
                <div class="custom-control custom-checkbox small mb-1">
                    <input type="checkbox" class="custom-control-input sim-evento" id="sim<%= e.getId() %>" data-duts="<%= e.getDuts() == null ? "0" : e.getDuts().toPlainString() %>">
                    <label class="custom-control-label" for="sim<%= e.getId() %>"><%= Formato.esc(e.getNombre()) %> <span class="badge-duts">+<%= Formato.numero(e.getDuts()) %></span></label>
                </div>
                <% } %>
                <div class="mock small mt-2" id="resSim">Selecciona eventos para ver la proyección.</div>
                <a href="calculadora.jsp" class="btn btn-sm btn-outline-uts mt-2">Calculadora completa <i class="fa-solid fa-arrow-right"></i></a>
            </div></div></div>

            <%-- 6. Ranking --%>
            <div class="col-lg-6 mb-4" id="ranking"><div class="card card-uts h-100"><div class="card-body">
                <div class="icon-box"><i class="fa-solid fa-ranking-star"></i></div><h3>6. Gamificación · Top Uteísta</h3>
                <% if (posicion > 0 && !esAdminDash) { %><p class="small mb-2">Estás en el puesto <strong>#<%= posicion %></strong> entre los estudiantes.</p><% } %>
                <ol class="small pl-3 mb-2">
                    <% for (Usuario t : topRanking) { %>
                    <li class="<%= t.getId() == uid ? "font-weight-bold text-danger" : "" %>"><%= Formato.esc(t.getNombreCompleto()) %> · <%= Formato.numero(t.getSaldo()) %> DUTS</li>
                    <% } %>
                    <% if (topRanking.isEmpty()) { %><li class="list-unstyled text-muted">Aún no hay estudiantes en el ranking.</li><% } %>
                </ol>
                <a href="top12.jsp" class="btn btn-uts btn-sm">Ver Top 12 <i class="fa-solid fa-arrow-right"></i></a>
            </div></div></div>

            <%-- 7. QR --%>
            <div class="col-lg-6 mb-4" id="qr"><div class="card card-uts h-100"><div class="card-body text-center">
                <div class="icon-box mx-auto"><i class="fa-solid fa-qrcode"></i></div><h3>7. Pase de asistencia con QR</h3>
                <div id="qrBox" class="d-flex justify-content-center mb-2" style="min-height:130px"></div>
                <p class="small text-muted">Presenta este código al organizador para registrar tu asistencia.</p>
                <button type="button" id="btnQr" class="btn btn-sm btn-outline-uts"><i class="fa-solid fa-download"></i> Descargar QR</button>
            </div></div></div>

            <%-- 8. Cobros --%>
            <div class="col-lg-6 mb-4" id="cobros"><div class="card card-uts h-100"><div class="card-body">
                <div class="icon-box"><i class="fa-solid fa-hand-holding-dollar"></i></div><h3>8. Solicitudes de cobro</h3>
                <p class="small text-muted">Divide gastos de proyectos entre compañeros.</p>
                <% if (cobrosPendientes.isEmpty()) { %><p class="small text-muted">No tienes solicitudes pendientes por pagar.</p><% } %>
                <% for (Object[] c : cobrosPendientes) { %>
                <div class="mock d-flex justify-content-between align-items-center mb-2">
                    <span class="small"><strong><%= Formato.esc(String.valueOf(c[1])) %></strong> te solicita <strong><%= Formato.numero((BigDecimal) c[2]) %> DUTS</strong><%= c[3] == null || String.valueOf(c[3]).isEmpty() ? "" : " · " + Formato.esc(String.valueOf(c[3])) %></span>
                    <span class="text-nowrap">
                        <form action="cobros" method="POST" class="d-inline"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>"><input type="hidden" name="accion" value="aceptar"><input type="hidden" name="id" value="<%= c[0] %>"><button type="submit" class="btn btn-sm btn-uts">Aceptar</button></form>
                        <form action="cobros" method="POST" class="d-inline"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>"><input type="hidden" name="accion" value="rechazar"><input type="hidden" name="id" value="<%= c[0] %>"><button type="submit" class="btn btn-sm btn-outline-uts">Rechazar</button></form>
                    </span>
                </div>
                <% } %>
                <hr>
                <form action="cobros" method="POST"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>"><input type="hidden" name="accion" value="crear">
                    <div class="form-row">
                        <div class="col-md-5 mb-2"><input type="email" name="destino" class="form-control form-control-sm" placeholder="Correo del compañero" required></div>
                        <div class="col-md-3 mb-2"><input type="number" name="monto" class="form-control form-control-sm" min="1" step="1" placeholder="DUTS" required></div>
                        <div class="col-md-4 mb-2"><input type="text" name="motivo" class="form-control form-control-sm" maxlength="140" placeholder="Motivo"></div>
                    </div>
                    <button type="submit" class="btn btn-sm btn-uts"><i class="fa-solid fa-paper-plane"></i> Solicitar cobro</button>
                    <small class="text-muted ml-2"><%= cobrosEnviados %> enviada(s) pendiente(s)</small>
                </form>
            </div></div></div>

            <%-- 9. Auditoría --%>
            <div class="col-lg-6 mb-4" id="auditoria"><div class="card card-uts h-100"><div class="card-body">
                <div class="icon-box"><i class="fa-solid fa-shield-halved"></i></div><h3>9. Auditoría de seguridad</h3>
                <ul class="timeline small mb-0">
                    <li>Último acceso registrado: <strong><%= usuarioActual == null ? "—" : Formato.fechaHora(usuarioActual.getUltimoAcceso()) %></strong></li>
                    <li>Sesión actual iniciada: <strong><%= Formato.fechaHora(new java.util.Date(session.getCreationTime())) %></strong> · IP <%= Formato.esc(request.getRemoteAddr()) %></li>
                    <li>Navegador: <%= Formato.esc(agente) %></li>
                    <li>Protecciones activas: contraseña con SHA-256 + sal, token CSRF en formularios y límite de intentos de acceso.</li>
                </ul>
                <a href="perfil.jsp" class="btn btn-sm btn-outline-uts mt-3"><i class="fa-solid fa-key"></i> Cambiar contraseña</a>
            </div></div></div>

            <%-- 10. Administración --%>
            <div class="col-lg-6 mb-4" id="admin"><div class="card card-uts h-100"><div class="card-body">
                <div class="icon-box"><i class="fa-solid fa-chart-pie"></i></div><h3>10. Dashboard para administradores</h3>
                <% if (esAdminDash) { %>
                <div class="row text-center mb-2">
                    <div class="col-4"><div class="stat"><div class="etq">DUTS circulantes</div><div class="valor" style="font-size:1.3rem"><%= Formato.numero(circulante) %></div></div></div>
                    <div class="col-4"><div class="stat lime"><div class="etq">Estudiantes</div><div class="valor" style="font-size:1.3rem"><%= totalEstudiantes %></div></div></div>
                    <div class="col-4"><div class="stat"><div class="etq">Aptos grado</div><div class="valor" style="font-size:1.3rem"><%= totalAptos %></div></div></div>
                </div>
                <p class="small mb-1"><strong>Eventos con mayor afluencia</strong></p>
                <ul class="small pl-3 mb-2">
                    <% for (Object[] a : afluencia) { %><li><%= Formato.esc(String.valueOf(a[0])) %> · <%= a[1] %> inscritos</li><% } %>
                    <% if (afluencia.isEmpty()) { %><li class="list-unstyled text-muted">Sin inscripciones todavía.</li><% } %>
                </ul>
                <a href="admin.jsp" class="btn btn-uts btn-sm">Abrir panel completo <i class="fa-solid fa-arrow-right"></i></a>
                <% } else { %>
                <p class="small text-muted mb-0"><i class="fa-solid fa-lock"></i> Esta herramienta es exclusiva para administradores: muestra el total de DUTS circulantes, los eventos con mayor afluencia y los estudiantes aptos para graduación.</p>
                <% } %>
            </div></div></div>

        </div>
    </div>
</section>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
<script>
    (function () {
        var ctx = document.getElementById('graficaDuts');
        if (!ctx) { return; }
        new Chart(ctx, {
            type: 'bar',
            data: {
                labels: [<%= etiquetas.toString() %>],
                datasets: [
                    {label: 'Ingresos', data: [<%= ingresosJs.toString() %>], backgroundColor: '#6D100A', borderRadius: 4},
                    {label: 'Egresos', data: [<%= egresosJs.toString() %>], backgroundColor: '#C1D001', borderRadius: 4}
                ]
            },
            options: {
                responsive: true,
                plugins: {legend: {position: 'bottom'}},
                scales: {y: {beginAtZero: true}}
            }
        });
    })();
</script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js"></script>
<script>
    (function () {
        var fmt = function (n) { return Math.round(n).toLocaleString('es-CO'); };

        // 1. Historial: filtros en el navegador + enlace CSV con los mismos filtros
        var datos = [<%= histJs.toString() %>];
        var fTipo = document.getElementById('fTipo'), fDesde = document.getElementById('fDesde'), fHasta = document.getElementById('fHasta');
        var res = document.getElementById('resHistorial'), btnCsv = document.getElementById('btnCsv');
        function filtrar() {
            var n = 0, ing = 0, egr = 0;
            datos.forEach(function (d) {
                if (fTipo.value && d[1] !== fTipo.value) { return; }
                if (fDesde.value && d[0] < fDesde.value) { return; }
                if (fHasta.value && d[0] > fHasta.value) { return; }
                n++;
                if (d[2] >= 0) { ing += d[2]; } else { egr += -d[2]; }
            });
            res.textContent = n + ' movimientos · ingresos +' + fmt(ing) + ' · egresos −' + fmt(egr) + ' DUTS';
            var q = [];
            if (fTipo.value) { q.push('tipo=' + encodeURIComponent(fTipo.value)); }
            if (fDesde.value) { q.push('desde=' + fDesde.value); }
            if (fHasta.value) { q.push('hasta=' + fHasta.value); }
            btnCsv.href = 'exportar' + (q.length ? '?' + q.join('&') : '');
        }
        [fTipo, fDesde, fHasta].forEach(function (el) { el.addEventListener('change', filtrar); });
        filtrar();

        // 5. Simulador de proyección
        var saldoActual = <%= saldo.toPlainString() %>, meta = <%= meta %>;
        var resSim = document.getElementById('resSim');
        function simular() {
            var total = 0, n = 0;
            document.querySelectorAll('.sim-evento:checked').forEach(function (c) { total += parseFloat(c.getAttribute('data-duts')) || 0; n++; });
            if (n === 0) { resSim.textContent = 'Selecciona eventos para ver la proyección.'; return; }
            var nuevo = saldoActual + total, pct = meta > 0 ? Math.min(100, nuevo * 100 / meta) : 0;
            resSim.innerHTML = n + ' evento(s): <strong>+' + fmt(total) + ' DUTS</strong> → saldo proyectado <strong>' + fmt(nuevo) + '</strong> (' + pct.toFixed(1) + ' % de la meta).';
        }
        document.querySelectorAll('.sim-evento').forEach(function (c) { c.addEventListener('change', simular); });

        // 7. Código QR de asistencia
        var qrBox = document.getElementById('qrBox');
        if (qrBox && window.QRCode) {
            new QRCode(qrBox, {text: '<%= qrTexto.replace("\\", "\\\\").replace("'", "\\'") %>', width: 128, height: 128, colorDark: '#6D100A', colorLight: '#ffffff'});
        } else if (qrBox) {
            qrBox.innerHTML = '<span class="small text-muted">No se pudo cargar el generador de QR (requiere internet).</span>';
        }
        document.getElementById('btnQr').addEventListener('click', function () {
            var canvas = qrBox.querySelector('canvas');
            if (!canvas) { return; }
            var a = document.createElement('a');
            a.href = canvas.toDataURL('image/png');
            a.download = 'pase-duts-pay.png';
            a.click();
        });
    })();
</script>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
