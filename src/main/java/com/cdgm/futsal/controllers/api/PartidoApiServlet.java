package com.cdgm.futsal.controllers.api;

import com.cdgm.futsal.models.Partido;
import com.cdgm.futsal.models.PartidoModelo;
import com.cdgm.futsal.models.CrudModelo;
import com.cdgm.futsal.services.ValidadorDatos;
import jakarta.servlet.annotation.WebServlet;

import java.util.List;
import java.util.Map;

/**
 * PartidoApiServlet  -  Paquete CONTROLLERS.API (Servlet)  ·  Taller 2
 * Rutas: GET /api/partidos, GET /api/partidos/{id}, POST /api/partidos,
 *        PUT /api/partidos/{id}, DELETE /api/partidos/{id}
 * Consultar: cualquier rol con sesión.  Crear/editar/eliminar: Administrador y Organizador.
 * Las 5 acciones están en ControladorCrud; aquí solo va lo propio del módulo.
 */
@WebServlet(name = "PartidoApiServlet", urlPatterns = {"/api/partidos/*"})
public class PartidoApiServlet extends ControladorCrud<Partido> {

    @Override protected String modulo() { return "partidos"; }
    @Override protected String campoLlave() { return "idPartido"; }
    @Override protected String nombreSingular() { return "Partido"; }

    @Override
    protected CrudModelo<Partido> crearModelo() {
        return new PartidoModelo();
    }

    @Override
    protected List<String> validar(Map<String, Object> datos, boolean esNuevo) {
        return ValidadorDatos.validarPartido(datos);
    }

    @Override
    protected Partido convertir(Map<String, Object> datos) {
        return Partido.desdeMapa(datos);
    }
}
