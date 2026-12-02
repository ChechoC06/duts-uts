<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="com.mycompany.mavenproject2.dao.UsuarioDAO"%>
<%@page import="com.mycompany.mavenproject2.modelo.Usuario"%>
<%@page import="com.mycompany.mavenproject2.util.Formato"%>
<% String titulo = "Calculadoras"; String activo = "extras"; %>
<%
    BigDecimal saldo = BigDecimal.ZERO;
    int meta = 70000;
    Integer uidObj = (Integer) session.getAttribute("usuarioId");
    try {
        if (uidObj != null) {
            Usuario u = new UsuarioDAO().buscarPorId(uidObj);
            if (u != null) {
                saldo = u.getSaldo();
            }
        }
        Object m = application.getAttribute("metaDuts");
        if (m instanceof Integer) {
            meta = (Integer) m;
        }
    } catch (Exception ignored) { }
%>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item active">Calculadoras</li></ol></nav>
    <h1><i class="fa-solid fa-calculator"></i> Calculadoras</h1><p>Planifica tus DUTS y calcula tus notas por cortes.</p></div>
</div>
<section class="section"><div class="container"><div class="row">
    <div class="col-lg-6 mb-4"><div class="card card-uts"><div class="card-body">
        <h3><i class="fa-solid fa-coins"></i> Simulador de DUTS</h3>
        <p class="text-muted small">Selecciona los eventos a los que planeas asistir. Tu saldo actual es <strong><%= Formato.numero(saldo) %> DUTS</strong>.</p>
        <div class="custom-control custom-checkbox mb-2"><input type="checkbox" class="custom-control-input evento-sim" id="s1" value="1500"><label class="custom-control-label" for="s1">Rally de Observación UTS <span class="badge-duts ml-1">+1.500</span></label></div>
        <div class="custom-control custom-checkbox mb-2"><input type="checkbox" class="custom-control-input evento-sim" id="s2" value="800"><label class="custom-control-label" for="s2">Semana por la Paz <span class="badge-duts ml-1">+800</span></label></div>
        <div class="custom-control custom-checkbox mb-2"><input type="checkbox" class="custom-control-input evento-sim" id="s3" value="2000"><label class="custom-control-label" for="s3">Desafío Uteísta <span class="badge-duts ml-1">+2.000</span></label></div>
        <div class="custom-control custom-checkbox mb-3"><input type="checkbox" class="custom-control-input evento-sim" id="s4" value="2500"><label class="custom-control-label" for="s4">Torneos ASCUN <span class="badge-duts ml-1">+2.500</span></label></div>
        <button type="button" class="btn btn-uts mb-3" id="btnSimular"><i class="fa-solid fa-play"></i> Simular</button>
        <div class="mock">
            <div class="d-flex justify-content-between"><span>DUTS a ganar</span><strong class="mov-in" id="simGanar">+0</strong></div>
            <div class="d-flex justify-content-between"><span>Saldo proyectado</span><strong id="simSaldo"><%= Formato.numero(saldo) %></strong></div>
            <div class="d-flex justify-content-between"><span>Avance de graduación</span><strong id="simAvance"><%= meta > 0 ? String.format(java.util.Locale.US, "%.1f", saldo.doubleValue() * 100.0 / meta) : "0" %> %</strong></div>
        </div>
    </div></div></div>
    <div class="col-lg-6 mb-4"><div class="card card-uts"><div class="card-body">
        <h3><i class="fa-solid fa-square-root-variable"></i> Calculadora de notas</h3>
        <p class="text-muted small">Ingresa tus notas (0,0 a 5,0) y el porcentaje de cada corte.</p>
        <div class="form-row font-weight-bold small mb-1"><div class="col-4">Corte</div><div class="col-4">Nota</div><div class="col-4">Porcentaje (%)</div></div>
        <% String[] cortes = {"Primer corte", "Segundo corte", "Tercer corte"}; int[] pct = {30, 30, 40};
           for (int i = 0; i < 3; i++) { %>
        <div class="form-row mb-2 align-items-center"><div class="col-4"><%= cortes[i] %></div><div class="col-4"><input type="number" class="form-control nota-corte" min="0" max="5" step="0.1" placeholder="0,0"></div><div class="col-4"><input type="number" class="form-control pct-corte" min="0" max="100" step="1" value="<%= pct[i] %>"></div></div>
        <% } %>
        <button type="button" class="btn btn-uts my-3" id="btnNotas"><i class="fa-solid fa-equals"></i> Calcular definitiva</button>
        <div class="mock text-center"><div class="etq small text-muted">NOTA DEFINITIVA</div><div class="valor" id="notaFinal" style="font-size:2.25rem;font-weight:800;color:var(--uts-red)">—</div><span id="estadoNota" class="badge badge-secondary">Sin calcular</span></div>
        <p class="small text-muted mt-2 mb-0">La nota se aprueba con 3,0 o más. Los porcentajes son editables y deben sumar 100 %.</p>
    </div></div></div>
</div></div></section>
<script>
    (function () {
        var saldo = <%= saldo.toPlainString() %>;
        var meta = <%= meta %>;
        var btn = document.getElementById('btnSimular');
        if (btn) {
            btn.addEventListener('click', function () {
                var total = 0;
                var checks = document.querySelectorAll('.evento-sim');
                for (var i = 0; i < checks.length; i++) {
                    if (checks[i].checked) { total += parseFloat(checks[i].value); }
                }
                var proyectado = saldo + total;
                var avance = meta > 0 ? (proyectado * 100 / meta) : 0;
                if (avance > 100) { avance = 100; }
                document.getElementById('simGanar').textContent = '+' + total.toLocaleString('es-CO');
                document.getElementById('simSaldo').textContent = proyectado.toLocaleString('es-CO');
                document.getElementById('simAvance').textContent = avance.toFixed(1).replace('.', ',') + ' %';
            });
        }
        var btnNotas = document.getElementById('btnNotas');
        if (btnNotas) {
            btnNotas.addEventListener('click', function () {
                var notas = document.querySelectorAll('.nota-corte');
                var pcts = document.querySelectorAll('.pct-corte');
                var suma = 0;
                var totalPct = 0;
                for (var i = 0; i < notas.length; i++) {
                    var nota = parseFloat(notas[i].value);
                    var pct = parseFloat(pcts[i].value);
                    if (isNaN(nota)) { nota = 0; }
                    if (isNaN(pct)) { pct = 0; }
                    if (nota < 0 || nota > 5) { alert('Cada nota debe estar entre 0,0 y 5,0.'); return; }
                    suma += nota * pct;
                    totalPct += pct;
                }
                if (Math.abs(totalPct - 100) > 0.01) {
                    alert('Los porcentajes deben sumar 100 %. Actualmente suman ' + totalPct + ' %.');
                    return;
                }
                var definitiva = suma / 100;
                var salida = document.getElementById('notaFinal');
                var estado = document.getElementById('estadoNota');
                salida.textContent = definitiva.toFixed(2).replace('.', ',');
                if (definitiva >= 3) {
                    estado.className = 'badge badge-success';
                    estado.textContent = 'Aprobado';
                } else {
                    estado.className = 'badge badge-danger';
                    estado.textContent = 'Reprobado';
                }
            });
        }
    })();
</script>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
