package com.cdgm.futsal.controllers.api;

import com.cdgm.futsal.exceptions.ErrorConflicto;
import com.cdgm.futsal.models.CrudModelo;
import com.cdgm.futsal.models.Usuario;
import com.cdgm.futsal.models.UsuarioModelo;
import com.cdgm.futsal.services.AutenticacionService;
import com.cdgm.futsal.services.ValidadorDatos;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

/**
 * UsuarioApiServlet  -  Paquete CONTROLLERS.API (Servlet)  ·  Taller 2
 * Rutas: GET/POST /api/usuarios, GET/PUT/DELETE /api/usuarios/{id}
 * Consultar: cualquier rol con sesión.  Crear/editar/desactivar: Administrador.
 *   - La contraseña llega en "clave" y se guarda como hash PBKDF2 (nunca en texto plano).
 *   - Al editar, si "clave" viene vacía la contraseña no cambia.
 *   - DELETE es una BAJA LÓGICA: el usuario queda Inactivo (así lo pide la vista).
 *   - Nadie puede desactivarse ni quitarse el rol de Administrador a sí mismo.
 */
@WebServlet(name = "UsuarioApiServlet", urlPatterns = {"/api/usuarios/*"})
public class UsuarioApiServlet extends ControladorCrud<Usuario> {

    @Override protected String modulo() { return "usuarios"; }
    @Override protected boolean soloLectura() { return true; }   // catálogo: solo consulta
    @Override protected String campoLlave() { return "idUsuario"; }
    @Override protected String nombreSingular() { return "Usuario"; }
    @Override protected String mensajeEliminado() { return "Usuario desactivado (baja lógica)."; }

    @Override
    protected CrudModelo<Usuario> crearModelo() {
        return new UsuarioModelo();
    }

    @Override
    protected List<String> validar(Map<String, Object> datos, boolean esNuevo) {
        return ValidadorDatos.validarUsuario(datos, esNuevo);
    }

    @Override
    protected Usuario convertir(Map<String, Object> datos) {
        return Usuario.desdeMapa(datos);
    }

    @Override
    protected void verificarReglas(HttpServletRequest peticion, Map<String, Object> datos, Integer idActual)
            throws SQLException {
        if (idActual == null || idActual != obtenerIdUsuario(peticion)) {
            return;
        }
        if ("Inactivo".equals(datos.get("estadoUsuario"))) {
            throw new ErrorConflicto("No puede desactivar su propia cuenta.");
        }
        Integer idRolAdministrador = new UsuarioModelo().buscarIdRol("Administrador");
        if (idRolAdministrador != null && !idRolAdministrador.equals(datos.get("idRol"))) {
            throw new ErrorConflicto("No puede quitarse a sí mismo el rol de Administrador.");
        }
    }

    @Override
    protected void antesDeEliminar(HttpServletRequest peticion, int id) {
        if (id == obtenerIdUsuario(peticion)) {
            throw new ErrorConflicto("No puede desactivar su propia cuenta.");
        }
    }

    @Override
    protected int guardarNuevo(CrudModelo<Usuario> modelo, Usuario usuario, Map<String, Object> datos)
            throws SQLException {
        String[] credencial = AutenticacionService.generarCredencial(String.valueOf(datos.get("clave")));
        return ((UsuarioModelo) modelo).insertar(usuario, credencial[0], credencial[1]);
    }

    @Override
    protected void guardarCambios(CrudModelo<Usuario> modelo, Usuario usuario, Map<String, Object> datos)
            throws SQLException {
        UsuarioModelo usuarioModelo = (UsuarioModelo) modelo;
        usuarioModelo.actualizar(usuario);
        Object clave = datos.get("clave");
        if (clave != null && !String.valueOf(clave).isEmpty()) {
            String[] credencial = AutenticacionService.generarCredencial(String.valueOf(clave));
            usuarioModelo.actualizarClave(usuario.getIdUsuario(), credencial[0], credencial[1]);
        }
    }
}
