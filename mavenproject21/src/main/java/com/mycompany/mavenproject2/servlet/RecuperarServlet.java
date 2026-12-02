package com.mycompany.mavenproject2.servlet;

import com.mycompany.mavenproject2.dao.UsuarioDAO;
import com.mycompany.mavenproject2.modelo.Usuario;
import com.mycompany.mavenproject2.util.LimiteIntentos;
import com.mycompany.mavenproject2.util.PasswordUtil;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "RecuperarServlet", urlPatterns = {"/recuperar"})
public class RecuperarServlet extends BaseServlet {

    private static final int MAX_INTENTOS = 5;
    private static final long VENTANA_MS = 15 * 60 * 1000L;

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String correo = texto(req.getParameter("correo"));
        String documento = texto(req.getParameter("documento"));
        if (correo.isEmpty() || documento.isEmpty()) {
            req.setAttribute("error", "Ingresa tu correo institucional y tu número de documento.");
            req.getRequestDispatcher("/recuperar.jsp").forward(req, res);
            return;
        }
        String claveLimite = "recuperar:" + req.getRemoteAddr();
        if (LimiteIntentos.bloqueado(claveLimite, MAX_INTENTOS, VENTANA_MS)) {
            req.setAttribute("error", "Demasiados intentos. Espera 15 minutos antes de volver a intentarlo.");
            req.getRequestDispatcher("/recuperar.jsp").forward(req, res);
            return;
        }
        LimiteIntentos.registrar(claveLimite, VENTANA_MS);
        try {
            UsuarioDAO dao = new UsuarioDAO();
            Usuario u = dao.buscarPorDocumento(correo, documento);
            if (u == null) {
                req.setAttribute("error", "Los datos no coinciden con ningún usuario registrado.");
                req.setAttribute("correo", correo);
                req.getRequestDispatcher("/recuperar.jsp").forward(req, res);
                return;
            }
            String temporal = PasswordUtil.generarTemporal();
            dao.actualizarClave(u.getId(), temporal);
            req.setAttribute("temporal", temporal);
            req.setAttribute("correoRecuperado", correo);
            req.getRequestDispatcher("/recuperar.jsp").forward(req, res);
        } catch (Exception ex) {
            log("DUTS-Pay: error en " + getClass().getSimpleName(), ex);
            req.setAttribute("error", "No fue posible recuperar la contraseña: " + ex.getMessage());
            req.getRequestDispatcher("/recuperar.jsp").forward(req, res);
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        redirect(req, res, "/recuperar.jsp");
    }
}
