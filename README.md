# CDGM Futsal — Base Java (JSP + Servlet + Maven)

Proyecto Maven listo para abrir en VS Code, generado a partir de tus vistas HTML.
Sigue el mismo patrón MVC del OVA de Inversión Bancaria: **Modelo → Java POJO**,
**Vista → JSP**, **Control → Servlet**.

## Requisitos
- JDK 21
- Apache Maven
- Apache Tomcat 11 (usa `jakarta.*`, no `javax.*`)
- Extensiones de VS Code: *Extension Pack for Java*, *Community Server Connectors*, *Maven for Java*

## Qué se hizo con tus archivos
- Cada `.html` se convirtió en un `.jsp` dentro de `src/main/webapp/WEB-INF/views/`.
- El `<style>` interno de cada página se extrajo a su propio archivo en `src/main/webapp/css/`.
- Los logos que venían incrustados en base64 ahora apuntan a `src/main/webapp/img/logo.png` (tu archivo original).
- Todos los enlaces `href="algo.html"` y los `action="algo.html"` de los formularios
  se cambiaron por rutas de Servlet, por ejemplo `${pageContext.request.contextPath}/equipos`.
- `index.html` (la landing con Tailwind) se dejó como `index.jsp` en la raíz de `webapp/`
  y **conserva el Tailwind por CDN**, tal como pediste.

## Módulos de esta entrega
Esta versión contiene solo el login y estos módulos:

| Módulo | Pantalla | Qué hace |
|---|---|---|
| Organización de torneos | `/torneos` | CRUD completo: crear, consultar, editar, eliminar |
| Programación de partidos | `/partidos` | CRUD completo; aquí también se registra el resultado (goles local/visitante) |
| Tabla de posiciones | `/posiciones` | Consulta: se calcula sola con los partidos *Finalizados* (vista `v_tabla_posiciones`) |

También quedan el **login**, el **registro**, la **recuperación de contraseña**, el **cierre de sesión**, la **landing page** (`index.jsp`) y el **Panel**.
Usuarios, equipos, canchas y árbitros quedan solo como catálogos de consulta (`GET`), porque los formularios
de torneos y partidos los necesitan para sus listas desplegables.
La base de datos `cdgm_futsal.sql` se deja completa (todas las tablas) porque las llaves foráneas la necesitan.

### Cómo correrlo
1. Importa `database/cdgm_futsal.sql` en MySQL (Workbench: *File → Open SQL Script* → rayo ⚡). Crea la base desde cero.
2. Revisa `src/main/resources/configuracion.properties`: `BD_USUARIO` y `BD_CLAVE` de tu MySQL.
3. `mvn clean package` → `target/cdgm-futsal.war`.
4. VS Code → **Servers** → Tomcat 11 → *Add Deployment* → el `.war` → *Start Server* / *Publish Server (Full)*.
5. Abre `http://localhost:8080/cdgm-futsal/` → Iniciar sesión.

### Usuarios de prueba (contraseña de todos: `Futsal2026*`)
| Rol | Correo | En el dashboard |
|---|---|---|
| Administrador | carlos@correo.com | crea, edita y elimina torneos y partidos |
| Organizador | ana@correo.com | crea, edita y elimina torneos y partidos |
| Delegado | maria@correo.com | solo consulta |
| Jugador | luis@correo.com | solo consulta |
| Árbitro | sandra@correo.com | solo consulta |

En el login hay que elegir el botón del rol de la cuenta (si no coincide, el sistema lo indica).

### Arquitectura MVC (igual que el ejemplo del profesor)
```
Vista (JSP + JavaScript)  --fetch JSON-->  Controlador (Servlets /api/*)  -->  Modelo (*Modelo + ConexionBd)  -->  MySQL
```
- **config/**: `Configuracion` (lee configuracion.properties), `ConexionBd` (JDBC con PreparedStatement), `UsuarioActual` (para la auditoría).
- **exceptions/**: 10 excepciones propias (400, 401, 403, 404, 409, 503) y `TraductorErroresBd`, que convierte los errores de MySQL
  (UNIQUE, FOREIGN KEY, CHECK, sin conexión) en mensajes claros.
- **models/**: `EntidadBase` + 6 entidades, `CrudModelo` + 6 modelos con su SQL, `ConsultasModelo` (consultas de solo lectura).
- **services/**: `ValidadorDatos` (reglas de cada formulario), `PermisosService` (qué rol modifica qué), `AutenticacionService` (PBKDF2).
- **controllers/api/**: `ControladorBase` (try/catch central y rutas CRUD), `ControladorCrud` (las 5 acciones), un servlet por módulo
  y `ConsultasApiServlet`.
- **filters/**: `FiltroSesion` protege las páginas del dashboard y la API (sin sesión → login / 401).

### API (todas responden `{ "exito": ..., "mensaje": "...", "datos": ... }`)
`GET /api/{modulo}` · `GET /api/{modulo}/{id}` · `POST /api/{modulo}` · `PUT /api/{modulo}/{id}` · `DELETE /api/{modulo}/{id}`
con modulo = torneos, partidos (CRUD completo).
Catálogos de solo lectura (`GET`): `/api/usuarios`, `/api/equipos`, `/api/canchas`, `/api/arbitros`.
Consultas: `/api/consultas/sesion`, `/roles`, `/posiciones`, `/panel`.

### Reglas que valida el servidor
- Datos obligatorios, formatos (correo, documento, fechas, horas) y valores de las listas (los ENUM de la base de datos).
- Nombres, documentos, correos y comprobantes únicos; un dorsal no se repite en el mismo equipo.
- No se elimina lo que otros registros usan (por ejemplo, un equipo con partidos): se sugiere marcarlo Inactivo.
- Un partido no puede tener el mismo equipo como local y visitante.
- Las contraseñas se guardan con PBKDF2-SHA256 (120 000 iteraciones + salt).

## Estructura del proyecto
```
cdgm-futsal/
├── pom.xml
├── src/main/
│   ├── java/com/cdgm/futsal/
│   │   ├── config/        (Configuracion, ConexionBd, UsuarioActual)
│   │   ├── exceptions/    (10 excepciones + TraductorErroresBd)
│   │   ├── filters/       (FiltroSesion)
│   │   ├── models/        (EntidadBase, 6 entidades, CrudModelo, 6 modelos, ConsultasModelo)
│   │   ├── services/      (AutenticacionService, ValidadorDatos, LectorFormulario, PermisosService)
│   │   └── controllers/   (+ api/: ControladorBase, ControladorCrud, 6 servlets, ConsultasApiServlet)
│   │       ├── LoginServlet.java        (/login)      GET muestra form, POST valida credenciales
│   │       ├── LogoutServlet.java       (/logout)     invalida sesión y vuelve al index
│   │       ├── RegistroServlet.java     (/registro)   GET muestra form, POST registra e inicia sesión
│   │       ├── RecuperarServlet.java    (/recuperar)  GET muestra form, POST muestra mensaje
│   │       ├── DashboardServlet.java    (/dashboard)  
│   │       ├── TorneosServlet.java      (/torneos)     organización de torneos
│   │       ├── PartidosServlet.java     (/partidos)    programación de partidos
│   │       └── PosicionesServlet.java   (/posiciones)  tabla de posiciones
│   └── webapp/
│       ├── index.jsp                    (landing, Tailwind CDN)
│       ├── WEB-INF/
│       │   ├── web.xml
│       │   └── views/                   (todas las JSP, protegidas de acceso directo)
│       ├── css/                         (un .css por vista)
│       └── img/
│           └── logo.png
```

## Cómo correrlo
Ver la sección **Cómo correrlo** más arriba (primero hay que importar la base de datos).
