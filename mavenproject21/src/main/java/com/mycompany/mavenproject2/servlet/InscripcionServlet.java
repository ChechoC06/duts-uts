package com.mycompany.mavenproject2.servlet;

import com.mycompany.mavenproject2.dao.InscripcionDAO;

import java.io.IOException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "InscripcionServlet", urlPatterns = {"/inscripcion"})
public class InscripcionServlet extends BaseServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        int uid = usuarioId(req);
        if (uid < 0) {
            redirect(req, res, "/login.jsp?sesion=1");
            return;
        }
        String accion = texto(req.getParameter("accion"));
        int eventoId = entero(req.getParameter("eventoId"), 0);
        InscripcionDAO dao = new InscripcionDAO();
        try {
            if ("cancelar".equals(accion)) {
                boolean ok = eventoId > 0 && dao.cancelar(uid, eventoId);
                if (ok) {
                    flashOk(req, "Inscripción cancelada. Se descontaron los DUTS abonados por el evento.");
                } else {
                    flashError(req, "No se encontró una inscripción activa para ese evento.");
                }
                redirect(req, res, "/mis-eventos.jsp");
                return;
            }

            if (eventoId <= 0) {
                throw new IllegalArgumentException("Evento no válido.");
            }
            String resultado = dao.inscribir(uid, eventoId);
            if ("ok".equals(resultado)) {
                flashOk(req, "¡Inscripción confirmada! Los DUTS del evento se abonaron a tu cuenta.");
                redirect(req, res, "/mis-eventos.jsp");
            } else if ("ya".equals(resultado)) {
                flashError(req, "Ya estás inscrito en este evento.");
                redirect(req, res, "/eventos.jsp");
            } else if ("pasado".equals(resultado)) {
                flashError(req, "Este evento ya se realizó: no es posible inscribirse.");
                redirect(req, res, "/eventos.jsp");
            } else if ("lleno".equals(resultado)) {
                flashError(req, "El evento ya no tiene cupos disponibles.");
                redirect(req, res, "/eventos.jsp");
            } else {
                flashError(req, "El evento no existe.");
                redirect(req, res, "/eventos.jsp");
            }
        } catch (IllegalArgumentException ex) {
            flashError(req, ex.getMessage());
            redirect(req, res, "cancelar".equals(accion) ? "/mis-eventos.jsp" : "/eventos.jsp");
        } catch (Exception ex) {
            log("DUTS-Pay: error en " + getClass().getSimpleName(), ex);
            flashError(req, "No fue posible gestionar la inscripción: " + ex.getMessage());
            redirect(req, res, "/eventos.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        redirect(req, res, "/eventos.jsp");
    }
}
