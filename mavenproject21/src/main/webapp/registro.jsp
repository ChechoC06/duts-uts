<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="javax.servlet.http.HttpServletRequest"%>
<%!
    private String v(HttpServletRequest req, String nombre) {
        String s = req.getParameter(nombre);
        return s == null ? "" : com.mycompany.mavenproject2.util.Formato.esc(s);
    }

    private String sel(HttpServletRequest req, String nombre, String valor) {
        return valor.equals(req.getParameter(nombre)) ? "selected" : "";
    }
%>
<% String titulo = "Registro de usuarios"; String activo = ""; %>
<%
    com.mycompany.mavenproject2.util.ReglasAcademicas.Nivel nivelReg = com.mycompany.mavenproject2.util.ReglasAcademicas.desdeTexto(request.getParameter("nivel"));
    if (nivelReg == null) {
        nivelReg = com.mycompany.mavenproject2.util.ReglasAcademicas.Nivel.TECNOLOGIA;
    }
    String nivelSel = nivelReg.getEtiqueta();
    int rangoMin = nivelReg.getMinimo();
    int rangoMax = nivelReg.getMaximo();
%>
<%@ include file="/WEB-INF/jspf/encabezado.jspf" %>
<%@ include file="/WEB-INF/jspf/mensajes.jspf" %>
<div class="page-head">
    <div class="container"><nav><ol class="breadcrumb"><li class="breadcrumb-item"><a href="index.jsp">Inicio</a></li><li class="breadcrumb-item active">Registro</li></ol></nav>
    <h1><i class="fa-solid fa-user-plus"></i> Registro de usuarios</h1><p>Crea tu cuenta DUTS-Pay y recibe 1.000 DUTS de bienvenida.</p></div>
</div>
<section class="section">
    <div class="container">
        <div class="card card-uts mx-auto" style="max-width:860px"><div class="card-body p-4">
            <form action="registro" method="POST"><input type="hidden" name="_csrf" value="<%= session.getAttribute("csrf") %>">
                <h4><i class="fa-solid fa-id-card"></i> Datos personales</h4><hr>
                <div class="form-row">
                    <div class="form-group col-md-6"><label for="nombres">Nombres</label><input type="text" class="form-control" id="nombres" name="nombres" value="<%= v(request, "nombres") %>" placeholder="Ej. Samuel Andrés" required></div>
                    <div class="form-group col-md-6"><label for="apellidos">Apellidos</label><input type="text" class="form-control" id="apellidos" name="apellidos" value="<%= v(request, "apellidos") %>" placeholder="Ej. González Pedraza" required></div>
                    <div class="form-group col-md-4"><label for="tipoDoc">Tipo de documento</label><select class="custom-select" id="tipoDoc" name="tipoDoc"><option <%= sel(request, "tipoDoc", "Cédula de ciudadanía") %>>Cédula de ciudadanía</option><option <%= sel(request, "tipoDoc", "Tarjeta de identidad") %>>Tarjeta de identidad</option><option <%= sel(request, "tipoDoc", "Cédula de extranjería") %>>Cédula de extranjería</option></select></div>
                    <div class="form-group col-md-8"><label for="documento">Número de documento</label><input type="text" class="form-control" id="documento" name="documento" value="<%= v(request, "documento") %>" placeholder="Sin puntos ni espacios" required></div>
                </div>
                <h4 class="mt-3"><i class="fa-solid fa-graduation-cap"></i> Datos académicos</h4><hr>
                <div class="form-row">
                    <div class="form-group col-md-6"><label for="facultad">Facultad</label><select class="custom-select" id="facultad" name="facultad"><option <%= sel(request, "facultad", "Ciencias Naturales e Ingenierías") %>>Ciencias Naturales e Ingenierías</option><option <%= sel(request, "facultad", "Ciencias Socioeconómicas y Empresariales") %>>Ciencias Socioeconómicas y Empresariales</option></select></div>
                    <div class="form-group col-md-6"><label for="programa">Programa académico</label><input type="text" class="form-control" id="programa" name="programa" value="<%= v(request, "programa") %>" placeholder="Ej. Tecnología en Desarrollo de Sistemas Informáticos" required></div>
                    <div class="form-group col-md-6"><label for="sede">Sede</label><select class="custom-select" id="sede" name="sede"><option <%= sel(request, "sede", "Bucaramanga") %>>Bucaramanga</option><option <%= sel(request, "sede", "Barrancabermeja") %>>Barrancabermeja</option><option <%= sel(request, "sede", "Piedecuesta") %>>Piedecuesta</option><option <%= sel(request, "sede", "Vélez") %>>Vélez</option></select></div>
                    <div class="form-group col-md-6"><label for="nivel">Nivel de formación</label><select class="custom-select" id="nivel" name="nivel" required><option value="Tecnología" <%= "Tecnología".equals(nivelSel) ? "selected" : "" %>>Tecnología (semestres 1 a 6)</option><option value="Ingeniería" <%= "Ingeniería".equals(nivelSel) ? "selected" : "" %>>Ingeniería (semestres 7 a 10)</option></select></div>
                    <div class="form-group col-md-6"><label for="semestre">Semestre actual</label><select class="custom-select" id="semestre" name="semestre" required><% for (int i = rangoMin; i <= rangoMax; i++) { %><option value="<%= i %>" <%= String.valueOf(i).equals(request.getParameter("semestre")) ? "selected" : "" %>><%= i %></option><% } %></select><small class="form-text text-muted" id="ayudaSemestre">Tecnología: semestres 1 a 6 · Ingeniería: semestres 7 a 10.</small></div>
                </div>
                <h4 class="mt-3"><i class="fa-solid fa-key"></i> Datos de acceso</h4><hr>
                <div class="form-row">
                    <div class="form-group col-12"><label for="correoReg">Correo institucional</label><input type="email" class="form-control" id="correoReg" name="correo" value="<%= v(request, "correo") %>" placeholder="usuario@correo.uts.edu.co" required></div>
                    <div class="form-group col-md-6"><label for="claveReg">Contraseña</label><input type="password" class="form-control" id="claveReg" name="clave" minlength="8" placeholder="Mínimo 8 caracteres" required></div>
                    <div class="form-group col-md-6"><label for="clave2">Confirmar contraseña</label><input type="password" class="form-control" id="clave2" name="clave2" placeholder="Repite la contraseña" required></div>
                </div>
                <div class="custom-control custom-checkbox mb-4"><input type="checkbox" class="custom-control-input" id="terminos" required><label class="custom-control-label" for="terminos">Acepto los términos y condiciones y el tratamiento de datos personales.</label></div>
                <a href="login.jsp" class="btn btn-outline-uts">Ya tengo cuenta</a>
                <button type="submit" class="btn btn-uts float-right">Crear cuenta <i class="fa-solid fa-circle-check"></i></button>
            </form>
        </div></div>
    </div>
</section>
<script>
    (function () {
        var nivel = document.getElementById('nivel');
        var semestre = document.getElementById('semestre');
        if (!nivel || !semestre) { return; }
        var rangos = {'Tecnología': [1, 6], 'Ingeniería': [7, 10]};
        function cargar() {
            var r = rangos[nivel.value] || [1, 6];
            var previo = parseInt(semestre.value, 10);
            semestre.innerHTML = '';
            for (var i = r[0]; i <= r[1]; i++) {
                var op = document.createElement('option');
                op.value = i; op.textContent = i;
                if (i === previo) { op.selected = true; }
                semestre.appendChild(op);
            }
        }
        nivel.addEventListener('change', cargar);
    })();
</script>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
