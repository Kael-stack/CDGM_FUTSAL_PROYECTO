package com.cdgm.futsal.services;

import com.cdgm.futsal.exceptions.ErrorPermiso;

import java.util.Map;
import java.util.Set;

/**
 * PermisosService  -  Paquete SERVICES  ·  Taller 2
 * AUTORIZACIÓN POR ROL (equivale a "solo el Coordinador modifica" del ejemplo del profesor):
 *   - Administrador: crea, edita y elimina torneos y partidos.
 *   - Organizador:   crea, edita y elimina torneos y partidos.
 *   - Los demás roles (Árbitro, Delegado, Jugador, Donante): solo consultan.
 * Cualquier usuario con sesión iniciada puede CONSULTAR todos los módulos.
 */
public final class PermisosService {

    /** Módulos con CRUD completo. Usuarios, equipos, canchas y árbitros son catálogos de solo consulta. */
    public static final Set<String> MODULOS = Set.of("torneos", "partidos");

    private static final Map<String, Set<String>> MODULOS_EDITABLES_POR_ROL = Map.of(
            "Administrador", MODULOS,
            "Organizador", Set.of("torneos", "partidos"));

    private PermisosService() {
    }

    /** Módulos que el rol puede modificar (vacío = solo lectura). */
    public static Set<String> modulosEditables(String rol) {
        return MODULOS_EDITABLES_POR_ROL.getOrDefault(rol, Set.of());
    }

    public static boolean puedeModificar(String rol, String modulo) {
        return modulosEditables(rol).contains(modulo);
    }

    /** Si el rol no puede modificar el módulo lanza ErrorPermiso (403). */
    public static void exigirPermiso(String rol, String modulo) {
        if (!puedeModificar(rol, modulo)) {
            throw new ErrorPermiso("Su rol (" + rol + ") solo puede consultar este módulo.");
        }
    }
}
