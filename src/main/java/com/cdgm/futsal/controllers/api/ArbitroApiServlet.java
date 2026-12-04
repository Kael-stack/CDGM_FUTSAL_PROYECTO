package com.cdgm.futsal.controllers.api;

import com.cdgm.futsal.models.Arbitro;
import com.cdgm.futsal.models.ArbitroModelo;
import com.cdgm.futsal.models.CrudModelo;
import com.cdgm.futsal.services.ValidadorDatos;
import jakarta.servlet.annotation.WebServlet;

import java.util.List;
import java.util.Map;

/**
 * ArbitroApiServlet  -  Paquete CONTROLLERS.API (Servlet)  ·  Taller 2
 * Rutas: GET /api/arbitros, GET /api/arbitros/{id}, POST /api/arbitros,
 *        PUT /api/arbitros/{id}, DELETE /api/arbitros/{id}
 * Consultar: cualquier rol con sesión.  Crear/editar/eliminar: Administrador.
 * Las 5 acciones están en ControladorCrud; aquí solo va lo propio del módulo.
 */
@WebServlet(name = "ArbitroApiServlet", urlPatterns = {"/api/arbitros/*"})
public class ArbitroApiServlet extends ControladorCrud<Arbitro> {

    @Override protected String modulo() { return "arbitros"; }
    @Override protected boolean soloLectura() { return true; }   // catálogo: solo consulta
    @Override protected String campoLlave() { return "idArbitro"; }
    @Override protected String nombreSingular() { return "Árbitro"; }

    @Override
    protected CrudModelo<Arbitro> crearModelo() {
        return new ArbitroModelo();
    }

    @Override
    protected List<String> validar(Map<String, Object> datos, boolean esNuevo) {
        return ValidadorDatos.validarArbitro(datos);
    }

    @Override
    protected Arbitro convertir(Map<String, Object> datos) {
        return Arbitro.desdeMapa(datos);
    }
}
