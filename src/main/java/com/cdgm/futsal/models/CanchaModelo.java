package com.cdgm.futsal.models;

import java.sql.SQLException;

/** CanchaModelo  -  Paquete MODELS (acceso a datos de "canchas")  ·  Taller 2 */
public class CanchaModelo extends CrudModelo<Cancha> {

    public CanchaModelo() {
        super(Cancha::desdeMapa);
    }

    @Override
    protected String consultaBase() {
        return "SELECT c.id_cancha, c.nom_cancha, c.direccion_cancha, c.capacidad, c.tipo_superficie, "
                + "c.horario, c.estado_cancha FROM canchas c";
    }

    @Override protected String columnaLlaveConsulta() { return "c.id_cancha"; }
    @Override protected String ordenListado() { return "c.nom_cancha"; }
    @Override protected String tabla() { return "canchas"; }
    @Override protected String llavePrimaria() { return "id_cancha"; }

    @Override
    public int insertar(Cancha c) throws SQLException {
        return insertarYObtenerId("INSERT INTO canchas (nom_cancha, direccion_cancha, capacidad, tipo_superficie, "
                        + "horario, estado_cancha) VALUES (?, ?, ?, ?, ?, ?)",
                c.getNomCancha(), c.getDireccionCancha(), c.getCapacidad(), c.getTipoSuperficie(),
                c.getHorario(), c.getEstadoCancha());
    }

    @Override
    public int actualizar(Cancha c) throws SQLException {
        return ejecutarComando("UPDATE canchas SET nom_cancha = ?, direccion_cancha = ?, capacidad = ?, "
                        + "tipo_superficie = ?, horario = ?, estado_cancha = ? WHERE id_cancha = ?",
                c.getNomCancha(), c.getDireccionCancha(), c.getCapacidad(), c.getTipoSuperficie(),
                c.getHorario(), c.getEstadoCancha(), c.getIdCancha());
    }
}
