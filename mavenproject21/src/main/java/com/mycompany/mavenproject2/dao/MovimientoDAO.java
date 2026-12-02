package com.mycompany.mavenproject2.dao;

import com.mycompany.mavenproject2.modelo.Movimiento;
import com.mycompany.mavenproject2.util.ConexionBD;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.List;

/**
 * Acceso a datos y reglas de negocio de los movimientos de DUTS.
 */
public class MovimientoDAO {

    public List<Movimiento> listarPorUsuario(int usuarioId) throws Exception {
        List<Movimiento> lista = new ArrayList<Movimiento>();
        String sql = "SELECT * FROM movimientos WHERE usuario_id = ? ORDER BY fecha DESC, id DESC";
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

    public List<Movimiento> listarUltimos(int usuarioId, int limite) throws Exception {
        List<Movimiento> lista = new ArrayList<Movimiento>();
        String sql = "SELECT * FROM movimientos WHERE usuario_id = ? ORDER BY fecha DESC, id DESC LIMIT ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, usuarioId);
            ps.setInt(2, limite);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
            }
        }
        return lista;
    }

    public Movimiento buscar(int id, int usuarioId) throws Exception {
        String sql = "SELECT * FROM movimientos WHERE id = ? AND usuario_id = ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.setInt(2, usuarioId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }

    /** Crea un movimiento y actualiza el saldo del usuario en una transacción. */
    public void registrar(int usuarioId, String concepto, String tipo, BigDecimal monto,
            java.util.Date fecha, Integer eventoId) throws Exception {
        if (monto == null || monto.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("El monto debe ser mayor que cero.");
        }
        boolean ingreso = esIngreso(tipo);
        Connection con = null;
        try {
            con = ConexionBD.obtener();
            con.setAutoCommit(false);
            BigDecimal saldo = saldoBloqueado(con, usuarioId);
            if (!ingreso && saldo.compareTo(monto) < 0) {
                throw new IllegalArgumentException("Saldo insuficiente: tu saldo actual es de "
                        + saldo.toPlainString() + " DUTS.");
            }
            insertar(con, usuarioId, concepto, tipo, monto, fecha, eventoId);
            actualizarSaldo(con, usuarioId, ingreso ? monto : monto.negate());
            con.commit();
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

    /** Edita un movimiento recalculando el saldo. */
    public void actualizar(int id, int usuarioId, String concepto, String tipo,
            BigDecimal monto, java.util.Date fecha) throws Exception {
        if (monto == null || monto.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("El monto debe ser mayor que cero.");
        }
        Connection con = null;
        try {
            con = ConexionBD.obtener();
            con.setAutoCommit(false);
            Movimiento anterior = buscarBloqueado(con, id, usuarioId);
            if (anterior == null) {
                throw new IllegalArgumentException("El movimiento no existe o no te pertenece.");
            }
            BigDecimal saldoBase = reversar(saldoBloqueado(con, usuarioId), anterior);
            boolean ingreso = esIngreso(tipo);
            if (!ingreso && saldoBase.compareTo(monto) < 0) {
                throw new IllegalArgumentException("Saldo insuficiente para guardar este egreso.");
            }
            BigDecimal nuevoSaldo = ingreso ? saldoBase.add(monto) : saldoBase.subtract(monto);
            String sql = "UPDATE movimientos SET concepto=?, tipo=?, monto=?, fecha=? WHERE id=? AND usuario_id=?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, concepto);
                ps.setString(2, tipo);
                ps.setBigDecimal(3, monto);
                ps.setDate(4, aSqlDate(fecha));
                ps.setInt(5, id);
                ps.setInt(6, usuarioId);
                ps.executeUpdate();
            }
            fijarSaldo(con, usuarioId, nuevoSaldo);
            con.commit();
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

    /** Elimina un movimiento y reversa su efecto en el saldo. */
    public void eliminar(int id, int usuarioId) throws Exception {
        Connection con = null;
        try {
            con = ConexionBD.obtener();
            con.setAutoCommit(false);
            Movimiento anterior = buscarBloqueado(con, id, usuarioId);
            if (anterior == null) {
                throw new IllegalArgumentException("El movimiento no existe o no te pertenece.");
            }
            BigDecimal saldo = reversar(saldoBloqueado(con, usuarioId), anterior);
            try (PreparedStatement ps = con.prepareStatement("DELETE FROM movimientos WHERE id = ? AND usuario_id = ?")) {
                ps.setInt(1, id);
                ps.setInt(2, usuarioId);
                ps.executeUpdate();
            }
            fijarSaldo(con, usuarioId, saldo);
            con.commit();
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

    public BigDecimal totalIngresos(int usuarioId) throws Exception {
        return sumar(usuarioId, true, null, null);
    }

    public BigDecimal totalEgresos(int usuarioId) throws Exception {
        return sumar(usuarioId, false, null, null);
    }

    public BigDecimal ingresosDesde(int usuarioId, int dias) throws Exception {
        Date desde = Date.valueOf(LocalDate.now().minusDays(dias));
        return sumar(usuarioId, true, desde, null);
    }

    public BigDecimal egresosDesde(int usuarioId, int dias) throws Exception {
        Date desde = Date.valueOf(LocalDate.now().minusDays(dias));
        return sumar(usuarioId, false, desde, null);
    }

    public BigDecimal ingresosEntre(int usuarioId, java.util.Date desde, java.util.Date hasta) throws Exception {
        return sumar(usuarioId, true, aSqlDate(desde), aSqlDate(hasta));
    }

    public BigDecimal egresosEntre(int usuarioId, java.util.Date desde, java.util.Date hasta) throws Exception {
        return sumar(usuarioId, false, aSqlDate(desde), aSqlDate(hasta));
    }

    private BigDecimal sumar(int usuarioId, boolean ingreso, Date desde, Date hasta) throws Exception {
        StringBuilder sql = new StringBuilder("SELECT COALESCE(SUM(monto),0) FROM movimientos WHERE usuario_id = ?");
        sql.append(ingreso ? " AND tipo IN ('Ingreso','Evento','Recibido')" : " AND tipo IN ('Egreso','Canje')");
        if (desde != null) {
            sql.append(" AND fecha >= ?");
        }
        if (hasta != null) {
            sql.append(" AND fecha <= ?");
        }
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql.toString())) {
            int i = 1;
            ps.setInt(i++, usuarioId);
            if (desde != null) {
                ps.setDate(i++, desde);
            }
            if (hasta != null) {
                ps.setDate(i++, hasta);
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getBigDecimal(1);
                }
            }
        }
        return BigDecimal.ZERO;
    }

    /**
     * Devuelve los últimos meses con etiqueta, ingresos y egresos para las
     * gráficas del dashboard. Cada fila: {etiqueta, ingresos, egresos}.
     */
    public List<Object[]> resumenMensual(int usuarioId, int meses) throws Exception {
        List<Object[]> resultado = new ArrayList<Object[]>();
        LocalDate inicio = YearMonth.now().minusMonths(meses - 1L).atDay(1);
        String sql = "SELECT DATE_FORMAT(fecha, '%Y-%m') AS ym, "
                + "COALESCE(SUM(CASE WHEN tipo IN ('Ingreso','Evento','Recibido') THEN monto ELSE 0 END),0) AS ingresos, "
                + "COALESCE(SUM(CASE WHEN tipo IN ('Egreso','Canje') THEN monto ELSE 0 END),0) AS egresos "
                + "FROM movimientos WHERE usuario_id = ? AND fecha >= ? GROUP BY ym";
        List<Object[]> crudos = new ArrayList<Object[]>();
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, usuarioId);
            ps.setDate(2, Date.valueOf(inicio));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    crudos.add(new Object[]{rs.getString("ym"), rs.getBigDecimal("ingresos"), rs.getBigDecimal("egresos")});
                }
            }
        }
        String[] nombres = {"ene", "feb", "mar", "abr", "may", "jun", "jul", "ago", "sep", "oct", "nov", "dic"};
        for (int i = 0; i < meses; i++) {
            YearMonth ym = YearMonth.now().minusMonths(meses - 1L - i);
            String clave = ym.toString();
            BigDecimal ing = BigDecimal.ZERO;
            BigDecimal egr = BigDecimal.ZERO;
            for (Object[] fila : crudos) {
                if (clave.equals(fila[0])) {
                    ing = (BigDecimal) fila[1];
                    egr = (BigDecimal) fila[2];
                    break;
                }
            }
            String etiqueta = nombres[ym.getMonthValue() - 1] + " " + String.valueOf(ym.getYear()).substring(2);
            resultado.add(new Object[]{etiqueta, ing, egr});
        }
        return resultado;
    }

    public int contarPorTipo(int usuarioId, String tipo) throws Exception {
        String sql = "SELECT COUNT(*) FROM movimientos WHERE usuario_id = ? AND tipo = ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, usuarioId);
            ps.setString(2, tipo);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    // ------------------------------------------------------------------ JDBC

    private void insertar(Connection con, int usuarioId, String concepto, String tipo,
            BigDecimal monto, java.util.Date fecha, Integer eventoId) throws Exception {
        String sql = "INSERT INTO movimientos (usuario_id, concepto, tipo, monto, fecha, evento_id) VALUES (?,?,?,?,?,?)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, usuarioId);
            ps.setString(2, concepto);
            ps.setString(3, tipo);
            ps.setBigDecimal(4, monto);
            ps.setDate(5, aSqlDate(fecha));
            if (eventoId == null) {
                ps.setNull(6, java.sql.Types.INTEGER);
            } else {
                ps.setInt(6, eventoId);
            }
            ps.executeUpdate();
        }
    }

    private BigDecimal saldoBloqueado(Connection con, int usuarioId) throws Exception {
        try (PreparedStatement ps = con.prepareStatement("SELECT saldo FROM usuarios WHERE id = ? FOR UPDATE")) {
            ps.setInt(1, usuarioId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getBigDecimal(1);
                }
            }
        }
        throw new IllegalArgumentException("El usuario no existe.");
    }

    private BigDecimal saldoActualBloqueado(Connection con, int usuarioId) throws Exception {
        return saldoBloqueado(con, usuarioId);
    }

    private Movimiento buscarBloqueado(Connection con, int id, int usuarioId) throws Exception {
        String sql = "SELECT * FROM movimientos WHERE id = ? AND usuario_id = ? FOR UPDATE";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.setInt(2, usuarioId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }

    private static boolean esIngreso(String tipo) {
        return "Ingreso".equalsIgnoreCase(tipo) || "Evento".equalsIgnoreCase(tipo) || "Recibido".equalsIgnoreCase(tipo);
    }

    private BigDecimal reversar(BigDecimal saldo, Movimiento m) {
        if (m.isIngreso()) {
            return saldo.subtract(m.getMonto());
        }
        return saldo.add(m.getMonto());
    }

    private void actualizarSaldo(Connection con, int usuarioId, BigDecimal delta) throws Exception {
        try (PreparedStatement ps = con.prepareStatement("UPDATE usuarios SET saldo = saldo + ? WHERE id = ?")) {
            ps.setBigDecimal(1, delta);
            ps.setInt(2, usuarioId);
            ps.executeUpdate();
        }
    }

    private void fijarSaldo(Connection con, int usuarioId, BigDecimal saldo) throws Exception {
        try (PreparedStatement ps = con.prepareStatement("UPDATE usuarios SET saldo = ? WHERE id = ?")) {
            ps.setBigDecimal(1, saldo);
            ps.setInt(2, usuarioId);
            ps.executeUpdate();
        }
    }

    private Date aSqlDate(java.util.Date fecha) {
        if (fecha == null) {
            return new Date(System.currentTimeMillis());
        }
        return new Date(fecha.getTime());
    }

    private Movimiento mapear(ResultSet rs) throws Exception {
        Movimiento m = new Movimiento();
        m.setId(rs.getInt("id"));
        m.setUsuarioId(rs.getInt("usuario_id"));
        m.setConcepto(rs.getString("concepto"));
        m.setTipo(rs.getString("tipo"));
        m.setMonto(rs.getBigDecimal("monto"));
        m.setFecha(rs.getDate("fecha"));
        int ev = rs.getInt("evento_id");
        m.setEventoId(rs.wasNull() ? null : ev);
        m.setCreadoEn(rs.getTimestamp("creado_en"));
        return m;
    }
}

