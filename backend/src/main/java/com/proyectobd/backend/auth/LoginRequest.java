package com.proyectobd.backend.auth;

import jakarta.validation.constraints.NotBlank;

/**
 * Solicitud de autenticacion unificada multi-actor.
 */
public record LoginRequest(
        @NotBlank(message = "El identificador es obligatorio.")
        String identificador,
        @NotBlank(message = "La contraseña es obligatoria.")
        String contrasena,
        String codLicencia
) {
}
