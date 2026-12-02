package com.mycompany.mavenproject2.dao;

import com.mycompany.mavenproject2.modelo.Usuario;
import com.mycompany.mavenproject2.util.ConexionBD;
import com.mycompany.mavenproject2.util.PasswordUtil;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

/**
 * Acceso a datos de usuarios mediante JDBC.
 */
public class UsuarioDAO {

    public Usuario login(String correo, String clave) throws Exception {
        String sql = "SELECT * FROM usuarios WHERE correo = ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, correo);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Usuario u = mapear(rs);
                    if (PasswordUtil.verificar(clave, u.getClave())) {
                        if (PasswordUtil.necesitaActualizar(u.getClave())) {
                            actualizarClave(u.getId(), clave); // migra al hash PBKDF2 con sal propia
                        }
                        u.setClave(null);
                        actualizarUltimoAcceso(u.getId());
                        return u;
                    }
                }
            }
        }
        return null;
    }

    public Usuario buscarPorId(int id) throws Exception {
        String sql = "SELECT * FROM usuarios WHERE id = ?";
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

    public Usuario buscarPorCorreo(String correo) throws Exception {
        String sql = "SELECT * FROM usuarios WHERE correo = ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, correo);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }

    public Usuario buscarPorDocumento(String correo, String documento) throws Exception {
        String sql = "SELECT * FROM usuarios WHERE correo = ? AND documento = ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, correo);
            ps.setString(2, documento);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }

    public boolean existeCorreo(String correo) throws Exception {
        String sql = "SELECT COUNT(*) FROM usuarios WHERE correo = ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, correo);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }

    public int crear(Usuario u) throws Exception {
        String sql = "INSERT INTO usuarios (nombres, apellidos, tipo_doc, documento, facultad, programa, sede, semestre, "
                + "correo, clave, telefono, nacimiento, ciudad, direccion, codigo, jornada, ingreso, "
                + "emerg_nombre, emerg_tel, rol, saldo) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, u.getNombres());
            ps.setString(2, u.getApellidos());
            ps.setString(3, u.getTipoDoc());
            ps.setString(4, u.getDocumento());
            ps.setString(5, u.getFacultad());
            ps.setString(6, u.getPrograma());
            ps.setString(7, u.getSede());
            ps.setInt(8, u.getSemestre());
            ps.setString(9, u.getCorreo());
            ps.setString(10, u.getClave());
            ps.setString(11, u.getTelefono());
            if (u.getNacimiento() == null) {
                ps.setNull(12, java.sql.Types.DATE);
            } else {
                ps.setDate(12, new Date(u.getNacimiento().getTime()));
            }
            ps.setString(13, u.getCiudad());
            ps.setString(14, u.getDireccion());
            ps.setString(15, u.getCodigo());
            ps.setString(16, u.getJornada());
            ps.setInt(17, u.getIngreso());
            ps.setString(18, u.getEmergNombre());
            ps.setString(19, u.getEmergTel());
            ps.setString(20, u.getRol());
            ps.setBigDecimal(21, u.getSaldo());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    u.setId(id);
                    return id;
                }
            }
        }
        return 0;
    }

    public boolean actualizarPerfil(Usuario u) throws Exception {
        String sql = "UPDATE usuarios SET nombres=?, apellidos=?, telefono=?, nacimiento=?, ciudad=?, direccion=?, "
                + "codigo=?, jornada=?, ingreso=?, emerg_nombre=?, emerg_tel=?, semestre=? WHERE id=?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, u.getNombres());
            ps.setString(2, u.getApellidos());
            ps.setString(3, u.getTelefono());
            if (u.getNacimiento() == null) {
                ps.setNull(4, java.sql.Types.DATE);
            } else {
                ps.setDate(4, new Date(u.getNacimiento().getTime()));
            }
            ps.setString(5, u.getCiudad());
            ps.setString(6, u.getDireccion());
            ps.setString(7, u.getCodigo());
            ps.setString(8, u.getJornada());
            ps.setInt(9, u.getIngreso());
            ps.setString(10, u.getEmergNombre());
            ps.setString(11, u.getEmergTel());
            ps.setInt(12, u.getSemestre());
            ps.setInt(13, u.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean actualizarClave(int id, String clavePlano) throws Exception {
        String sql = "UPDATE usuarios SET clave = ? WHERE id = ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, PasswordUtil.hash(clavePlano));
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        }
    }

    public void actualizarUltimoAcceso(int id) throws Exception {
        String sql = "UPDATE usuarios SET ultimo_acceso = NOW() WHERE id = ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }

    public int contar() throws Exception {
        return contarPorRol(null);
    }

    public int contarPorRol(String rol) throws Exception {
        String sql = rol == null ? "SELECT COUNT(*) FROM usuarios" : "SELECT COUNT(*) FROM usuarios WHERE rol = ?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            if (rol != null) {
                ps.setString(1, rol);
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    public BigDecimal sumarSaldos() throws Exception {
        String sql = "SELECT COALESCE(SUM(saldo),0) FROM usuarios";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getBigDecimal(1);
            }
        }
        return BigDecimal.ZERO;
    }

    public List<Usuario> listarTodos() throws Exception {
        List<Usuario> lista = new ArrayList<Usuario>();
        String sql = "SELECT * FROM usuarios ORDER BY saldo DESC";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(mapear(rs));
            }
        }
        return lista;
    }

    public List<Usuario> top(int limite) throws Exception {
        List<Usuario> lista = new ArrayList<Usuario>();
        String sql = "SELECT * FROM usuarios WHERE rol = 'ESTUDIANTE' ORDER BY saldo DESC LIMIT ?";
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

    /** Puesto del estudiante en el ranking por saldo (1 = mayor saldo). */
    public int posicionRanking(int usuarioId) throws Exception {
        String sql = "SELECT COUNT(*) + 1 FROM usuarios WHERE rol = 'ESTUDIANTE' "
                + "AND saldo > (SELECT saldo FROM usuarios WHERE id = ?)";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, usuarioId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    public List<Usuario> aptosParaGraduacion(BigDecimal meta) throws Exception {
        List<Usuario> lista = new ArrayList<Usuario>();
        String sql = "SELECT * FROM usuarios WHERE rol = 'ESTUDIANTE' AND saldo >= ? ORDER BY saldo DESC";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setBigDecimal(1, meta);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
            }
        }
        return lista;
    }

    public List<Object[]> promedioPorFacultad() throws Exception {
        List<Object[]> lista = new ArrayList<Object[]>();
        String sql = "SELECT facultad, COUNT(*), COALESCE(AVG(saldo),0) FROM usuarios "
                + "WHERE rol = 'ESTUDIANTE' GROUP BY facultad ORDER BY AVG(saldo) DESC";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(new Object[]{rs.getString(1), rs.getInt(2), rs.getBigDecimal(3)});
            }
        }
        return lista;
    }

    private Usuario mapear(ResultSet rs) throws Exception {
        Usuario u = new Usuario();
        u.setId(rs.getInt("id"));
        u.setNombres(rs.getString("nombres"));
        u.setApellidos(rs.getString("apellidos"));
        u.setTipoDoc(rs.getString("tipo_doc"));
        u.setDocumento(rs.getString("documento"));
        u.setFacultad(rs.getString("facultad"));
        u.setPrograma(rs.getString("programa"));
        u.setSede(rs.getString("sede"));
        u.setSemestre(rs.getInt("semestre"));
        u.setCorreo(rs.getString("correo"));
        u.setClave(rs.getString("clave"));
        u.setTelefono(rs.getString("telefono"));
        u.setNacimiento(rs.getDate("nacimiento"));
        u.setCiudad(rs.getString("ciudad"));
        u.setDireccion(rs.getString("direccion"));
        u.setCodigo(rs.getString("codigo"));
        u.setJornada(rs.getString("jornada"));
        u.setIngreso(rs.getInt("ingreso"));
        u.setEmergNombre(rs.getString("emerg_nombre"));
        u.setEmergTel(rs.getString("emerg_tel"));
        u.setRol(rs.getString("rol"));
        u.setSaldo(rs.getBigDecimal("saldo"));
        Timestamp ua = rs.getTimestamp("ultimo_acceso");
        if (ua != null) {
            u.setUltimoAcceso(new java.util.Date(ua.getTime()));
        }
        Timestamp ce = rs.getTimestamp("creado_en");
        if (ce != null) {
            u.setCreadoEn(new java.util.Date(ce.getTime()));
        }
        return u;
    }
}
