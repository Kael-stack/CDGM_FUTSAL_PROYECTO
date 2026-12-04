package com.cdgm.futsal.controllers.api;

import com.cdgm.futsal.exceptions.ErrorNoEncontrado;
import com.cdgm.futsal.exceptions.ErrorValidacion;
import com.cdgm.futsal.models.CrudModelo;
import com.cdgm.futsal.models.EntidadBase;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

/**
 * ControladorCrud  -  Paquete CONTROLLERS.API  ·  Taller 2
 * Las 5 acciones CRUD escritas UNA sola vez para los 11 módulos:
 *     listar -> consultar -> crear (valida + inserta) -> actualizar -> eliminar
 * Cada servlet hijo solo dice: qué modelo usa, cómo se valida su formulario,
 * cómo se llama la llave ("idEquipo") y, si las tiene, sus reglas extra.
 *
 * @param <T> la entidad del módulo
 */
public abstract class ControladorCrud<T extends EntidadBase> extends ControladorBase {

    /** Modelo (acceso a datos) del módulo. */
    protected abstract CrudModelo<T> crearModelo();

    /** Valida el formulario y deja los datos limpios. esNuevo = true al crear. */
    protected abstract List<String> validar(Map<String, Object> datos, boolean esNuevo);

    /** Datos limpios -> entidad. */
    protected abstract T convertir(Map<String, Object> datos);

    /** Nombre del atributo llave en el JSON: "idEquipo". */
    protected abstract String campoLlave();

    /** Para los mensajes: "Equipo", "Cancha"... */
    protected abstract String nombreSingular();

    /** true para "creada / actualizada / eliminada" (Cancha, Inscripción...). */
    protected boolean esFemenino() {
        return false;
    }

    /** Reglas de negocio que necesitan la base de datos (idActual = null al crear). */
    protected void verificarReglas(HttpServletRequest peticion, Map<String, Object> datos, Integer idActual)
            throws SQLException {
        // por defecto no hay reglas extra: los UNIQUE y FOREIGN KEY los revisa MySQL
    }

    /** INSERT. Usuarios lo cambia porque también guarda la contraseña. */
    protected int guardarNuevo(CrudModelo<T> modelo, T entidad, Map<String, Object> datos) throws SQLException {
        return modelo.insertar(entidad);
    }

    /** UPDATE. Usuarios lo cambia porque puede cambiar la contraseña. */
    protected void guardarCambios(CrudModelo<T> modelo, T entidad, Map<String, Object> datos) throws SQLException {
        modelo.actualizar(entidad);
    }

    protected String mensajeEliminado() {
        return nombreSingular() + (esFemenino() ? " eliminada." : " eliminado.");
    }

    protected T buscarOFallar(CrudModelo<T> modelo, int id) throws SQLException {
        T entidad = modelo.buscarPorId(id);
        if (entidad == null) {
            throw new ErrorNoEncontrado("No existe " + (esFemenino() ? "la " : "el ")
                    + nombreSingular().toLowerCase() + " con id " + id + ".");
        }
        return entidad;
    }

    @Override
    protected void listar(HttpServletRequest peticion, HttpServletResponse respuesta) throws SQLException, IOException {
        List<T> registros = crearModelo().listar();
        RespuestaJson.responder(respuesta, true, registros.size() + " registros encontrados.",
                registros.stream().map(EntidadBase::aMapa).toList(), 200);
    }

    @Override
    protected void consultar(HttpServletRequest peticion, HttpServletResponse respuesta, int id)
            throws SQLException, IOException {
        RespuestaJson.responder(respuesta, true, nombreSingular() + (esFemenino() ? " consultada." : " consultado."),
                buscarOFallar(crearModelo(), id).aMapa(), 200);
    }

    @Override
    protected void crear(HttpServletRequest peticion, HttpServletResponse respuesta) throws SQLException, IOException {
        Map<String, Object> datos = RespuestaJson.leerDatos(peticion);
        datos.remove(campoLlave());                         // el id lo asigna MySQL
        validarOFallar(datos, true);
        verificarReglas(peticion, datos, null);

        CrudModelo<T> modelo = crearModelo();
        int idNuevo = guardarNuevo(modelo, convertir(datos), datos);
        RespuestaJson.responder(respuesta, true, nombreSingular() + (esFemenino() ? " creada." : " creado."),
                Map.of(campoLlave(), idNuevo), 201);
    }

    @Override
    protected void actualizar(HttpServletRequest peticion, HttpServletResponse respuesta, int id)
            throws SQLException, IOException {
        CrudModelo<T> modelo = crearModelo();
        buscarOFallar(modelo, id);                           // 404 si no existe

        Map<String, Object> datos = RespuestaJson.leerDatos(peticion);
        validarOFallar(datos, false);
        datos.put(campoLlave(), id);                         // la llave sale de la URL, no del formulario
        verificarReglas(peticion, datos, id);

        guardarCambios(modelo, convertir(datos), datos);
        RespuestaJson.responder(respuesta, true,
                nombreSingular() + (esFemenino() ? " actualizada." : " actualizado."), null, 200);
    }

    @Override
    protected void eliminar(HttpServletRequest peticion, HttpServletResponse respuesta, int id)
            throws SQLException, IOException {
        CrudModelo<T> modelo = crearModelo();
        buscarOFallar(modelo, id);
        antesDeEliminar(peticion, id);
        modelo.eliminar(id);                                 // si está en uso: ErrorRegistroEnUso (409)
        RespuestaJson.responder(respuesta, true, mensajeEliminado(), null, 200);
    }

    /** Reglas antes de borrar (Usuarios impide desactivarse a sí mismo). */
    protected void antesDeEliminar(HttpServletRequest peticion, int id) {
        // por defecto nada
    }

    private void validarOFallar(Map<String, Object> datos, boolean esNuevo) {
        List<String> errores = validar(datos, esNuevo);
        if (!errores.isEmpty()) {
            throw new ErrorValidacion(errores);
        }
    }
}
