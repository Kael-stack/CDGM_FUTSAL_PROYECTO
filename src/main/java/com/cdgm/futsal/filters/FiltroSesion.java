package com.cdgm.futsal.filters;

import com.cdgm.futsal.config.UsuarioActual;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * FiltroSesion  -  Paquete FILTERS  ·  Taller 2
 * Se ejecuta ANTES de cada página del dashboard y de cada ruta /api/*.
 *   - Sin sesión: las páginas redirigen al login; la API responde 401 en JSON.
 *   - Con sesión: guarda el id del usuario en UsuarioActual para la auditoría.
 * (Antes, en el taller 1, cualquiera podía abrir /dashboard escribiendo la URL.)
 */
@WebFilter(urlPatterns = {"/dashboard", "/torneos", "/partidos", "/posiciones",
        "/api/*"})
public class FiltroSesion extends HttpFilter {

    @Override
    protected void doFilter(HttpServletRequest peticion, HttpServletResponse respuesta, FilterChain cadena)
            throws IOException, ServletException {
        HttpSession sesion = peticion.getSession(false);
        Integer idUsuario = sesion == null ? null : (Integer) sesion.getAttribute("usuarioId");

        if (idUsuario == null) {
            if (peticion.getRequestURI().startsWith(peticion.getContextPath() + "/api/")) {
                respuesta.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                respuesta.setContentType("application/json");
                respuesta.setCharacterEncoding("UTF-8");
                respuesta.getWriter().write("{\"exito\":false,\"mensaje\":\"Su sesión terminó. Inicie sesión de nuevo.\","
                        + "\"datos\":null}");
            } else {
                respuesta.sendRedirect(peticion.getContextPath() + "/login");
            }
            return;
        }

        // Las páginas con datos no se guardan en caché: al cerrar sesión, "Atrás" no las muestra.
        respuesta.setHeader("Cache-Control", "no-store");
        UsuarioActual.establecer(idUsuario);
        try {
            cadena.doFilter(peticion, respuesta);
        } finally {
            UsuarioActual.limpiar();
        }
    }
}
