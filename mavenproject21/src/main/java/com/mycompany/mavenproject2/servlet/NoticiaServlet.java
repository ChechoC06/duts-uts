package com.mycompany.mavenproject2.servlet;

import com.mycompany.mavenproject2.dao.NoticiaDAO;
import com.mycompany.mavenproject2.modelo.Noticia;

import java.io.IOException;
import java.sql.Date;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "NoticiaServlet", urlPatterns = {"/noticias"})
public class NoticiaServlet extends BaseServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        if (!esAdmin(req)) {
            flashError(req, "Solo un administrador puede publicar novedades.");
            redirect(req, res, "/dashboard.jsp?denegado=1");
            return;
        }
        String accion = texto(req.getParameter("accion"));
        NoticiaDAO dao = new NoticiaDAO();
        try {
            if ("eliminar".equals(accion)) {
                int id = entero(req.getParameter("id"), 0);
                if (id > 0) {
                    dao.eliminar(id);
                    flashOk(req, "Novedad eliminada correctamente.");
                }
            } else {
                String titulo = texto(req.getParameter("titulo"));
                String contenido = texto(req.getParameter("contenido"));
                String fechaTxt = texto(req.getParameter("fecha"));
                if (titulo.isEmpty() || contenido.isEmpty() || fechaTxt.isEmpty()) {
                    throw new IllegalArgumentException("Título, contenido y fecha son obligatorios.");
                }
                Noticia n = new Noticia();
                n.setTitulo(titulo);
                n.setContenido(contenido);
                n.setCategoria(texto(req.getParameter("categoria")));
                String autor = texto(req.getParameter("autor"));
                n.setAutor(autor.isEmpty() ? "Bienestar Institucional" : autor);
                n.setFecha(Date.valueOf(fechaTxt));
                if ("actualizar".equals(accion)) {
                    int id = entero(req.getParameter("id"), 0);
                    if (id <= 0) {
                        throw new IllegalArgumentException("Novedad no válida.");
                    }
                    n.setId(id);
                    dao.actualizar(n);
                    flashOk(req, "Novedad actualizada correctamente.");
                } else {
                    dao.crear(n);
                    flashOk(req, "Novedad publicada correctamente.");
                }
            }
        } catch (IllegalArgumentException ex) {
            flashError(req, ex.getMessage());
        } catch (Exception ex) {
            log("DUTS-Pay: error en " + getClass().getSimpleName(), ex);
            flashError(req, "No fue posible guardar la novedad: " + ex.getMessage());
        }
        redirect(req, res, "/admin-novedades.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        redirect(req, res, "/novedades.jsp");
    }
}
