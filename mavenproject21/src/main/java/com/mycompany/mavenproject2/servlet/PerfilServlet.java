package com.mycompany.mavenproject2.servlet;

import com.mycompany.mavenproject2.dao.UsuarioDAO;
import com.mycompany.mavenproject2.modelo.Usuario;
import com.mycompany.mavenproject2.util.PasswordUtil;
import com.mycompany.mavenproject2.util.ReglasAcademicas;

import java.io.IOException;
import java.sql.Date;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "PerfilServlet", urlPatterns = {"/perfil"})
public class PerfilServlet extends BaseServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        int uid = usuarioId(req);
        if (uid < 0) {
            redirect(req, res, "/login.jsp?sesion=1");
            return;
        }
        String accion = texto(req.getParameter("accion"));
        UsuarioDAO dao = new UsuarioDAO();
        try {
            Usuario u = dao.buscarPorId(uid);
            if (u == null) {
                redirect(req, res, "/login.jsp");
                return;
            }
            if ("clave".equals(accion)) {
                String actual = req.getParameter("actual");
                String nueva = req.getParameter("nueva");
                String confirmar = req.getParameter("confirmar");
                if (actual == null || !PasswordUtil.verificar(actual, u.getClave())) {
                    flashError(req, "La contraseña actual no es correcta.");
                } else if (nueva == null || nueva.length() < 8) {
                    flashError(req, "La nueva contraseña debe tener mínimo 8 caracteres.");
                } else if (!nueva.equals(confirmar)) {
                    flashError(req, "La nueva contraseña y su confirmación no coinciden.");
                } else {
                    dao.actualizarClave(uid, nueva);
                    flashOk(req, "Contraseña actualizada correctamente.");
                }
                redirect(req, res, "/perfil.jsp");
                return;
            }

            String nombres = texto(req.getParameter("nombres"));
            String apellidos = texto(req.getParameter("apellidos"));
            if (!nombres.isEmpty()) {
                u.setNombres(nombres);
            }
            if (!apellidos.isEmpty()) {
                u.setApellidos(apellidos);
            }
            u.setTelefono(texto(req.getParameter("telefono")));
            u.setCiudad(texto(req.getParameter("ciudad")));
            u.setDireccion(texto(req.getParameter("direccion")));
            u.setCodigo(texto(req.getParameter("codigo")));
            u.setJornada(texto(req.getParameter("jornada")));
            u.setEmergNombre(texto(req.getParameter("emergNombre")));
            u.setEmergTel(texto(req.getParameter("emergTel")));
            int semestreNuevo = entero(req.getParameter("semestre"), u.getSemestre());
            ReglasAcademicas.Nivel nivel = ReglasAcademicas.dePrograma(u.getPrograma());
            if (nivel == null) {
                nivel = u.getSemestre() >= ReglasAcademicas.Nivel.INGENIERIA.getMinimo()
                        ? ReglasAcademicas.Nivel.INGENIERIA : ReglasAcademicas.Nivel.TECNOLOGIA;
            }
            String errorSemestre = ReglasAcademicas.validarSemestre(nivel, semestreNuevo);
            if (errorSemestre != null) {
                flashError(req, errorSemestre);
                redirect(req, res, "/ingreso-informacion.jsp");
                return;
            }
            u.setSemestre(semestreNuevo);
            int ingreso = entero(req.getParameter("ingreso"), u.getIngreso());
            u.setIngreso(ingreso);
            String nacimiento = texto(req.getParameter("nacimiento"));
            if (!nacimiento.isEmpty()) {
                try {
                    u.setNacimiento(Date.valueOf(nacimiento));
                } catch (Exception ignored) {
                    // Se conserva la fecha anterior si el formato no es válido.
                }
            }
            dao.actualizarPerfil(u);
            req.getSession().setAttribute("usuario", u);
            req.getSession().setAttribute("nombre", u.getNombres());
            req.getSession().setAttribute("nombreCompleto", u.getNombreCompleto());
            flashOk(req, "Información actualizada correctamente.");
            redirect(req, res, "/perfil.jsp");
        } catch (Exception ex) {
            log("DUTS-Pay: error en " + getClass().getSimpleName(), ex);
            flashError(req, "No fue posible actualizar el perfil: " + ex.getMessage());
            redirect(req, res, "/perfil.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        redirect(req, res, "/perfil.jsp");
    }
}
