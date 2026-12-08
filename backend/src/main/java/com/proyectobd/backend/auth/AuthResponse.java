package com.proyectobd.backend.auth;

/**
 * Respuesta de autenticacion emitida por ga_fn_autenticar_usuario con token de sesion firmado.
 */
public record AuthResponse(
        String tipoActor,
        String identificador,
        String codLicencia,
        String nombreMostrar,
        String estadoCuenta,
        boolean autenticado,
        String mensaje,
        String token
) {
}
