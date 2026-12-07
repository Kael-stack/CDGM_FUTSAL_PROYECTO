package com.cdgm.futsal.config;

import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.Properties;

/**
 * Configuracion  -  Paquete CONFIG  ·  Taller 2
 * Lee UNA sola vez src/main/resources/configuracion.properties.
 * Si existe una variable de entorno con el mismo nombre, tiene prioridad.
 */
public final class Configuracion {

    private static final Properties propiedades = new Properties();

    static {
        try (InputStream archivo = Configuracion.class.getClassLoader()
                .getResourceAsStream("configuracion.properties")) {
            if (archivo != null) {
                propiedades.load(new InputStreamReader(archivo, StandardCharsets.UTF_8));
            }
        } catch (IOException errorLectura) {
            throw new IllegalStateException("No se pudo leer configuracion.properties", errorLectura);
        }
    }

    private Configuracion() {
    }

    /** Variable de entorno > archivo .properties > valor por defecto. */
    public static String obtenerTexto(String clave, String porDefecto) {
        String valorEntorno = System.getenv(clave);
        if (valorEntorno != null && !valorEntorno.isBlank()) {
            return valorEntorno.trim();
        }
        String valorArchivo = propiedades.getProperty(clave);
        return valorArchivo == null ? porDefecto : valorArchivo.trim();
    }

    public static int obtenerEntero(String clave, int porDefecto) {
        try {
            return Integer.parseInt(obtenerTexto(clave, String.valueOf(porDefecto)));
        } catch (NumberFormatException errorNumero) {
            return porDefecto;
        }
    }

    public static String bdServidor() { return obtenerTexto("BD_SERVIDOR", "localhost"); }
    public static int bdPuerto() { return obtenerEntero("BD_PUERTO", 3306); }
    public static String bdNombre() { return obtenerTexto("BD_NOMBRE", "cdgm_futsal"); }
    public static String bdUsuario() { return obtenerTexto("BD_USUARIO", "root"); }
    public static String bdClave() { return obtenerTexto("BD_CLAVE", ""); }
    public static String appBaseUrl() { return obtenerTexto("APP_BASE_URL", "http://localhost:8080"); }
    public static int tokenRecuperacionMinutos() { return obtenerEntero("TOKEN_RECUPERACION_MINUTOS", 30); }
    public static String smtpHost() { return obtenerTexto("SMTP_HOST", ""); }
    public static int smtpPuerto() { return obtenerEntero("SMTP_PUERTO", 587); }
    public static String smtpUsuario() { return obtenerTexto("SMTP_USUARIO", ""); }
    public static String smtpClave() { return obtenerTexto("SMTP_CLAVE", ""); }
    public static String jwtSecreto() { return obtenerTexto("JWT_SECRETO", ""); }
    public static String smtpRemitente() { return obtenerTexto("SMTP_REMITENTE", ""); }
    public static boolean smtpAutenticacion() {
        return Boolean.parseBoolean(obtenerTexto("SMTP_AUTENTICACION", "true"));
    }
    public static boolean smtpStartTls() {
        return Boolean.parseBoolean(obtenerTexto("SMTP_STARTTLS", "true"));
    }
}
