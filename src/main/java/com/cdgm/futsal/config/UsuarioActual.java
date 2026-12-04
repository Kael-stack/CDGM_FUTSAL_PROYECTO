package com.cdgm.futsal.config;

/**
 * UsuarioActual  -  Paquete CONFIG  ·  Taller 2
 * Guarda el id del usuario que hizo la petición mientras Tomcat la atiende
 * (un ThreadLocal: cada petición tiene su propio hilo y su propio valor).
 * ConexionBd lo usa para "SET @id_usuario_app", así los TRIGGERS de
 * auditoría de la base de datos saben quién hizo cada cambio.
 */
public final class UsuarioActual {

    private static final ThreadLocal<Integer> idUsuario = new ThreadLocal<>();

    private UsuarioActual() {
    }

    public static void establecer(Integer id) {
        idUsuario.set(id);
    }

    public static Integer obtener() {
        return idUsuario.get();
    }

    /** Se llama al terminar la petición: Tomcat reutiliza los hilos. */
    public static void limpiar() {
        idUsuario.remove();
    }
}
