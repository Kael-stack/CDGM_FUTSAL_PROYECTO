package com.cdgm.futsal.models;

import java.sql.SQLException;

/** EquipoModelo  -  Paquete MODELS (acceso a datos de "equipos")  ·  Taller 2 */
public class EquipoModelo extends CrudModelo<Equipo> {

    public EquipoModelo() {
        super(Equipo::desdeMapa);
    }

    @Override
    protected String consultaBase() {
        return "SELECT e.id_equipo, e.nom_equipo, e.id_delegado, u.nom_usuario AS nom_delegado, "
                + "e.id_cancha_sede, c.nom_cancha AS nom_cancha_sede, e.categoria, e.color_uniforme, "
                + "e.descripcion, e.estado_equipo, e.fecha_creacion, "
                + "(SELECT COUNT(*) FROM jugadores j WHERE j.id_equipo = e.id_equipo) AS total_jugadores "
                + "FROM equipos e "
                + "LEFT JOIN usuarios u ON u.id_usuario = e.id_delegado "
                + "LEFT JOIN canchas c ON c.id_cancha = e.id_cancha_sede";
    }

    @Override protected String columnaLlaveConsulta() { return "e.id_equipo"; }
    @Override protected String ordenListado() { return "e.nom_equipo"; }
    @Override protected String tabla() { return "equipos"; }
    @Override protected String llavePrimaria() { return "id_equipo"; }

    @Override
    public int insertar(Equipo e) throws SQLException {
        return insertarYObtenerId("INSERT INTO equipos (nom_equipo, id_delegado, id_cancha_sede, categoria, "
                        + "color_uniforme, descripcion, estado_equipo) VALUES (?, ?, ?, ?, ?, ?, ?)",
                e.getNomEquipo(), e.getIdDelegado(), e.getIdCanchaSede(), e.getCategoria(),
                e.getColorUniforme(), e.getDescripcion(), e.getEstadoEquipo());
    }

    @Override
    public int actualizar(Equipo e) throws SQLException {
        return ejecutarComando("UPDATE equipos SET nom_equipo = ?, id_delegado = ?, id_cancha_sede = ?, "
                        + "categoria = ?, color_uniforme = ?, descripcion = ?, estado_equipo = ? WHERE id_equipo = ?",
                e.getNomEquipo(), e.getIdDelegado(), e.getIdCanchaSede(), e.getCategoria(),
                e.getColorUniforme(), e.getDescripcion(), e.getEstadoEquipo(), e.getIdEquipo());
    }
}
