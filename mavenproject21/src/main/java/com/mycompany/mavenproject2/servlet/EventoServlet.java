package com.mycompany.mavenproject2.servlet;

import com.mycompany.mavenproject2.dao.EventoDAO;
import com.mycompany.mavenproject2.modelo.Evento;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "EventoServlet", urlPatterns = {"/eventos"})
public class EventoServlet extends BaseServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        if (!esAdmin(req)) {
            flashError(req, "Solo un administrador puede gestionar los eventos.");
            redirect(req, res, "/dashboard.jsp?denegado=1");
            return;
        }
        String accion = texto(req.getParameter("accion"));
        EventoDAO dao = new EventoDAO();
        try {
            if ("eliminar".equals(accion)) {
                int id = entero(req.getParameter("id"), 0);
                if (id > 0) {
                    dao.eliminar(id);
                    flashOk(req, "Evento eliminado junto con sus inscripciones.");
                }
            } else {
                String nombre = texto(req.getParameter("nombre"));
                String fechaTxt = texto(req.getParameter("fecha"));
                if (nombre.isEmpty() || fechaTxt.isEmpty()) {
                    throw new IllegalArgumentException("El nombre y la fecha del evento son obligatorios.");
                }
                BigDecimal dutsEvento = monto(req.getParameter("duts"));
                int cuposEvento = entero(req.getParameter("cupos"), 0);
                if (dutsEvento == null || dutsEvento.compareTo(BigDecimal.ZERO) < 0) {
                    throw new IllegalArgumentException("Los DUTS del evento no pueden ser negativos.");
                }
                if (cuposEvento < 0) {
                    throw new IllegalArgumentException("Los cupos no pueden ser negativos.");
                }
                if (nombre.length() > 150) {
                    throw new IllegalArgumentException("El nombre del evento no puede superar 150 caracteres.");
                }
                try {
                    Date.valueOf(fechaTxt);
                } catch (IllegalArgumentException fe) {
                    throw new IllegalArgumentException("La fecha del evento no es válida (use AAAA-MM-DD).");
                }
                if ("actualizar".equals(accion) && cuposEvento > 0) {
                    int inscritos = new com.mycompany.mavenproject2.dao.InscripcionDAO()
                            .contarPorEvento(entero(req.getParameter("id"), 0));
                    if (cuposEvento < inscritos) {
                        throw new IllegalArgumentException("Los cupos (" + cuposEvento
                                + ") no pueden ser menores que los inscritos actuales (" + inscritos + ").");
                    }
                }
                Evento e = new Evento();
                e.setNombre(nombre);
                e.setCategoria(texto(req.getParameter("categoria")));
                e.setFecha(Date.valueOf(fechaTxt));
                e.setSede(texto(req.getParameter("sede")));
                e.setDuts(monto(req.getParameter("duts")));
                e.setCupos(entero(req.getParameter("cupos"), 0));
                e.setDescripcion(texto(req.getParameter("descripcion")));
                e.setOrganizador(texto(req.getParameter("organizador")));
                String imagen = texto(req.getParameter("imagen"));
                e.setImagen(imagen.isEmpty() ? "evento-rally.jpg" : imagen);
                if ("actualizar".equals(accion)) {
                    int id = entero(req.getParameter("id"), 0);
                    if (id <= 0) {
                        throw new IllegalArgumentException("Evento no válido.");
                    }
                    e.setId(id);
                    dao.actualizar(e);
                    flashOk(req, "Evento actualizado correctamente.");
                } else {
                    dao.crear(e);
                    flashOk(req, "Evento creado correctamente.");
                }
            }
        } catch (IllegalArgumentException ex) {
            flashError(req, ex.getMessage());
        } catch (Exception ex) {
            log("DUTS-Pay: error en " + getClass().getSimpleName(), ex);
            flashError(req, "No fue posible guardar el evento: " + ex.getMessage());
        }
        redirect(req, res, "/admin-eventos.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        redirect(req, res, "/admin-eventos.jsp");
    }
}
