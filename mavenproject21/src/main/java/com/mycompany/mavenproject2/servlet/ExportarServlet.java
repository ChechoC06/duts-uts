package com.mycompany.mavenproject2.servlet;

import com.mycompany.mavenproject2.dao.MovimientoDAO;
import com.mycompany.mavenproject2.modelo.Movimiento;

import java.io.IOException;
import java.io.PrintWriter;
import java.text.SimpleDateFormat;
import java.util.List;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "ExportarServlet", urlPatterns = {"/exportar"})
public class ExportarServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        int uid = usuarioId(req);
        if (uid < 0) {
            redirect(req, res, "/login.jsp?sesion=1");
            return;
        }
        try {
            List<Movimiento> movimientos = filtrar(new MovimientoDAO().listarPorUsuario(uid),
                    req.getParameter("tipo"), req.getParameter("desde"), req.getParameter("hasta"));
            res.setContentType("text/csv; charset=UTF-8");
            res.setHeader("Content-Disposition", "attachment; filename=\"movimientos-DUTS.csv\"");
            PrintWriter out = res.getWriter();
            out.write("\uFEFF");
            out.println("ID;Fecha;Concepto;Tipo;Monto (DUTS)");
            SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
            for (Movimiento m : movimientos) {
                out.println(m.getId() + ";" + sdf.format(m.getFecha()) + ";\"" + limpiar(m.getConcepto()) + "\";"
                        + m.getTipo() + ";" + m.getMonto().toPlainString());
            }
            out.flush();
        } catch (Exception ex) {
            log("DUTS-Pay: error en " + getClass().getSimpleName(), ex);
            flashError(req, "No fue posible exportar el historial: " + ex.getMessage());
            redirect(req, res, "/funcionalidades.jsp");
        }
    }

    /** Aplica los filtros opcionales del dashboard: tipo y rango de fechas (yyyy-MM-dd). */
    private List<Movimiento> filtrar(List<Movimiento> todos, String tipo, String desde, String hasta) {
        java.sql.Date d = fechaIso(desde);
        java.sql.Date h = fechaIso(hasta);
        List<Movimiento> resultado = new java.util.ArrayList<Movimiento>();
        for (Movimiento m : todos) {
            if (tipo != null && !tipo.isEmpty() && !tipo.equalsIgnoreCase(m.getTipo())) {
                continue;
            }
            if (d != null && m.getFecha().before(d)) {
                continue;
            }
            if (h != null && m.getFecha().after(h)) {
                continue;
            }
            resultado.add(m);
        }
        return resultado;
    }

    private java.sql.Date fechaIso(String valor) {
        if (valor == null || valor.trim().isEmpty()) {
            return null;
        }
        try {
            return java.sql.Date.valueOf(valor.trim());
        } catch (IllegalArgumentException ex) {
            return null;
        }
    }

    private String limpiar(String texto) {
        if (texto == null) {
            return "";
        }
        return texto.replace("\"", "\"\"");
    }
}
