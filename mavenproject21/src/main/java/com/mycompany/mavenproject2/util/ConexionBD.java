package com.mycompany.mavenproject2.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Administra la conexión JDBC con MySQL. La configuración se carga al iniciar
 * la aplicación desde los parámetros de contexto definidos en WEB-INF/web.xml.
 */
public final class ConexionBD {

    private static String url = "jdbc:mysql://localhost:3307/jsp?useSSL=false&serverTimezone=America/Bogota&allowPublicKeyRetrieval=true&characterEncoding=UTF-8";
    private static String usuario = "estudiantes";
    private static String clave = "Uts2022";
    private static boolean driverCargado = false;

    private ConexionBD() {
    }

    public static synchronized void configurar(String nuevaUrl, String nuevoUsuario, String nuevaClave) {
        if (nuevaUrl != null && !nuevaUrl.trim().isEmpty()) {
            url = nuevaUrl.trim();
        }
        if (nuevoUsuario != null && !nuevoUsuario.trim().isEmpty()) {
            usuario = nuevoUsuario.trim();
        }
        if (nuevaClave != null) {
            clave = nuevaClave;
        }
        cargarDriver();
    }

    public static void cargarDriver() {
        if (!driverCargado) {
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                driverCargado = true;
            } catch (ClassNotFoundException ex) {
                System.err.println("No se encontró el driver JDBC de MySQL: " + ex.getMessage());
            }
        }
    }

    public static Connection obtener() throws SQLException {
        cargarDriver();
        return DriverManager.getConnection(url, usuario, clave);
    }

    public static String getUrl() {
        return url;
    }

    public static String getUsuario() {
        return usuario;
    }
}
