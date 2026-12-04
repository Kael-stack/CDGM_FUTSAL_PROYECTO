package com.cdgm.futsal.controllers.api;

import com.cdgm.futsal.exceptions.ErrorAplicacion;
import com.cdgm.futsal.exceptions.ErrorNoEncontrado;
import com.cdgm.futsal.services.PermisosService;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.regex.Pattern;

/**
 * ControladorBase  -  Paquete CONTROLLERS.API  ·  Taller 2
 * Clase padre de todos los servlets de la API. Hace dos trabajos:
 *
 * 1) MANEJO CENTRAL DE EXCEPCIONES (un solo try/catch para toda la API):
 *      ErrorAplicacion (y sus hijas) -> su código HTTP (400, 401, 403, 404, 409, 503)
 *      cualquier otra excepción      -> 500 + registro en el log de Tomcat
 *    Los controladores solo hacen "throw new ErrorNoEncontrado(...)".
 *
 * 2) ENRUTAMIENTO CRUD leyendo getPathInfo():
 *      GET    /api/equipos     -> listar          POST   /api/equipos     -> crear
 *      GET    /api/equipos/7   -> consultar(7)    PUT    /api/equipos/7   -> actualizar(7)
 *                                                 DELETE /api/equipos/7   -> eliminar(7)
 *    POST, PUT y DELETE revisan el permiso del rol (PermisosService).
 *    FiltroSesion ya se ejecutó antes: aquí siempre hay un usuario con sesión.
 */
public abstract class ControladorBase extends HttpServlet {

    private static final Logger registro = Logger.getLogger("cdgm-futsal");
    private static final Pattern PATRON_ID = Pattern.compile("\\d{1,9}");

    /** Tomcat llama a service() en CADA petición: aquí está el try/catch central. */
    @Override
    protected void service(HttpServletRequest peticion, HttpServletResponse respuesta) throws IOException {
        try {
            procesarPeticion(peticion, respuesta);
        } catch (ErrorAplicacion errorAplicacion) {                  // nuestras excepciones
            Object datos = errorAplicacion.getErrores().isEmpty()
                    ? null : Map.of("errores", errorAplicacion.getErrores());
            RespuestaJson.responder(respuesta, false, errorAplicacion.getMensaje(), datos,
                    errorAplicacion.getCodigoEstado());
        } catch (Exception errorInterno) {                           // lo inesperado: 500
            registro.log(Level.SEVERE, "Error no controlado", errorInterno);
            RespuestaJson.responder(respuesta, false, "Ocurrió un error interno. Intente más tarde.", null, 500);
        }
    }

    /** Enrutamiento CRUD por defecto. Los servlets de solo consulta lo reemplazan. */
    protected void procesarPeticion(HttpServletRequest peticion, HttpServletResponse respuesta)
            throws SQLException, IOException {
        Integer id = obtenerId(peticion);                      // null = la colección completa
        String metodoHttp = peticion.getMethod();
        if (soloLectura() && !"GET".equals(metodoHttp)) {     // catálogos: solo GET
            responderMetodoNoPermitido(respuesta);
            return;
        }

        if (id == null && "GET".equals(metodoHttp)) {
            listar(peticion, respuesta);
        } else if (id == null && "POST".equals(metodoHttp)) {
            exigirPermiso(peticion);
            crear(peticion, respuesta);
        } else if (id != null && "GET".equals(metodoHttp)) {
            consultar(peticion, respuesta, id);
        } else if (id != null && "PUT".equals(metodoHttp)) {
            exigirPermiso(peticion);
            actualizar(peticion, respuesta, id);
        } else if (id != null && "DELETE".equals(metodoHttp)) {
            exigirPermiso(peticion);
            eliminar(peticion, respuesta, id);
        } else {
            responderMetodoNoPermitido(respuesta);
        }
    }

    /** /api/equipos -> null    /api/equipos/7 -> 7    /api/equipos/abc -> 404 */
    protected Integer obtenerId(HttpServletRequest peticion) {
        String rutaExtra = peticion.getPathInfo();
        if (rutaExtra == null || rutaExtra.equals("/")) {
            return null;
        }
        String llave = rutaExtra.substring(1);
        if (!PATRON_ID.matcher(llave).matches()) {
            throw new ErrorNoEncontrado("Recurso no encontrado.");
        }
        return Integer.valueOf(llave);
    }

    /** true = catálogo de solo consulta (usuarios, equipos, canchas, árbitros): POST, PUT y DELETE -> 405. */
    protected boolean soloLectura() {
        return false;
    }

    /** Nombre del módulo para los permisos ("equipos", "partidos"...). */
    protected abstract String modulo();

    // --- Acciones CRUD: cada controlador sobrescribe las que usa ---
    protected void listar(HttpServletRequest peticion, HttpServletResponse respuesta) throws SQLException, IOException {
        responderMetodoNoPermitido(respuesta);
    }

    protected void consultar(HttpServletRequest peticion, HttpServletResponse respuesta, int id)
            throws SQLException, IOException {
        responderMetodoNoPermitido(respuesta);
    }

    protected void crear(HttpServletRequest peticion, HttpServletResponse respuesta) throws SQLException, IOException {
        responderMetodoNoPermitido(respuesta);
    }

    protected void actualizar(HttpServletRequest peticion, HttpServletResponse respuesta, int id)
            throws SQLException, IOException {
        responderMetodoNoPermitido(respuesta);
    }

    protected void eliminar(HttpServletRequest peticion, HttpServletResponse respuesta, int id)
            throws SQLException, IOException {
        responderMetodoNoPermitido(respuesta);
    }

    // --- Utilidades para los controladores hijos ---
    protected void responderMetodoNoPermitido(HttpServletResponse respuesta) throws IOException {
        RespuestaJson.responder(respuesta, false, "Método no permitido para esta ruta.", null, 405);
    }

    /** Rol de quien inició sesión ("Administrador", "Organizador"...). Lo guardó LoginServlet. */
    protected String obtenerRol(HttpServletRequest peticion) {
        HttpSession sesion = peticion.getSession(false);
        return sesion == null ? "" : String.valueOf(sesion.getAttribute("usuarioRol"));
    }

    protected int obtenerIdUsuario(HttpServletRequest peticion) {
        HttpSession sesion = peticion.getSession(false);
        return sesion == null ? 0 : (Integer) sesion.getAttribute("usuarioId");
    }

    /** Autorización por rol: si no puede modificar este módulo -> 403. */
    protected void exigirPermiso(HttpServletRequest peticion) {
        PermisosService.exigirPermiso(obtenerRol(peticion), modulo());
    }
}
