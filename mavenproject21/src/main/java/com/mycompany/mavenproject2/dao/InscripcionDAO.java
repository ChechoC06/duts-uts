package com.mycompany.mavenproject2.dao;

import com.mycompany.mavenproject2.modelo.Inscripcion;
import com.mycompany.mavenproject2.util.ConexionBD;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

/**
 * Inscripciones de estudiantes a eventos y abono/cancelación de DUTS.
 */
public class InscripcionDAO {

    public List<Inscripcion> listarPorUsuario(int usuarioId) throws Exception {
        List<Inscripcion> lista = new ArrayList<Inscripcion>();
        String sql = "SELECT i.*, e.nombre AS evento_nombre, e.fecha AS evento_fecha, e.sede AS evento_sede, "
                + "e.duts AS evento_duts, e.organizador AS evento_organizador "
                + "FROM inscripciones i INNER JOIN eventos e ON e.id = i.evento_id "
                + "WHERE i.usuario_id = ? ORDER BY e.fecha ASC";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, usuarioId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
            }
        }
        return lista;
    }

    public boolean existe(int usuarioId, int eventoId) throws Exception {
        String sql = "SELECT COUNT(*) FROM inscripciones WHERE usuario_id = ? AND evento_id = ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, usuarioId);
            ps.setInt(2, eventoId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }

    public int contarPorEvento(int eventoId) throws Exception {
        String sql = "SELECT COUNT(*) FROM inscripciones WHERE evento_id = ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, eventoId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    public int contarTotal() throws Exception {
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM inscripciones");
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }

    /**
     * Inscribe al usuario y abona automáticamente los DUTS del evento.
     * Devuelve: "ok", "ya", "lleno", "pasado" o "noexiste".
     */
    public String inscribir(int usuarioId, int eventoId) throws Exception {
        Connection con = null;
        try {
            con = ConexionBD.obtener();
            con.setAutoCommit(false);
            String nombreEvento = null;
            BigDecimal duts = BigDecimal.ZERO;
            int cupos = 0;
            java.sql.Date fechaEvento = null;
            try (PreparedStatement ps = con.prepareStatement("SELECT nombre, duts, cupos, fecha FROM eventos WHERE id = ? FOR UPDATE")) {
                ps.setInt(1, eventoId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        nombreEvento = rs.getString("nombre");
                        duts = rs.getBigDecimal("duts");
                        cupos = rs.getInt("cupos");
                        fechaEvento = rs.getDate("fecha");
                    }
                }
            }
            if (nombreEvento == null) {
                con.rollback();
                return "noexiste";
            }
            if (fechaEvento != null && fechaEvento.toLocalDate().isBefore(java.time.LocalDate.now())) {
                con.rollback();
                return "pasado";
            }
            int yaInscrito = 0;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT COUNT(*) FROM inscripciones WHERE usuario_id = ? AND evento_id = ?")) {
                ps.setInt(1, usuarioId);
                ps.setInt(2, eventoId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        yaInscrito = rs.getInt(1);
                    }
                }
            }
            if (yaInscrito > 0) {
                con.rollback();
                return "ya";
            }
            if (cupos > 0) {
                int inscritos = 0;
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT COUNT(*) FROM inscripciones WHERE evento_id = ?")) {
                    ps.setInt(1, eventoId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            inscritos = rs.getInt(1);
                        }
                    }
                }
                if (inscritos >= cupos) {
                    con.rollback();
                    return "lleno";
                }
            }
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO inscripciones (usuario_id, evento_id, estado) VALUES (?, ?, 'Inscrito')")) {
                ps.setInt(1, usuarioId);
                ps.setInt(2, eventoId);
                ps.executeUpdate();
            }
            if (duts != null && duts.compareTo(BigDecimal.ZERO) > 0) {
                try (PreparedStatement ps = con.prepareStatement("UPDATE usuarios SET saldo = saldo + ? WHERE id = ?")) {
                    ps.setBigDecimal(1, duts);
                    ps.setInt(2, usuarioId);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO movimientos (usuario_id, concepto, tipo, monto, fecha, evento_id) "
                        + "VALUES (?, ?, 'Evento', ?, CURDATE(), ?)")) {
                    ps.setInt(1, usuarioId);
                    ps.setString(2, "Inscripción: " + nombreEvento);
                    ps.setBigDecimal(3, duts);
                    ps.setInt(4, eventoId);
                    ps.executeUpdate();
                }
            }
            con.commit();
            return "ok";
        } catch (Exception ex) {
            if (con != null) {
                con.rollback();
            }
            throw ex;
        } finally {
            if (con != null) {
                con.setAutoCommit(true);
                con.close();
            }
        }
    }

    /** Cancela la inscripción y reversa los DUTS abonados por ese evento. */
    public boolean cancelar(int usuarioId, int eventoId) throws Exception {
        Connection con = null;
        try {
            con = ConexionBD.obtener();
            con.setAutoCommit(false);
            int inscripcionId = 0;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT id FROM inscripciones WHERE usuario_id = ? AND evento_id = ? FOR UPDATE")) {
                ps.setInt(1, usuarioId);
                ps.setInt(2, eventoId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        inscripcionId = rs.getInt(1);
                    }
                }
            }
            if (inscripcionId == 0) {
                con.rollback();
                return false;
            }
            try (PreparedStatement ps = con.prepareStatement("SELECT fecha FROM eventos WHERE id = ?")) {
                ps.setInt(1, eventoId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && rs.getDate(1) != null
                            && rs.getDate(1).toLocalDate().isBefore(java.time.LocalDate.now())) {
                        throw new IllegalArgumentException(
                                "El evento ya se realizó: no es posible darse de baja.");
                    }
                }
            }
            try (PreparedStatement ps = con.prepareStatement("DELETE FROM inscripciones WHERE id = ?")) {
                ps.setInt(1, inscripcionId);
                ps.executeUpdate();
            }
            BigDecimal devuelto = BigDecimal.ZERO;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT COALESCE(SUM(monto),0) FROM movimientos WHERE usuario_id = ? AND evento_id = ? AND tipo = 'Evento'")) {
                ps.setInt(1, usuarioId);
                ps.setInt(2, eventoId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        devuelto = rs.getBigDecimal(1);
                    }
                }
            }
            try (PreparedStatement ps = con.prepareStatement(
                    "DELETE FROM movimientos WHERE usuario_id = ? AND evento_id = ? AND tipo = 'Evento'")) {
                ps.setInt(1, usuarioId);
                ps.setInt(2, eventoId);
                ps.executeUpdate();
            }
            if (devuelto.compareTo(BigDecimal.ZERO) > 0) {
                try (PreparedStatement ps = con.prepareStatement("SELECT saldo FROM usuarios WHERE id = ? FOR UPDATE")) {
                    ps.setInt(1, usuarioId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next() && rs.getBigDecimal(1).compareTo(devuelto) < 0) {
                            throw new IllegalArgumentException("No puedes darte de baja: ya usaste parte de los "
                                    + devuelto.toPlainString() + " DUTS que te dio este evento y tu saldo quedaría negativo.");
                        }
                    }
                }
                try (PreparedStatement ps = con.prepareStatement("UPDATE usuarios SET saldo = saldo - ? WHERE id = ?")) {
                    ps.setBigDecimal(1, devuelto);
                    ps.setInt(2, usuarioId);
                    ps.executeUpdate();
                }
            }
            con.commit();
            return true;
        } catch (Exception ex) {
            if (con != null) {
                con.rollback();
            }
            throw ex;
        } finally {
            if (con != null) {
                con.setAutoCommit(true);
                con.close();
            }
        }
    }

    private Inscripcion mapear(ResultSet rs) throws Exception {
        Inscripcion i = new Inscripcion();
        i.setId(rs.getInt("id"));
        i.setUsuarioId(rs.getInt("usuario_id"));
        i.setEventoId(rs.getInt("evento_id"));
        i.setEstado(rs.getString("estado"));
        i.setFechaInscripcion(rs.getTimestamp("fecha_inscripcion"));
        i.setEventoNombre(rs.getString("evento_nombre"));
        i.setEventoFecha(rs.getDate("evento_fecha"));
        i.setEventoSede(rs.getString("evento_sede"));
        i.setEventoDuts(rs.getBigDecimal("evento_duts"));
        i.setOrganizador(rs.getString("evento_organizador"));
        return i;
    }
}
