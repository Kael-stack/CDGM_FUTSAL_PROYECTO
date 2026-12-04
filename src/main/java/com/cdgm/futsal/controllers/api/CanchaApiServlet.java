package com.cdgm.futsal.controllers.api;

import com.cdgm.futsal.models.Cancha;
import com.cdgm.futsal.models.CanchaModelo;
import com.cdgm.futsal.models.CrudModelo;
import com.cdgm.futsal.services.ValidadorDatos;
import jakarta.servlet.annotation.WebServlet;

import java.util.List;
import java.util.Map;

/**
 * CanchaApiServlet  -  Paquete CONTROLLERS.API (Servlet)  ·  Taller 2
 * Rutas: GET /api/canchas, GET /api/canchas/{id}, POST /api/canchas,
 *        PUT /api/canchas/{id}, DELETE /api/canchas/{id}
 * Consultar: cualquier rol con sesión.  Crear/editar/eliminar: Administrador.
 * Las 5 acciones están en ControladorCrud; aquí solo va lo propio del módulo.
 */
@WebServlet(name = "CanchaApiServlet", urlPatterns = {"/api/canchas/*"})
public class CanchaApiServlet extends ControladorCrud<Cancha> {

    @Override protected String modulo() { return "canchas"; }
    @Override protected boolean soloLectura() { return true; }   // catálogo: solo consulta
    @Override protected String campoLlave() { return "idCancha"; }
    @Override protected String nombreSingular() { return "Cancha"; }

    @Override
    protected boolean esFemenino() {
        return true;
    }

    @Override
    protected CrudModelo<Cancha> crearModelo() {
        return new CanchaModelo();
    }

    @Override
    protected List<String> validar(Map<String, Object> datos, boolean esNuevo) {
        return ValidadorDatos.validarCancha(datos);
    }

    @Override
    protected Cancha convertir(Map<String, Object> datos) {
        return Cancha.desdeMapa(datos);
    }
}
