package com.proyectobd.backend.common;

import java.time.Instant;
import java.util.Map;

/**
 * Respuesta estandarizada de error para la API REST de RutasVenezuela.
 */
public record ApiErrorResponse(
        Instant timestamp,
        int status,
        String codigoRegla,
        String mensaje,
        Map<String, String> campos
) {
}
