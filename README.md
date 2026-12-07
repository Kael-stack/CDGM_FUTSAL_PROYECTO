# CDGM Futsal: inicio de sesión, recuperación de contraseña y módulos organización de torneos, programación de partidos y tabla de posiciones.

Trabajo individual de Diego Fernando Gutierrez Aconcha. Aplicación web para administrar torneos de fútbol sala. Java (JSP + Servlet), Maven y MySQL.

## Requisitos

- JDK 21
- Apache Maven
- Apache Tomcat 11 (usa `jakarta.*`, no `javax.*`)
- MySQL Server y MySQL Workbench
- VS Code con Extension Pack for Java, Community Server Connectors y Maven for Java

## Cómo ejecutarlo

1. En MySQL Workbench, abrir `database/cdgm_futsal.sql` y ejecutar todo el script. Crea la base desde cero.
2. En `src/main/resources/configuracion.properties`, escribir `BD_USUARIO` y `BD_CLAVE` de MySQL. Para la recuperación de contraseña, configurar también SMTP, `APP_BASE_URL` y `JWT_SECRETO` (mínimo 32 caracteres).
3. Compilar: `mvn clean package` (genera `target/cdgm-futsal.war`).
4. En VS Code: Servers → Tomcat 11 → Add Deployment → seleccionar el `.war` → Start Server.
5. Abrir http://localhost:8080/cdgm-futsal/

## Usuarios de prueba

Contraseña de todos: `Futsal2026*`

| Rol           | Correo            | Permisos en el panel                     |
|---------------|-------------------|------------------------------------------|
| Administrador | carlos@correo.com | Crea, edita y elimina torneos y partidos |
| Organizador   | ana@correo.com    | Crea, edita y elimina torneos y partidos |
| Delegado      | maria@correo.com  | Solo consulta                            |
| Jugador       | luis@correo.com   | Solo consulta                            |
| Árbitro       | sandra@correo.com | Solo consulta                            |

En el login se debe elegir el rol de la cuenta; si no coincide, el sistema lo indica.

## Módulos

- Registro y cierre de sesión.
- Recuperación de contraseña por correo con JWT.
- Organización de torneos (`/torneos`): crear, consultar, editar y eliminar.
- Programación de partidos (`/partidos`): CRUD completo y registro del resultado.
- Tabla de posiciones (`/posiciones`): se calcula con los partidos finalizados (vista `v_tabla_posiciones`).
- Usuarios, equipos, canchas y árbitros: solo consulta, porque alimentan las listas desplegables.

## Seguridad

**Contraseñas.** Se guardan con PBKDF2-SHA256 (120 000 iteraciones y salt) en `AutenticacionService`.

**Recuperación de contraseña.**
- La solicitud responde siempre el mismo mensaje, exista o no el correo, para no revelar cuentas registradas.
- Se genera un JWT firmado (HS256, librería jjwt) con el correo como sujeto y expiración de 30 minutos (`TOKEN_RECUPERACION_MINUTOS`). En la base solo se guarda su hash SHA-256 (tabla `tokens_recuperacion`), lo que permite usarlo una sola vez.
- El enlace con el JWT llega por correo SMTP.
- La lógica está en `RecuperacionClaveService`.

**Sesión.** `FiltroSesion` protege el panel y la API: sin sesión redirige al login o responde 401.

**Validación en el servidor.** Campos obligatorios, formatos, valores permitidos y unicidad. Un partido no puede tener el mismo equipo como local y visitante, y no se elimina un registro que otros usan.

## Landing page, login y dashboard

- **Landing page** (`index.jsp`): página de presentación con enlace a inicio de sesión y registro.
- **Login** (`/login`): valida el correo y la contraseña contra la base de datos y el rol elegido.
- **Dashboard** (`/dashboard`): panel con acceso a torneos, partidos y tabla de posiciones. Desde ahí se ve el CRUD completo de torneos (`/torneos`) y partidos (`/partidos`): crear, consultar, editar y eliminar.

## Arquitectura MVC

- **Modelo:** `src/main/java/com/cdgm/futsal/models/` (entidades, modelos con su SQL y `ConsultasModelo`)
- **Vista:** `src/main/webapp/WEB-INF/views/` (JSP)
- **Controlador:** `src/main/java/com/cdgm/futsal/controllers/` (servlets de página y `controllers/api/` para la API JSON)

Otras capas: `services/` (autenticación, recuperación, validación, permisos), `config/` (conexión JDBC con `PreparedStatement`), `exceptions/` y `filters/`.
