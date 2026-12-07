package com.cdgm.futsal.services;

import com.cdgm.futsal.config.Configuracion;
import com.cdgm.futsal.models.UsuarioModelo;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.MessagingException;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

import javax.crypto.SecretKey;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.SQLException;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;
import java.util.Date;
import java.util.HexFormat;
import java.util.Properties;
import java.util.UUID;
import java.util.regex.Pattern;

public final class RecuperacionClaveService {

    private static final Pattern FORMATO_TOKEN =
            Pattern.compile("[A-Za-z0-9_-]+\\.[A-Za-z0-9_-]+\\.[A-Za-z0-9_-]+");

    private RecuperacionClaveService() {
    }

    public static void solicitarRecuperacion(String correo, String contextPath)
            throws SQLException, MessagingException {
        int minutos = Configuracion.tokenRecuperacionMinutos();
        if (minutos < 1) {
            throw new IllegalStateException("TOKEN_RECUPERACION_MINUTOS debe ser mayor que cero.");
        }

        String correoNormalizado = AutenticacionService.normalizarCorreo(correo);
        String token = generarToken(correoNormalizado, minutos);
        String tokenHash = hashToken(token);
        UsuarioModelo usuarios = new UsuarioModelo();
        boolean cuentaEncontrada = usuarios.crearTokenRecuperacion(correoNormalizado, tokenHash,
                LocalDateTime.now(ZoneOffset.UTC).plusMinutes(minutos));
        if (!cuentaEncontrada) {
            return;
        }

        String enlace = construirEnlace(contextPath, token);
        enviarCorreo(correoNormalizado, enlace, minutos);
    }

    public static boolean tokenValido(String token) throws SQLException {
        return FORMATO_TOKEN.matcher(token == null ? "" : token).matches()
                && jwtValido(token)
                && new UsuarioModelo().tokenRecuperacionValido(hashToken(token));
    }

    public static boolean restablecerClave(String token, String nuevaClave) throws SQLException {
        if (!FORMATO_TOKEN.matcher(token == null ? "" : token).matches()) {
            return false;
        }
        if (!jwtValido(token)) {
            return false;
        }
        String[] credencial = AutenticacionService.generarCredencial(nuevaClave);
        return new UsuarioModelo().actualizarClaveConToken(hashToken(token), credencial[0], credencial[1]);
    }

    private static SecretKey claveJwt() {
        String secreto = Configuracion.jwtSecreto();
        if (secreto == null || secreto.length() < 32) {
            throw new IllegalStateException("JWT_SECRETO debe tener al menos 32 caracteres.");
        }
        return Keys.hmacShaKeyFor(secreto.getBytes(StandardCharsets.UTF_8));
    }

    private static String generarToken(String correo, int minutos) {
        Instant ahora = Instant.now();
        return Jwts.builder()
                .subject(correo)
                .id(UUID.randomUUID().toString())
                .issuedAt(Date.from(ahora))
                .expiration(Date.from(ahora.plus(minutos, ChronoUnit.MINUTES)))
                .signWith(claveJwt())
                .compact();
    }

    private static boolean jwtValido(String token) {
        try {
            Jwts.parser().verifyWith(claveJwt()).build().parseSignedClaims(token);
            return true;
        } catch (JwtException | IllegalArgumentException errorJwt) {
            return false;
        }
    }

    private static String hashToken(String token) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(token.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException errorAlgoritmo) {
            throw new IllegalStateException("No se pudo generar el token de recuperación.", errorAlgoritmo);
        }
    }

    private static String construirEnlace(String contextPath, String token) {
        String baseUrl = Configuracion.appBaseUrl().replaceAll("/+$", "");
        URI uri;
        try {
            uri = URI.create(baseUrl);
        } catch (IllegalArgumentException errorUrl) {
            throw new IllegalStateException("APP_BASE_URL no es una URL válida.", errorUrl);
        }
        String esquema = uri.getScheme();
        boolean localHttp = "http".equalsIgnoreCase(esquema)
                && ("localhost".equalsIgnoreCase(uri.getHost()) || "127.0.0.1".equals(uri.getHost()));
        boolean https = "https".equalsIgnoreCase(esquema) && uri.getHost() != null;
        if (!(localHttp || https) || uri.getRawUserInfo() != null || uri.getRawQuery() != null
                || uri.getRawFragment() != null || (uri.getRawPath() != null
                && !uri.getRawPath().isEmpty() && !"/".equals(uri.getRawPath()))) {
            throw new IllegalStateException("APP_BASE_URL debe usar HTTPS (HTTP solo se permite en localhost).");
        }
        return baseUrl + contextPath + "/recuperar?token=" + token;
    }

    private static void enviarCorreo(String destinatario, String enlace, int minutos) throws MessagingException {
        String host = Configuracion.smtpHost();
        String remitente = Configuracion.smtpRemitente();
        boolean autenticacion = Configuracion.smtpAutenticacion();
        boolean startTls = Configuracion.smtpStartTls();
        String usuario = Configuracion.smtpUsuario();
        String clave = Configuracion.smtpClave();
        if (host.isBlank() || remitente.isBlank()
                || (autenticacion && (usuario.isBlank() || clave.isBlank()))) {
            throw new IllegalStateException("Configura SMTP_HOST, SMTP_REMITENTE y las credenciales SMTP.");
        }
        if (autenticacion && !startTls) {
            throw new IllegalStateException("Activa SMTP_STARTTLS cuando SMTP_AUTENTICACION está habilitada.");
        }

        Properties propiedades = new Properties();
        propiedades.put("mail.smtp.host", host);
        propiedades.put("mail.smtp.port", String.valueOf(Configuracion.smtpPuerto()));
        propiedades.put("mail.smtp.auth", String.valueOf(autenticacion));
        propiedades.put("mail.smtp.starttls.enable", String.valueOf(startTls));
        propiedades.put("mail.smtp.starttls.required", String.valueOf(startTls));
        propiedades.put("mail.smtp.connectiontimeout", "10000");
        propiedades.put("mail.smtp.timeout", "10000");
        propiedades.put("mail.smtp.writetimeout", "10000");

        Authenticator autenticador = autenticacion
                ? new Authenticator() {
                    @Override
                    protected PasswordAuthentication getPasswordAuthentication() {
                        return new PasswordAuthentication(usuario, clave);
                    }
                }
                : null;
        Session sesion = Session.getInstance(propiedades, autenticador);
        MimeMessage mensaje = new MimeMessage(sesion);
        mensaje.setFrom(new InternetAddress(remitente, true));
        mensaje.setRecipient(Message.RecipientType.TO, new InternetAddress(destinatario, true));
        mensaje.setSubject("Restablece tu contraseña de CDGM Futsal", StandardCharsets.UTF_8.name());
        mensaje.setText("Recibimos una solicitud para cambiar la contraseña de tu cuenta de CDGM Futsal.\n\n"
                + "Abre este enlace para elegir una contraseña nueva:\n" + enlace + "\n\n"
                + "El enlace vence en " + minutos + " minutos y solo puede usarse una vez. "
                + "Si no solicitaste este cambio, ignora este correo.", StandardCharsets.UTF_8.name());
        Transport.send(mensaje);
    }
}