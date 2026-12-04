package com.cdgm.futsal.controllers;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Control (MVC) para el modulo de Torneos e Inscripciones.
 * Solo hace forward hacia la Vista JSP; los datos que hoy se muestran
 * en la tabla vienen del mock de JavaScript de la propia vista.
 * Aqui es donde se conectaria el Modelo real (Servicio + DAO) cuando
 * se agregue persistencia en base de datos.
 */
@WebServlet("/torneos")
public class TorneosServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher rd = request.getRequestDispatcher("/WEB-INF/views/torneos.jsp");
        rd.forward(request, response);
    }
}
