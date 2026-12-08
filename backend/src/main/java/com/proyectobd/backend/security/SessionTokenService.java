package com.proyectobd.backend.security;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Instant;
import java.util.Base64;

/**
 * Emision y verificacion de tokens de sesion firmados con HMAC-SHA256.
 */
@Component
public class SessionTokenService {

    private static final String HMAC_ALG = "HmacSHA256";
    private final byte[] secretBytes;
    private final long ttlSeconds;

    public SessionTokenService(
            @Value("${app.security.token-secret}") String secret,
            @Value("${app.security.token-ttl-seconds:28800}") long ttlSeconds
    ) {
        this.secretBytes = secret.getBytes(StandardCharsets.UTF_8);
        this.ttlSeconds = ttlSeconds;
    }

    public String issueToken(AuthPrincipal principal) {
        if (principal == null || !principal.isAuthenticated()) {
            throw new IllegalArgumentException("No se puede emitir token para usuario anonimo.");
        }
        long exp = Instant.now().getEpochSecond() + ttlSeconds;
        String payload = String.join("\n",
                encode(principal.role().name()),
                encode(principal.identificador()),
                encode(principal.codLicencia() != null ? principal.codLicencia() : ""),
                encode(principal.nombreMostrar() != null ? principal.nombreMostrar() : ""),
                Long.toString(exp)
        );
        String payloadB64 = Base64.getUrlEncoder().withoutPadding()
                .encodeToString(payload.getBytes(StandardCharsets.UTF_8));
        String sigB64 = sign(payloadB64);
        return payloadB64 + "." + sigB64;
    }

    public AuthPrincipal verifyToken(String token) {
        if (token == null || token.isBlank()) {
            throw new UnauthorizedException("Token de sesion ausente.");
        }
        String[] parts = token.split("\\.");
        if (parts.length != 2) {
            throw new UnauthorizedException("Token de sesion invalido.");
        }
        String expectedSig = sign(parts[0]);
        if (!MessageDigest.isEqual(
                expectedSig.getBytes(StandardCharsets.UTF_8),
                parts[1].getBytes(StandardCharsets.UTF_8))) {
            throw new UnauthorizedException("Firma de token invalida.");
        }

        String decoded;
        try {
            decoded = new String(Base64.getUrlDecoder().decode(parts[0]), StandardCharsets.UTF_8);
        } catch (IllegalArgumentException ex) {
            throw new UnauthorizedException("Token de sesion corrupto.");
        }

        String[] fields = decoded.split("\n", -1);
        if (fields.length != 5) {
            throw new UnauthorizedException("Estructura de token invalida.");
        }

        long exp;
        try {
            exp = Long.parseLong(fields[4]);
        } catch (NumberFormatException ex) {
            throw new UnauthorizedException("Expiracion de token invalida.");
        }
        if (Instant.now().getEpochSecond() > exp) {
            throw new UnauthorizedException("La sesion ha expirado. Inicia sesion nuevamente.");
        }

        ActorRole role;
        try {
            role = ActorRole.valueOf(decode(fields[0]));
        } catch (IllegalArgumentException ex) {
            throw new UnauthorizedException("Rol de sesion invalido.");
        }
        if (role == ActorRole.ANONIMO) {
            throw new UnauthorizedException("Rol de token no permitido.");
        }

        String id = decode(fields[1]);
        String lic = decode(fields[2]);
        String nombre = decode(fields[3]);
        return new AuthPrincipal(role, id, lic.isEmpty() ? null : lic, nombre);
    }

    private String sign(String data) {
        try {
            Mac mac = Mac.getInstance(HMAC_ALG);
            mac.init(new SecretKeySpec(secretBytes, HMAC_ALG));
            byte[] raw = mac.doFinal(data.getBytes(StandardCharsets.UTF_8));
            return Base64.getUrlEncoder().withoutPadding().encodeToString(raw);
        } catch (Exception ex) {
            throw new IllegalStateException("Error al firmar token de sesion.", ex);
        }
    }

    private static String encode(String value) {
        return Base64.getUrlEncoder().withoutPadding()
                .encodeToString(value.getBytes(StandardCharsets.UTF_8));
    }

    private static String decode(String value) {
        return new String(Base64.getUrlDecoder().decode(value), StandardCharsets.UTF_8);
    }
}
