package com.mycompany.mavenproject2.dao;

import com.mycompany.mavenproject2.util.ConexionBD;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

/**
 * Transferencias de DUTS entre dos estudiantes, con control transaccional del
 * saldo de origen y destino.
 */
public class TransferenciaDAO {

    /**
     * @return true si la transferencia se realizó; false si el saldo es
     * insuficiente.
     */
    public boolean transferir(int origenId, int destinoId, BigDecimal monto, String mensaje) throws Exception {
        if (monto == null || monto.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("El monto debe ser mayor que cero.");
        }
        if (origenId == destinoId) {
            throw new IllegalArgumentException("No puedes transferirte DUTS a ti mismo.");
        }
        Connection con = null;
        try {
            con = ConexionBD.obtener();
            con.setAutoCommit(false);

            // Se bloquean ambas cuentas siempre en orden de id para evitar deadlocks
            // cuando dos estudiantes se transfieren DUTS al mismo tiempo.
            BigDecimal saldoOrigen = null;
            String nombreDestino = null;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT id, saldo, nombres, apellidos FROM usuarios WHERE id IN (?, ?) ORDER BY id FOR UPDATE")) {
                ps.setInt(1, origenId);
                ps.setInt(2, destinoId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        if (rs.getInt("id") == origenId) {
                            saldoOrigen = rs.getBigDecimal("saldo");
                        } else {
                            nombreDestino = (rs.getString("nombres") + " " + rs.getString("apellidos")).trim();
                        }
                    }
                }
            }
            if (saldoOrigen == null) {
                con.rollback();
                throw new IllegalArgumentException("El usuario de origen no existe.");
            }
            if (nombreDestino == null) {
                con.rollback();
                throw new IllegalArgumentException("El destinatario no está registrado en DUTS-Pay.");
            }
            if (saldoOrigen.compareTo(monto) < 0) {
                con.rollback();
                return false;
            }
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE usuarios SET saldo = saldo - ? WHERE id = ?")) {
                ps.setBigDecimal(1, monto);
                ps.setInt(2, origenId);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE usuarios SET saldo = saldo + ? WHERE id = ?")) {
                ps.setBigDecimal(1, monto);
                ps.setInt(2, destinoId);
                ps.executeUpdate();
            }
            String nota = (mensaje == null || mensaje.trim().isEmpty()) ? "" : " (" + mensaje.trim() + ")";
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO movimientos (usuario_id, concepto, tipo, monto, fecha) VALUES (?, ?, 'Egreso', ?, CURDATE())")) {
                ps.setInt(1, origenId);
                ps.setString(2, "Transferencia enviada a " + nombreDestino + nota);
                ps.setBigDecimal(3, monto);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO movimientos (usuario_id, concepto, tipo, monto, fecha) VALUES (?, ?, 'Recibido', ?, CURDATE())")) {
                ps.setInt(1, destinoId);
                ps.setString(2, "Transferencia recibida" + nota);
                ps.setBigDecimal(3, monto);
                ps.executeUpdate();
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
}
