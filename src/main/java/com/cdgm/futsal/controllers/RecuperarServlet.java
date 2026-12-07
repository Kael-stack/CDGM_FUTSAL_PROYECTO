package com.cdgm.futsal.controllers;

import com.cdgm.futsal.exceptions.ErrorAplicacion;
import com.cdgm.futsal.services.RecuperacionClaveService;
import jakarta.mail.MessagingException;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/recuperar")
public class RecuperarServlet extends HttpServlet {

    private static final Logger REGISTRO = Logger.getLogger(RecuperarServlet.class.getName());
    private static final String MENSAJE_SOLICITUD = "Si el correo está registrado, recibirás un enlace "
            + "de recuperación. Si no llega en unos minutos, revisa la configuración de correo o contacta "
            + "al administrador.";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String token = request.getParameter("token");
        if (token == null) {
            mostrarRecuperacion(request, response);
            return;
        }

        try {
            if (RecuperacionClaveService.tokenValido(token)) {
                request.setAttribute("token", token);
                request.getRequestDispatcher("/WEB-INF/views/restablecer.jsp").forward(request, response);
            } else {
                request.setAttribute("mensaje", "El enlace venció o ya fue utilizado. Solicita uno nuevo.");
                mostrarRecuperacion(request, response);
            }
        } catch (ErrorAplicacion errorAplicacion) {
            mostrarErrorServicio(request, response, errorAplicacion.getMensaje(),
                    errorAplicacion.getCodigoEstado());
        } catch (SQLException errorSql) {
            throw new ServletException(errorSql);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String token = request.getParameter("token");
        if (token != null) {
            procesarCambioClave(request, response, token);
        } else {
            procesarSolicitud(request, response);
        }
    }

    private void procesarSolicitud(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String correo = request.getParameter("email");
        if (correo == null || correo.isBlank()) {
            request.setAttribute("validationError", "Ingresa tu correo electrónico.");
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            mostrarRecuperacion(request, response);
            return;
        }

        try {
            RecuperacionClaveService.solicitarRecuperacion(correo, request.getContextPath());
            request.setAttribute("mensaje", MENSAJE_SOLICITUD);
            mostrarRecuperacion(request, response);
        } catch (MessagingException | IllegalStateException errorCorreo) {
            REGISTRO.log(Level.SEVERE, "No se pudo enviar el correo de recuperación.", errorCorreo);
            request.setAttribute("mensaje", MENSAJE_SOLICITUD);
            mostrarRecuperacion(request, response);
        } catch (ErrorAplicacion errorAplicacion) {
            mostrarErrorServicio(request, response, "No se pudo procesar la solicitud. Intenta más tarde.",
                    errorAplicacion.getCodigoEstado());
        } catch (SQLException errorSql) {
            throw new ServletException(errorSql);
        }
    }

    private void procesarCambioClave(HttpServletRequest request, HttpServletResponse response, String token)
            throws ServletException, IOException {
        if (!token.matches("[A-Za-z0-9_-]+\\.[A-Za-z0-9_-]+\\.[A-Za-z0-9_-]+")) {
            request.setAttribute("mensaje", "El enlace venció o ya fue utilizado. Solicita uno nuevo.");
            mostrarRecuperacion(request, response);
            return;
        }

        String clave = request.getParameter("password");
        String confirmacion = request.getParameter("confirmPassword");
        if (clave == null || clave.length() < 8 || clave.length() > 72) {
            mostrarRestablecimiento(request, response, token,
                    "La contraseña debe tener entre 8 y 72 caracteres.", HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        if (!clave.equals(confirmacion)) {
            mostrarRestablecimiento(request, response, token, "Las contraseñas no coinciden.",
                    HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        try {
            if (!RecuperacionClaveService.restablecerClave(token, clave)) {
                request.setAttribute("mensaje", "El enlace venció o ya fue utilizado. Solicita uno nuevo.");
                mostrarRecuperacion(request, response);
                return;
            }
            request.setAttribute("restablecida", true);
            request.getRequestDispatcher("/WEB-INF/views/restablecer.jsp").forward(request, response);
        } catch (ErrorAplicacion errorAplicacion) {
            mostrarErrorServicio(request, response, errorAplicacion.getMensaje(),
                    errorAplicacion.getCodigoEstado());
        } catch (SQLException errorSql) {
            throw new ServletException(errorSql);
        }
    }

    private void mostrarRestablecimiento(HttpServletRequest request, HttpServletResponse response, String token,
                                          String error, int estado)
            throws ServletException, IOException {
        request.setAttribute("token", token);
        request.setAttribute("validationError", error);
        response.setStatus(estado);
        request.getRequestDispatcher("/WEB-INF/views/restablecer.jsp").forward(request, response);
    }

    private void mostrarRecuperacion(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/recuperar.jsp");
        dispatcher.forward(request, response);
    }

    private void mostrarErrorServicio(HttpServletRequest request, HttpServletResponse response,
                                      String mensaje, int estado)
            throws ServletException, IOException {
        REGISTRO.log(Level.SEVERE, "Falló una operación de recuperación de contraseña: {0}", mensaje);
        request.setAttribute("validationError", mensaje);
        response.setStatus(estado);
        mostrarRecuperacion(request, response);
    }
}
