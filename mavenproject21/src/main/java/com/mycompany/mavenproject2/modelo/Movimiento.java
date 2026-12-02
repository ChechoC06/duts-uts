package com.mycompany.mavenproject2.modelo;

import java.math.BigDecimal;
import java.util.Date;

/**
 * Movimiento (ingreso o egreso) de DUTS de un usuario.
 */
public class Movimiento {

    private int id;
    private int usuarioId;
    private String concepto;
    private String tipo;
    private BigDecimal monto;
    private Date fecha;
    private Integer eventoId;
    private Date creadoEn;

    public Movimiento() {
        this.monto = BigDecimal.ZERO;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getUsuarioId() {
        return usuarioId;
    }

    public void setUsuarioId(int usuarioId) {
        this.usuarioId = usuarioId;
    }

    public String getConcepto() {
        return concepto;
    }

    public void setConcepto(String concepto) {
        this.concepto = concepto;
    }

    public String getTipo() {
        return tipo;
    }

    public void setTipo(String tipo) {
        this.tipo = tipo;
    }

    public BigDecimal getMonto() {
        return monto == null ? BigDecimal.ZERO : monto;
    }

    public void setMonto(BigDecimal monto) {
        this.monto = monto;
    }

    public Date getFecha() {
        return fecha;
    }

    public void setFecha(Date fecha) {
        this.fecha = fecha;
    }

    public Integer getEventoId() {
        return eventoId;
    }

    public void setEventoId(Integer eventoId) {
        this.eventoId = eventoId;
    }

    public Date getCreadoEn() {
        return creadoEn;
    }

    public void setCreadoEn(Date creadoEn) {
        this.creadoEn = creadoEn;
    }

    public boolean isIngreso() {
        return "Ingreso".equalsIgnoreCase(tipo)
                || "Evento".equalsIgnoreCase(tipo)
                || "Recibido".equalsIgnoreCase(tipo);
    }

    public String getSigno() {
        return isIngreso() ? "+" : "−";
    }
}
