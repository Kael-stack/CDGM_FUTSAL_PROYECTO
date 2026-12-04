package com.cdgm.futsal.models;

import com.cdgm.futsal.config.ConexionBd;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

/**
 * ConsultasModelo  -  Paquete MODELS (solo lectura)  ·  Taller 2
 * Consultas que NO son CRUD: tabla de posiciones
 * y el resumen del panel principal. Usa las VISTAS del script cdgm_futsal.sql.
 * Los alias van en camelCase porque el resultado viaja directo al JSON.
 */
public class ConsultasModelo extends ConexionBd {

    /** v_tabla_posiciones: una fila por equipo y torneo (solo partidos Finalizados). */
    public List<Map<String, Object>> posiciones() throws SQLException {
        return ejecutarConsulta("SELECT id_torneo AS idTorneo, nom_torneo AS nomTorneo, id_equipo AS idEquipo, "
                + "nom_equipo AS nomEquipo, pj, g, e, p, gf, gc, dg, pts FROM v_tabla_posiciones "
                + "ORDER BY nom_torneo, pts DESC, dg DESC, gf DESC");
    }

    // ------------------------- Panel principal -------------------------

    public Map<String, Object> resumenPanel() throws SQLException {
        return ejecutarConsulta("SELECT "
                + "(SELECT COUNT(*) FROM torneos) AS totalTorneos, "
                + "(SELECT COUNT(*) FROM torneos WHERE estado_torneo = 'En curso') AS torneosEnCurso, "
                + "(SELECT COUNT(*) FROM partidos WHERE estado_partido IN ('Programado','En Vivo')) AS partidosProgramados, "
                + "(SELECT COUNT(*) FROM partidos WHERE estado_partido = 'Finalizado') AS partidosFinalizados").get(0);
    }

    public List<Map<String, Object>> proximosPartidos() throws SQLException {
        return ejecutarConsulta("SELECT id_partido AS idPartido, equipo_local AS equipoLocal, "
                + "equipo_visitante AS equipoVisitante, fecha_partido AS fechaPartido, hora_partido AS horaPartido, "
                + "nom_cancha AS nomCancha, nom_arbitro AS nomArbitro, estado_partido AS estadoPartido "
                + "FROM v_partidos WHERE estado_partido IN ('Programado','En Vivo') "
                + "ORDER BY fecha_partido, hora_partido LIMIT 5");
    }

}
