package com.mycompany.mavenproject2.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

/**
 * Almacenamiento seguro de contraseñas.
 *
 * <p>Las contraseñas nuevas se guardan con PBKDF2-HMAC-SHA256, una sal aleatoria
 * distinta por usuario y 65.000 iteraciones, con el formato
 * {@code pbkdf2$iteraciones$sal$hash} (Base64). Los hashes antiguos
 * (SHA-256 con sal fija) se siguen aceptando y se actualizan al formato nuevo
 * la próxima vez que el usuario inicia sesión.</p>
 */
public final class PasswordUtil {

    private static final String PREFIJO = "pbkdf2";
    private static final int ITERACIONES = 65000;
    private static final int BYTES_SAL = 16;
    private static final int BITS_HASH = 256;
    /** Sal fija del esquema anterior; solo se usa para validar hashes antiguos. */
    private static final String SAL_LEGADA = "DUTS-PAY-UTS-2026";
    private static final String CARACTERES = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789";
    private static final SecureRandom RANDOM = new SecureRandom();

    private PasswordUtil() {
    }

    public static String hash(String clavePlano) {
        if (clavePlano == null) {
            clavePlano = "";
        }
        byte[] sal = new byte[BYTES_SAL];
        RANDOM.nextBytes(sal);
        byte[] resultado = pbkdf2(clavePlano, sal, ITERACIONES);
        return PREFIJO + "$" + ITERACIONES + "$"
                + Base64.getEncoder().encodeToString(sal) + "$"
                + Base64.getEncoder().encodeToString(resultado);
    }

    public static boolean verificar(String clavePlano, String hashGuardado) {
        if (hashGuardado == null || clavePlano == null) {
            return false;
        }
        if (hashGuardado.startsWith(PREFIJO + "$")) {
            String[] partes = hashGuardado.split("\\$");
            if (partes.length != 4) {
                return false;
            }
            try {
                int iteraciones = Integer.parseInt(partes[1]);
                byte[] sal = Base64.getDecoder().decode(partes[2]);
                byte[] esperado = Base64.getDecoder().decode(partes[3]);
                return MessageDigest.isEqual(esperado, pbkdf2(clavePlano, sal, iteraciones));
            } catch (IllegalArgumentException ex) {
                return false;
            }
        }
        return MessageDigest.isEqual(
                hashLegado(clavePlano).toLowerCase().getBytes(StandardCharsets.UTF_8),
                hashGuardado.toLowerCase().getBytes(StandardCharsets.UTF_8));
    }

    /** true si el hash guardado usa el esquema antiguo y conviene regenerarlo. */
    public static boolean necesitaActualizar(String hashGuardado) {
        return hashGuardado != null && !hashGuardado.startsWith(PREFIJO + "$");
    }

    /** Genera una contraseña temporal para el proceso de recuperación. */
    public static String generarTemporal() {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < 8; i++) {
            sb.append(CARACTERES.charAt(RANDOM.nextInt(CARACTERES.length())));
        }
        return sb.toString();
    }

    private static byte[] pbkdf2(String clave, byte[] sal, int iteraciones) {
        try {
            PBEKeySpec spec = new PBEKeySpec(clave.toCharArray(), sal, iteraciones, BITS_HASH);
            return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
        } catch (Exception ex) {
            throw new IllegalStateException("No fue posible cifrar la contraseña", ex);
        }
    }

    private static String hashLegado(String clavePlano) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] bytes = digest.digest((SAL_LEGADA + clavePlano).getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : bytes) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception ex) {
            throw new IllegalStateException("No fue posible cifrar la contraseña", ex);
        }
    }
}
