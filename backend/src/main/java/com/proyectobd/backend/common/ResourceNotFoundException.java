package com.proyectobd.backend.common;

/**
 * Excepcion de dominio cuando un recurso consultado no existe en la base de datos.
 */
public class ResourceNotFoundException extends RuntimeException {

    public ResourceNotFoundException(String message) {
        super(message);
    }
}
