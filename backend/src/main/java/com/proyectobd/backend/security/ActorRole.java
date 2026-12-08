package com.proyectobd.backend.security;

import java.util.Locale;

/**
 * Mapeo estricto entre los roles funcionales de la aplicacion y los roles de PostgreSQL.
 */
public enum ActorRole {
    ANONIMO("rol_anonimo"),
    VISITANTE("rol_visitante"),
    GUIA_TURISTICO("rol_guia_turistico"),
    COMERCIO_ALIADO("rol_comercio_aliado"),
    ENTE_PUBLICO("rol_ente_publico"),
    ADMIN_PATRIMONIAL("rol_admin_patrimonial"),
    ADMIN_SISTEMA("rol_admin_sistema");

    private final String pgRole;

    ActorRole(String pgRole) {
        this.pgRole = pgRole;
    }

    public String pgRole() {
        return pgRole;
    }

    public static ActorRole fromTipoActor(String tipoActor) {
        if (tipoActor == null || tipoActor.isBlank()) {
            throw new IllegalArgumentException("Tipo de actor invalido.");
        }
        return switch (tipoActor.trim().toUpperCase(Locale.ROOT)) {
            case "VISITANTE" -> VISITANTE;
            case "GUIA_TURISTICO" -> GUIA_TURISTICO;
            case "COMERCIO_ALIADO" -> COMERCIO_ALIADO;
            case "ENTE_PUBLICO" -> ENTE_PUBLICO;
            case "ADMIN_PATRIMONIAL" -> ADMIN_PATRIMONIAL;
            case "ADMIN_SISTEMA" -> ADMIN_SISTEMA;
            default -> throw new IllegalArgumentException("Tipo de actor desconocido: " + tipoActor);
        };
    }
}
