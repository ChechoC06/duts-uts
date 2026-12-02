package com.mycompany.mavenproject2.util;

import java.math.BigDecimal;
import java.text.NumberFormat;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/**
 * Formatos comunes para las vistas JSP: números, fechas y escape de texto.
 */
public final class Formato {

    private static final Locale COLOMBIA = new Locale("es", "CO");

    private Formato() {
    }

    public static String numero(BigDecimal valor) {
        if (valor == null) {
            valor = BigDecimal.ZERO;
        }
        NumberFormat nf = NumberFormat.getNumberInstance(COLOMBIA);
        nf.setMinimumFractionDigits(0);
        nf.setMaximumFractionDigits(0);
        return nf.format(valor);
    }

    public static String numero(long valor) {
        return numero(BigDecimal.valueOf(valor));
    }

    public static String fecha(Date fecha) {
        if (fecha == null) {
            return "—";
        }
        return new SimpleDateFormat("dd/MM/yyyy", COLOMBIA).format(fecha);
    }

    public static String fechaLarga(Date fecha) {
        if (fecha == null) {
            return "—";
        }
        return new SimpleDateFormat("dd 'de' MMMM 'de' yyyy", COLOMBIA).format(fecha);
    }

    public static String fechaIso(Date fecha) {
        if (fecha == null) {
            return "";
        }
        return new SimpleDateFormat("yyyy-MM-dd").format(fecha);
    }

    public static String fechaHora(Date fecha) {
        if (fecha == null) {
            return "—";
        }
        return new SimpleDateFormat("dd/MM/yyyy HH:mm", COLOMBIA).format(fecha);
    }

    /** Escapa texto para imprimirlo dentro de HTML y evitar inyección. */
    public static String esc(String texto) {
        if (texto == null) {
            return "";
        }
        return texto.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    public static BigDecimal decimal(String valor) {
        if (valor == null || valor.trim().isEmpty()) {
            return BigDecimal.ZERO;
        }
        try {
            return new BigDecimal(valor.trim().replace(",", "."));
        } catch (NumberFormatException ex) {
            return BigDecimal.ZERO;
        }
    }

    public static int entero(String valor, int porDefecto) {
        if (valor == null || valor.trim().isEmpty()) {
            return porDefecto;
        }
        try {
            return Integer.parseInt(valor.trim());
        } catch (NumberFormatException ex) {
            return porDefecto;
        }
    }

    public static String texto(String valor) {
        return valor == null ? "" : valor.trim();
    }
}
