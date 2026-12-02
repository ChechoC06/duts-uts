package com.mycompany.mavenproject2.modelo;

import java.math.BigDecimal;
import java.util.Date;

/**
 * Representa a un estudiante o administrador registrado en DUTS-Pay.
 */
public class Usuario {

    private int id;
    private String nombres;
    private String apellidos;
    private String tipoDoc;
    private String documento;
    private String facultad;
    private String programa;
    private String sede;
    private int semestre;
    private String correo;
    private String clave;
    private String telefono;
    private Date nacimiento;
    private String ciudad;
    private String direccion;
    private String codigo;
    private String jornada;
    private int ingreso;
    private String emergNombre;
    private String emergTel;
    private String rol;
    private BigDecimal saldo;
    private Date ultimoAcceso;
    private Date creadoEn;

    public Usuario() {
        this.saldo = BigDecimal.ZERO;
        this.rol = "ESTUDIANTE";
        this.semestre = 1;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getNombres() {
        return nombres;
    }

    public void setNombres(String nombres) {
        this.nombres = nombres;
    }

    public String getApellidos() {
        return apellidos;
    }

    public void setApellidos(String apellidos) {
        this.apellidos = apellidos;
    }

    public String getTipoDoc() {
        return tipoDoc;
    }

    public void setTipoDoc(String tipoDoc) {
        this.tipoDoc = tipoDoc;
    }

    public String getDocumento() {
        return documento;
    }

    public void setDocumento(String documento) {
        this.documento = documento;
    }

    public String getFacultad() {
        return facultad;
    }

    public void setFacultad(String facultad) {
        this.facultad = facultad;
    }

    public String getPrograma() {
        return programa;
    }

    public void setPrograma(String programa) {
        this.programa = programa;
    }

    public String getSede() {
        return sede;
    }

    public void setSede(String sede) {
        this.sede = sede;
    }

    public int getSemestre() {
        return semestre;
    }

    public void setSemestre(int semestre) {
        this.semestre = semestre;
    }

    public String getCorreo() {
        return correo;
    }

    public void setCorreo(String correo) {
        this.correo = correo;
    }

    public String getClave() {
        return clave;
    }

    public void setClave(String clave) {
        this.clave = clave;
    }

    public String getTelefono() {
        return telefono;
    }

    public void setTelefono(String telefono) {
        this.telefono = telefono;
    }

    public Date getNacimiento() {
        return nacimiento;
    }

    public void setNacimiento(Date nacimiento) {
        this.nacimiento = nacimiento;
    }

    public String getCiudad() {
        return ciudad;
    }

    public void setCiudad(String ciudad) {
        this.ciudad = ciudad;
    }

    public String getDireccion() {
        return direccion;
    }

    public void setDireccion(String direccion) {
        this.direccion = direccion;
    }

    public String getCodigo() {
        return codigo;
    }

    public void setCodigo(String codigo) {
        this.codigo = codigo;
    }

    public String getJornada() {
        return jornada;
    }

    public void setJornada(String jornada) {
        this.jornada = jornada;
    }

    public int getIngreso() {
        return ingreso;
    }

    public void setIngreso(int ingreso) {
        this.ingreso = ingreso;
    }

    public String getEmergNombre() {
        return emergNombre;
    }

    public void setEmergNombre(String emergNombre) {
        this.emergNombre = emergNombre;
    }

    public String getEmergTel() {
        return emergTel;
    }

    public void setEmergTel(String emergTel) {
        this.emergTel = emergTel;
    }

    public String getRol() {
        return rol;
    }

    public void setRol(String rol) {
        this.rol = rol;
    }

    public BigDecimal getSaldo() {
        return saldo == null ? BigDecimal.ZERO : saldo;
    }

    public void setSaldo(BigDecimal saldo) {
        this.saldo = saldo;
    }

    public Date getUltimoAcceso() {
        return ultimoAcceso;
    }

    public void setUltimoAcceso(Date ultimoAcceso) {
        this.ultimoAcceso = ultimoAcceso;
    }

    public Date getCreadoEn() {
        return creadoEn;
    }

    public void setCreadoEn(Date creadoEn) {
        this.creadoEn = creadoEn;
    }

    public String getNombreCompleto() {
        String n = nombres == null ? "" : nombres;
        String a = apellidos == null ? "" : apellidos;
        return (n + " " + a).trim();
    }

    public String getNombreCorto() {
        if (nombres == null || nombres.isEmpty()) {
            return correo == null ? "Estudiante" : correo;
        }
        String[] partes = nombres.split(" ");
        String primerNombre = partes[0];
        String inicial = (apellidos != null && !apellidos.isEmpty()) ? apellidos.substring(0, 1) + "." : "";
        return (primerNombre + " " + inicial).trim();
    }

    public boolean isAdministrador() {
        return "ADMIN".equalsIgnoreCase(rol);
    }
}
