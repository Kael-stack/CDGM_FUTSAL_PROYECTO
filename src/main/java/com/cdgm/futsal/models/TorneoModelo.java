package com.cdgm.futsal.models;

import java.sql.SQLException;

/** TorneoModelo  -  Paquete MODELS (acceso a datos de "torneos")  ·  Taller 2 */
public class TorneoModelo extends CrudModelo<Torneo> {

    public TorneoModelo() {
        super(Torneo::desdeMapa);
    }

    @Override
    protected String consultaBase() {
        return "SELECT t.id_torneo, t.nom_torneo, t.id_organizador, u.nom_usuario AS nom_organizador, "
                + "t.formato_torneo, t.fecha_inicio, t.fecha_fin, t.cupo_maximo, t.estado_torneo, t.reglamento, "
                + "(SELECT COUNT(*) FROM inscripciones i WHERE i.id_torneo = t.id_torneo "
                + "AND i.estado_inscripcion = 'Aprobada') AS total_inscritos "
                + "FROM torneos t LEFT JOIN usuarios u ON u.id_usuario = t.id_organizador";
    }

    @Override protected String columnaLlaveConsulta() { return "t.id_torneo"; }
    @Override protected String ordenListado() { return "t.fecha_inicio DESC, t.nom_torneo"; }
    @Override protected String tabla() { return "torneos"; }
    @Override protected String llavePrimaria() { return "id_torneo"; }

    @Override
    public int insertar(Torneo t) throws SQLException {
        return insertarYObtenerId("INSERT INTO torneos (nom_torneo, id_organizador, formato_torneo, fecha_inicio, "
                        + "fecha_fin, cupo_maximo, estado_torneo, reglamento) VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
                t.getNomTorneo(), t.getIdOrganizador(), t.getFormatoTorneo(), t.getFechaInicio(),
                t.getFechaFin(), t.getCupoMaximo(), t.getEstadoTorneo(), t.getReglamento());
    }

    @Override
    public int actualizar(Torneo t) throws SQLException {
        return ejecutarComando("UPDATE torneos SET nom_torneo = ?, id_organizador = ?, formato_torneo = ?, "
                        + "fecha_inicio = ?, fecha_fin = ?, cupo_maximo = ?, estado_torneo = ?, reglamento = ? "
                        + "WHERE id_torneo = ?",
                t.getNomTorneo(), t.getIdOrganizador(), t.getFormatoTorneo(), t.getFechaInicio(),
                t.getFechaFin(), t.getCupoMaximo(), t.getEstadoTorneo(), t.getReglamento(), t.getIdTorneo());
    }
}
