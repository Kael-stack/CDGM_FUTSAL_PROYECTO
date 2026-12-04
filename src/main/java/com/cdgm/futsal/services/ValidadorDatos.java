package com.cdgm.futsal.services;

import java.time.LocalDate;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * ValidadorDatos  -  Paquete SERVICES  ·  Taller 2
 * Reglas de CADA formulario del dashboard. Se valida en el servidor aunque la
 * vista ya valide en JavaScript: el navegador se puede saltar, el servidor no.
 * Cada método devuelve la lista de errores (vacía = todo bien) y deja los
 * datos limpios y con su tipo correcto para el modelo.
 *
 * Las listas cerradas son las mismas de los ENUM del script cdgm_futsal.sql.
 */
public final class ValidadorDatos {

    public static final Set<String> ESTADOS_ACTIVO = conjunto("Activo", "Inactivo");
    public static final Set<String> SUPERFICIES = conjunto("Sintética", "Parqué", "Cemento", "Madera");
    public static final Set<String> ESTADOS_CANCHA = conjunto("Disponible", "Ocupada", "Mantenimiento", "Inactiva");
    public static final Set<String> CATEGORIAS = conjunto("A", "B", "C");
    public static final Set<String> NIVELES_ARBITRO = conjunto("Local", "Regional", "Nacional");
    public static final Set<String> ESTADOS_ARBITRO = conjunto("Activo", "Suspendido", "Inactivo");
    public static final Set<String> FORMATOS_TORNEO = conjunto("Liga", "Eliminación directa", "Grupos + Eliminación");
    public static final Set<String> ESTADOS_TORNEO = conjunto("Planificado", "Inscripciones", "En curso", "Finalizado", "Cancelado");
    public static final Set<String> ESTADOS_PARTIDO = conjunto("Programado", "En Vivo", "Finalizado", "Suspendido", "Cancelado");

    public static final int CLAVE_MINIMA = 8;

    private ValidadorDatos() {
    }

    /** esNuevo = true al crear: la contraseña es obligatoria. Al editar es opcional (vacía = no cambia). */
    public static List<String> validarUsuario(Map<String, Object> datos, boolean esNuevo) {
        LectorFormulario campos = new LectorFormulario(datos);
        campos.texto("nomUsuario", "El nombre", 100, true);
        campos.correo("correoUsuario", "El correo", true);
        campos.documento("documento", "El documento", false);
        campos.telefono("telefono", "El teléfono");
        campos.id("idRol", "El rol", true);
        campos.opcion("estadoUsuario", "El estado", ESTADOS_ACTIVO, "Activo");
        Object clave = datos.get("clave");
        String textoClave = clave == null ? "" : String.valueOf(clave);
        if (esNuevo || !textoClave.isEmpty()) {
            if (textoClave.length() < CLAVE_MINIMA) {
                campos.agregarError("La contraseña debe tener mínimo " + CLAVE_MINIMA + " caracteres.");
            } else if (textoClave.length() > 72) {
                campos.agregarError("La contraseña admite máximo 72 caracteres.");
            }
        }
        return campos.errores();
    }

    public static List<String> validarCancha(Map<String, Object> datos) {
        LectorFormulario campos = new LectorFormulario(datos);
        campos.texto("nomCancha", "El nombre de la cancha", 100, true);
        campos.texto("direccionCancha", "La dirección", 200, true);
        campos.entero("capacidad", "La capacidad", 0, 100000, false);
        if (datos.get("capacidad") == null) {
            datos.put("capacidad", 0);
        }
        campos.opcion("tipoSuperficie", "La superficie", SUPERFICIES, null);
        campos.texto("horario", "El horario", 60, false);
        campos.opcion("estadoCancha", "El estado", ESTADOS_CANCHA, "Disponible");
        return campos.errores();
    }

    public static List<String> validarEquipo(Map<String, Object> datos) {
        LectorFormulario campos = new LectorFormulario(datos);
        campos.texto("nomEquipo", "El nombre del equipo", 100, true);
        campos.id("idDelegado", "El delegado", false);
        campos.id("idCanchaSede", "La sede", false);
        campos.opcion("categoria", "La categoría", CATEGORIAS, null);
        campos.texto("colorUniforme", "El color del uniforme", 50, false);
        campos.texto("descripcion", "La descripción", 1000, false);
        campos.opcion("estadoEquipo", "El estado", ESTADOS_ACTIVO, "Activo");
        return campos.errores();
    }

    public static List<String> validarArbitro(Map<String, Object> datos) {
        LectorFormulario campos = new LectorFormulario(datos);
        campos.texto("nomArbitro", "El nombre del árbitro", 100, true);
        campos.documento("documento", "El documento", true);
        campos.correo("correoArbitro", "El correo", false);
        campos.telefono("telefono", "El teléfono");
        campos.opcion("nivel", "El nivel", NIVELES_ARBITRO, "Local");
        campos.texto("licencia", "La licencia", 30, false);
        campos.opcion("estadoArbitro", "El estado", ESTADOS_ARBITRO, "Activo");
        return campos.errores();
    }

    public static List<String> validarTorneo(Map<String, Object> datos) {
        LectorFormulario campos = new LectorFormulario(datos);
        campos.texto("nomTorneo", "El nombre del torneo", 100, true);
        campos.id("idOrganizador", "El organizador", false);
        campos.opcion("formatoTorneo", "El formato", FORMATOS_TORNEO, "Liga");
        LocalDate inicio = campos.fecha("fechaInicio", "La fecha de inicio", false);
        LocalDate fin = campos.fecha("fechaFin", "La fecha de fin", false);
        if (inicio != null && fin != null && fin.isBefore(inicio)) {
            campos.agregarError("La fecha de fin no puede ser anterior a la de inicio.");
        }
        campos.entero("cupoMaximo", "El cupo máximo", 2, 64, false);
        if (datos.get("cupoMaximo") == null) {
            datos.put("cupoMaximo", 16);
        }
        campos.opcion("estadoTorneo", "El estado", ESTADOS_TORNEO, "Planificado");
        campos.texto("reglamento", "El reglamento", 2000, false);
        return campos.errores();
    }

    public static List<String> validarPartido(Map<String, Object> datos) {
        LectorFormulario campos = new LectorFormulario(datos);
        campos.id("idTorneo", "El torneo", true);
        Integer local = campos.id("idEquipoLocal", "El equipo local", true);
        Integer visitante = campos.id("idEquipoVisitante", "El equipo visitante", true);
        if (local != null && local.equals(visitante)) {
            campos.agregarError("El equipo local y el visitante deben ser diferentes.");
        }
        campos.fecha("fechaPartido", "La fecha", true);
        campos.hora("horaPartido", "La hora", true);
        campos.id("idCancha", "La cancha", false);
        campos.id("idArbitro", "El árbitro", false);
        campos.entero("golesLocal", "Los goles del local", 0, 99, false);
        campos.entero("golesVisitante", "Los goles del visitante", 0, 99, false);
        if (datos.get("golesLocal") == null) {
            datos.put("golesLocal", 0);
        }
        if (datos.get("golesVisitante") == null) {
            datos.put("golesVisitante", 0);
        }
        campos.opcion("estadoPartido", "El estado", ESTADOS_PARTIDO, "Programado");
        return campos.errores();
    }

    /** Conjunto que conserva el orden (para mostrar las opciones en el mensaje de error). */
    private static Set<String> conjunto(String... valores) {
        return java.util.Collections.unmodifiableSet(new LinkedHashSet<>(List.of(valores)));
    }
}
