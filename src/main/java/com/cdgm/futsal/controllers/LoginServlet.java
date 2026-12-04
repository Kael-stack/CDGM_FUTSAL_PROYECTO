package com.cdgm.futsal.controllers;

import com.cdgm.futsal.exceptions.ErrorAplicacion;
import com.cdgm.futsal.models.UsuarioModelo;
import com.cdgm.futsal.services.AutenticacionService;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Map;
import java.util.Set;

/**
 * Control (MVC) para el Login  ·  Taller 2: ahora valida contra la tabla "usuarios" de MySQL.
 *
 * doGet  -> muestra el formulario (login.jsp)
 * doPost -> 1) correo + contraseña (PBKDF2)   2) cuenta Activa
 *           3) el rol elegido en los botones debe ser el de la cuenta
 *           4) abre la sesión y registra el último acceso
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    /** Roles que tienen botón en la pantalla de login (Donante no tiene). */
    private static final Set<String> ROLES_CON_BOTON = Set.of("ADMINISTRADOR", "ORGANIZADOR", "ARBITRO", "DELEGADO",
            "JUGADOR");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher rd = request.getRequestDispatcher("/WEB-INF/views/login.jsp");
        rd.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String correo = request.getParameter("email");
        String password = request.getParameter("password");
        String rolElegido = AutenticacionService.normalizarRol(request.getParameter("rol"));

        try {
            Map<String, Object> usuario = AutenticacionService.autenticar(correo, password);
            if (usuario == null) {
                mostrarError(request, response, "Correo o contraseña incorrectos.", HttpServletResponse.SC_UNAUTHORIZED);
                return;
            }
            if (!"Activo".equals(usuario.get("estado_usuario"))) {
                mostrarError(request, response, "Tu cuenta está inactiva. Comunícate con el administrador.",
                        HttpServletResponse.SC_FORBIDDEN);
                return;
            }
            String rolCuenta = (String) usuario.get("nom_rol");
            String rolCuentaNormalizado = AutenticacionService.normalizarRol(rolCuenta);
            if (ROLES_CON_BOTON.contains(rolCuentaNormalizado) && !rolCuentaNormalizado.equals(rolElegido)) {
                mostrarError(request, response, "Esta cuenta es de tipo " + rolCuenta
                        + ". Selecciona ese rol para ingresar.", HttpServletResponse.SC_FORBIDDEN);
                return;
            }

            int idUsuario = ((Number) usuario.get("id_usuario")).intValue();
            SesionUsuario.iniciar(request, idUsuario, (String) usuario.get("nom_usuario"),
                    (String) usuario.get("correo_usuario"), rolCuenta);
            new UsuarioModelo().registrarAcceso(idUsuario);
            response.sendRedirect(request.getContextPath() + "/dashboard");
        } catch (ErrorAplicacion errorAplicacion) {          // por ejemplo: MySQL apagado (503)
            mostrarError(request, response, errorAplicacion.getMensaje(), errorAplicacion.getCodigoEstado());
        } catch (SQLException errorSql) {
            throw new ServletException(errorSql);
        }
    }

    /** El formulario de login vive en el modal de index.jsp: allí se muestra el error. */
    private void mostrarError(HttpServletRequest request, HttpServletResponse response, String mensaje, int estado)
            throws ServletException, IOException {
        response.setStatus(estado);
        request.setAttribute("loginError", mensaje);
        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }
}
