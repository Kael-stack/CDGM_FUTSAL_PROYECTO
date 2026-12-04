package com.cdgm.futsal.controllers;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Control (MVC) para el Panel Principal.
 * Solo se encarga de reenviar (forward) hacia la Vista JSP correspondiente.
 * Aqui es donde luego se agregaria la logica para traer los datos reales
 * del panel (resumen de torneos, equipos, partidos, etc).
 */
@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher rd = request.getRequestDispatcher("/WEB-INF/views/dashboard.jsp");
        rd.forward(request, response);
    }
}
