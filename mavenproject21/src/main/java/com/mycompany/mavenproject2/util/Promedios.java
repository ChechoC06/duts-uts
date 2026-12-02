package com.mycompany.mavenproject2.util;

import com.mycompany.mavenproject2.modelo.Movimiento;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * Calcula los promedios de DUTS por semana, mes, semestre y año calendario.
 *
 * <p>El promedio de un periodo es el total de DUTS del historial dividido entre el
 * número de periodos transcurridos desde el primer movimiento del estudiante hasta
 * el periodo actual (incluido). Los periodos sin movimientos cuentan como cero, de
 * modo que el promedio refleja el ritmo real de ingresos y no solo los periodos
 * en los que hubo actividad. El periodo en curso se cuenta completo aunque no haya
 * terminado.</p>
 *
 * <ul>
 * <li>Semana: lunes a domingo.</li>
 * <li>Mes: mes calendario.</li>
 * <li>Semestre: enero–junio (I) y julio–diciembre (II).</li>
 * <li>Año: año calendario.</li>
 * </ul>
 */
public final class Promedios {

    public enum Periodo {
        SEMANA("semana"), MES("mes"), SEMESTRE("semestre"), ANIO("año");

        private final String nombre;

        Periodo(String nombre) {
            this.nombre = nombre;
        }

        public String getNombre() {
            return nombre;
        }
    }

    /** Totales de un periodo concreto. */
    public static final class Fila {

        private final String etiqueta;
        private final LocalDate inicio;
        private BigDecimal ingresos = BigDecimal.ZERO;
        private BigDecimal egresos = BigDecimal.ZERO;

        Fila(String etiqueta, LocalDate inicio) {
            this.etiqueta = etiqueta;
            this.inicio = inicio;
        }

        public String getEtiqueta() {
            return etiqueta;
        }

        public LocalDate getInicio() {
            return inicio;
        }

        public BigDecimal getIngresos() {
            return ingresos;
        }

        public BigDecimal getEgresos() {
            return egresos;
        }
    }

    /** Resultado del cálculo: filas cronológicas y promedios. */
    public static final class Resultado {

        private final Periodo periodo;
        private final List<Fila> filas;
        private final BigDecimal promedioIngresos;
        private final BigDecimal promedioEgresos;

        Resultado(Periodo periodo, List<Fila> filas, BigDecimal promedioIngresos, BigDecimal promedioEgresos) {
            this.periodo = periodo;
            this.filas = Collections.unmodifiableList(filas);
            this.promedioIngresos = promedioIngresos;
            this.promedioEgresos = promedioEgresos;
        }

        public Periodo getPeriodo() {
            return periodo;
        }

        /** Filas en orden cronológico (la última es el periodo actual). */
        public List<Fila> getFilas() {
            return filas;
        }

        /** Filas de la más reciente a la más antigua, limitadas a {@code max}. */
        public List<Fila> getRecientes(int max) {
            List<Fila> copia = new ArrayList<Fila>(filas);
            Collections.reverse(copia);
            return copia.size() > max ? new ArrayList<Fila>(copia.subList(0, max)) : copia;
        }

        public int getCantidadPeriodos() {
            return filas.size();
        }

        public BigDecimal getPromedioIngresos() {
            return promedioIngresos;
        }

        public BigDecimal getPromedioEgresos() {
            return promedioEgresos;
        }
    }

    private static final String[] MESES = {"ene", "feb", "mar", "abr", "may", "jun",
        "jul", "ago", "sep", "oct", "nov", "dic"};

    private Promedios() {
    }

    public static Resultado calcular(List<Movimiento> movimientos, Periodo periodo, LocalDate hoy) {
        if (hoy == null) {
            hoy = LocalDate.now();
        }
        LocalDate primero = null;
        if (movimientos != null) {
            for (Movimiento m : movimientos) {
                LocalDate f = aLocalDate(m);
                if (f != null && !f.isAfter(hoy) && (primero == null || f.isBefore(primero))) {
                    primero = f;
                }
            }
        }
        List<Fila> filas = new ArrayList<Fila>();
        if (primero == null) {
            return new Resultado(periodo, filas, BigDecimal.ZERO, BigDecimal.ZERO);
        }
        LocalDate actual = inicio(periodo, primero);
        LocalDate ultimo = inicio(periodo, hoy);
        while (!actual.isAfter(ultimo)) {
            filas.add(new Fila(etiqueta(periodo, actual), actual));
            actual = siguiente(periodo, actual);
        }
        BigDecimal totalIng = BigDecimal.ZERO;
        BigDecimal totalEgr = BigDecimal.ZERO;
        for (Movimiento m : movimientos) {
            LocalDate f = aLocalDate(m);
            if (f == null || f.isAfter(hoy)) {
                continue;
            }
            LocalDate clave = inicio(periodo, f);
            for (Fila fila : filas) {
                if (fila.inicio.equals(clave)) {
                    if (m.isIngreso()) {
                        fila.ingresos = fila.ingresos.add(m.getMonto());
                        totalIng = totalIng.add(m.getMonto());
                    } else {
                        fila.egresos = fila.egresos.add(m.getMonto());
                        totalEgr = totalEgr.add(m.getMonto());
                    }
                    break;
                }
            }
        }
        BigDecimal n = BigDecimal.valueOf(filas.size());
        return new Resultado(periodo, filas,
                totalIng.divide(n, 2, RoundingMode.HALF_UP),
                totalEgr.divide(n, 2, RoundingMode.HALF_UP));
    }

    static LocalDate inicio(Periodo periodo, LocalDate f) {
        switch (periodo) {
            case SEMANA:
                return f.with(DayOfWeek.MONDAY);
            case MES:
                return f.withDayOfMonth(1);
            case SEMESTRE:
                return LocalDate.of(f.getYear(), f.getMonthValue() <= 6 ? 1 : 7, 1);
            default:
                return LocalDate.of(f.getYear(), 1, 1);
        }
    }

    static LocalDate siguiente(Periodo periodo, LocalDate inicio) {
        switch (periodo) {
            case SEMANA:
                return inicio.plusWeeks(1);
            case MES:
                return inicio.plusMonths(1);
            case SEMESTRE:
                return inicio.plusMonths(6);
            default:
                return inicio.plusYears(1);
        }
    }

    static String etiqueta(Periodo periodo, LocalDate inicio) {
        switch (periodo) {
            case SEMANA:
                LocalDate fin = inicio.plusDays(6);
                return inicio.getDayOfMonth() + " " + MESES[inicio.getMonthValue() - 1] + " – "
                        + fin.getDayOfMonth() + " " + MESES[fin.getMonthValue() - 1] + " " + fin.getYear();
            case MES:
                return MESES[inicio.getMonthValue() - 1] + " " + inicio.getYear();
            case SEMESTRE:
                return inicio.getYear() + (inicio.getMonthValue() == 1 ? "-I" : "-II");
            default:
                return String.valueOf(inicio.getYear());
        }
    }

    private static LocalDate aLocalDate(Movimiento m) {
        if (m == null || m.getFecha() == null) {
            return null;
        }
        // new java.sql.Date(...) funciona tanto con java.util.Date como con java.sql.Date.
        return new java.sql.Date(m.getFecha().getTime()).toLocalDate();
    }
}
