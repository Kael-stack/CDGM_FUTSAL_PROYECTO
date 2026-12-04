package com.cdgm.futsal.controllers;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Control (MVC) para "Recuperar contrasena".
 *
 * doGet  -> muestra el formulario (recuperar.jsp)
 * doPost -> por ahora no envia ningun correo real, solo vuelve a mostrar
 *           la misma vista con un mensaje de confirmacion. Aqui se
 *           conectaria, mas adelante, el envio real del enlace por correo.
 */
@WebServlet("/recuperar")
public class RecuperarServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher rd = request.getRequestDispatcher("/WEB-INF/views/recuperar.jsp");
        rd.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String correo = request.getParameter("email");

        if (correo == null || correo.trim().isEmpty()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            request.setAttribute("validationError", "Ingresa tu correo electrónico.");
            RequestDispatcher rd = request.getRequestDispatcher("/WEB-INF/views/recuperar.jsp");
            rd.forward(request, response);
            return;
        }

        // TODO: generar token y enviar correo real cuando exista backend.
        request.setAttribute("mensaje",
                "Si el correo " + correo + " esta registrado, recibiras un enlace en unos minutos.");

        RequestDispatcher rd = request.getRequestDispatcher("/WEB-INF/views/recuperar.jsp");
        rd.forward(request, response);
    }
}
