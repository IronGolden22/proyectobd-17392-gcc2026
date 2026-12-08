package com.proyectobd.backend.security;

/**
 * Identidad autenticada del usuario actual extraida del token de sesion.
 */
public record AuthPrincipal(
        ActorRole role,
        String identificador,
        String codLicencia,
        String nombreMostrar
) {
    public static final AuthPrincipal ANONIMO =
            new AuthPrincipal(ActorRole.ANONIMO, "ANONIMO", null, "Anonimo");

    public boolean isAuthenticated() {
        return role != ActorRole.ANONIMO;
    }

    public boolean isAdminSistema() {
        return role == ActorRole.ADMIN_SISTEMA;
    }

    public boolean isSelf(String targetIdentificador) {
        return identificador != null
                && targetIdentificador != null
                && identificador.trim().equalsIgnoreCase(targetIdentificador.trim());
    }

    public boolean isSelfGuia(String nroRtn, String targetCodLicencia) {
        return role == ActorRole.GUIA_TURISTICO
                && isSelf(nroRtn)
                && codLicencia != null
                && targetCodLicencia != null
                && codLicencia.trim().equalsIgnoreCase(targetCodLicencia.trim());
    }
}
