package com.mycompany.mavenproject2.util;

import java.text.Normalizer;
import java.util.Locale;

/**
 * Reglas académicas de DUTS-Pay: el nivel de formación limita los semestres
 * que un estudiante puede seleccionar.
 * <ul>
 * <li>Tecnología: semestres 1 a 6.</li>
 * <li>Ingeniería: semestres 7 a 10.</li>
 * </ul>
 */
public final class ReglasAcademicas {

    public enum Nivel {
        TECNOLOGIA("Tecnología", 1, 6),
        INGENIERIA("Ingeniería", 7, 10);

        private final String etiqueta;
        private final int minimo;
        private final int maximo;

        Nivel(String etiqueta, int minimo, int maximo) {
            this.etiqueta = etiqueta;
            this.minimo = minimo;
            this.maximo = maximo;
        }

        public String getEtiqueta() {
            return etiqueta;
        }

        public int getMinimo() {
            return minimo;
        }

        public int getMaximo() {
            return maximo;
        }

        public boolean permite(int semestre) {
            return semestre >= minimo && semestre <= maximo;
        }

        /** Texto listo para mostrar al usuario, por ejemplo "Tecnología: semestres 1 a 6". */
        public String descripcionRango() {
            return etiqueta + ": semestres " + minimo + " a " + maximo;
        }
    }

    private ReglasAcademicas() {
    }

    private static String normalizar(String texto) {
        if (texto == null) {
            return "";
        }
        String sinTildes = Normalizer.normalize(texto.trim(), Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "");
        return sinTildes.toLowerCase(Locale.ROOT);
    }

    /** Convierte "Tecnología" / "tecnologia" / "Ingeniería" en un nivel; null si no se reconoce. */
    public static Nivel desdeTexto(String texto) {
        String t = normalizar(texto);
        if (t.equals("tecnologia")) {
            return Nivel.TECNOLOGIA;
        }
        if (t.equals("ingenieria")) {
            return Nivel.INGENIERIA;
        }
        return null;
    }

    /**
     * Deduce el nivel a partir del nombre del programa ("Tecnología en ...",
     * "Ingeniería de ..."); null si el nombre no empieza por ninguno.
     */
    public static Nivel dePrograma(String programa) {
        String p = normalizar(programa);
        if (p.startsWith("ingenieria")) {
            return Nivel.INGENIERIA;
        }
        if (p.startsWith("tecnologia")) {
            return Nivel.TECNOLOGIA;
        }
        return null;
    }

    /**
     * Valida el semestre para el nivel indicado.
     *
     * @return null si es válido; en caso contrario, el mensaje de error.
     */
    public static String validarSemestre(Nivel nivel, int semestre) {
        if (nivel == null) {
            return "Selecciona el nivel de formación (Tecnología o Ingeniería).";
        }
        if (!nivel.permite(semestre)) {
            return "Para " + nivel.descripcionRango() + ". Elegiste el semestre " + semestre + ".";
        }
        return null;
    }
}
