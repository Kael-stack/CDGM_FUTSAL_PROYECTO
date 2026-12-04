package com.cdgm.futsal.models;

import com.cdgm.futsal.config.ConexionBd;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;
import java.util.function.Function;

/**
 * CrudModelo  -  Paquete MODELS  ·  Taller 2
 * Clase PADRE de los 11 modelos. Hace lo que todos repiten igual:
 *     listar()          SELECT ... ORDER BY ...
 *     buscarPorId(id)   SELECT ... WHERE llave = ?
 *     eliminar(id)      DELETE FROM tabla WHERE llave = ?
 * Cada modelo hijo escribe su propio SELECT (con sus JOIN), su INSERT y su UPDATE.
 *
 * @param <T> la entidad que maneja (Equipo, Partido...)
 */
public abstract class CrudModelo<T extends EntidadBase> extends ConexionBd {

    private final Function<Map<String, Object>, T> convertidor;

    protected CrudModelo(Function<Map<String, Object>, T> convertidor) {
        this.convertidor = convertidor;   // por ejemplo Equipo::desdeMapa
    }

    /** SELECT ... FROM ... JOIN ...  (sin WHERE ni ORDER BY). */
    protected abstract String consultaBase();

    /** Columna llave dentro de la consulta base, con su alias: "e.id_equipo". */
    protected abstract String columnaLlaveConsulta();

    /** Orden del listado: "e.nom_equipo". */
    protected abstract String ordenListado();

    /** Tabla y llave para el DELETE: "equipos", "id_equipo". */
    protected abstract String tabla();

    protected abstract String llavePrimaria();

    /** INSERT: devuelve el id que asignó MySQL (AUTO_INCREMENT). */
    public abstract int insertar(T entidad) throws SQLException;

    /** UPDATE: devuelve cuántas filas cambiaron. */
    public abstract int actualizar(T entidad) throws SQLException;

    public List<T> listar() throws SQLException {
        return ejecutarConsulta(consultaBase() + " ORDER BY " + ordenListado())
                .stream().map(convertidor).toList();
    }

    public T buscarPorId(int id) throws SQLException {
        List<Map<String, Object>> filas = ejecutarConsulta(
                consultaBase() + " WHERE " + columnaLlaveConsulta() + " = ?", id);
        return filas.isEmpty() ? null : convertidor.apply(filas.get(0));
    }

    /** Si otra tabla depende del registro, MySQL lo impide y llega ErrorRegistroEnUso (409). */
    public boolean eliminar(int id) throws SQLException {
        return ejecutarComando("DELETE FROM " + tabla() + " WHERE " + llavePrimaria() + " = ?", id) == 1;
    }
}
