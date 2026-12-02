package com.mycompany.mavenproject2.servlet;

import com.mycompany.mavenproject2.dao.TransferenciaDAO;
import com.mycompany.mavenproject2.dao.UsuarioDAO;
import com.mycompany.mavenproject2.modelo.Usuario;

import java.io.IOException;
import java.math.BigDecimal;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "TransferenciaServlet", urlPatterns = {"/transferir"})
public class TransferenciaServlet extends BaseServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        int uid = usuarioId(req);
        if (uid < 0) {
            redirect(req, res, "/login.jsp?sesion=1");
            return;
        }
        String correoDestino = texto(req.getParameter("destino"));
        String mensaje = texto(req.getParameter("mensaje"));
        BigDecimal monto = monto(req.getParameter("monto"));
        try {
            Usuario destinatario = new UsuarioDAO().buscarPorCorreo(correoDestino);
            if (destinatario == null) {
                throw new IllegalArgumentException("El correo del destinatario no está registrado en DUTS-Pay.");
            }
            boolean ok = new TransferenciaDAO().transferir(uid, destinatario.getId(), monto, mensaje);
            if (ok) {
                flashOk(req, "Transferencia realizada: enviaste " + monto.toPlainString()
                        + " DUTS a " + destinatario.getNombreCompleto() + ".");
            } else {
                flashError(req, "Saldo insuficiente para realizar la transferencia.");
            }
        } catch (IllegalArgumentException ex) {
            flashError(req, ex.getMessage());
        } catch (Exception ex) {
            log("DUTS-Pay: error en " + getClass().getSimpleName(), ex);
            flashError(req, "No fue posible realizar la transferencia: " + ex.getMessage());
        }
        redirect(req, res, "/enviar.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        redirect(req, res, "/enviar.jsp");
    }
}
