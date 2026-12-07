package com.proyectobd.backend.auth;

/**
 * Respuesta de autenticacion emitida por ga_fn_autenticar_usuario.
 */
public record AuthResponse(
        String tipoActor,
        String identificador,
        String codLicencia,
        String nombreMostrar,
        String estadoCuenta,
        boolean autenticado,
        String mensaje
) {
}
