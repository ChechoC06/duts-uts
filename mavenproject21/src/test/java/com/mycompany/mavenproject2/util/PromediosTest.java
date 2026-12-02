package com.mycompany.mavenproject2.util;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertTrue;

import com.mycompany.mavenproject2.modelo.Movimiento;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import org.junit.Test;

public class PromediosTest {

    private static final LocalDate HOY = LocalDate.of(2026, 11, 29); // domingo

    private static Movimiento mov(String tipo, String monto, LocalDate fecha) {
        Movimiento m = new Movimiento();
        m.setTipo(tipo);
        m.setMonto(new BigDecimal(monto));
        m.setFecha(java.sql.Date.valueOf(fecha));
        return m;
    }

    private static List<Movimiento> ejemplo() {
        List<Movimiento> l = new ArrayList<Movimiento>();
        l.add(mov("Evento", "100", LocalDate.of(2026, 2, 1)));
        l.add(mov("Ingreso", "600", LocalDate.of(2026, 9, 7)));
        l.add(mov("Egreso", "100", LocalDate.of(2026, 11, 10)));
        l.add(mov("Recibido", "300", HOY));
        return l;
    }

    @Test
    public void sinMovimientosTodoEsCero() {
        Promedios.Resultado r = Promedios.calcular(new ArrayList<Movimiento>(), Promedios.Periodo.MES, HOY);
        assertEquals(0, r.getCantidadPeriodos());
        assertEquals(0, r.getPromedioIngresos().compareTo(BigDecimal.ZERO));
    }

    @Test
    public void promedioAnualEsElTotalDelAnio() {
        Promedios.Resultado r = Promedios.calcular(ejemplo(), Promedios.Periodo.ANIO, HOY);
        assertEquals(1, r.getCantidadPeriodos());
        assertEquals(0, r.getPromedioIngresos().compareTo(new BigDecimal("1000")));
    }

    @Test
    public void promedioSemestralCuentaSemestresSinActividad() {
        Promedios.Resultado r = Promedios.calcular(ejemplo(), Promedios.Periodo.SEMESTRE, HOY);
        assertEquals(2, r.getCantidadPeriodos());
        assertEquals("2026-I", r.getFilas().get(0).getEtiqueta());
        assertEquals(0, r.getPromedioIngresos().compareTo(new BigDecimal("500")));
    }

    @Test
    public void promedioMensualIncluyeMesesVacios() {
        Promedios.Resultado r = Promedios.calcular(ejemplo(), Promedios.Periodo.MES, HOY);
        // feb a nov 2026 = 10 meses; 1000 DUTS ganados
        assertEquals(10, r.getCantidadPeriodos());
        assertEquals(0, r.getPromedioIngresos().compareTo(new BigDecimal("100")));
        assertEquals(0, r.getPromedioEgresos().compareTo(new BigDecimal("10")));
    }

    @Test
    public void semanasVanDeLunesADomingo() {
        List<Movimiento> l = new ArrayList<Movimiento>();
        l.add(mov("Ingreso", "600", LocalDate.of(2026, 9, 7)));  // lunes
        l.add(mov("Ingreso", "60", HOY));                         // domingo
        Promedios.Resultado r = Promedios.calcular(l, Promedios.Periodo.SEMANA, HOY);
        assertEquals(12, r.getCantidadPeriodos()); // 7 sep ... 23 nov
        assertEquals(LocalDate.of(2026, 11, 23), r.getFilas().get(11).getInicio());
        assertEquals(0, r.getFilas().get(11).getIngresos().compareTo(new BigDecimal("60")));
        assertEquals(0, r.getPromedioIngresos().compareTo(new BigDecimal("55")));
    }

    @Test
    public void ignoraMovimientosConFechaFutura() {
        List<Movimiento> l = ejemplo();
        l.add(mov("Ingreso", "9999", HOY.plusDays(10)));
        Promedios.Resultado r = Promedios.calcular(l, Promedios.Periodo.ANIO, HOY);
        assertEquals(0, r.getPromedioIngresos().compareTo(new BigDecimal("1000")));
    }

    @Test
    public void recientesDevuelveLaMasNuevaPrimero() {
        Promedios.Resultado r = Promedios.calcular(ejemplo(), Promedios.Periodo.MES, HOY);
        assertEquals("nov 2026", r.getRecientes(3).get(0).getEtiqueta());
        assertTrue(r.getRecientes(3).size() == 3);
    }
}
