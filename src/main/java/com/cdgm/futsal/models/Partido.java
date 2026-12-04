package com.cdgm.futsal.models;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.Map;

/**
 * Partido  -  Paquete MODELS (entidad)  ·  Taller 2
 * Una fila de "partidos" con los nombres de torneo, equipos, cancha y árbitro.
 * Los atributos se llaman como las columnas en camelCase (nom_equipo -> nomEquipo).
 */
public class Partido extends EntidadBase {

    private Integer idPartido;
    private Integer idTorneo;
    private String nomTorneo;
    private Integer idEquipoLocal;
    private String nomEquipoLocal;
    private Integer idEquipoVisitante;
    private String nomEquipoVisitante;
    private LocalDate fechaPartido;
    private LocalTime horaPartido;
    private Integer idCancha;
    private String nomCancha;
    private Integer idArbitro;
    private String nomArbitro;
    private Integer golesLocal;
    private Integer golesVisitante;
    private String estadoPartido;

    /** Fila de MySQL o datos del formulario -> Partido. */
    public static Partido desdeMapa(Map<String, Object> datos) {
        return crearDesdeMapa(Partido.class, datos);
    }

    public Integer getIdPartido() { return idPartido; }
    public Integer getIdTorneo() { return idTorneo; }
    public String getNomTorneo() { return nomTorneo; }
    public Integer getIdEquipoLocal() { return idEquipoLocal; }
    public String getNomEquipoLocal() { return nomEquipoLocal; }
    public Integer getIdEquipoVisitante() { return idEquipoVisitante; }
    public String getNomEquipoVisitante() { return nomEquipoVisitante; }
    public LocalDate getFechaPartido() { return fechaPartido; }
    public LocalTime getHoraPartido() { return horaPartido; }
    public Integer getIdCancha() { return idCancha; }
    public String getNomCancha() { return nomCancha; }
    public Integer getIdArbitro() { return idArbitro; }
    public String getNomArbitro() { return nomArbitro; }
    public Integer getGolesLocal() { return golesLocal; }
    public Integer getGolesVisitante() { return golesVisitante; }
    public String getEstadoPartido() { return estadoPartido; }
}
