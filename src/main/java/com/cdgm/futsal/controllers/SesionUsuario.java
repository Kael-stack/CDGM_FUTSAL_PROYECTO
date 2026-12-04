package com.cdgm.futsal.controllers;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

/**
 * SesionUsuario  -  Paquete CONTROLLERS  ·  Taller 2
 * Abre la sesión del usuario que se autenticó (lo usan Login y Registro).
 * Se crea una sesión NUEVA (evita la "fijación de sesión") y se guardan
 * id, nombre, correo y rol: FiltroSesion y la API los leen de aquí.
 */
final class SesionUsuario {

    private SesionUsuario() {
    }

    static void iniciar(HttpServletRequest peticion, int idUsuario, String nombre, String correo, String rol) {
        HttpSession sesionAnterior = peticion.getSession(false);
        if (sesionAnterior != null) {
            sesionAnterior.invalidate();
        }
        HttpSession sesion = peticion.getSession(true);
        sesion.setAttribute("usuarioId", idUsuario);
        sesion.setAttribute("usuarioNombre", nombre);
        sesion.setAttribute("usuarioCorreo", correo);
        sesion.setAttribute("usuarioRol", rol);
        sesion.setMaxInactiveInterval(2 * 60 * 60);      // 2 horas sin actividad
    }
}
