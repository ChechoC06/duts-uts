package com.mycompany.mavenproject2.util;

import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;

/**
 * Limita los intentos repetidos (inicio de sesión, recuperación de clave) para
 * frenar la adivinación de contraseñas. Los contadores viven en memoria y se
 * reinician al reiniciar la aplicación.
 */
public final class LimiteIntentos {

    private static final class Registro {
        int intentos;
        long inicio;
    }

    private static final Map<String, Registro> REGISTROS = new HashMap<String, Registro>();
    private static final int MAX_REGISTROS = 10000;

    private LimiteIntentos() {
    }

    /** @return true si ya se alcanzó el máximo de intentos dentro de la ventana. */
    public static synchronized boolean bloqueado(String clave, int maximo, long ventanaMs) {
        Registro r = REGISTROS.get(clave);
        if (r == null) {
            return false;
        }
        if (System.currentTimeMillis() - r.inicio > ventanaMs) {
            REGISTROS.remove(clave);
            return false;
        }
        return r.intentos >= maximo;
    }

    /** Registra un intento (normalmente fallido) para la clave. */
    public static synchronized void registrar(String clave, long ventanaMs) {
        long ahora = System.currentTimeMillis();
        if (REGISTROS.size() > MAX_REGISTROS) {
            Iterator<Map.Entry<String, Registro>> it = REGISTROS.entrySet().iterator();
            while (it.hasNext()) {
                if (ahora - it.next().getValue().inicio > ventanaMs) {
                    it.remove();
                }
            }
        }
        Registro r = REGISTROS.get(clave);
        if (r == null || ahora - r.inicio > ventanaMs) {
            r = new Registro();
            r.inicio = ahora;
            REGISTROS.put(clave, r);
        }
        r.intentos++;
    }

    public static synchronized void limpiar(String clave) {
        REGISTROS.remove(clave);
    }
}
