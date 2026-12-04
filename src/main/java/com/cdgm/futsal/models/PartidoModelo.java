package com.cdgm.futsal.models;

import java.sql.SQLException;

/** PartidoModelo  -  Paquete MODELS (acceso a datos de "partidos")  ·  Taller 2 */
public class PartidoModelo extends CrudModelo<Partido> {

    public PartidoModelo() {
        super(Partido::desdeMapa);
    }

    @Override
    protected String consultaBase() {
        return "SELECT p.id_partido, p.id_torneo, t.nom_torneo, p.id_equipo_local, el.nom_equipo AS nom_equipo_local, "
                + "p.id_equipo_visitante, ev.nom_equipo AS nom_equipo_visitante, p.fecha_partido, p.hora_partido, "
                + "p.id_cancha, c.nom_cancha, p.id_arbitro, a.nom_arbitro, p.goles_local, p.goles_visitante, "
                + "p.estado_partido "
                + "FROM partidos p "
                + "JOIN torneos t ON t.id_torneo = p.id_torneo "
                + "JOIN equipos el ON el.id_equipo = p.id_equipo_local "
                + "JOIN equipos ev ON ev.id_equipo = p.id_equipo_visitante "
                + "LEFT JOIN canchas c ON c.id_cancha = p.id_cancha "
                + "LEFT JOIN arbitros a ON a.id_arbitro = p.id_arbitro";
    }

    @Override protected String columnaLlaveConsulta() { return "p.id_partido"; }
    @Override protected String ordenListado() { return "p.fecha_partido DESC, p.hora_partido DESC"; }
    @Override protected String tabla() { return "partidos"; }
    @Override protected String llavePrimaria() { return "id_partido"; }

    @Override
    public int insertar(Partido p) throws SQLException {
        return insertarYObtenerId("INSERT INTO partidos (id_torneo, id_equipo_local, id_equipo_visitante, fecha_partido, "
                        + "hora_partido, id_cancha, id_arbitro, goles_local, goles_visitante, estado_partido) "
                        + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                p.getIdTorneo(), p.getIdEquipoLocal(), p.getIdEquipoVisitante(), p.getFechaPartido(),
                p.getHoraPartido(), p.getIdCancha(), p.getIdArbitro(), p.getGolesLocal(), p.getGolesVisitante(),
                p.getEstadoPartido());
    }

    @Override
    public int actualizar(Partido p) throws SQLException {
        return ejecutarComando("UPDATE partidos SET id_torneo = ?, id_equipo_local = ?, id_equipo_visitante = ?, "
                        + "fecha_partido = ?, hora_partido = ?, id_cancha = ?, id_arbitro = ?, goles_local = ?, "
                        + "goles_visitante = ?, estado_partido = ? WHERE id_partido = ?",
                p.getIdTorneo(), p.getIdEquipoLocal(), p.getIdEquipoVisitante(), p.getFechaPartido(),
                p.getHoraPartido(), p.getIdCancha(), p.getIdArbitro(), p.getGolesLocal(), p.getGolesVisitante(),
                p.getEstadoPartido(), p.getIdPartido());
    }
}
