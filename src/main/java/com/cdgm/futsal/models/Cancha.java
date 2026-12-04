package com.cdgm.futsal.models;

import java.util.Map;

/**
 * Cancha  -  Paquete MODELS (entidad)  ·  Taller 2
 * Una fila de "canchas".
 * Los atributos se llaman como las columnas en camelCase (nom_equipo -> nomEquipo).
 */
public class Cancha extends EntidadBase {

    private Integer idCancha;
    private String nomCancha;
    private String direccionCancha;
    private Integer capacidad;
    private String tipoSuperficie;
    private String horario;
    private String estadoCancha;

    /** Fila de MySQL o datos del formulario -> Cancha. */
    public static Cancha desdeMapa(Map<String, Object> datos) {
        return crearDesdeMapa(Cancha.class, datos);
    }

    public Integer getIdCancha() { return idCancha; }
    public String getNomCancha() { return nomCancha; }
    public String getDireccionCancha() { return direccionCancha; }
    public Integer getCapacidad() { return capacidad; }
    public String getTipoSuperficie() { return tipoSuperficie; }
    public String getHorario() { return horario; }
    public String getEstadoCancha() { return estadoCancha; }
}
