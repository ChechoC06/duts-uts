# Mantenimiento regular · DUTS-Pay

Guía para mantener la aplicación funcionando y corregir errores con orden.

## 1. Rutina

| Frecuencia | Tarea | Cómo |
|---|---|---|
| Cada cambio | Ejecutar las pruebas | `mvn test` (promedios, contraseñas, límite de intentos) |
| Cada cambio | Compilar limpio | `mvn clean package` y desplegar el WAR nuevo |
| Semanal | Revisar el log de errores | Buscar `DUTS-Pay: error en` en `TOMCAT_HOME/logs/localhost.*.log` (o la pestaña *Output* de NetBeans) |
| Semanal | Respaldo de la base de datos | `mysqldump -u USUARIO -p --routines duts_pay > respaldo-AAAA-MM-DD.sql` |
| Cada semestre | Revisar eventos y novedades vencidos | `admin-eventos.jsp` y `admin-novedades.jsp` |
| Cada semestre | Actualizar dependencias | Versión de `mysql-connector-j` en `pom.xml`; probar con `mvn test` |
| Cada semestre | Verificar que la suma de saldos cuadre | Consulta de la sección 4 |

## 2. Cómo corregir un error

1. Reproducirlo y anotar la pantalla, el usuario y la hora.
2. Buscar la traza en el log: todos los servlets escriben `DUTS-Pay: error en <Servlet>` con la excepción completa. La página `error.jsp` también muestra la ruta y el detalle técnico.
3. Escribir una prueba que falle (en `src/test/java`) cuando el error esté en lógica pura (promedios, claves, etc.).
4. Corregir, ejecutar `mvn test`, hacer *Clean and Build* y volver a probar en el navegador.
5. Anotar el cambio en la sección 5 de este archivo.

## 3. Configuración sin dejar claves en el código

Las variables de entorno tienen prioridad sobre `web.xml`:

```
DUTS_DB_URL=jdbc:mysql://localhost:3306/duts_pay?useSSL=false&serverTimezone=America/Bogota&allowPublicKeyRetrieval=true
DUTS_DB_USER=usuario
DUTS_DB_PASSWORD=clave
```

El dominio de correo permitido al registrarse se cambia con el parámetro `dominioCorreo` de `web.xml` (por defecto `uts.edu.co`; vacío = cualquier correo).

## 4. Consultas de verificación

```sql
-- El saldo de cada usuario debe ser igual a ingresos - egresos de sus movimientos.
-- (Los usuarios sembrados con saldo inicial pueden diferir por su bono de bienvenida.)
SELECT u.correo, u.saldo,
       COALESCE(SUM(CASE WHEN m.tipo IN ('Ingreso','Evento','Recibido') THEN m.monto ELSE -m.monto END),0) AS calculado
FROM usuarios u LEFT JOIN movimientos m ON m.usuario_id = u.id
GROUP BY u.id, u.correo, u.saldo
HAVING u.saldo <> calculado;

-- Saldos negativos (no deberían existir):
SELECT correo, saldo FROM usuarios WHERE saldo < 0;
```

## 5. Registro de cambios

- **Versión corregida**
  - Corregido el error de compilación de 8 páginas JSP (variables duplicadas con el encabezado) que causaba errores 500.
  - Un estudiante ya no puede crearse DUTS: solo registra egresos/canjes; los ingresos vienen de eventos y transferencias.
  - El saldo no puede quedar negativo al darse de baja de un evento ni al eliminar un evento.
  - No se puede inscribir ni dar de baja en eventos que ya pasaron; los eventos llenos o finalizados se marcan en la lista.
  - Las transferencias bloquean las cuentas en orden de `id` (sin deadlocks).
  - Nueva página `promedios.jsp`: promedio por semana, mes, semestre y año calendario con detalle por periodo.
  - Contraseñas con PBKDF2 y sal propia por usuario (las antiguas se migran al iniciar sesión).
  - Protección CSRF en todos los formularios; límite de intentos en login y recuperación.
  - Registro de errores en el log en todos los servlets; historial de movimientos con paginación.
  - Pruebas unitarias con JUnit.

## 6. Pendientes conocidos

- «Recuperar contraseña» muestra la clave temporal en pantalla. Lo correcto es enviarla por correo (requiere servidor SMTP y la librería Jakarta Mail).
- Los DUTS de un evento se abonan al inscribirse; falta un paso de confirmación de asistencia por el organizador.
- Faltan las fotos (`img/campus.jpg`, `evento-*.jpg`) y el video `video/duts-pay.mp4`: deben ser de ustedes.
- Bootstrap, Font Awesome y Chart.js se cargan por CDN (requieren internet).
