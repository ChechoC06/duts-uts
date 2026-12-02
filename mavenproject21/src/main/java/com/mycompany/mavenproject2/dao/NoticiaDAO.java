package com.mycompany.mavenproject2.dao;

import com.mycompany.mavenproject2.modelo.Noticia;
import com.mycompany.mavenproject2.util.ConexionBD;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * CRUD de novedades y noticias institucionales.
 */
public class NoticiaDAO {

    public List<Noticia> listar() throws Exception {
        List<Noticia> lista = new ArrayList<Noticia>();
        String sql = "SELECT * FROM noticias ORDER BY fecha DESC, id DESC";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(mapear(rs));
            }
        }
        return lista;
    }

    public List<Noticia> ultimas(int limite) throws Exception {
        List<Noticia> lista = new ArrayList<Noticia>();
        String sql = "SELECT * FROM noticias ORDER BY fecha DESC, id DESC LIMIT ?";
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

    public Noticia buscar(int id) throws Exception {
        String sql = "SELECT * FROM noticias WHERE id = ?";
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

    public int crear(Noticia n) throws Exception {
        String sql = "INSERT INTO noticias (titulo, contenido, categoria, autor, fecha) VALUES (?,?,?,?,?)";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, n.getTitulo());
            ps.setString(2, n.getContenido());
            ps.setString(3, n.getCategoria());
            ps.setString(4, n.getAutor());
            ps.setDate(5, new Date(n.getFecha().getTime()));
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    n.setId(id);
                    return id;
                }
            }
        }
        return 0;
    }

    public boolean actualizar(Noticia n) throws Exception {
        String sql = "UPDATE noticias SET titulo=?, contenido=?, categoria=?, autor=?, fecha=? WHERE id=?";
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, n.getTitulo());
            ps.setString(2, n.getContenido());
            ps.setString(3, n.getCategoria());
            ps.setString(4, n.getAutor());
            ps.setDate(5, new Date(n.getFecha().getTime()));
            ps.setInt(6, n.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean eliminar(int id) throws Exception {
        try (Connection con = ConexionBD.obtener();
                PreparedStatement ps = con.prepareStatement("DELETE FROM noticias WHERE id = ?")) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    private Noticia mapear(ResultSet rs) throws Exception {
        Noticia n = new Noticia();
        n.setId(rs.getInt("id"));
        n.setTitulo(rs.getString("titulo"));
        n.setContenido(rs.getString("contenido"));
        n.setCategoria(rs.getString("categoria"));
        n.setAutor(rs.getString("autor"));
        n.setFecha(rs.getDate("fecha"));
        n.setCreadoEn(rs.getTimestamp("creado_en"));
        return n;
    }
}
