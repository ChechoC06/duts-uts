package com.mycompany.mavenproject2.servlet;

import com.mycompany.mavenproject2.dao.UsuarioDAO;
import com.mycompany.mavenproject2.modelo.Usuario;
import com.mycompany.mavenproject2.util.PasswordUtil;
import com.mycompany.mavenproject2.util.ReglasAcademicas;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.Year;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "RegistroServlet", urlPatterns = {"/registro"})
public class RegistroServlet extends BaseServlet {

    private static final BigDecimal SALDO_BIENVENIDA = new BigDecimal("1000");

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String nombres = texto(req.getParameter("nombres"));
        String apellidos = texto(req.getParameter("apellidos"));
        String tipoDoc = texto(req.getParameter("tipoDoc"));
        String documento = texto(req.getParameter("documento"));
        String facultad = texto(req.getParameter("facultad"));
        String programa = texto(req.getParameter("programa"));
        String sede = texto(req.getParameter("sede"));
        String correo = texto(req.getParameter("correo"));
        String clave = req.getParameter("clave");
        String clave2 = req.getParameter("clave2");
        int semestre = entero(req.getParameter("semestre"), 1);
        ReglasAcademicas.Nivel nivel = ReglasAcademicas.desdeTexto(req.getParameter("nivel"));
        ReglasAcademicas.Nivel nivelPrograma = ReglasAcademicas.dePrograma(programa);

        String error = null;
        if (nombres.isEmpty() || apellidos.isEmpty() || documento.isEmpty() || programa.isEmpty()
                || correo.isEmpty() || clave == null || clave.isEmpty()) {
            error = "Todos los campos obligatorios deben estar diligenciados.";
        } else if (!correo.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")) {
            error = "El correo institucional no tiene un formato válido.";
        } else if (!dominioPermitido(correo)) {
            error = "Debes registrarte con tu correo institucional (@" + dominioConfigurado() + ").";
        } else if (clave.length() < 8) {
            error = "La contraseña debe tener mínimo 8 caracteres.";
        } else if (!clave.equals(clave2)) {
            error = "Las contraseñas no coinciden.";
        } else if (ReglasAcademicas.validarSemestre(nivel, semestre) != null) {
            error = ReglasAcademicas.validarSemestre(nivel, semestre);
        } else if (nivelPrograma != null && nivelPrograma != nivel) {
            error = "El programa \"" + programa + "\" es de nivel " + nivelPrograma.getEtiqueta()
                    + ", pero seleccionaste " + nivel.getEtiqueta() + ".";
        }

        if (error == null) {
            try {
                UsuarioDAO dao = new UsuarioDAO();
                if (dao.existeCorreo(correo)) {
                    error = "Ya existe una cuenta registrada con ese correo.";
                } else {
                    Usuario u = new Usuario();
                    u.setNombres(nombres);
                    u.setApellidos(apellidos);
                    u.setTipoDoc(tipoDoc);
                    u.setDocumento(documento);
                    u.setFacultad(facultad);
                    u.setPrograma(programa);
                    u.setSede(sede);
                    u.setSemestre(semestre);
                    u.setCorreo(correo);
                    u.setClave(PasswordUtil.hash(clave));
                    u.setRol("ESTUDIANTE");
                    u.setIngreso(Year.now().getValue());
                    u.setSaldo(SALDO_BIENVENIDA);
                    dao.crear(u);
                    flashOk(req, "¡Cuenta creada con éxito! Ya tienes " + SALDO_BIENVENIDA + " DUTS de bienvenida. Inicia sesión.");
                    redirect(req, res, "/login.jsp");
                    return;
                }
            } catch (Exception ex) {
            log("DUTS-Pay: error en " + getClass().getSimpleName(), ex);
                error = "No fue posible registrar la cuenta: " + ex.getMessage();
            }
        }

        req.setAttribute("error", error);
        req.getRequestDispatcher("/registro.jsp").forward(req, res);
    }

    /** Dominio institucional exigido (parámetro dominioCorreo de web.xml; vacío = sin restricción). */
    private String dominioConfigurado() {
        String d = getServletContext().getInitParameter("dominioCorreo");
        return d == null ? "" : d.trim().toLowerCase();
    }

    private boolean dominioPermitido(String correo) {
        String d = dominioConfigurado();
        if (d.isEmpty()) {
            return true;
        }
        String c = correo.toLowerCase();
        int arroba = c.lastIndexOf('@');
        if (arroba < 1) {
            return false;
        }
        String host = c.substring(arroba + 1);
        return host.equals(d) || host.endsWith("." + d);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        redirect(req, res, "/registro.jsp");
    }
}
