package com.cdgm.futsal.controllers.api;

import com.cdgm.futsal.models.Torneo;
import com.cdgm.futsal.models.TorneoModelo;
import com.cdgm.futsal.models.CrudModelo;
import com.cdgm.futsal.services.ValidadorDatos;
import jakarta.servlet.annotation.WebServlet;

import java.util.List;
import java.util.Map;

/**
 * TorneoApiServlet  -  Paquete CONTROLLERS.API (Servlet)  ·  Taller 2
 * Rutas: GET /api/torneos, GET /api/torneos/{id}, POST /api/torneos,
 *        PUT /api/torneos/{id}, DELETE /api/torneos/{id}
 * Consultar: cualquier rol con sesión.  Crear/editar/eliminar: Administrador y Organizador.
 * Las 5 acciones están en ControladorCrud; aquí solo va lo propio del módulo.
 */
@WebServlet(name = "TorneoApiServlet", urlPatterns = {"/api/torneos/*"})
public class TorneoApiServlet extends ControladorCrud<Torneo> {

    @Override protected String modulo() { return "torneos"; }
    @Override protected String campoLlave() { return "idTorneo"; }
    @Override protected String nombreSingular() { return "Torneo"; }

    @Override
    protected CrudModelo<Torneo> crearModelo() {
        return new TorneoModelo();
    }

    @Override
    protected List<String> validar(Map<String, Object> datos, boolean esNuevo) {
        return ValidadorDatos.validarTorneo(datos);
    }

    @Override
    protected Torneo convertir(Map<String, Object> datos) {
        return Torneo.desdeMapa(datos);
    }
}
