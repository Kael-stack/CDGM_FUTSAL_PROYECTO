package com.cdgm.futsal.services;

import com.cdgm.futsal.models.UsuarioModelo;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.sql.SQLException;
import java.text.Normalizer;
import java.util.Base64;
import java.util.Locale;
import java.util.Map;

/**
 * AutenticacionService  -  Paquete SERVICES  ·  Taller 2
 * Antes (taller 1) las cuentas se guardaban en un archivo users.db.
 * Ahora se leen de la tabla "usuarios" de MySQL con el MISMO formato:
 *     PBKDF2-SHA256, 120 000 iteraciones, salt de 16 bytes, todo en Base64.
 * Por eso funcionan las contraseñas de ejemplo del script (Futsal2026*).
 */
public final class AutenticacionService {

    private static final int LARGO_SALT = 16;
    private static final int LARGO_HASH_BITS = 256;
    private static final int ITERACIONES = 120_000;
    private static final SecureRandom ALEATORIO = new SecureRandom();

    private AutenticacionService() {
    }

    /** Resultado del login: la fila del usuario (sin la contraseña) o null si correo/clave no coinciden. */
    public static Map<String, Object> autenticar(String correo, String clave) throws SQLException {
        if (correo == null || clave == null || correo.isBlank() || clave.isEmpty()) {
            return null;
        }
        Map<String, Object> usuario = new UsuarioModelo().buscarCredencialPorCorreo(normalizarCorreo(correo));
        if (usuario == null) {
            return null;
        }
        boolean claveCorrecta = verificarClave(clave, (String) usuario.get("pass_usuario"),
                (String) usuario.get("salt_usuario"));
        usuario.remove("pass_usuario");          // ya no se necesitan: no salen de aquí
        usuario.remove("salt_usuario");
        return claveCorrecta ? usuario : null;
    }

    /** Nueva credencial: [0] = hash en Base64, [1] = salt en Base64. */
    public static String[] generarCredencial(String clave) {
        byte[] salt = new byte[LARGO_SALT];
        ALEATORIO.nextBytes(salt);
        Base64.Encoder base64 = Base64.getEncoder();
        return new String[]{base64.encodeToString(derivarHash(clave, salt)), base64.encodeToString(salt)};
    }

    public static boolean verificarClave(String clave, String hashBase64, String saltBase64) {
        try {
            byte[] salt = Base64.getDecoder().decode(saltBase64);
            byte[] hashGuardado = Base64.getDecoder().decode(hashBase64);
            return MessageDigest.isEqual(hashGuardado, derivarHash(clave, salt));   // comparación en tiempo constante
        } catch (IllegalArgumentException | NullPointerException errorFormato) {
            return false;
        }
    }

    public static String normalizarCorreo(String correo) {
        return correo.trim().toLowerCase(Locale.ROOT);
    }

    /** "ÁRBITRO", "Árbitro" y "arbitro" -> "ARBITRO" (para comparar el rol elegido en el login). */
    public static String normalizarRol(String rol) {
        if (rol == null) {
            return "";
        }
        String sinTildes = Normalizer.normalize(rol, Normalizer.Form.NFD).replaceAll("\\p{M}", "");
        return sinTildes.trim().toUpperCase(Locale.ROOT);
    }

    private static byte[] derivarHash(String clave, byte[] salt) {
        PBEKeySpec especificacion = new PBEKeySpec(clave.toCharArray(), salt, ITERACIONES, LARGO_HASH_BITS);
        try {
            return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(especificacion).getEncoded();
        } catch (GeneralSecurityException errorCifrado) {
            throw new IllegalStateException("No se pudo proteger la contraseña.", errorCifrado);
        } finally {
            especificacion.clearPassword();
        }
    }
}
