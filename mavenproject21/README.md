# DUTS-Pay · Unidades Tecnológicas de Santander

Plataforma financiera digital para estudiantes de las UTS. El proyecto evolucionó de una maqueta de interfaces a una aplicación **Java Web dinámica** con JSP, Servlets, JDBC/MySQL, sesiones y control de roles.

## Tecnologías

- Java 8+
- Maven (empaquetado WAR)
- JSP + Servlets (API `javax.servlet` 4.0)
- JDBC con MySQL Connector/J 8.4.0
- HTML5, CSS3, JavaScript, Bootstrap 4.3.1, Font Awesome, Chart.js
- Apache Tomcat 9 (usa `javax.servlet`; no usar Tomcat 10)

## 1. Configurar la base de datos

La aplicación toma la configuración de `src/main/webapp/WEB-INF/web.xml`:

```xml
<context-param><param-name>dbUrl</param-name>
  <param-value>jdbc:mysql://localhost:3307/jsp?useSSL=false&amp;serverTimezone=America/Bogota&amp;allowPublicKeyRetrieval=true&amp;characterEncoding=UTF-8&amp;createDatabaseIfNotExist=true</param-value>
</context-param>
<context-param><param-name>dbUsuario</param-name><param-value>estudiantes</param-value></context-param>
<context-param><param-name>dbClave</param-name><param-value>Uts2022</param-value></context-param>
```

Esos son los valores del ejemplo de clase (MySQL en el puerto **3307**, base `jsp`, usuario `estudiantes`). Si tu MySQL usa el puerto 3306 y el usuario `root`, cámbialos, por ejemplo:

```xml
<param-value>jdbc:mysql://localhost:3306/duts_pay?useSSL=false&amp;serverTimezone=America/Bogota&amp;allowPublicKeyRetrieval=true&amp;characterEncoding=UTF-8&amp;createDatabaseIfNotExist=true</param-value>
```

Al arrancar, `InicializadorBD` crea automáticamente las tablas (`usuarios`, `eventos`, `movimientos`, `inscripciones`, `noticias`, `cobros`) y carga datos de demostración. También puedes ejecutar manualmente `database/duts_pay.sql`; en ese caso cambia la base de la URL a `duts_pay` (`/duts_pay?useSSL=...`).

## 2. Compilar y desplegar

```bash
mvn clean package
```

Se genera `target/mavenproject2.war`. Cópialo en `TOMCAT_HOME/webapps/` o ejecútalo desde NetBeans (Run Project). Luego abre:

```
http://localhost:8080/mavenproject2/
```

## 3. Cuentas de prueba

| Rol | Correo | Contraseña |
|---|---|---|
| Administrador | `admin@uts.edu.co` | `admin123` |
| Estudiante | `samuel.gonzalez@correo.uts.edu.co` | `uts2026` |

Los usuarios nuevos reciben **1.000 DUTS** de bienvenida.

## 3.1. Abrir el proyecto en NetBeans

El proyecto es un **proyecto Maven web estándar** (`pom.xml` + `src/main/webapp`), así que no depende de archivos privados de NetBeans. Para abrirlo en el otro PC:

1. Descomprimir `DUTS-Pay-UTS.zip`.
2. En NetBeans: **File → Open Project** y seleccionar la carpeta `mavenproject21` (la que contiene `pom.xml`). No abrir archivos sueltos.
3. Instalar/registrar **Apache Tomcat 9** en **Services → Servers → Add Server**. No usar Tomcat 10 ni 11 porque el proyecto usa `javax.servlet`.
4. En **Project Properties → Run**, seleccionar el servidor Tomcat 9 y verificar que el JDK sea 8 o superior (NetBeans moderno suele traer JDK 17 y también compila el proyecto).
5. Iniciar MySQL y ajustar `dbUrl`, `dbUsuario` y `dbClave` en `src/main/webapp/WEB-INF/web.xml`.
6. Clic derecho sobre el proyecto → **Clean and Build**, luego **Run**. Se abrirá `http://localhost:8080/mavenproject2/`.

Si aparece `ClassNotFoundException: com.mysql.cj.jdbc.Driver`, ejecutar **Clean and Build** o `mvn clean package` para que Maven descargue las dependencias. Si aparece un error de `javax.servlet`, el servidor configurado es Tomcat 10/11: cambiar a Tomcat 9.

### Codificación de caracteres y fuentes

Todos los archivos del proyecto están en **UTF-8**. Las páginas JSP y los fragmentos `WEB-INF/jspf/*.jspf` declaran `pageEncoding="UTF-8"`; además `WEB-INF/web.xml` fuerza UTF-8 en peticiones, respuestas, JSP y JSPF. Si en NetBeans ves palabras como `menÃº` o `pÃ¡gina`, el editor está interpretando UTF-8 como ANSI: ve a **Tools → Options → Miscellaneous → Encoding** o a **Project Properties → Sources → Encoding** y selecciona **UTF-8**. Eso no cambia el funcionamiento del sitio, solo cómo se muestra el código en el IDE.

### Si aparece un error 500

La página `error.jsp` muestra ahora la **ruta**, el **detalle técnico** y un enlace para **ver la traza completa**. También escribe el error en el log de Tomcat/NetBeans con el prefijo `DUTS-Pay: error en ...`.

Pasos recomendados:

1. Reproducir el error y copiar el texto de **Detalle técnico** o la traza completa.
2. Revisar la pestaña **Output** de NetBeans o el archivo `logs/localhost.*.log` de Tomcat.
3. Ejecutar **Clean and Build** y redesplegar; esto descarta clases viejas o WAR incompletos.
4. Si la traza menciona una columna/tabla inexistente, ejecutar `database/duts_pay.sql` y verificar que `dbUrl` apunte a esa misma base.
5. Si la traza menciona `javax.servlet` o `NoClassDefFoundError`, confirmar que el servidor es **Tomcat 9** y que el JDK es 8 o superior.

Las tipografías Open Sans/Raleway y los iconos de Font Awesome se cargan desde CDN (requieren internet). Sin conexión, el navegador usa Arial como respaldo y los iconos pueden verse como cuadros; el texto y las funcionalidades siguen operando normalmente.

## 4. Funcionalidades implementadas

### Gestión de usuarios
- Login con contraseñas cifradas (SHA-256 + sal) y sesión HTTP.
- Registro de usuarios con validaciones y saldo inicial.
- Recuperación de contraseña mediante correo + documento (genera clave temporal).
- Perfil: consulta y actualización de datos personales/académicos y cambio de contraseña.
- Cierre de sesión seguro (`/logout`, invalida la sesión).
- Filtro `AuthFilter`: protege páginas privadas y valida el rol ADMIN.

### Gestión de DUTS
- Saldo actual y estadísticas.
- CRUD de movimientos con ajuste automático del saldo (transacciones JDBC).
- Transferencias a otros estudiantes (`/transferir`) con control de saldo y registro doble.
- Historial de movimientos con búsqueda, exportación CSV y reporte imprimible (PDF).
- Promedios semanal, mensual, semestral y anual calculados desde los movimientos.

### Gestión de eventos
- Listado público de eventos y filtro por categoría.
- Inscripción con descuento de cupos y abono automático de DUTS.
- Cancelación de inscripción con reversión de DUTS.
- CRUD de eventos exclusivo para administradores.
- CRUD de novedades/noticias y vista pública en `novedades.jsp`.

### Reglas académicas (nivel de formación y semestre)
- El registro pide el **nivel de formación**: *Tecnología* solo permite los semestres **1 a 6** e *Ingeniería* solo **7 a 10**. El selector de semestre se actualiza al cambiar el nivel.
- La regla también se valida en el servidor (`ReglasAcademicas`, usada por `RegistroServlet` y `PerfilServlet`), así que no se puede saltar manipulando el formulario. En el perfil el nivel se deduce del programa (empieza por «Tecnología» o «Ingeniería»).

### Dashboard web
- Indicadores de saldo, promedios, ingresos/egresos del mes y eventos asistidos.
- **Las 10 funcionalidades integradas en `dashboard.jsp`** (con índice de anclas): 1 historial con filtros y exportación CSV filtrada, 2 barómetro con proyección de semestres/eventos, 3 DUTS Store con canje real (`/canjear`), 4 notificaciones calculadas desde tus movimientos y eventos próximos, 5 simulador de proyección, 6 ranking Top 5 con tu puesto, 7 pase QR descargable, 8 solicitudes de cobro (`/cobros`, tabla `cobros`), 9 auditoría de seguridad (último acceso, sesión, IP y protecciones) y 10 panel de administración (solo rol ADMIN).
- Gráfica mensual de ingresos/egresos con Chart.js.
- Movimientos recientes y próximos eventos.
- Barómetro de graduación (meta configurable, por defecto 70.000 DUTS).

### Secciones de la Parte 1
- Menú inicial, encabezado, pie, logos, iconos, formularios, video y contenido real de las UTS.
- Paleta institucional: rojo `#6D100A` y verde `#C1D001`.
- Tamaños de texto definidos en `css/duts.css` (base 16 px, h1 36 px, h2 28 px, h3 22 px).
- 10 funcionalidades adicionales en `funcionalidades.jsp` (historial/exportación, barómetro, store, notificaciones, simulador, ranking, QR, cobros, auditoría y dashboard administrativo).

### Novedades de la versión corregida
- `promedios.jsp`: DUTS promedio por **semana, mes, semestre y año** (periodos calendario) con detalle.
- Seguridad: CSRF, PBKDF2 con sal por usuario, límite de intentos, un estudiante no puede crearse DUTS, el saldo no queda negativo.
- Eventos: no se inscribe/cancela en eventos pasados; validaciones del CRUD de eventos.
- Pruebas (`mvn test`) y guía de mantenimiento en [`MANTENIMIENTO.md`](MANTENIMIENTO.md).

## 5. Estructura del código

```
src/main/java/com/mycompany/mavenproject2/
├── dao/       UsuarioDAO, MovimientoDAO, EventoDAO, InscripcionDAO,
│              NoticiaDAO, TransferenciaDAO
├── filtro/    AuthFilter
├── listener/  InicializadorBD (crea tablas y datos demo)
├── modelo/    Usuario, Movimiento, Evento, Inscripcion, Noticia
├── servlet/   Login, Logout, Registro, Recuperar, Perfil, Duts,
│              Transferencia, Evento, Inscripcion, Noticia, Exportar
└── util/      ConexionBD, PasswordUtil, Formato

src/main/webapp/
├── WEB-INF/web.xml, jspf/encabezado.jspf, jspf/pie.jspf, jspf/mensajes.jspf
├── index.jsp, login.jsp, registro.jsp, recuperar.jsp, dashboard.jsp,
│   duts.jsp, enviar.jsp, eventos.jsp, mis-eventos.jsp, perfil.jsp,
│   ingreso-informacion.jsp, top12.jsp, calculadora.jsp,
│   funcionalidades.jsp, novedades.jsp, reporte.jsp, error.jsp
├── admin.jsp, admin-eventos.jsp, admin-novedades.jsp
└── css/duts.css, img/, video/
```

## 6. Imágenes y PDF

- Las fotos deben colocarse en `src/main/webapp/img/` (`campus.jpg`, `evento-rally.jpg`, `evento-paz.jpg`, `evento-desafio.jpg`, `evento-ascun.jpg`). Si faltan, la interfaz muestra un degradado institucional como respaldo.
- El video de presentación va en `src/main/webapp/video/duts-pay.mp4`.
- Para entregar en PDF: abre `reporte.jsp` (o el sitio) en el navegador y usa **Imprimir → Guardar como PDF**. El reporte de movimientos incluye encabezado institucional, datos del estudiante y totales.
- La documentación del proyecto está en `docs/DUTS-Pay-documentacion.pdf` (fuente editable: `docs/documentacion.html`).
