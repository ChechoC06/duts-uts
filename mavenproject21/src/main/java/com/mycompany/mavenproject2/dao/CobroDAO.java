package com.mycompany.mavenproject2.dao;

import com.mycompany.mavenproject2.util.ConexionBD;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

/**
 * Solicitudes de cobro entre estudiantes. Al aceptar una solicitud se hace una
 * transferencia real de DUTS del pagador al solicitante.
 */
public class CobroDAO {

    public int crear(int solicitanteId, int pagadorId, BigDecimal monto, String motivo) throws Exception {
        if (monto == null || monto.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("El monto debe ser mayor que cero.");
        }
        if (solicitanteId == pagadorId) {
            throw new IllegalArgumentException("No puedes enviarte una solicitud de cobro a ti mismo.");
        }
        String sql = "INSERT INTO cobros (solicitante_id, pagador_id, monto, motivo) VALUES (?,?,?,?)";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql, java.sql.Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, solicitanteId);
            ps.setInt(2, pagadorId);
            ps.setBigDecimal(3, monto);
            ps.setString(4, motivo);
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    /** Solicitudes pendientes dirigidas al usuario: {id, nombreSolicitante, monto, motivo}. */
    public List<Object[]> pendientesPara(int pagadorId) throws Exception {
        List<Object[]> lista = new ArrayList<Object[]>();
        String sql = "SELECT c.id, CONCAT(u.nombres,' ',u.apellidos) AS solicitante, c.monto, c.motivo "
                + "FROM cobros c JOIN usuarios u ON u.id = c.solicitante_id "
                + "WHERE c.pagador_id = ? AND c.estado = 'PENDIENTE' ORDER BY c.creado_en DESC LIMIT 5";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, pagadorId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(new Object[]{rs.getInt(1), rs.getString(2), rs.getBigDecimal(3), rs.getString(4)});
                }
            }
        }
        return lista;
    }

    /** Solicitudes que el usuario envió y siguen pendientes. */
    public int contarEnviadasPendientes(int solicitanteId) throws Exception {
        String sql = "SELECT COUNT(*) FROM cobros WHERE solicitante_id = ? AND estado = 'PENDIENTE'";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, solicitanteId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    /**
     * Acepta o rechaza una solicitud dirigida al usuario.
     *
     * @return "OK" si se procesó; "SALDO" si al aceptar no alcanza el saldo; "NO_ENCONTRADA"
     * si no existe, no es suya o ya fue resuelta.
     */
    public String resolver(int cobroId, int pagadorId, boolean aceptar) throws Exception {
        int solicitanteId;
        BigDecimal monto;
        String motivo;
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(
                        "SELECT solicitante_id, monto, motivo FROM cobros WHERE id = ? AND pagador_id = ? AND estado = 'PENDIENTE'")) {
            ps.setInt(1, cobroId);
            ps.setInt(2, pagadorId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return "NO_ENCONTRADA";
                }
                solicitanteId = rs.getInt(1);
                monto = rs.getBigDecimal(2);
                motivo = rs.getString(3);
            }
        }
        // Se reclama la solicitud antes de mover saldo para que un doble clic no cobre dos veces.
        if (!cambiarEstado(cobroId, pagadorId, aceptar ? "ACEPTADO" : "RECHAZADO")) {
            return "NO_ENCONTRADA";
        }
        if (!aceptar) {
            return "OK";
        }
        boolean pagado = false;
        try {
            String mensaje = (motivo == null || motivo.isEmpty()) ? "Solicitud de cobro #" + cobroId : motivo;
            pagado = new TransferenciaDAO().transferir(pagadorId, solicitanteId, monto, mensaje);
        } finally {
            if (!pagado) {
                restaurarPendiente(cobroId);
            }
        }
        return pagado ? "OK" : "SALDO";
    }

    private boolean cambiarEstado(int cobroId, int pagadorId, String estado) throws Exception {
        String sql = "UPDATE cobros SET estado = ? WHERE id = ? AND pagador_id = ? AND estado = 'PENDIENTE'";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, estado);
            ps.setInt(2, cobroId);
            ps.setInt(3, pagadorId);
            return ps.executeUpdate() == 1;
        }
    }

    private void restaurarPendiente(int cobroId) throws Exception {
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement("UPDATE cobros SET estado = 'PENDIENTE' WHERE id = ?")) {
            ps.setInt(1, cobroId);
            ps.executeUpdate();
        }
    }
}
