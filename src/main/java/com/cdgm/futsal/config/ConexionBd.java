package com.cdgm.futsal.config;

import com.cdgm.futsal.exceptions.ErrorBaseDatos;
import com.cdgm.futsal.exceptions.TraductorErroresBd;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * ConexionBd  -  Paquete CONFIG  ·  Taller 2
 * Clase PADRE de todos los modelos (EquipoModelo, PartidoModelo...).
 * Centraliza TODO el acceso a MySQL:
 *   - ejecutarConsulta(): SELECT -> lista de filas (Map columna -> valor)
 *   - ejecutarComando():  INSERT / UPDATE / DELETE -> filas afectadas
 * Siempre usa PreparedStatement con "?" (evita la inyección SQL) y
 * try-with-resources (la conexión se cierra sola aunque haya error).
 *
 * Los errores de MySQL se TRADUCEN a nuestras excepciones con un mensaje
 * claro para el usuario (ver TraductorErroresBd): nombre repetido,
 * registro en uso, referencia inexistente, base de datos apagada...
 */
public abstract class ConexionBd {

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");   // Tomcat no siempre lo registra solo
        } catch (ClassNotFoundException errorDriver) {
            throw new IllegalStateException("Falta el driver mysql-connector-j en el pom.xml", errorDriver);
        }
    }

    protected Connection obtenerConexion() throws SQLException {
        String url = "jdbc:mysql://" + Configuracion.bdServidor() + ":" + Configuracion.bdPuerto() + "/"
                + Configuracion.bdNombre()
                + "?useUnicode=true&characterEncoding=UTF-8&serverTimezone=America/Bogota"
                + "&allowPublicKeyRetrieval=true&useSSL=false";
        try {
            return DriverManager.getConnection(url, Configuracion.bdUsuario(), Configuracion.bdClave());
        } catch (SQLException errorConexion) {
            throw new ErrorBaseDatos("No hay conexión con la base de datos. Verifique que MySQL esté encendido "
                    + "y los datos de configuracion.properties.", errorConexion);
        }
    }

    /** SELECT: cada fila llega como Map (nombre de columna -> valor). */
    protected List<Map<String, Object>> ejecutarConsulta(String consultaSql, Object... parametros) throws SQLException {
        try (Connection conexion = obtenerConexion();
             PreparedStatement sentencia = prepararSentencia(conexion, consultaSql, false, parametros);
             ResultSet resultado = sentencia.executeQuery()) {
            ResultSetMetaData columnas = resultado.getMetaData();
            List<Map<String, Object>> filas = new ArrayList<>();
            while (resultado.next()) {
                Map<String, Object> fila = new LinkedHashMap<>();
                for (int i = 1; i <= columnas.getColumnCount(); i++) {
                    fila.put(columnas.getColumnLabel(i), normalizarValor(resultado.getObject(i)));
                }
                filas.add(fila);
            }
            return filas;
        } catch (SQLException errorSql) {
            throw TraductorErroresBd.traducir(errorSql);
        }
    }

    /** INSERT / UPDATE / DELETE: devuelve cuántas filas cambiaron. */
    protected int ejecutarComando(String comandoSql, Object... parametros) throws SQLException {
        try (Connection conexion = obtenerConexion()) {
            registrarUsuarioParaAuditoria(conexion);
            try (PreparedStatement sentencia = prepararSentencia(conexion, comandoSql, false, parametros)) {
                return sentencia.executeUpdate();
            }
        } catch (SQLException errorSql) {
            throw TraductorErroresBd.traducir(errorSql);
        }
    }

    /** INSERT que devuelve el id AUTO_INCREMENT que asignó MySQL. */
    protected int insertarYObtenerId(String comandoSql, Object... parametros) throws SQLException {
        try (Connection conexion = obtenerConexion()) {
            registrarUsuarioParaAuditoria(conexion);
            try (PreparedStatement sentencia = prepararSentencia(conexion, comandoSql, true, parametros)) {
                sentencia.executeUpdate();
                try (ResultSet llaves = sentencia.getGeneratedKeys()) {
                    return llaves.next() ? llaves.getInt(1) : 0;
                }
            }
        } catch (SQLException errorSql) {
            throw TraductorErroresBd.traducir(errorSql);
        }
    }

    /** Los triggers de auditoría leen @id_usuario_app para saber quién hizo el cambio. */
    private void registrarUsuarioParaAuditoria(Connection conexion) throws SQLException {
        try (PreparedStatement sentencia = conexion.prepareStatement("SET @id_usuario_app = ?")) {
            sentencia.setObject(1, UsuarioActual.obtener());
            sentencia.execute();
        }
    }

    private PreparedStatement prepararSentencia(Connection conexion, String sql, boolean devolverLlaves,
                                                Object... parametros) throws SQLException {
        PreparedStatement sentencia = devolverLlaves
                ? conexion.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)
                : conexion.prepareStatement(sql);
        for (int i = 0; i < parametros.length; i++) {
            sentencia.setObject(i + 1, parametros[i]);
        }
        return sentencia;
    }

    /** Convierte los tipos de JDBC (java.sql.Date, Time, Timestamp) a java.time. */
    private static Object normalizarValor(Object valor) {
        if (valor instanceof java.sql.Date fecha) {
            return fecha.toLocalDate();
        }
        if (valor instanceof java.sql.Time hora) {
            return hora.toLocalTime();
        }
        if (valor instanceof java.sql.Timestamp fechaHora) {
            return fechaHora.toLocalDateTime();
        }
        return valor;   // LocalDate, LocalTime y LocalDateTime ya vienen bien
    }

    /** Utilidad para los modelos: BOOLEAN de MySQL puede llegar como Boolean o como número. */
    protected static boolean convertirABooleano(Object valor) {
        if (valor instanceof Boolean booleano) {
            return booleano;
        }
        return valor instanceof Number numero && numero.intValue() != 0;
    }
}
