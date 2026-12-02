package com.mycompany.mavenproject2.modelo;

import java.math.BigDecimal;
import java.util.Date;

/**
 * Inscripción de un usuario a un evento. Incluye datos del evento para
 * facilitar el listado en "Mis inscripciones".
 */
public class Inscripcion {

    private int id;
    private int usuarioId;
    private int eventoId;
    private String estado;
    private Date fechaInscripcion;

    private String eventoNombre;
    private Date eventoFecha;
    private String eventoSede;
    private BigDecimal eventoDuts;
    private String organizador;

    public Inscripcion() {
        this.estado = "Inscrito";
        this.eventoDuts = BigDecimal.ZERO;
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

    public int getEventoId() {
        return eventoId;
    }

    public void setEventoId(int eventoId) {
        this.eventoId = eventoId;
    }

    public String getEstado() {
        return estado;
    }

    public void setEstado(String estado) {
        this.estado = estado;
    }

    public Date getFechaInscripcion() {
        return fechaInscripcion;
    }

    public void setFechaInscripcion(Date fechaInscripcion) {
        this.fechaInscripcion = fechaInscripcion;
    }

    public String getEventoNombre() {
        return eventoNombre;
    }

    public void setEventoNombre(String eventoNombre) {
        this.eventoNombre = eventoNombre;
    }

    public Date getEventoFecha() {
        return eventoFecha;
    }

    public void setEventoFecha(Date eventoFecha) {
        this.eventoFecha = eventoFecha;
    }

    public String getEventoSede() {
        return eventoSede;
    }

    public void setEventoSede(String eventoSede) {
        this.eventoSede = eventoSede;
    }

    public BigDecimal getEventoDuts() {
        return eventoDuts;
    }

    public void setEventoDuts(BigDecimal eventoDuts) {
        this.eventoDuts = eventoDuts;
    }

    public String getOrganizador() {
        return organizador;
    }

    public void setOrganizador(String organizador) {
        this.organizador = organizador;
    }
}
