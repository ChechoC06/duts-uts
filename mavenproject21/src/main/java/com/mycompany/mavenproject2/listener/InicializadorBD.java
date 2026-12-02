package com.mycompany.mavenproject2.listener;

import com.mycompany.mavenproject2.util.ConexionBD;
import com.mycompany.mavenproject2.util.PasswordUtil;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.time.LocalDate;
import javax.servlet.ServletContext;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;

/**
 * Al iniciar la aplicación: configura la conexión, crea las tablas si no
 * existen y carga datos de demostración.
 */
@WebListener
public class InicializadorBD implements ServletContextListener {

    private static String preferir(String entorno, String contexto) {
        return entorno != null && !entorno.trim().isEmpty() ? entorno : contexto;
    }

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        ServletContext ctx = sce.getServletContext();
        // Las variables de entorno (DUTS_DB_URL, DUTS_DB_USER, DUTS_DB_PASSWORD) tienen
        // prioridad sobre web.xml, así no hace falta dejar la clave escrita en el código.
        ConexionBD.configurar(
                preferir(System.getenv("DUTS_DB_URL"), ctx.getInitParameter("dbUrl")),
                preferir(System.getenv("DUTS_DB_USER"), ctx.getInitParameter("dbUsuario")),
                System.getenv("DUTS_DB_PASSWORD") != null ? System.getenv("DUTS_DB_PASSWORD") : ctx.getInitParameter("dbClave"));

        String meta = ctx.getInitParameter("metaDuts");
        ctx.setAttribute("metaDuts", meta == null ? 70000 : Integer.parseInt(meta.trim()));

        try (Connection con = ConexionBD.obtener();
                Statement st = con.createStatement()) {

            st.executeUpdate("CREATE TABLE IF NOT EXISTS usuarios ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "nombres VARCHAR(80) NOT NULL,"
                    + "apellidos VARCHAR(80) NOT NULL,"
                    + "tipo_doc VARCHAR(40) NULL,"
                    + "documento VARCHAR(30) NULL,"
                    + "facultad VARCHAR(120) NULL,"
                    + "programa VARCHAR(150) NULL,"
                    + "sede VARCHAR(60) NULL,"
                    + "semestre INT DEFAULT 1,"
                    + "correo VARCHAR(120) NOT NULL UNIQUE,"
                    + "clave VARCHAR(128) NOT NULL,"
                    + "telefono VARCHAR(30) NULL,"
                    + "nacimiento DATE NULL,"
                    + "ciudad VARCHAR(80) NULL,"
                    + "direccion VARCHAR(150) NULL,"
                    + "codigo VARCHAR(30) NULL,"
                    + "jornada VARCHAR(30) NULL,"
                    + "ingreso INT DEFAULT 0,"
                    + "emerg_nombre VARCHAR(120) NULL,"
                    + "emerg_tel VARCHAR(30) NULL,"
                    + "rol VARCHAR(20) NOT NULL DEFAULT 'ESTUDIANTE',"
                    + "saldo DECIMAL(12,2) NOT NULL DEFAULT 0,"
                    + "ultimo_acceso DATETIME NULL,"
                    + "creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
                    + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

            st.executeUpdate("CREATE TABLE IF NOT EXISTS eventos ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "nombre VARCHAR(150) NOT NULL,"
                    + "categoria VARCHAR(40) NULL,"
                    + "fecha DATE NOT NULL,"
                    + "sede VARCHAR(60) NULL,"
                    + "duts DECIMAL(12,2) NOT NULL DEFAULT 0,"
                    + "cupos INT NOT NULL DEFAULT 0,"
                    + "descripcion VARCHAR(500) NULL,"
                    + "organizador VARCHAR(120) NULL,"
                    + "imagen VARCHAR(120) NULL,"
                    + "creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
                    + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

            st.executeUpdate("CREATE TABLE IF NOT EXISTS movimientos ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "usuario_id INT NOT NULL,"
                    + "concepto VARCHAR(200) NOT NULL,"
                    + "tipo VARCHAR(30) NOT NULL,"
                    + "monto DECIMAL(12,2) NOT NULL,"
                    + "fecha DATE NOT NULL,"
                    + "evento_id INT NULL,"
                    + "creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "INDEX idx_mov_usuario (usuario_id),"
                    + "CONSTRAINT fk_mov_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,"
                    + "CONSTRAINT fk_mov_evento FOREIGN KEY (evento_id) REFERENCES eventos(id) ON DELETE SET NULL"
                    + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

            st.executeUpdate("CREATE TABLE IF NOT EXISTS inscripciones ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "usuario_id INT NOT NULL,"
                    + "evento_id INT NOT NULL,"
                    + "estado VARCHAR(30) NOT NULL DEFAULT 'Inscrito',"
                    + "fecha_inscripcion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "UNIQUE KEY uk_inscripcion (usuario_id, evento_id),"
                    + "CONSTRAINT fk_ins_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,"
                    + "CONSTRAINT fk_ins_evento FOREIGN KEY (evento_id) REFERENCES eventos(id) ON DELETE CASCADE"
                    + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

            st.executeUpdate("CREATE TABLE IF NOT EXISTS noticias ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "titulo VARCHAR(200) NOT NULL,"
                    + "contenido TEXT NOT NULL,"
                    + "categoria VARCHAR(50) NULL,"
                    + "autor VARCHAR(120) NULL,"
                    + "fecha DATE NOT NULL,"
                    + "creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
                    + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

            st.executeUpdate("CREATE TABLE IF NOT EXISTS cobros ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "solicitante_id INT NOT NULL,"
                    + "pagador_id INT NOT NULL,"
                    + "monto DECIMAL(12,2) NOT NULL,"
                    + "motivo VARCHAR(140) NULL,"
                    + "estado VARCHAR(12) NOT NULL DEFAULT 'PENDIENTE',"
                    + "creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "INDEX idx_cobro_pagador (pagador_id, estado),"
                    + "CONSTRAINT fk_cobro_solicitante FOREIGN KEY (solicitante_id) REFERENCES usuarios(id) ON DELETE CASCADE,"
                    + "CONSTRAINT fk_cobro_pagador FOREIGN KEY (pagador_id) REFERENCES usuarios(id) ON DELETE CASCADE"
                    + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

            sembrarUsuarios(con);
            sembrarEventos(con);
            sembrarNoticias(con);

            ctx.setAttribute("dbOk", Boolean.TRUE);
            ctx.log("DUTS-Pay: base de datos inicializada correctamente.");
        } catch (Exception ex) {
            ctx.setAttribute("dbError", ex.getMessage());
            ctx.log("DUTS-Pay: error al inicializar la base de datos. " + ex.getMessage(), ex);
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        // No hay recursos globales que liberar.
    }

    private void sembrarUsuarios(Connection con) throws Exception {
        if (contar(con, "usuarios") > 0) {
            return;
        }
        String sql = "INSERT INTO usuarios (nombres, apellidos, tipo_doc, documento, facultad, programa, sede, semestre, "
                + "correo, clave, telefono, ciudad, codigo, jornada, ingreso, rol, saldo) "
                + "VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, "Administrador");
            ps.setString(2, "DUTS-Pay");
            ps.setString(3, "Cédula de ciudadanía");
            ps.setString(4, "0000000000");
            ps.setString(5, "Bienestar Institucional");
            ps.setString(6, "Coordinación DUTS-Pay");
            ps.setString(7, "Bucaramanga");
            ps.setInt(8, 1);
            ps.setString(9, "admin@uts.edu.co");
            ps.setString(10, PasswordUtil.hash("admin123"));
            ps.setString(11, "6076917700");
            ps.setString(12, "Bucaramanga");
            ps.setString(13, "ADMIN-001");
            ps.setString(14, "Diurna");
            ps.setInt(15, 2026);
            ps.setString(16, "ADMIN");
            ps.setBigDecimal(17, BigDecimal.ZERO);
            ps.executeUpdate();

            ps.setString(1, "Samuel Andrés");
            ps.setString(2, "González Pedraza");
            ps.setString(3, "Cédula de ciudadanía");
            ps.setString(4, "1098000001");
            ps.setString(5, "Ciencias Naturales e Ingenierías");
            ps.setString(6, "Tecnología en Desarrollo de Sistemas Informáticos");
            ps.setString(7, "Bucaramanga");
            ps.setInt(8, 5);
            ps.setString(9, "samuel.gonzalez@correo.uts.edu.co");
            ps.setString(10, PasswordUtil.hash("uts2026"));
            ps.setString(11, "3001234567");
            ps.setString(12, "Bucaramanga");
            ps.setString(13, "2023-0001");
            ps.setString(14, "Diurna");
            ps.setInt(15, 2023);
            ps.setString(16, "ESTUDIANTE");
            ps.setBigDecimal(17, new BigDecimal("18450"));
            ps.executeUpdate();
        }
        sembrarMovimientosDemo(con);
    }

    private void sembrarMovimientosDemo(Connection con) throws Exception {
        if (contar(con, "movimientos") > 0) {
            return;
        }
        int usuarioId = 0;
        try (PreparedStatement ps = con.prepareStatement("SELECT id FROM usuarios WHERE correo = ?")) {
            ps.setString(1, "samuel.gonzalez@correo.uts.edu.co");
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    usuarioId = rs.getInt(1);
                }
            }
        }
        if (usuarioId == 0) {
            return;
        }
        String sql = "INSERT INTO movimientos (usuario_id, concepto, tipo, monto, fecha) VALUES (?,?,?,?,?)";
        Object[][] datos = {
            {"Asistencia Desafío Uteísta", "Evento", new BigDecimal("2000"), 3},
            {"Semana por la Paz", "Evento", new BigDecimal("800"), 8},
            {"Transferencia recibida", "Recibido", new BigDecimal("150"), 15},
            {"Torneos ASCUN", "Evento", new BigDecimal("5100"), 30},
            {"Rally de Observación UTS", "Evento", new BigDecimal("6350"), 60},
            {"Bono de bienvenida DUTS-Pay", "Ingreso", new BigDecimal("4050"), 120}
        };
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            for (Object[] d : datos) {
                ps.setInt(1, usuarioId);
                ps.setString(2, (String) d[0]);
                ps.setString(3, (String) d[1]);
                ps.setBigDecimal(4, (BigDecimal) d[2]);
                ps.setDate(5, Date.valueOf(LocalDate.now().minusDays((Integer) d[3])));
                ps.executeUpdate();
            }
        }
    }

    private void sembrarEventos(Connection con) throws Exception {
        if (contar(con, "eventos") > 0) {
            return;
        }
        String sql = "INSERT INTO eventos (nombre, categoria, fecha, sede, duts, cupos, descripcion, organizador, imagen) "
                + "VALUES (?,?,?,?,?,?,?,?,?)";
        Object[][] datos = {
            {"Rally de Observación UTS", "Cultural", 3, "Bucaramanga", new BigDecimal("1500"), 120,
                "Recorrido de observación y trabajo en equipo por la sede principal.", "Bienestar Institucional", "evento-rally.jpg"},
            {"Semana por la Paz", "Cultural", 10, "Todas las sedes", new BigDecimal("800"), 500,
                "Jornadas culturales y académicas de convivencia y paz.", "Extensión Universitaria", "evento-paz.jpg"},
            {"Desafío Uteísta", "Deportivo", 17, "Bucaramanga", new BigDecimal("2000"), 200,
                "Retos académicos y deportivos entre programas y facultades.", "Coordinaciones Académicas", "evento-desafio.jpg"},
            {"Torneos ASCUN", "Deportivo", 24, "Bucaramanga", new BigDecimal("2500"), 80,
                "Competencias deportivas y culturales entre universidades.", "Bienestar Institucional", "evento-ascun.jpg"}
        };
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            for (Object[] d : datos) {
                ps.setString(1, (String) d[0]);
                ps.setString(2, (String) d[1]);
                ps.setDate(3, Date.valueOf(LocalDate.now().plusDays((Integer) d[2])));
                ps.setString(4, (String) d[3]);
                ps.setBigDecimal(5, (BigDecimal) d[4]);
                ps.setInt(6, (Integer) d[5]);
                ps.setString(7, (String) d[6]);
                ps.setString(8, (String) d[7]);
                ps.setString(9, (String) d[8]);
                ps.executeUpdate();
            }
        }
    }

    private void sembrarNoticias(Connection con) throws Exception {
        if (contar(con, "noticias") > 0) {
            return;
        }
        String sql = "INSERT INTO noticias (titulo, contenido, categoria, autor, fecha) VALUES (?,?,?,?,?)";
        Object[][] datos = {
            {"DUTS-Pay inicia su piloto con estudiantes de las UTS",
                "La plataforma de moneda digital estudiantil abre su primera fase de prueba en las cuatro sedes. Los estudiantes podrán acumular DUTS participando en eventos institucionales y transferirlos entre compañeros.",
                "Institucional", "Bienestar Institucional", 1},
            {"Nueva alianza con el DUTS Store",
                "Ya puedes canjear tus DUTS por beneficios como parqueadero, souvenirs y bonos de cafetería. Consulta el catálogo desde la sección de funcionalidades.",
                "Beneficios", "Coordinación DUTS-Pay", 5},
            {"Calendario de eventos del semestre",
                "El Rally de Observación, la Semana por la Paz, el Desafío Uteísta y los Torneos ASCUN otorgarán DUTS a los participantes. Inscríbete desde el portal para reservar tu cupo.",
                "Eventos", "Extensión Universitaria", 9}
        };
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            for (Object[] d : datos) {
                ps.setString(1, (String) d[0]);
                ps.setString(2, (String) d[1]);
                ps.setString(3, (String) d[2]);
                ps.setString(4, (String) d[3]);
                ps.setDate(5, Date.valueOf(LocalDate.now().minusDays((Integer) d[4])));
                ps.executeUpdate();
            }
        }
    }

    private int contar(Connection con, String tabla) throws Exception {
        try (PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM " + tabla);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }
}
