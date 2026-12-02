package com.mycompany.mavenproject2.servlet;

import com.mycompany.mavenproject2.dao.MovimientoDAO;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "DutsServlet", urlPatterns = {"/duts"})
public class DutsServlet extends BaseServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        int uid = usuarioId(req);
        if (uid < 0) {
            redirect(req, res, "/login.jsp?sesion=1");
            return;
        }
        String accion = texto(req.getParameter("accion"));
        String concepto = texto(req.getParameter("concepto"));
        String tipo = texto(req.getParameter("tipo"));
        BigDecimal monto = monto(req.getParameter("monto"));
        java.util.Date fecha = leerFecha(req.getParameter("fecha"));
        int id = entero(req.getParameter("id"), 0);
        MovimientoDAO dao = new MovimientoDAO();

        try {
            boolean admin = esAdmin(req);
            if ("crear".equals(accion)) {
                if (concepto.isEmpty()) {
                    throw new IllegalArgumentException("El concepto es obligatorio.");
                }
                validarTipo(tipo, admin);
                dao.registrar(uid, concepto, tipo, monto, fecha, null);
                flashOk(req, "Movimiento registrado y saldo actualizado.");
            } else if ("actualizar".equals(accion)) {
                if (id <= 0) {
                    throw new IllegalArgumentException("Movimiento no válido.");
                }
                if (concepto.isEmpty()) {
                    throw new IllegalArgumentException("El concepto es obligatorio.");
                }
                validarTipo(tipo, admin);
                validarEditable(dao, id, uid, admin);
                dao.actualizar(id, uid, concepto, tipo, monto, fecha);
                flashOk(req, "Movimiento actualizado correctamente.");
            } else if ("eliminar".equals(accion)) {
                if (id <= 0) {
                    throw new IllegalArgumentException("Movimiento no válido.");
                }
                validarEditable(dao, id, uid, admin);
                dao.eliminar(id, uid);
                flashOk(req, "Movimiento eliminado y saldo actualizado.");
            } else {
                throw new IllegalArgumentException("Acción no reconocida.");
            }
        } catch (IllegalArgumentException ex) {
            flashError(req, ex.getMessage());
        } catch (Exception ex) {
            log("DUTS-Pay: error en " + getClass().getSimpleName(), ex);
            flashError(req, "No fue posible completar la operación: " + ex.getMessage());
        }
        redirect(req, res, "/duts.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        redirect(req, res, "/duts.jsp");
    }

    /**
     * Los DUTS solo se "crean" por eventos, transferencias o por un administrador.
     * Un estudiante únicamente puede registrar egresos o canjes propios; de lo
     * contrario cualquiera podría fabricarse saldo.
     */
    private void validarTipo(String tipo, boolean admin) {
        if (admin) {
            return;
        }
        if (!"Egreso".equalsIgnoreCase(tipo) && !"Canje".equalsIgnoreCase(tipo)) {
            throw new IllegalArgumentException(
                    "Solo puedes registrar egresos o canjes. Los DUTS se obtienen con eventos o transferencias.");
        }
    }

    /** Un estudiante no puede editar ni borrar ingresos generados por el sistema. */
    private void validarEditable(MovimientoDAO dao, int id, int uid, boolean admin) throws Exception {
        if (admin) {
            return;
        }
        com.mycompany.mavenproject2.modelo.Movimiento m = dao.buscar(id, uid);
        if (m == null) {
            throw new IllegalArgumentException("El movimiento no existe o no te pertenece.");
        }
        boolean propio = "Egreso".equalsIgnoreCase(m.getTipo()) || "Canje".equalsIgnoreCase(m.getTipo());
        if (!propio || m.getEventoId() != null) {
            throw new IllegalArgumentException(
                    "Este movimiento fue generado por el sistema (evento, transferencia o ingreso) y no se puede modificar.");
        }
    }

    private java.util.Date leerFecha(String valor) {
        if (valor == null || valor.trim().isEmpty()) {
            return new java.util.Date();
        }
        try {
            return Date.valueOf(valor);
        } catch (Exception ex) {
            log("DUTS-Pay: error en " + getClass().getSimpleName(), ex);
            return new java.util.Date();
        }
    }
}
