package com.proyectobd.backend.common;

import com.proyectobd.backend.security.ForbiddenException;
import com.proyectobd.backend.security.UnauthorizedException;
import org.springframework.dao.DataAccessException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

import java.sql.SQLException;
import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Manejador centralizado de errores HTTP y traduccion de excepciones SQL/PostgreSQL
 * (constraints CHECK/UNIQUE/FK y triggers diferibles RM-01, RM-02, RM-12, RM-13, HU-07..HU-14).
 */
@RestControllerAdvice(basePackages = {
    "com.proyectobd.backend.auth",
    "com.proyectobd.backend.dashboard",
    "com.proyectobd.backend.hitos",
    "com.proyectobd.backend.operacion",
    "com.proyectobd.backend.territorio",
    "com.proyectobd.backend.usuarios"
})
public class GlobalExceptionHandler {

    private static final Pattern RULE_PATTERN = Pattern.compile("\\b(RM-\\d{2}|HU-\\d{2}|RE-\\d{2})\\b");
    private static final Pattern CONSTRAINT_PATTERN = Pattern.compile("[\"«]([a-z0-9_]+)[\"»]", Pattern.CASE_INSENSITIVE);

    @ExceptionHandler(UnauthorizedException.class)
    public ResponseEntity<ApiErrorResponse> handleUnauthorized(UnauthorizedException ex) {
        return buildResponse(HttpStatus.UNAUTHORIZED, "SESION_INVALIDA", ex.getMessage(), Map.of());
    }

    @ExceptionHandler(ForbiddenException.class)
    public ResponseEntity<ApiErrorResponse> handleForbidden(ForbiddenException ex) {
        return buildResponse(HttpStatus.FORBIDDEN, "ACCESO_DENEGADO", ex.getMessage(), Map.of());
    }

    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ApiErrorResponse> handleNotFound(ResourceNotFoundException ex) {
        return buildResponse(HttpStatus.NOT_FOUND, "RECURSO_NO_ENCONTRADO", ex.getMessage(), Map.of());
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ApiErrorResponse> handleValidation(MethodArgumentNotValidException ex) {
        Map<String, String> campos = new LinkedHashMap<>();
        for (FieldError error : ex.getBindingResult().getFieldErrors()) {
            campos.putIfAbsent(error.getField(), error.getDefaultMessage());
        }
        String detalle = campos.isEmpty()
                ? "Error de validacion en los datos enviados."
                : campos.values().iterator().next();
        return buildResponse(HttpStatus.BAD_REQUEST, "VALIDACION_CAMPOS", detalle, campos);
    }

    @ExceptionHandler({
            IllegalArgumentException.class,
            MissingServletRequestParameterException.class,
            MethodArgumentTypeMismatchException.class,
            HttpMessageNotReadableException.class
    })
    public ResponseEntity<ApiErrorResponse> handleBadRequest(Exception ex) {
        String mensaje = ex.getMessage() != null ? ex.getMessage() : "Solicitud invalida.";
        if (ex instanceof HttpMessageNotReadableException) {
            mensaje = "El cuerpo JSON de la solicitud tiene un formato invalido o tipos incompatibles.";
        }
        return buildResponse(HttpStatus.BAD_REQUEST, "SOLICITUD_INVALIDA", mensaje, Map.of());
    }

    @ExceptionHandler({DataAccessException.class, SQLException.class})
    public ResponseEntity<ApiErrorResponse> handleDatabaseException(Exception ex) {
        SQLException sqlEx = findSqlException(ex);
        if (sqlEx == null) {
            return buildResponse(
                    HttpStatus.BAD_REQUEST,
                    "ERROR_BD",
                    ex.getMessage() != null ? ex.getMessage() : "Error al ejecutar la operacion en base de datos.",
                    Map.of()
            );
        }

        String sqlState = sqlEx.getSQLState() != null ? sqlEx.getSQLState() : "";
        String rawMessage = sqlEx.getMessage() != null ? sqlEx.getMessage() : "";
        String firstLine = rawMessage.split("\\r?\\n")[0]
                .replaceFirst("^(?i)ERROR:\\s*", "")
                .trim();

        String constraint = extractConstraintName(firstLine);
        Translation translated = translateSqlError(sqlState, constraint, firstLine);
        HttpStatus status = "23505".equals(sqlState) ? HttpStatus.CONFLICT : HttpStatus.BAD_REQUEST;
        return buildResponse(status, translated.codigoRegla(), translated.mensaje(), Map.of());
    }

    private SQLException findSqlException(Throwable ex) {
        SQLException deepest = null;
        Throwable current = ex;
        while (current != null) {
            if (current instanceof SQLException sql && sql.getSQLState() != null) {
                deepest = sql;
            }
            current = current.getCause();
        }
        if (deepest != null) {
            return deepest;
        }
        current = ex;
        while (current != null) {
            if (current instanceof SQLException sql) {
                return sql;
            }
            current = current.getCause();
        }
        return null;
    }

    private String extractConstraintName(String firstLine) {
        Matcher matcher = CONSTRAINT_PATTERN.matcher(firstLine);
        while (matcher.find()) {
            String candidate = matcher.group(1).toLowerCase();
            if (candidate.startsWith("ga_")
                    || candidate.startsWith("chk_")
                    || candidate.startsWith("uq_")
                    || candidate.startsWith("fk_")
                    || candidate.endsWith("_pkey")) {
                return candidate;
            }
        }
        return "";
    }

    private Translation translateSqlError(String sqlState, String constraint, String msg) {
        Matcher ruleMatcher = RULE_PATTERN.matcher(msg);
        if (ruleMatcher.find()) {
            return new Translation(ruleMatcher.group(1), msg);
        }

        if (msg.contains("cerrado permanentemente")) {
            return new Translation("HU-10", msg);
        }
        if (msg.contains("al menos 8 caracteres") || msg.contains("contraseña")) {
            return new Translation("SEGURIDAD_CLAVE", msg);
        }

        return switch (constraint) {
            case "ga_uq_hito_coordenada_3d" -> new Translation(
                    "HU-13",
                    "HU-13 violada: ya existe un hito registrado exactamente en esas mismas coordenadas 3D (latitud, longitud y altitud_msnm)."
            );
            case "ga_uq_hito_nombre_normalizado_parroquia" -> new Translation(
                    "HU-12",
                    "HU-12 violada: ya existe un hito con ese mismo nombre normalizado en la parroquia y municipio seleccionados."
            );
            case "ga_chk_comercio_formato_rif" -> new Translation(
                    "HU-05 / RE-15",
                    "Formato de RIF comercial invalido. Debe cumplir el patron ^[JVEGP]-[0-9]{8}-[0-9]$ (ej. J-40123456-7)."
            );
            case "ga_chk_ente_formato_rif" -> new Translation(
                    "HU-06 / RE-16",
                    "Formato de RIF gubernamental invalido. Debe cumplir el patron ^G-[0-9]{8}-[0-9]$ (ej. G-20001234-5)."
            );
            case "ga_chk_ente_nivel_competencia" -> new Translation(
                    "HU-06",
                    "Nivel de competencia invalido. Valores permitidos: nacional, estadal o municipal."
            );
            case "ga_chk_comercio_aforo_positivo" -> new Translation(
                    "HU-05 / RE-15",
                    "El aforo maximo del comercio aliado debe ser mayor que cero."
            );
            case "ga_chk_visitante_grupo_sanguineo" -> new Translation(
                    "HU-01",
                    "Grupo sanguineo invalido. Valores permitidos: O+, O-, A+, A-, B+, B-, AB+, AB-."
            );
            case "ga_chk_visitante_formato_correo", "ga_chk_guia_formato_correo",
                    "ga_chk_comercio_formato_correo", "ga_chk_ente_formato_correo" -> new Translation(
                    "HU-08",
                    "El formato del correo electronico de contacto no es valido."
            );
            case "ga_uq_visitante_correo_contacto", "ga_uq_guia_correo_contacto",
                    "ga_uq_comercio_correo_contacto", "ga_uq_ente_correo_contacto" -> new Translation(
                    "CORREO_DUPLICADO",
                    "El correo de contacto indicado ya se encuentra registrado en otro usuario de esa categoria."
            );
            case "ga_uq_comercio_razon_social" -> new Translation(
                    "HU-05",
                    "Ya existe un comercio aliado registrado con esa misma razon social."
            );
            case "ga_uq_ente_denominacion_oficial" -> new Translation(
                    "HU-06",
                    "Ya existe un ente publico registrado con esa misma denominacion oficial."
            );
            case "ga_chk_hito_estado_operativo" -> new Translation(
                    "HU-10",
                    "Estado operativo de hito invalido. Use: disponible, en restauracion, clausurado temporalmente o cerrado permanentemente."
            );
            case "ga_chk_categoria_hito_catalogo" -> new Translation(
                    "HU-10 / RE-02",
                    "Categoria de hito invalida. Use: historico, religioso, natural, gastronomico, recreativo o descanso."
            );
            case "ga_chk_hito_coordenadas_geodesicas" -> new Translation(
                    "HU-11 / HU-13",
                    "Coordenadas fuera de rango geodesico: latitud [-90, 90], longitud [-180, 180], altitud [-500, 9000] msnm."
            );
            case "ga_chk_guia_trayectoria_tarifa" -> new Translation(
                    "HU-03 / RE-14",
                    "Los anos de trayectoria y la tarifa horaria del guia no pueden ser negativos."
            );
            case "ga_fk_hito_parroquia" -> new Translation(
                    "HU-09 / HU-10",
                    "La combinacion Estado / Municipio / Parroquia indicada no existe en la jerarquia politico-territorial."
            );
            case "ga_fk_guia_zona_municipio" -> new Translation(
                    "HU-03 / HU-04",
                    "La zona geografica (Estado / Municipio) asignada al guia no existe en el catalogo territorial."
            );
            case "ga_fk_acompana_ruta_ruta" -> new Translation(
                    "HU-03 / RM-13",
                    "La ruta turistica seleccionada para el guia no existe en el catalogo de rutas."
            );
            default -> {
                if ("23505".equals(sqlState)) {
                    yield new Translation("CLAVE_DUPLICADA", "Ya existe un registro con ese identificador o clave unica en la plataforma.");
                }
                if ("23503".equals(sqlState)) {
                    yield new Translation("INTEGRIDAD_REFERENCIAL", "Referencia territorial o de entidad inexistente: " + msg);
                }
                if ("23514".equals(sqlState)) {
                    yield new Translation("RESTRICCION_DOMINIO", "Los datos incumplen una restriccion de dominio: " + msg);
                }
                yield new Translation("REGLA_BD", msg);
            }
        };
    }

    private ResponseEntity<ApiErrorResponse> buildResponse(
            HttpStatus status,
            String codigoRegla,
            String mensaje,
            Map<String, String> campos
    ) {
        return ResponseEntity.status(status).body(new ApiErrorResponse(
                Instant.now(),
                status.value(),
                codigoRegla,
                mensaje,
                campos
        ));
    }

    private record Translation(String codigoRegla, String mensaje) {
    }
}
