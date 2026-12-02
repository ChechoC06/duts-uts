package com.mycompany.mavenproject2.modelo;

import java.util.Date;

/**
 * Noticia o novedad institucional publicada en el portal DUTS-Pay.
 */
public class Noticia {

    private int id;
    private String titulo;
    private String contenido;
    private String categoria;
    private String autor;
    private Date fecha;
    private Date creadoEn;

    public Noticia() {
        this.categoria = "Institucional";
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getTitulo() {
        return titulo;
    }

    public void setTitulo(String titulo) {
        this.titulo = titulo;
    }

    public String getContenido() {
        return contenido;
    }

    public void setContenido(String contenido) {
        this.contenido = contenido;
    }

    public String getCategoria() {
        return categoria;
    }

    public void setCategoria(String categoria) {
        this.categoria = categoria;
    }

    public String getAutor() {
        return autor;
    }

    public void setAutor(String autor) {
        this.autor = autor;
    }

    public Date getFecha() {
        return fecha;
    }

    public void setFecha(Date fecha) {
        this.fecha = fecha;
    }

    public Date getCreadoEn() {
        return creadoEn;
    }

    public void setCreadoEn(Date creadoEn) {
        this.creadoEn = creadoEn;
    }

    public String getResumen(int caracteres) {
        if (contenido == null) {
            return "";
        }
        if (contenido.length() <= caracteres) {
            return contenido;
        }
        return contenido.substring(0, caracteres).trim() + "…";
    }
}
