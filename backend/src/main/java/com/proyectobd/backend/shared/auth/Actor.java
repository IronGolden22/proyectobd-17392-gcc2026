package com.proyectobd.backend.shared.auth;

import java.util.Set;

public record Actor(Tipo tipo, String identificador, String codigoLicencia,
                    String nombreMostrar, Set<Permiso> permisos) {
    public enum Tipo { VISITANTE, GUIA_TURISTICO, COMERCIO_ALIADO, ENTE_PUBLICO }
    public enum Permiso { ADMIN_PATRIMONIAL, OPERADOR_TRANSPORTE }
}
