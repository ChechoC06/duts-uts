package com.mycompany.mavenproject2.servlet;

import com.mycompany.mavenproject2.dao.UsuarioDAO;
import com.mycompany.mavenproject2.modelo.Usuario;
import com.mycompany.mavenproject2.util.LimiteIntentos;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends BaseServlet {

    private static final int MAX_INTENTOS = 5;
    private static final long VENTANA_MS = 10 * 60 * 1000L;

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String correo = texto(req.getParameter("correo"));
        String clave = req.getParameter("clave");
        if (correo.isEmpty() || clave == null || clave.isEmpty()) {
            req.setAttribute("error", "Debes ingresar tu correo y contraseña.");
            req.getRequestDispatcher("/login.jsp").forward(req, res);
            return;
        }
        String claveLimite = "login:" + req.getRemoteAddr() + ":" + correo.toLowerCase();
        if (LimiteIntentos.bloqueado(claveLimite, MAX_INTENTOS, VENTANA_MS)) {
            req.setAttribute("error", "Demasiados intentos fallidos. Espera 10 minutos e inténtalo de nuevo.");
            req.setAttribute("correo", correo);
            req.getRequestDispatcher("/login.jsp").forward(req, res);
            return;
        }
        try {
            Usuario u = new UsuarioDAO().login(correo, clave);
            if (u == null) {
                LimiteIntentos.registrar(claveLimite, VENTANA_MS);
                req.setAttribute("error", "Correo o contraseña incorrectos.");
                req.setAttribute("correo", correo);
                req.getRequestDispatcher("/login.jsp").forward(req, res);
                return;
            }
            LimiteIntentos.limpiar(claveLimite);
            HttpSession anterior = req.getSession(false);
            if (anterior != null) {
                anterior.invalidate();
            }
            HttpSession sesion = req.getSession(true);
            sesion.setAttribute("usuarioId", u.getId());
            sesion.setAttribute("usuario", u);
            sesion.setAttribute("rol", u.getRol());
            sesion.setAttribute("nombre", u.getNombres());
            sesion.setAttribute("nombreCompleto", u.getNombreCompleto());
            sesion.setAttribute("correo", u.getCorreo());
            redirect(req, res, "/dashboard.jsp");
        } catch (Exception ex) {
            log("DUTS-Pay: error en " + getClass().getSimpleName(), ex);
            req.setAttribute("error", "No fue posible conectar con la base de datos. " + ex.getMessage());
            req.getRequestDispatcher("/login.jsp").forward(req, res);
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        redirect(req, res, "/login.jsp");
    }
}
