package com.mycompany.mavenproject2.util;

import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import org.junit.Test;

public class LimiteIntentosTest {

    @Test
    public void bloqueaTrasElMaximoYSeLiberaConLimpiar() {
        String k = "prueba:1";
        LimiteIntentos.limpiar(k);
        for (int i = 0; i < 3; i++) {
            assertFalse(LimiteIntentos.bloqueado(k, 3, 60000));
            LimiteIntentos.registrar(k, 60000);
        }
        assertTrue(LimiteIntentos.bloqueado(k, 3, 60000));
        LimiteIntentos.limpiar(k);
        assertFalse(LimiteIntentos.bloqueado(k, 3, 60000));
    }

    @Test
    public void laVentanaExpira() throws Exception {
        String k = "prueba:2";
        LimiteIntentos.registrar(k, 20);
        LimiteIntentos.registrar(k, 20);
        assertTrue(LimiteIntentos.bloqueado(k, 2, 20));
        Thread.sleep(40);
        assertFalse(LimiteIntentos.bloqueado(k, 2, 20));
    }
}
