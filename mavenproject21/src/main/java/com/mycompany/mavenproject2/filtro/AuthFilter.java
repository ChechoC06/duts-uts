package com.mycompany.mavenproject2.filtro;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Controla el acceso: las páginas privadas exigen sesión iniciada y las
 * páginas administrativas exigen rol ADMIN.
 */
@WebFilter(filterName = "AuthFilter", urlPatterns = {"/*"})
public class AuthFilter implements Filter {

    private static final SecureRandom ALEATORIO = new SecureRandom();

    private static final Set<String> PUBLICAS = new HashSet<String>(Arrays.asList(
            "/", "/index.jsp", "/login.jsp", "/registro.jsp", "/recuperar.jsp",
            "/eventos.jsp", "/novedades.jsp", "/error.jsp",
            "/login", "/registro", "/recuperar", "/logout"));

    private static final Set<String> ADMIN = new HashSet<String>(Arrays.asList(
            "/admin.jsp", "/admin-eventos.jsp", "/admin-novedades.jsp"));

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        String path = req.getServletPath();
        if (path == null) {
            path = "";
        }

        // Recursos estáticos y librerías
        if (path.startsWith("/css/") || path.startsWith("/img/") || path.startsWith("/video/")
                || path.startsWith("/js/") || path.endsWith(".png") || path.endsWith(".jpg")
                || path.endsWith(".jpeg") || path.endsWith(".gif") || path.endsWith(".svg")
                || path.endsWith(".ico") || path.endsWith(".css") || path.endsWith(".js")
                || path.endsWith(".woff") || path.endsWith(".woff2") || path.endsWith(".ttf")) {
            chain.doFilter(request, response);
            return;
        }

        req.setCharacterEncoding("UTF-8");
        res.setCharacterEncoding("UTF-8");

        // Protección CSRF: cada sesión tiene un token que todo formulario POST debe enviar.
        HttpSession sesionCsrf = req.getSession(true);
        String token = (String) sesionCsrf.getAttribute("csrf");
        if (token == null) {
            byte[] bytes = new byte[24];
            ALEATORIO.nextBytes(bytes);
            StringBuilder sb = new StringBuilder();
            for (byte b : bytes) {
                sb.append(String.format("%02x", b));
            }
            token = sb.toString();
            sesionCsrf.setAttribute("csrf", token);
        }
        if ("POST".equalsIgnoreCase(req.getMethod())) {
            String enviado = req.getParameter("_csrf");
            if (enviado == null || !MessageDigest.isEqual(
                    token.getBytes(StandardCharsets.UTF_8), enviado.getBytes(StandardCharsets.UTF_8))) {
                res.sendError(HttpServletResponse.SC_FORBIDDEN, "Token de seguridad inválido o expirado");
                return;
            }
        }

        if (PUBLICAS.contains(path)) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession sesion = req.getSession(false);
        Object usuarioId = sesion == null ? null : sesion.getAttribute("usuarioId");
        if (usuarioId == null) {
            if ("/logout".equals(path)) {
                res.sendRedirect(req.getContextPath() + "/index.jsp");
            } else {
                res.sendRedirect(req.getContextPath() + "/login.jsp?sesion=1");
            }
            return;
        }

        boolean esAdmin = "ADMIN".equalsIgnoreCase(String.valueOf(sesion.getAttribute("rol")));
        if (ADMIN.contains(path) && !esAdmin) {
            res.sendRedirect(req.getContextPath() + "/dashboard.jsp?denegado=1");
            return;
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}
