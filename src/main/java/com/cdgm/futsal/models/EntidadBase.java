package com.cdgm.futsal.models;

import java.lang.reflect.Field;
import java.lang.reflect.Modifier;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * EntidadBase  -  Paquete MODELS  ·  Taller 2
 * Comportamiento común de las 11 entidades (Equipo, Jugador, Partido...).
 *
 * Los atributos Java usan camelCase y las columnas de MySQL snake_case:
 *     columna nom_equipo  <->  atributo nomEquipo
 * Con REFLEXIÓN (java.lang.reflect) un solo método convierte cualquier fila
 * de la base de datos, o cualquier formulario, en el objeto correspondiente,
 * sin escribir un "set" por cada columna.
 */
public abstract class EntidadBase {

    private static final DateTimeFormatter FORMATO_HORA = DateTimeFormatter.ofPattern("HH:mm");
    private static final DateTimeFormatter FORMATO_FECHA_HORA = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    /** Mapa (fila de la BD o datos del formulario) -> objeto. Ignora las claves sobrantes. */
    protected static <T extends EntidadBase> T crearDesdeMapa(Class<T> claseEntidad, Map<String, Object> datos) {
        if (datos == null) {
            return null;
        }
        try {
            T entidad = claseEntidad.getDeclaredConstructor().newInstance();
            for (Field atributo : claseEntidad.getDeclaredFields()) {
                if (Modifier.isStatic(atributo.getModifiers())) {
                    continue;
                }
                String nombre = atributo.getName();
                // El formulario manda "nomEquipo"; la fila de MySQL trae "nom_equipo".
                Object valor = datos.containsKey(nombre) ? datos.get(nombre) : datos.get(aSnakeCase(nombre));
                atributo.setAccessible(true);                   // permite escribir el atributo privado
                atributo.set(entidad, convertirValor(valor, atributo.getType()));
            }
            return entidad;
        } catch (ReflectiveOperationException errorReflexion) {
            throw new IllegalStateException("No se pudo crear " + claseEntidad.getSimpleName(), errorReflexion);
        }
    }

    /** Objeto -> mapa listo para JSON. Fechas y horas viajan como texto. */
    public Map<String, Object> aMapa() {
        Map<String, Object> mapa = new LinkedHashMap<>();
        try {
            for (Field atributo : getClass().getDeclaredFields()) {
                if (Modifier.isStatic(atributo.getModifiers())) {
                    continue;
                }
                atributo.setAccessible(true);
                mapa.put(atributo.getName(), aTextoSiEsFecha(atributo.get(this)));
            }
        } catch (IllegalAccessException errorReflexion) {
            throw new IllegalStateException("No se pudo leer " + getClass().getSimpleName(), errorReflexion);
        }
        return mapa;
    }

    /** nomEquipo -> nom_equipo */
    static String aSnakeCase(String camelCase) {
        return camelCase.replaceAll("([a-z0-9])([A-Z])", "$1_$2").toLowerCase();
    }

    /** Ajusta el tipo: INT UNSIGNED llega como Long, DECIMAL como BigDecimal, el formulario manda texto. */
    private static Object convertirValor(Object valor, Class<?> tipo) {
        if (valor == null || tipo.isInstance(valor)) {
            return valor;
        }
        String texto = String.valueOf(valor).trim();
        if (texto.isEmpty()) {
            return null;
        }
        if (tipo == Integer.class) {
            return valor instanceof Number numero ? numero.intValue() : Integer.valueOf(texto);
        }
        if (tipo == BigDecimal.class) {
            return new BigDecimal(texto);
        }
        if (tipo == LocalDate.class) {
            return LocalDate.parse(texto.length() > 10 ? texto.substring(0, 10) : texto);
        }
        if (tipo == LocalTime.class) {
            return LocalTime.parse(texto.length() == 5 ? texto + ":00" : texto);
        }
        if (tipo == String.class) {
            return texto;
        }
        return null;        // un dato con un tipo que no corresponde se descarta
    }

    private static Object aTextoSiEsFecha(Object valor) {
        if (valor instanceof LocalDate fecha) {
            return fecha.toString();                       // 2026-06-17
        }
        if (valor instanceof LocalTime hora) {
            return hora.format(FORMATO_HORA);              // 18:00
        }
        if (valor instanceof LocalDateTime fechaHora) {
            return fechaHora.format(FORMATO_FECHA_HORA);   // 2026-06-17 18:00
        }
        return valor;
    }
}
