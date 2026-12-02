<%@page contentType="text/html" pageEncoding="UTF-8"%>
<% String titulo = "10 funcionalidades"; String activo = "extras"; boolean privado = true; %>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item active">Funcionalidades</li></ol></nav>
    <h1><i class="fa-solid fa-layer-group"></i> 10 funcionalidades adicionales</h1><p>Diseño de las herramientas que complementan DUTS-Pay.</p></div>
</div>
<section class="section"><div class="container"><div class="row">

    <div class="col-lg-6 mb-4" id="historial"><div class="card card-uts"><div class="card-body">
        <div class="icon-box"><i class="fa-solid fa-file-invoice"></i></div><h3>1. Historial con filtros y exportación</h3>
        <p class="small text-muted">Filtra por tipo y fechas y descarga tu extracto en PDF o CSV.</p>
        <div class="form-row mb-2"><div class="col"><select class="custom-select custom-select-sm"><option>Todos los tipos</option><option>Eventos</option><option>Enviados</option><option>Recibidos</option></select></div><div class="col"><input type="date" class="form-control form-control-sm"></div><div class="col"><input type="date" class="form-control form-control-sm"></div></div>
        <a href="reporte.jsp" target="_blank" class="btn btn-sm btn-uts"><i class="fa-solid fa-file-pdf"></i> PDF</a> <a href="exportar" class="btn btn-sm btn-outline-uts"><i class="fa-solid fa-file-csv"></i> CSV</a>
    </div></div></div>

    <div class="col-lg-6 mb-4" id="barometro"><div class="card card-uts"><div class="card-body">
        <div class="icon-box"><i class="fa-solid fa-gauge-high"></i></div><h3>2. Barómetro de progreso</h3>
        <p class="small text-muted">Porcentaje acumulado frente a la meta de 70.000 DUTS.</p>
        <div class="baro mb-2"><div class="progress-bar" style="width:26.4%">26,4 %</div></div><small>Proyección: ~8 semestres · ~26 eventos restantes (promedio 2.000 DUTS).</small>
    </div></div></div>

    <div class="col-lg-6 mb-4" id="store"><div class="card card-uts"><div class="card-body">
        <div class="icon-box"><i class="fa-solid fa-store"></i></div><h3>3. DUTS Store · Canje de incentivos</h3>
        <p class="small text-muted">Canjea DUTS por beneficios institucionales.</p>
        <div class="row text-center small">
            <div class="col-4"><div class="mock"><i class="fa-solid fa-square-parking fa-2x text-danger"></i><br>Desprendible de parqueadero<br><strong>500</strong></div></div>
            <div class="col-4"><div class="mock"><i class="fa-solid fa-shirt fa-2x text-danger"></i><br>Souvenir UTS<br><strong>800</strong></div></div>
            <div class="col-4"><div class="mock"><i class="fa-solid fa-mug-hot fa-2x text-danger"></i><br>Bono de cafetería<br><strong>300</strong></div></div>
        </div>
    </div></div></div>

    <div class="col-lg-6 mb-4" id="notificaciones"><div class="card card-uts"><div class="card-body">
        <div class="icon-box"><i class="fa-solid fa-bell"></i></div><h3>4. Centro de notificaciones</h3>
        <ul class="list-unstyled small mb-0">
            <li class="border-bottom py-2"><i class="fa-solid fa-circle-arrow-down text-success"></i> Recibiste 150 DUTS de un compañero.</li>
            <li class="border-bottom py-2"><i class="fa-solid fa-circle-check text-success"></i> Se aprobó tu inscripción al Desafío Uteísta.</li>
            <li class="py-2"><i class="fa-solid fa-clock text-danger"></i> El Rally de Observación UTS es en 9 días.</li>
        </ul>
    </div></div></div>

    <div class="col-lg-6 mb-4" id="simulador"><div class="card card-uts"><div class="card-body">
        <div class="icon-box"><i class="fa-solid fa-calculator"></i></div><h3>5. Simulador de proyección</h3>
        <p class="small text-muted">Combina eventos futuros y calcula cuánto ganarás.</p>
        <a href="calculadora.jsp" class="btn btn-uts btn-sm">Abrir calculadora <i class="fa-solid fa-arrow-right"></i></a>
    </div></div></div>

    <div class="col-lg-6 mb-4" id="ranking"><div class="card card-uts"><div class="card-body">
        <div class="icon-box"><i class="fa-solid fa-ranking-star"></i></div><h3>6. Gamificación · Top Uteísta</h3>
        <p class="small text-muted">Ranking por programa y facultad.</p>
        <a href="top12.jsp" class="btn btn-uts btn-sm">Ver Top 12 <i class="fa-solid fa-arrow-right"></i></a>
    </div></div></div>

    <div class="col-lg-6 mb-4" id="qr"><div class="card card-uts"><div class="card-body text-center">
        <div class="icon-box mx-auto"><i class="fa-solid fa-qrcode"></i></div><h3>7. Pase de asistencia con QR</h3>
        <div class="qr mb-2"><i class="fa-solid fa-qrcode"></i></div><p class="small text-muted">Presenta este código al organizador para recibir tus DUTS.</p>
        <button class="btn btn-sm btn-outline-uts"><i class="fa-solid fa-download"></i> Descargar QR</button>
    </div></div></div>

    <div class="col-lg-6 mb-4" id="cobros"><div class="card card-uts"><div class="card-body">
        <div class="icon-box"><i class="fa-solid fa-hand-holding-dollar"></i></div><h3>8. Solicitudes de cobro</h3>
        <p class="small text-muted">Divide gastos de proyectos entre compañeros.</p>
        <div class="mock d-flex justify-content-between align-items-center"><span class="small">Un compañero te solicita <strong>250 DUTS</strong></span><span><button class="btn btn-sm btn-uts">Aceptar</button> <button class="btn btn-sm btn-outline-uts">Rechazar</button></span></div>
    </div></div></div>

    <div class="col-lg-6 mb-4" id="auditoria"><div class="card card-uts"><div class="card-body">
        <div class="icon-box"><i class="fa-solid fa-shield-halved"></i></div><h3>9. Auditoría de seguridad</h3>
        <ul class="timeline small mb-0"><li>03/11/2026 · 08:12 · IP simulada 192.168.0.14 — Exitoso</li><li>30/10/2026 · 22:05 · IP simulada 10.0.0.8 — Intento fallido</li><li>25/10/2026 · 10:30 — Cambio de contraseña</li></ul>
    </div></div></div>

    <div class="col-lg-6 mb-4" id="admin"><div class="card card-uts"><div class="card-body">
        <div class="icon-box"><i class="fa-solid fa-chart-pie"></i></div><h3>10. Dashboard para administradores</h3>
        <p class="small text-muted">Total de DUTS circulantes, eventos con mayor afluencia y estudiantes aptos para graduación.</p>
        <a href="admin.jsp" class="btn btn-uts btn-sm">Abrir panel <i class="fa-solid fa-arrow-right"></i></a>
    </div></div></div>

</div></div></section>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
