package com.cdgm.futsal.controllers;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Control (MVC) para la Tabla de posiciones.
 * Solo hace forward hacia la Vista JSP; los datos los pide la vista a /api/consultas/posiciones.
 */
@WebServlet("/posiciones")
public class PosicionesServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher rd = request.getRequestDispatcher("/WEB-INF/views/posiciones.jsp");
        rd.forward(request, response);
    }
}
