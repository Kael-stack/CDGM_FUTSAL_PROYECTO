package com.cdgm.futsal.models;

import java.time.LocalDateTime;
import java.util.Map;

/**
 * Usuario  -  Paquete MODELS (entidad)  ·  Taller 2
 * Una fila de "usuarios". NUNCA incluye la contraseña ni el salt (no viajan al navegador).
 * Los atributos se llaman como las columnas en camelCase (nom_equipo -> nomEquipo).
 */
public class Usuario extends EntidadBase {

    private Integer idUsuario;
    private String nomUsuario;
    private String correoUsuario;
    private String documento;
    private String telefono;
    private Integer idRol;
    private String nomRol;   // rol (JOIN con roles)
    private String estadoUsuario;
    private LocalDateTime fechaRegistro;
    private LocalDateTime ultimoAcceso;

    /** Fila de MySQL o datos del formulario -> Usuario. */
    public static Usuario desdeMapa(Map<String, Object> datos) {
        return crearDesdeMapa(Usuario.class, datos);
    }

    public Integer getIdUsuario() { return idUsuario; }
    public String getNomUsuario() { return nomUsuario; }
    public String getCorreoUsuario() { return correoUsuario; }
    public String getDocumento() { return documento; }
    public String getTelefono() { return telefono; }
    public Integer getIdRol() { return idRol; }
    public String getNomRol() { return nomRol; }
    public String getEstadoUsuario() { return estadoUsuario; }
    public LocalDateTime getFechaRegistro() { return fechaRegistro; }
    public LocalDateTime getUltimoAcceso() { return ultimoAcceso; }
}
