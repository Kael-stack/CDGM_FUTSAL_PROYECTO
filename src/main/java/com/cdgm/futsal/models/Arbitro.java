package com.cdgm.futsal.models;

import java.util.Map;

/**
 * Arbitro  -  Paquete MODELS (entidad)  ·  Taller 2
 * Una fila de "arbitros" con los partidos que ha dirigido.
 * Los atributos se llaman como las columnas en camelCase (nom_equipo -> nomEquipo).
 */
public class Arbitro extends EntidadBase {

    private Integer idArbitro;
    private Integer idUsuario;
    private String nomArbitro;
    private String documento;
    private String correoArbitro;
    private String telefono;
    private String nivel;
    private String licencia;
    private String estadoArbitro;
    private Integer partidosDirigidos;   // subconsulta COUNT

    /** Fila de MySQL o datos del formulario -> Arbitro. */
    public static Arbitro desdeMapa(Map<String, Object> datos) {
        return crearDesdeMapa(Arbitro.class, datos);
    }

    public Integer getIdArbitro() { return idArbitro; }
    public Integer getIdUsuario() { return idUsuario; }
    public String getNomArbitro() { return nomArbitro; }
    public String getDocumento() { return documento; }
    public String getCorreoArbitro() { return correoArbitro; }
    public String getTelefono() { return telefono; }
    public String getNivel() { return nivel; }
    public String getLicencia() { return licencia; }
    public String getEstadoArbitro() { return estadoArbitro; }
    public Integer getPartidosDirigidos() { return partidosDirigidos; }
}
