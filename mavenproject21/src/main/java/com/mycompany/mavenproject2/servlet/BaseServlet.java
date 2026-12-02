package com.mycompany.mavenproject2.servlet;

import com.mycompany.mavenproject2.util.Formato;

import java.io.IOException;
import java.math.BigDecimal;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Utilidades comunes para los servlets de DUTS-Pay.
 */
public abstract class BaseServlet extends HttpServlet {

    protected int usuarioId(HttpServletRequest req) {
        HttpSession sesion = req.getSession(false);
        if (sesion == null) {
            return -1;
        }
        Object id = sesion.getAttribute("usuarioId");
        return id instanceof Integer ? (Integer) id : -1;
    }

    protected boolean esAdmin(HttpServletRequest req) {
        HttpSession sesion = req.getSession(false);
        if (sesion == null) {
            return false;
        }
        return "ADMIN".equalsIgnoreCase(String.valueOf(sesion.getAttribute("rol")));
    }

    protected void flashOk(HttpServletRequest req, String mensaje) {
        req.getSession().setAttribute("ok", mensaje);
    }

    protected void flashError(HttpServletRequest req, String mensaje) {
        req.getSession().setAttribute("error", mensaje);
    }

    protected void redirect(HttpServletRequest req, HttpServletResponse res, String ruta) throws IOException {
        res.sendRedirect(req.getContextPath() + ruta);
    }

    protected BigDecimal monto(String valor) {
        return Formato.decimal(valor);
    }

    protected int entero(String valor, int porDefecto) {
        return Formato.entero(valor, porDefecto);
    }

    protected String texto(String valor) {
        return Formato.texto(valor);
    }
}
