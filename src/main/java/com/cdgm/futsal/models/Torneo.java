package com.cdgm.futsal.models;

import java.time.LocalDate;
import java.util.Map;

/**
 * Torneo  -  Paquete MODELS (entidad)  ·  Taller 2
 * Una fila de "torneos" con el organizador y los equipos inscritos.
 * Los atributos se llaman como las columnas en camelCase (nom_equipo -> nomEquipo).
 */
public class Torneo extends EntidadBase {

    private Integer idTorneo;
    private String nomTorneo;
    private Integer idOrganizador;
    private String nomOrganizador;   // JOIN con usuarios
    private String formatoTorneo;
    private LocalDate fechaInicio;
    private LocalDate fechaFin;
    private Integer cupoMaximo;
    private String estadoTorneo;
    private String reglamento;
    private Integer totalInscritos;   // subconsulta COUNT

    /** Fila de MySQL o datos del formulario -> Torneo. */
    public static Torneo desdeMapa(Map<String, Object> datos) {
        return crearDesdeMapa(Torneo.class, datos);
    }

    public Integer getIdTorneo() { return idTorneo; }
    public String getNomTorneo() { return nomTorneo; }
    public Integer getIdOrganizador() { return idOrganizador; }
    public String getNomOrganizador() { return nomOrganizador; }
    public String getFormatoTorneo() { return formatoTorneo; }
    public LocalDate getFechaInicio() { return fechaInicio; }
    public LocalDate getFechaFin() { return fechaFin; }
    public Integer getCupoMaximo() { return cupoMaximo; }
    public String getEstadoTorneo() { return estadoTorneo; }
    public String getReglamento() { return reglamento; }
    public Integer getTotalInscritos() { return totalInscritos; }
}
