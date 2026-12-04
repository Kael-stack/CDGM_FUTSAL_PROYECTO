package com.cdgm.futsal.controllers.api;

import com.cdgm.futsal.models.Equipo;
import com.cdgm.futsal.models.EquipoModelo;
import com.cdgm.futsal.models.CrudModelo;
import com.cdgm.futsal.services.ValidadorDatos;
import jakarta.servlet.annotation.WebServlet;

import java.util.List;
import java.util.Map;

/**
 * EquipoApiServlet  -  Paquete CONTROLLERS.API (Servlet)  ·  Taller 2
 * Rutas: GET /api/equipos, GET /api/equipos/{id}, POST /api/equipos,
 *        PUT /api/equipos/{id}, DELETE /api/equipos/{id}
 * Consultar: cualquier rol con sesión.  Crear/editar/eliminar: Administrador.
 * Las 5 acciones están en ControladorCrud; aquí solo va lo propio del módulo.
 */
@WebServlet(name = "EquipoApiServlet", urlPatterns = {"/api/equipos/*"})
public class EquipoApiServlet extends ControladorCrud<Equipo> {

    @Override protected String modulo() { return "equipos"; }
    @Override protected boolean soloLectura() { return true; }   // catálogo: solo consulta
    @Override protected String campoLlave() { return "idEquipo"; }
    @Override protected String nombreSingular() { return "Equipo"; }

    @Override
    protected CrudModelo<Equipo> crearModelo() {
        return new EquipoModelo();
    }

    @Override
    protected List<String> validar(Map<String, Object> datos, boolean esNuevo) {
        return ValidadorDatos.validarEquipo(datos);
    }

    @Override
    protected Equipo convertir(Map<String, Object> datos) {
        return Equipo.desdeMapa(datos);
    }
}
