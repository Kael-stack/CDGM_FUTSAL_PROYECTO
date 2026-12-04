package com.cdgm.futsal.models;

import java.time.LocalDateTime;
import java.util.Map;

/**
 * Equipo  -  Paquete MODELS (entidad)  ·  Taller 2
 * Una fila de "equipos" con el nombre del delegado, la sede y cuántos jugadores tiene.
 * Los atributos se llaman como las columnas en camelCase (nom_equipo -> nomEquipo).
 */
public class Equipo extends EntidadBase {

    private Integer idEquipo;
    private String nomEquipo;
    private Integer idDelegado;
    private String nomDelegado;   // JOIN con usuarios
    private Integer idCanchaSede;
    private String nomCanchaSede;   // JOIN con canchas
    private String categoria;
    private String colorUniforme;
    private String descripcion;
    private String estadoEquipo;
    private LocalDateTime fechaCreacion;
    private Integer totalJugadores;   // subconsulta COUNT

    /** Fila de MySQL o datos del formulario -> Equipo. */
    public static Equipo desdeMapa(Map<String, Object> datos) {
        return crearDesdeMapa(Equipo.class, datos);
    }

    public Integer getIdEquipo() { return idEquipo; }
    public String getNomEquipo() { return nomEquipo; }
    public Integer getIdDelegado() { return idDelegado; }
    public String getNomDelegado() { return nomDelegado; }
    public Integer getIdCanchaSede() { return idCanchaSede; }
    public String getNomCanchaSede() { return nomCanchaSede; }
    public String getCategoria() { return categoria; }
    public String getColorUniforme() { return colorUniforme; }
    public String getDescripcion() { return descripcion; }
    public String getEstadoEquipo() { return estadoEquipo; }
    public LocalDateTime getFechaCreacion() { return fechaCreacion; }
    public Integer getTotalJugadores() { return totalJugadores; }
}
