package com.cdgm.futsal.exceptions;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * TraductorErroresBd  -  Paquete EXCEPTIONS  ·  Taller 2
 * Convierte los errores de MySQL en NUESTRAS excepciones con un mensaje claro.
 * Así la base de datos es la que garantiza las reglas (UNIQUE, FOREIGN KEY,
 * CHECK del script cdgm_futsal.sql) y el usuario ve un texto entendible.
 *
 *   1062  llave UNIQUE repetida            -> ErrorRegistroDuplicado  (409)
 *   1451  otra tabla depende del registro  -> ErrorRegistroEnUso      (409)
 *   1452  apunta a un registro inexistente -> ErrorReferenciaInvalida (409)
 *   3819  no cumple un CHECK               -> ErrorValidacion         (400)
 *   1406, 1264, 1265, 1366  dato inválido  -> ErrorValidacion         (400)
 *   sin conexión / clave incorrecta        -> ErrorBaseDatos          (503)
 * El mensaje se elige con el NOMBRE de la restricción que viene en el error.
 */
public final class TraductorErroresBd {

    private static final Logger registro = Logger.getLogger("cdgm-futsal");
    private static final Pattern PATRON_LLAVE_UNICA = Pattern.compile("for key '(?:[^'.]+\\.)?([^']+)'");
    private static final Pattern PATRON_RESTRICCION = Pattern.compile("CONSTRAINT `([^`]+)`");
    private static final Pattern PATRON_CHECK = Pattern.compile("[Cc]heck constraint '([^']+)'");

    /** 1062: valores repetidos. */
    private static final Map<String, String> DUPLICADOS = Map.ofEntries(
            Map.entry("uq_usuarios_correo", "Ya existe un usuario con ese correo."),
            Map.entry("uq_canchas_nombre", "Ya existe una cancha con ese nombre."),
            Map.entry("uq_equipos_nombre", "Ya existe un equipo con ese nombre."),
            Map.entry("uq_jugadores_documento", "Ya existe un jugador con ese documento."),
            Map.entry("uq_jugadores_dorsal_equipo", "Ese número de dorsal ya está usado en el equipo."),
            Map.entry("uq_arbitros_documento", "Ya existe un árbitro con ese documento."),
            Map.entry("uq_torneos_nombre", "Ya existe un torneo con ese nombre."),
            Map.entry("uq_inscripciones_equipo_torneo", "Ese equipo ya está inscrito en ese torneo."),
            Map.entry("uq_pagos_comprobante", "Ya existe un pago con ese número de comprobante."));

    /** 1451: no se puede borrar porque otra tabla lo usa (el nombre es la FK de la tabla HIJA). */
    private static final Map<String, String> EN_USO = Map.ofEntries(
            Map.entry("fk_usuarios_rol", "el rol tiene usuarios asignados"),
            Map.entry("fk_pagos_inscripcion", "tiene pagos registrados"),
            Map.entry("fk_partidos_local", "el equipo tiene partidos registrados"),
            Map.entry("fk_partidos_visitante", "el equipo tiene partidos registrados"));

    /** 1452: el id enviado no existe en la tabla PADRE. */
    private static final Map<String, String> REFERENCIAS = Map.ofEntries(
            Map.entry("fk_usuarios_rol", "El rol seleccionado no existe."),
            Map.entry("fk_equipos_delegado", "El delegado seleccionado no existe."),
            Map.entry("fk_equipos_sede", "La cancha sede seleccionada no existe."),
            Map.entry("fk_jugadores_equipo", "El equipo seleccionado no existe."),
            Map.entry("fk_torneos_organizador", "El organizador seleccionado no existe."),
            Map.entry("fk_inscripciones_equipo", "El equipo seleccionado no existe."),
            Map.entry("fk_inscripciones_torneo", "El torneo seleccionado no existe."),
            Map.entry("fk_inscripciones_delegado", "El delegado seleccionado no existe."),
            Map.entry("fk_pagos_inscripcion", "La inscripción seleccionada no existe."),
            Map.entry("fk_partidos_torneo", "El torneo seleccionado no existe."),
            Map.entry("fk_partidos_local", "El equipo local seleccionado no existe."),
            Map.entry("fk_partidos_visitante", "El equipo visitante seleccionado no existe."),
            Map.entry("fk_partidos_cancha", "La cancha seleccionada no existe."),
            Map.entry("fk_partidos_arbitro", "El árbitro seleccionado no existe."),
            Map.entry("fk_goles_partido", "El partido seleccionado no existe."),
            Map.entry("fk_goles_jugador", "El jugador seleccionado no existe."),
            Map.entry("fk_goles_equipo", "El equipo seleccionado no existe."),
            Map.entry("fk_tarjetas_partido", "El partido seleccionado no existe."),
            Map.entry("fk_tarjetas_jugador", "El jugador seleccionado no existe."),
            Map.entry("fk_tarjetas_equipo", "El equipo seleccionado no existe."));

    /** 3819: reglas CHECK. */
    private static final Map<String, String> CHECKS = Map.ofEntries(
            Map.entry("chk_jugadores_dorsal", "El dorsal debe estar entre 1 y 99."),
            Map.entry("chk_torneos_fechas", "La fecha de fin no puede ser anterior a la de inicio."),
            Map.entry("chk_torneos_cupo", "El cupo máximo debe ser de al menos 2 equipos."),
            Map.entry("chk_pagos_monto", "El monto del pago debe ser mayor que cero."),
            Map.entry("chk_partidos_equipos", "El equipo local y el visitante deben ser diferentes."),
            Map.entry("chk_goles_minuto", "El minuto debe estar entre 0 y 60."),
            Map.entry("chk_tarjetas_minuto", "El minuto debe estar entre 0 y 60."));

    private TraductorErroresBd() {
    }

    /** Devuelve la excepción PROPIA que corresponde; si ya es nuestra la deja pasar. */
    public static RuntimeException traducir(SQLException errorSql) {
        String texto = errorSql.getMessage() == null ? "" : errorSql.getMessage();
        String estadoSql = errorSql.getSQLState() == null ? "" : errorSql.getSQLState();

        switch (errorSql.getErrorCode()) {
            case 1062:
                return new ErrorRegistroDuplicado(buscar(DUPLICADOS, PATRON_LLAVE_UNICA, texto,
                        "Ya existe un registro con esos datos."), errorSql);
            case 1451:
                return new ErrorRegistroEnUso("No se puede eliminar porque "
                        + buscar(EN_USO, PATRON_RESTRICCION, texto, "otros registros dependen de él")
                        + ". Puede cambiar su estado a Inactivo.", errorSql);
            case 1452:
                return new ErrorReferenciaInvalida(buscar(REFERENCIAS, PATRON_RESTRICCION, texto,
                        "Uno de los registros seleccionados no existe."), errorSql);
            case 3819:
                return new ErrorValidacion(List.of(buscar(CHECKS, PATRON_CHECK, texto,
                        "Los datos no cumplen las reglas de la base de datos.")));
            case 1406:
                return new ErrorValidacion(List.of("Uno de los textos es demasiado largo."));
            case 1264, 1265, 1366:
                return new ErrorValidacion(List.of("Uno de los datos tiene un valor no permitido."));
            case 1045, 1049:
                return new ErrorBaseDatos("No se pudo entrar a la base de datos: revise BD_USUARIO, BD_CLAVE "
                        + "y BD_NOMBRE en configuracion.properties.", errorSql);
            default:
                if (estadoSql.startsWith("08")) {           // familia 08 = problemas de conexión
                    return new ErrorBaseDatos("No hay conexión con la base de datos. Verifique que MySQL "
                            + "esté encendido.", errorSql);
                }
                registro.log(Level.SEVERE, "Error SQL no esperado", errorSql);   // queda en el log de Tomcat
                return new ErrorBaseDatos("Ocurrió un error en la base de datos. Intente más tarde.", errorSql);
        }
    }

    private static String buscar(Map<String, String> mensajes, Pattern patron, String texto, String porDefecto) {
        Matcher coincidencia = patron.matcher(texto);
        if (coincidencia.find()) {
            return mensajes.getOrDefault(coincidencia.group(1), porDefecto);
        }
        return porDefecto;
    }
}
