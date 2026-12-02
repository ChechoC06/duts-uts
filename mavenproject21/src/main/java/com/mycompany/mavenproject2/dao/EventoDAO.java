package com.mycompany.mavenproject2.dao;

import com.mycompany.mavenproject2.modelo.Evento;
import com.mycompany.mavenproject2.util.ConexionBD;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Acceso a datos de eventos institucionales.
 */
public class EventoDAO {

    public List<Evento> listar() throws Exception {
        return listarPorCategoria(null);
    }

    public List<Evento> listarPorCategoria(String categoria) throws Exception {
        List<Evento> lista = new ArrayList<Evento>();
        boolean filtrar = categoria != null && !categoria.trim().isEmpty() && !"Todos".equalsIgnoreCase(categoria);
        String sql = "SELECT * FROM eventos" + (filtrar ? " WHERE categoria = ?" : "") + " ORDER BY fecha ASC, id ASC";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            if (filtrar) {
                ps.setString(1, categoria);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
            }
        }
        return lista;
    }

    public List<Evento> listarProximos(int limite) throws Exception {
        List<Evento> lista = new ArrayList<Evento>();
        String sql = "SELECT * FROM eventos WHERE fecha >= CURDATE() ORDER BY fecha ASC LIMIT ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limite);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
            }
        }
        return lista;
    }

    public Evento buscar(int id) throws Exception {
        String sql = "SELECT * FROM eventos WHERE id = ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }

    public int crear(Evento e) throws Exception {
        String sql = "INSERT INTO eventos (nombre, categoria, fecha, sede, duts, cupos, descripcion, organizador, imagen) "
                + "VALUES (?,?,?,?,?,?,?,?,?)";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, e.getNombre());
            ps.setString(2, e.getCategoria());
            ps.setDate(3, new Date(e.getFecha().getTime()));
            ps.setString(4, e.getSede());
            ps.setBigDecimal(5, e.getDuts());
            ps.setInt(6, e.getCupos());
            ps.setString(7, e.getDescripcion());
            ps.setString(8, e.getOrganizador());
            ps.setString(9, e.getImagen());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    e.setId(id);
                    return id;
                }
            }
        }
        return 0;
    }

    public boolean actualizar(Evento e) throws Exception {
        String sql = "UPDATE eventos SET nombre=?, categoria=?, fecha=?, sede=?, duts=?, cupos=?, descripcion=?, "
                + "organizador=?, imagen=? WHERE id=?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, e.getNombre());
            ps.setString(2, e.getCategoria());
            ps.setDate(3, new Date(e.getFecha().getTime()));
            ps.setString(4, e.getSede());
            ps.setBigDecimal(5, e.getDuts());
            ps.setInt(6, e.getCupos());
            ps.setString(7, e.getDescripcion());
            ps.setString(8, e.getOrganizador());
            ps.setString(9, e.getImagen());
            ps.setInt(10, e.getId());
            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Elimina el evento, sus inscripciones y reversa los DUTS que ya se habían
     * abonado por concepto de ese evento.
     */
    public boolean eliminar(int id) throws Exception {
        Connection con = null;
        try {
            con = ConexionBD.obtener();
            con.setAutoCommit(false);
            String sqlMov = "SELECT usuario_id, monto FROM movimientos WHERE evento_id = ?";
            List<Object[]> movimientos = new ArrayList<Object[]>();
            try (PreparedStatement ps = con.prepareStatement(sqlMov)) {
                ps.setInt(1, id);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        movimientos.add(new Object[]{rs.getInt("usuario_id"), rs.getBigDecimal("monto")});
                    }
                }
            }
            // Verifica que ningún estudiante quede con saldo negativo al reversar.
            java.util.Map<Integer, BigDecimal> porUsuario = new java.util.LinkedHashMap<Integer, BigDecimal>();
            for (Object[] fila : movimientos) {
                Integer uid = (Integer) fila[0];
                BigDecimal previo = porUsuario.get(uid);
                porUsuario.put(uid, previo == null ? (BigDecimal) fila[1] : previo.add((BigDecimal) fila[1]));
            }
            for (java.util.Map.Entry<Integer, BigDecimal> en : porUsuario.entrySet()) {
                try (PreparedStatement ps = con.prepareStatement("SELECT saldo, correo FROM usuarios WHERE id = ? FOR UPDATE")) {
                    ps.setInt(1, en.getKey());
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next() && rs.getBigDecimal("saldo").compareTo(en.getValue()) < 0) {
                            throw new IllegalArgumentException("No se puede eliminar el evento: "
                                    + rs.getString("correo") + " ya gastó DUTS que recibió por este evento y su saldo quedaría negativo.");
                        }
                    }
                }
            }
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE usuarios SET saldo = saldo - ? WHERE id = ?")) {
                for (Object[] fila : movimientos) {
                    ps.setBigDecimal(1, (BigDecimal) fila[1]);
                    ps.setInt(2, (Integer) fila[0]);
                    ps.executeUpdate();
                }
            }
            try (PreparedStatement ps = con.prepareStatement("DELETE FROM movimientos WHERE evento_id = ?")) {
                ps.setInt(1, id);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = con.prepareStatement("DELETE FROM eventos WHERE id = ?")) {
                ps.setInt(1, id);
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

    public int contar() throws Exception {
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM eventos");
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }

    public int contarActivos() throws Exception {
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM eventos WHERE fecha >= CURDATE()");
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }

    /** {nombre, inscritos} de los eventos con más inscripciones. */
    public List<Object[]> afluencia(int limite) throws Exception {
        List<Object[]> lista = new ArrayList<Object[]>();
        String sql = "SELECT e.nombre, COUNT(i.id) AS inscritos FROM eventos e "
                + "LEFT JOIN inscripciones i ON i.evento_id = e.id "
                + "GROUP BY e.id, e.nombre ORDER BY inscritos DESC, e.fecha ASC LIMIT ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limite);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(new Object[]{rs.getString(1), rs.getInt(2)});
                }
            }
        }
        return lista;
    }

    private Evento mapear(ResultSet rs) throws Exception {
        Evento e = new Evento();
        e.setId(rs.getInt("id"));
        e.setNombre(rs.getString("nombre"));
        e.setCategoria(rs.getString("categoria"));
        e.setFecha(rs.getDate("fecha"));
        e.setSede(rs.getString("sede"));
        e.setDuts(rs.getBigDecimal("duts"));
        e.setCupos(rs.getInt("cupos"));
        e.setDescripcion(rs.getString("descripcion"));
        e.setOrganizador(rs.getString("organizador"));
        e.setImagen(rs.getString("imagen"));
        e.setCreadoEn(rs.getTimestamp("creado_en"));
        return e;
    }
}
