package com.mycompany.mavenproject2.servlet;

import com.mycompany.mavenproject2.dao.MovimientoDAO;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.Date;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/** DUTS Store: canje de DUTS por incentivos institucionales (registra un egreso de tipo Canje). */
@WebServlet(name = "CanjeServlet", urlPatterns = {"/canjear"})
public class CanjeServlet extends BaseServlet {

    /** Catálogo fijo: el precio lo define el servidor, nunca el navegador. */
    private static final String[][] CATALOGO = {
        {"parqueadero", "Desprendible de parqueadero", "500"},
        {"souvenir", "Souvenir UTS", "800"},
        {"cafeteria", "Bono de cafetería", "300"}
    };

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        int uid = usuarioId(req);
        if (uid < 0) {
            redirect(req, res, "/login.jsp?sesion=1");
            return;
        }
        String codigo = texto(req.getParameter("item"));
        String[] item = null;
        for (String[] fila : CATALOGO) {
            if (fila[0].equals(codigo)) {
                item = fila;
            }
        }
        if (item == null) {
            flashError(req, "El incentivo seleccionado no existe.");
        } else {
            try {
                new MovimientoDAO().registrar(uid, "Canje: " + item[1], "Canje",
                        new BigDecimal(item[2]), new Date(), null);
                flashOk(req, "¡Canje exitoso! " + item[1] + " por " + item[2] + " DUTS.");
            } catch (IllegalArgumentException ex) {
                flashError(req, ex.getMessage());
            } catch (Exception ex) {
                log("DUTS-Pay: error en " + getClass().getSimpleName(), ex);
                flashError(req, "No fue posible realizar el canje: " + ex.getMessage());
            }
        }
        redirect(req, res, "/dashboard.jsp#store");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        redirect(req, res, "/dashboard.jsp#store");
    }
}
