package com.mycompany.mavenproject2.modelo;

import java.math.BigDecimal;
import java.util.Date;

/**
 * Evento institucional de las UTS que otorga DUTS.
 */
public class Evento {

    private int id;
    private String nombre;
    private String categoria;
    private Date fecha;
    private String sede;
    private BigDecimal duts;
    private int cupos;
    private String descripcion;
    private String organizador;
    private String imagen;
    private Date creadoEn;

    public Evento() {
        this.duts = BigDecimal.ZERO;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getCategoria() {
        return categoria;
    }

    public void setCategoria(String categoria) {
        this.categoria = categoria;
    }

    public Date getFecha() {
        return fecha;
    }

    public void setFecha(Date fecha) {
        this.fecha = fecha;
    }

    public String getSede() {
        return sede;
    }

    public void setSede(String sede) {
        this.sede = sede;
    }

    public BigDecimal getDuts() {
        return duts == null ? BigDecimal.ZERO : duts;
    }

    public void setDuts(BigDecimal duts) {
        this.duts = duts;
    }

    public int getCupos() {
        return cupos;
    }

    public void setCupos(int cupos) {
        this.cupos = cupos;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        this.descripcion = descripcion;
    }

    public String getOrganizador() {
        return organizador;
    }

    public void setOrganizador(String organizador) {
        this.organizador = organizador;
    }

    public String getImagen() {
        return imagen;
    }

    public void setImagen(String imagen) {
        this.imagen = imagen;
    }

    public Date getCreadoEn() {
        return creadoEn;
    }

    public void setCreadoEn(Date creadoEn) {
        this.creadoEn = creadoEn;
    }
}
