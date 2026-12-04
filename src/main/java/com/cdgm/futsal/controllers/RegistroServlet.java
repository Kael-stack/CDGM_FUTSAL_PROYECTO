package com.cdgm.futsal.controllers;

import com.cdgm.futsal.exceptions.ErrorAplicacion;
import com.cdgm.futsal.models.Usuario;
import com.cdgm.futsal.models.UsuarioModelo;
import com.cdgm.futsal.services.AutenticacionService;
import com.cdgm.futsal.services.ValidadorDatos;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Control (MVC) para el Registro  ·  Taller 2: ahora guarda en la tabla "usuarios" de MySQL.
 *
 * doGet  -> muestra el formulario (registro.jsp)
 * doPost -> valida (ValidadorDatos), guarda la contraseña como hash PBKDF2,
 *           inserta el usuario con el rol elegido e inicia la sesión.
 */
@WebServlet("/registro")
public class RegistroServlet extends HttpServlet {

    /** Botones de registro.jsp -> nombre del rol en la tabla "roles". */
    private static final Map<String, String> ROLES_REGISTRO = Map.of(
            "ORGANIZADOR", "Organizador", "JUGADOR", "Jugador", "ARBITRO", "Árbitro");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher rd = request.getRequestDispatcher("/WEB-INF/views/registro.jsp");
        rd.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String nomRol = ROLES_REGISTRO.get(AutenticacionService.normalizarRol(request.getParameter("rol")));

        if (nomRol == null) {
            mostrarError(request, response, "Selecciona un rol válido.", HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        if (password == null || !password.equals(confirmPassword)) {
            mostrarError(request, response, "Las contraseñas no coinciden.", HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        try {
            UsuarioModelo usuarioModelo = new UsuarioModelo();
            Map<String, Object> datos = new HashMap<>();
            datos.put("nomUsuario", request.getParameter("fullName"));
            datos.put("correoUsuario", request.getParameter("email"));
            datos.put("idRol", usuarioModelo.buscarIdRol(nomRol));
            datos.put("estadoUsuario", "Activo");
            datos.put("clave", password);

            List<String> errores = ValidadorDatos.validarUsuario(datos, true);
            if (!errores.isEmpty()) {
                mostrarError(request, response, errores.get(0), HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
            String correo = (String) datos.get("correoUsuario");
            if (usuarioModelo.existeCorreo(correo, 0)) {
                mostrarError(request, response, "Ya existe una cuenta registrada con ese correo.",
                        HttpServletResponse.SC_CONFLICT);
                return;
            }

            String[] credencial = AutenticacionService.generarCredencial(password);
            int idUsuario = usuarioModelo.insertar(Usuario.desdeMapa(datos), credencial[0], credencial[1]);
            SesionUsuario.iniciar(request, idUsuario, (String) datos.get("nomUsuario"), correo, nomRol);
            response.sendRedirect(request.getContextPath() + "/dashboard");
        } catch (ErrorAplicacion errorAplicacion) {          // correo repetido (409), MySQL apagado (503)...
            mostrarError(request, response, errorAplicacion.getMensaje(), errorAplicacion.getCodigoEstado());
        } catch (SQLException errorSql) {
            throw new ServletException(errorSql);
        }
    }

    private void mostrarError(HttpServletRequest request, HttpServletResponse response, String mensaje, int estado)
            throws ServletException, IOException {
        request.setAttribute("validationError", mensaje);
        response.setStatus(estado);
        RequestDispatcher rd = request.getRequestDispatcher("/WEB-INF/views/registro.jsp");
        rd.forward(request, response);
    }
}
