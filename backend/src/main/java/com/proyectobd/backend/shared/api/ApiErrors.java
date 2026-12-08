// Christian Villera · infraestructura común de HU-15 a HU-28.
package com.proyectobd.backend.shared.api;

import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;
import org.springframework.dao.DataAccessException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice(basePackages = {
    "com.proyectobd.backend.rutas",
    "com.proyectobd.backend.ra",
    "com.proyectobd.backend.promocionesincidencias",
    "com.proyectobd.backend.shared"
})
public class ApiErrors {
    public record ErrorBody(String code, String message, Map<String, String> fieldErrors) {}

    @ExceptionHandler(ApiException.class)
    public ResponseEntity<ErrorBody> negocio(ApiException error) {
        return respuesta(error.status(), error.code(), error.getMessage());
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ErrorBody> formulario(MethodArgumentNotValidException error) {
        Map<String, String> campos = new LinkedHashMap<>();
        error.getBindingResult().getFieldErrors()
            .forEach(campo -> campos.putIfAbsent(campo.getField(), campo.getDefaultMessage()));
        return ResponseEntity.badRequest().body(new ErrorBody("FORMATO_INVALIDO", "Revisa los campos.", campos));
    }

    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<ErrorBody> json() {
        return respuesta(HttpStatus.BAD_REQUEST, "FORMATO_INVALIDO", "Revisa el formato de la solicitud.");
    }

    @ExceptionHandler({DataAccessException.class, org.springframework.transaction.TransactionSystemException.class})
    public ResponseEntity<ErrorBody> baseDatos(RuntimeException error) {
        Throwable cause = error;
        while (cause != null && !(cause instanceof SQLException)) {
            cause = cause.getCause();
        }
        String state = cause instanceof SQLException sql && sql.getSQLState() != null ? sql.getSQLState() : "";
        return switch (state) {
            case "23505" -> respuesta(HttpStatus.CONFLICT, "DUPLICADO", "El registro ya existe.");
            case "23503" -> respuesta(HttpStatus.CONFLICT, "REFERENCIA", "Revisa las referencias del registro.");
            case "23502", "23514", "RV001" ->
                respuesta(HttpStatus.UNPROCESSABLE_CONTENT, "REGLA_DE_NEGOCIO", "La operación incumple una regla de datos.");
            case "55P03", "40001", "40P01" ->
                respuesta(HttpStatus.CONFLICT, "CONCURRENCIA", "Los datos cambiaron durante la operación.");
            default -> respuesta(HttpStatus.INTERNAL_SERVER_ERROR, "ERROR_PERSISTENCIA", "No se pudo completar la operación.");
        };
    }

    private static ResponseEntity<ErrorBody> respuesta(HttpStatus status, String code, String message) {
        return ResponseEntity.status(status).body(new ErrorBody(code, message, Map.of()));
    }
}
