package com.proyectobd.backend.security;

/**
 * Excepcion lanzada cuando una solicitud carece de credenciales o sesion valida (HTTP 401).
 */
public class UnauthorizedException extends RuntimeException {
    public UnauthorizedException(String message) {
        super(message);
    }
}
