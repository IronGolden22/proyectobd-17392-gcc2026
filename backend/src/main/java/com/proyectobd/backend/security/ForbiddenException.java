package com.proyectobd.backend.security;

/**
 * Excepcion lanzada cuando el rol autenticado no tiene permiso sobre un recurso u operacion (HTTP 403).
 */
public class ForbiddenException extends RuntimeException {
    public ForbiddenException(String message) {
        super(message);
    }
}
