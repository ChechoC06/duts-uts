package com.mycompany.mavenproject2.util;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;

import com.mycompany.mavenproject2.util.ReglasAcademicas.Nivel;
import org.junit.Test;

public class ReglasAcademicasTest {

    @Test
    public void tecnologiaPermiteSoloDelPrimeroAlSextoSemestre() {
        for (int s = 1; s <= 6; s++) {
            assertTrue("semestre " + s, Nivel.TECNOLOGIA.permite(s));
        }
        assertFalse(Nivel.TECNOLOGIA.permite(0));
        assertFalse(Nivel.TECNOLOGIA.permite(7));
        assertFalse(Nivel.TECNOLOGIA.permite(10));
    }

    @Test
    public void ingenieriaPermiteSoloDelSeptimoAlDecimoSemestre() {
        for (int s = 7; s <= 10; s++) {
            assertTrue("semestre " + s, Nivel.INGENIERIA.permite(s));
        }
        assertFalse(Nivel.INGENIERIA.permite(6));
        assertFalse(Nivel.INGENIERIA.permite(1));
        assertFalse(Nivel.INGENIERIA.permite(11));
    }

    @Test
    public void reconoceElNivelConOSinTilde() {
        assertEquals(Nivel.TECNOLOGIA, ReglasAcademicas.desdeTexto("Tecnología"));
        assertEquals(Nivel.TECNOLOGIA, ReglasAcademicas.desdeTexto(" tecnologia "));
        assertEquals(Nivel.INGENIERIA, ReglasAcademicas.desdeTexto("INGENIERÍA"));
        assertNull(ReglasAcademicas.desdeTexto("Posgrado"));
        assertNull(ReglasAcademicas.desdeTexto(null));
    }

    @Test
    public void deduceElNivelDesdeElPrograma() {
        assertEquals(Nivel.TECNOLOGIA,
                ReglasAcademicas.dePrograma("Tecnología en Desarrollo de Sistemas Informáticos"));
        assertEquals(Nivel.INGENIERIA,
                ReglasAcademicas.dePrograma("Ingeniería de Sistemas"));
        assertNull(ReglasAcademicas.dePrograma("Administración de Empresas"));
    }

    @Test
    public void validarSemestreDevuelveMensajeSoloSiEsInvalido() {
        assertNull(ReglasAcademicas.validarSemestre(Nivel.TECNOLOGIA, 5));
        assertNull(ReglasAcademicas.validarSemestre(Nivel.INGENIERIA, 8));
        assertNotNull(ReglasAcademicas.validarSemestre(Nivel.TECNOLOGIA, 8));
        assertNotNull(ReglasAcademicas.validarSemestre(Nivel.INGENIERIA, 3));
        assertNotNull(ReglasAcademicas.validarSemestre(null, 3));
    }
}
