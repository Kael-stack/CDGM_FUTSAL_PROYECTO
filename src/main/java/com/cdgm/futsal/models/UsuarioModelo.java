package com.cdgm.futsal.models;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

/**
 * UsuarioModelo  -  Paquete MODELS (acceso a datos de "usuarios")  ·  Taller 2
 * Además del CRUD tiene lo que necesita el login: buscar la credencial
 * (hash + salt PBKDF2), registrar el último acceso y cambiar la contraseña.
 * La contraseña NUNCA se guarda en texto plano.
 */
public class UsuarioModelo extends CrudModelo<Usuario> {

    public UsuarioModelo() {
        super(Usuario::desdeMapa);
    }

    @Override
    protected String consultaBase() {
        return "SELECT u.id_usuario, u.nom_usuario, u.correo_usuario, u.documento, u.telefono, u.id_rol, "
                + "r.nom_rol, u.estado_usuario, u.fecha_registro, u.ultimo_acceso "
                + "FROM usuarios u JOIN roles r ON r.id_rol = u.id_rol";
    }

    @Override protected String columnaLlaveConsulta() { return "u.id_usuario"; }
    @Override protected String ordenListado() { return "u.nom_usuario"; }
    @Override protected String tabla() { return "usuarios"; }
    @Override protected String llavePrimaria() { return "id_usuario"; }

    /** Un usuario SIEMPRE se crea con contraseña: use insertar(usuario, hash, salt). */
    @Override
    public int insertar(Usuario usuario) {
        throw new UnsupportedOperationException("Use insertar(usuario, hashClave, salt)");
    }

    public int insertar(Usuario u, String hashClave, String salt) throws SQLException {
        return insertarYObtenerId("INSERT INTO usuarios (nom_usuario, correo_usuario, pass_usuario, salt_usuario, "
                        + "documento, telefono, id_rol, estado_usuario) VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
                u.getNomUsuario(), u.getCorreoUsuario(), hashClave, salt, u.getDocumento(), u.getTelefono(),
                u.getIdRol(), u.getEstadoUsuario());
    }

    /** No toca la contraseña: para eso está actualizarClave(). */
    @Override
    public int actualizar(Usuario u) throws SQLException {
        return ejecutarComando("UPDATE usuarios SET nom_usuario = ?, correo_usuario = ?, documento = ?, telefono = ?, "
                        + "id_rol = ?, estado_usuario = ? WHERE id_usuario = ?",
                u.getNomUsuario(), u.getCorreoUsuario(), u.getDocumento(), u.getTelefono(), u.getIdRol(),
                u.getEstadoUsuario(), u.getIdUsuario());
    }

    /** BAJA LÓGICA (así lo pide la vista): el usuario queda Inactivo y no puede iniciar sesión. */
    @Override
    public boolean eliminar(int idUsuario) throws SQLException {
        return ejecutarComando("UPDATE usuarios SET estado_usuario = 'Inactivo' WHERE id_usuario = ?", idUsuario) == 1;
    }

    // ------------------------- Login y contraseña -------------------------

    /** Fila con id, nombre, rol, estado, hash y salt; null si el correo no existe. */
    public Map<String, Object> buscarCredencialPorCorreo(String correo) throws SQLException {
        List<Map<String, Object>> filas = ejecutarConsulta(
                "SELECT u.id_usuario, u.nom_usuario, u.correo_usuario, u.estado_usuario, u.pass_usuario, "
                        + "u.salt_usuario, r.nom_rol FROM usuarios u JOIN roles r ON r.id_rol = u.id_rol "
                        + "WHERE u.correo_usuario = ?", correo);
        return filas.isEmpty() ? null : filas.get(0);
    }

    public void registrarAcceso(int idUsuario) throws SQLException {
        ejecutarComando("UPDATE usuarios SET ultimo_acceso = NOW() WHERE id_usuario = ?", idUsuario);
    }

    public int actualizarClave(int idUsuario, String hashClave, String salt) throws SQLException {
        return ejecutarComando("UPDATE usuarios SET pass_usuario = ?, salt_usuario = ? WHERE id_usuario = ?",
                hashClave, salt, idUsuario);
    }

    public boolean existeCorreo(String correo, int idExcluir) throws SQLException {
        return !ejecutarConsulta("SELECT id_usuario FROM usuarios WHERE correo_usuario = ? AND id_usuario <> ?",
                correo, idExcluir).isEmpty();
    }

    /** Roles para el formulario de usuarios: [{idRol, nomRol}, ...]. */
    public List<Map<String, Object>> listarRoles() throws SQLException {
        return ejecutarConsulta("SELECT id_rol AS idRol, nom_rol AS nomRol FROM roles ORDER BY id_rol");
    }

    /** id del rol por nombre ("Organizador"); null si no existe. */
    public Integer buscarIdRol(String nomRol) throws SQLException {
        List<Map<String, Object>> filas = ejecutarConsulta("SELECT id_rol FROM roles WHERE nom_rol = ?", nomRol);
        return filas.isEmpty() ? null : ((Number) filas.get(0).get("id_rol")).intValue();
    }
}
