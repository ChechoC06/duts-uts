package com.mycompany.mavenproject2.servlet;

import com.mycompany.mavenproject2.dao.CobroDAO;
import com.mycompany.mavenproject2.dao.UsuarioDAO;
import com.mycompany.mavenproject2.modelo.Usuario;

import java.io.IOException;
import java.math.BigDecimal;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/** Crea, acepta y rechaza solicitudes de cobro entre estudiantes. */
@WebServlet(name = "CobroServlet", urlPatterns = {"/cobros"})
public class CobroServlet extends BaseServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        int uid = usuarioId(req);
        if (uid < 0) {
            redirect(req, res, "/login.jsp?sesion=1");
            return;
        }
        String accion = texto(req.getParameter("accion"));
        try {
            CobroDAO dao = new CobroDAO();
            if ("crear".equals(accion)) {
                Usuario pagador = new UsuarioDAO().buscarPorCorreo(texto(req.getParameter("destino")));
                if (pagador == null) {
                    throw new IllegalArgumentException("El correo del compañero no está registrado en DUTS-Pay.");
                }
                BigDecimal monto = monto(req.getParameter("monto"));
                String motivo = texto(req.getParameter("motivo"));
                if (motivo.length() > 140) {
                    motivo = motivo.substring(0, 140);
                }
                dao.crear(uid, pagador.getId(), monto, motivo);
                flashOk(req, "Solicitud de " + monto.toPlainString() + " DUTS enviada a " + pagador.getNombreCompleto() + ".");
            } else if ("aceptar".equals(accion) || "rechazar".equals(accion)) {
                int id = entero(req.getParameter("id"), 0);
                String resultado = dao.resolver(id, uid, "aceptar".equals(accion));
                if ("OK".equals(resultado)) {
                    flashOk(req, "aceptar".equals(accion) ? "Pago realizado correctamente." : "Solicitud rechazada.");
                } else if ("SALDO".equals(resultado)) {
                    flashError(req, "Saldo insuficiente para aceptar esta solicitud.");
                } else {
                    flashError(req, "La solicitud no existe o ya fue resuelta.");
                }
            } else {
                flashError(req, "Acción no reconocida.");
            }
        } catch (IllegalArgumentException ex) {
            flashError(req, ex.getMessage());
        } catch (Exception ex) {
            log("DUTS-Pay: error en " + getClass().getSimpleName(), ex);
            flashError(req, "No fue posible procesar la solicitud de cobro: " + ex.getMessage());
        }
        redirect(req, res, "/dashboard.jsp#cobros");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        redirect(req, res, "/dashboard.jsp#cobros");
    }
}
