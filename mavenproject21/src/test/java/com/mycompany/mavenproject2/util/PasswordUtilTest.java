package com.mycompany.mavenproject2.util;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNotEquals;
import static org.junit.Assert.assertTrue;

import org.junit.Test;

public class PasswordUtilTest {

    @Test
    public void hashNuevoSeVerificaYUsaSalDistintaPorUsuario() {
        String h1 = PasswordUtil.hash("uts2026");
        String h2 = PasswordUtil.hash("uts2026");
        assertNotEquals(h1, h2);
        assertTrue(PasswordUtil.verificar("uts2026", h1));
        assertTrue(PasswordUtil.verificar("uts2026", h2));
        assertFalse(PasswordUtil.verificar("otra-clave", h1));
        assertFalse(PasswordUtil.necesitaActualizar(h1));
    }

    @Test
    public void aceptaLosHashesAntiguosDelScriptSql() {
        // Hashes SHA-256 con sal fija incluidos en database/duts_pay.sql
        String admin = "befa27800c5b4b32bc8dd390c6ff43782999487e0a9d8ecb2bfb9f1821217b6f";
        String samuel = "705b622b9e92540049bc9f32565f77cf6c2694ee105e22854455e574a8dd0562";
        assertTrue(PasswordUtil.verificar("admin123", admin));
        assertTrue(PasswordUtil.verificar("uts2026", samuel));
        assertFalse(PasswordUtil.verificar("mala", admin));
        assertTrue(PasswordUtil.necesitaActualizar(admin));
    }

    @Test
    public void entradasInvalidasNoVerifican() {
        assertFalse(PasswordUtil.verificar(null, "x"));
        assertFalse(PasswordUtil.verificar("x", null));
        assertFalse(PasswordUtil.verificar("x", "pbkdf2$mal$formato"));
    }

    @Test
    public void temporalTieneOchoCaracteres() {
        assertEquals(8, PasswordUtil.generarTemporal().length());
    }
}
