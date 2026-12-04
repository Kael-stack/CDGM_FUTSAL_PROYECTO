package com.cdgm.futsal.exceptions;

/** 401: falta iniciar sesión o la sesión venció. */
public class ErrorNoAutorizado extends ErrorAplicacion {

    public ErrorNoAutorizado(String mensaje) {
        super(mensaje);
    }

    @Override
    public int getCodigoEstado() { return 401; }
}
