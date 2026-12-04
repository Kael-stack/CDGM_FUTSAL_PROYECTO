package com.cdgm.futsal.controllers.api;

import com.cdgm.futsal.exceptions.ErrorValidacion;
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import com.google.gson.JsonParseException;
import com.google.gson.JsonPrimitive;
import com.google.gson.JsonSerializer;
import com.google.gson.reflect.TypeToken;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.BufferedReader;
import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * RespuestaJson  -  Paquete CONTROLLERS.API  ·  Taller 2
 * TODAS las respuestas de la API tienen la misma forma (como en el ejemplo del profesor):
 *     { "exito": true|false, "mensaje": "...", "datos": ... }
 * También lee el cuerpo JSON que envían los formularios (fetch).
 */
public final class RespuestaJson {

    private static final Gson gson = new GsonBuilder()
            .serializeNulls()
            .registerTypeAdapter(LocalDate.class,
                    (JsonSerializer<LocalDate>) (fecha, tipo, contexto) -> new JsonPrimitive(fecha.toString()))
            .registerTypeAdapter(LocalTime.class, (JsonSerializer<LocalTime>) (hora, tipo, contexto) ->
                    new JsonPrimitive(hora.format(DateTimeFormatter.ofPattern("HH:mm"))))
            .registerTypeAdapter(LocalDateTime.class, (JsonSerializer<LocalDateTime>) (fechaHora, tipo, contexto) ->
                    new JsonPrimitive(fechaHora.format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm"))))
            .create();

    private RespuestaJson() {
    }

    public static void responder(HttpServletResponse respuesta, boolean exito, String mensaje, Object datos,
                                 int codigoEstado) throws IOException {
        Map<String, Object> cuerpo = new LinkedHashMap<>();
        cuerpo.put("exito", exito);
        cuerpo.put("mensaje", mensaje);
        cuerpo.put("datos", datos);
        respuesta.setStatus(codigoEstado);
        respuesta.setContentType("application/json");
        respuesta.setCharacterEncoding("UTF-8");
        respuesta.getWriter().write(gson.toJson(cuerpo));
    }

    /** Cuerpo JSON de la petición -> Map. Si no es un JSON válido responde 400. */
    public static Map<String, Object> leerDatos(HttpServletRequest peticion) throws IOException {
        peticion.setCharacterEncoding("UTF-8");
        StringBuilder texto = new StringBuilder();
        try (BufferedReader lector = peticion.getReader()) {
            String linea;
            while ((linea = lector.readLine()) != null) {
                texto.append(linea);
            }
        }
        if (texto.toString().isBlank()) {
            return new HashMap<>();
        }
        try {
            Map<String, Object> datos = gson.fromJson(texto.toString(), new TypeToken<Map<String, Object>>() { }.getType());
            return datos == null ? new HashMap<>() : new HashMap<>(datos);
        } catch (JsonParseException errorJson) {
            throw new ErrorValidacion(List.of("Los datos enviados no son un JSON válido."));
        }
    }
}
