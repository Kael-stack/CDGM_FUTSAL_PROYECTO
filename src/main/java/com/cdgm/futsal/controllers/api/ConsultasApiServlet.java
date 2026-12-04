package com.cdgm.futsal.controllers.api;

import com.cdgm.futsal.exceptions.ErrorNoEncontrado;
import com.cdgm.futsal.models.ConsultasModelo;
import com.cdgm.futsal.models.UsuarioModelo;
import com.cdgm.futsal.services.PermisosService;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * ConsultasApiServlet  -  Paquete CONTROLLERS.API (Servlet de SOLO LECTURA)  ·  Taller 2
 *   GET /api/consultas/sesion          quién inició sesión y qué módulos puede modificar
 *   GET /api/consultas/roles           roles para el formulario de usuarios
 *   GET /api/consultas/posiciones      tabla de posiciones (vista v_tabla_posiciones)
 *   GET /api/consultas/panel           números del panel principal
 */
@WebServlet(name = "ConsultasApiServlet", urlPatterns = {"/api/consultas/*"})
public class ConsultasApiServlet extends ControladorBase {

    @Override
    protected String modulo() {
        return "consultas";
    }

    @Override
    protected void procesarPeticion(HttpServletRequest peticion, HttpServletResponse respuesta)
            throws SQLException, IOException {
        if (!"GET".equals(peticion.getMethod())) {
            responderMetodoNoPermitido(respuesta);
            return;
        }
        String consulta = peticion.getPathInfo() == null ? "" : peticion.getPathInfo();
        ConsultasModelo consultas = new ConsultasModelo();
        switch (consulta) {
            case "/sesion" -> RespuestaJson.responder(respuesta, true, "Sesión activa.", datosSesion(peticion), 200);
            case "/roles" -> RespuestaJson.responder(respuesta, true, "Roles.", new UsuarioModelo().listarRoles(), 200);
            case "/posiciones" -> RespuestaJson.responder(respuesta, true, "Tabla de posiciones.",
                    consultas.posiciones(), 200);
            case "/panel" -> {
                Map<String, Object> panel = new LinkedHashMap<>();
                panel.put("resumen", consultas.resumenPanel());
                panel.put("proximosPartidos", consultas.proximosPartidos());
                RespuestaJson.responder(respuesta, true, "Resumen del panel.", panel, 200);
            }
            default -> throw new ErrorNoEncontrado("Recurso no encontrado.");
        }
    }

    private Map<String, Object> datosSesion(HttpServletRequest peticion) {
        HttpSession sesion = peticion.getSession(false);
        String rol = obtenerRol(peticion);
        Map<String, Object> datos = new LinkedHashMap<>();
        datos.put("idUsuario", sesion.getAttribute("usuarioId"));
        datos.put("nombre", sesion.getAttribute("usuarioNombre"));
        datos.put("correo", sesion.getAttribute("usuarioCorreo"));
        datos.put("rol", rol);
        datos.put("modulosEditables", PermisosService.modulosEditables(rol).stream().sorted().toList());
        return datos;
    }
}
