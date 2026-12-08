package com.proyectobd.backend.hitos;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;

import java.math.BigDecimal;
import java.util.List;

/**
 * DTOs para hitos turisticos 3D, ficha integral, geodesia y coexistencia vertical (HU-10 a HU-14).
 */
public final class HitoDtos {

    private HitoDtos() {
    }

    public record HitoCatalogoDto(
            String nombreEstado,
            String nombreMunicipio,
            String nombreParroquia,
            String nombreHito,
            BigDecimal latitud,
            BigDecimal longitud,
            BigDecimal altitudMsnm,
            String estadoOperativo,
            boolean libreAcceso,
            List<String> categorias
    ) {
    }

    public record AnclajeRaDto(
            String codigoRecurso3d,
            BigDecimal latitudRa,
            BigDecimal longitudRa,
            BigDecimal altitudSuelo,
            BigDecimal azimut,
            BigDecimal inclinacion,
            BigDecimal rotacion,
            BigDecimal radioActivacionM,
            BigDecimal escalaVisual
    ) {
    }

    public record ParadaCercanaDto(
            String codigoTerminal,
            String nombreDescriptivo,
            String modalidadTransp,
            BigDecimal distanciaMetros,
            String estadoDisponib
    ) {
    }

    public record HitoFichaIntegralDto(
            String nombreEstado,
            String nombreMunicipio,
            String nombreParroquia,
            String nombreHito,
            BigDecimal latitud,
            BigDecimal longitud,
            BigDecimal altitudMsnm,
            String estadoOperativo,
            boolean libreAcceso,
            String historia,
            List<String> categorias,
            List<String> horariosVisita,
            List<String> cronogramaEventos,
            long cantidadAnclajesRa,
            List<String> rutasAsociadas,
            List<AnclajeRaDto> anclajesRa,
            List<ParadaCercanaDto> paradasCercanas
    ) {
    }

    public record RegistrarHitoRequest(
            @NotBlank(message = "El estado es obligatorio.")
            String nombreEstado,
            @NotBlank(message = "El municipio es obligatorio.")
            String nombreMunicipio,
            @NotBlank(message = "La parroquia es obligatoria.")
            String nombreParroquia,
            @NotBlank(message = "El nombre del hito es obligatorio.")
            String nombreHito,
            @NotNull(message = "La latitud es obligatoria.")
            @DecimalMin(value = "-90.0", message = "Latitud minima -90.")
            @DecimalMax(value = "90.0", message = "Latitud maxima 90.")
            BigDecimal latitud,
            @NotNull(message = "La longitud es obligatoria.")
            @DecimalMin(value = "-180.0", message = "Longitud minima -180.")
            @DecimalMax(value = "180.0", message = "Longitud maxima 180.")
            BigDecimal longitud,
            @NotNull(message = "La altitud (msnm) es obligatoria.")
            @DecimalMin(value = "-500.0", message = "Altitud minima -500 msnm.")
            @DecimalMax(value = "9000.0", message = "Altitud maxima 9000 msnm.")
            BigDecimal altitudMsnm,
            @NotBlank(message = "El estado operativo es obligatorio.")
            @Pattern(
                    regexp = "^(?i)(disponible|en restauracion|clausurado temporalmente|cerrado permanentemente)$",
                    message = "Estado operativo invalido."
            )
            String estadoOperativo,
            @NotNull(message = "Debe indicar si es de libre acceso.")
            Boolean libreAcceso,
            @NotBlank(message = "La historia patrimonial es obligatoria.")
            String historia,
            @NotEmpty(message = "Debe seleccionar al menos una categoria oficial (HU-10).")
            List<String> categorias,
            List<String> horarios,
            List<String> cronogramaEventos
    ) {
    }

    public record ActualizarEstadoHitoRequest(
            @NotBlank(message = "El estado territorial es obligatorio.")
            String nombreEstado,
            @NotBlank(message = "El municipio territorial es obligatorio.")
            String nombreMunicipio,
            @NotBlank(message = "La parroquia territorial es obligatoria.")
            String nombreParroquia,
            @NotBlank(message = "El nombre del hito es obligatorio.")
            String nombreHito,
            @NotBlank(message = "El nuevo estado operativo es obligatorio.")
            @Pattern(
                    regexp = "^(?i)(disponible|en restauracion|clausurado temporalmente|cerrado permanentemente)$",
                    message = "Estado operativo invalido."
            )
            String nuevoEstado,
            String nuevoEvento,
            List<String> nuevosHorarios
    ) {
    }

    public record Distancia3dDto(
            BigDecimal lat1,
            BigDecimal lon1,
            BigDecimal alt1,
            BigDecimal lat2,
            BigDecimal lon2,
            BigDecimal alt2,
            BigDecimal distanciaHorizontal2dM,
            BigDecimal desnivelVerticalM,
            BigDecimal distancia3dM
    ) {
    }

    public record HitoCercano3dDto(
            String nombreEstado,
            String nombreMunicipio,
            String nombreParroquia,
            String nombreHito,
            BigDecimal latitud,
            BigDecimal longitud,
            BigDecimal altitudMsnm,
            String estadoOperativo,
            BigDecimal diferenciaAltM,
            BigDecimal distancia3dM
    ) {
    }

    public record HitoVerticalItemDto(
            String nombreEstado,
            String nombreMunicipio,
            String nombreParroquia,
            String nombreHito,
            BigDecimal altitudMsnm,
            String estadoOperativo,
            boolean libreAcceso
    ) {
    }

    public record CoexistenciaVerticalGrupoDto(
            BigDecimal latitud,
            BigDecimal longitud,
            BigDecimal altitudMinMsnm,
            BigDecimal altitudMaxMsnm,
            BigDecimal desnivelTotalM,
            List<HitoVerticalItemDto> hitos
    ) {
    }

    public record ValidacionUnicidadHitoDto(
            boolean nombreDuplicadoEnParroquia,
            boolean coordenada3dExactaDuplicada,
            boolean comparteCoordenadaHorizontalConOtraAltitud,
            List<String> hitosMismaCoordenadaHorizontal,
            String mensaje
    ) {
    }

    public record AnclajeRaAdminDto(
            String nombreEstado,
            String nombreMunicipio,
            String nombreParroquia,
            String nombreHito,
            String codigoRecurso3d,
            BigDecimal latitudRa,
            BigDecimal longitudRa,
            BigDecimal altitudSuelo,
            BigDecimal azimut,
            BigDecimal inclinacion,
            BigDecimal rotacion,
            BigDecimal radioActivacionM,
            BigDecimal escalaVisual
    ) {
    }

    public record AnclajeRaRequest(
            @NotBlank(message = "El estado del hito es obligatorio.")
            String nombreEstado,
            @NotBlank(message = "El municipio del hito es obligatorio.")
            String nombreMunicipio,
            @NotBlank(message = "La parroquia del hito es obligatoria.")
            String nombreParroquia,
            @NotBlank(message = "El nombre del hito es obligatorio.")
            String nombreHito,
            @NotBlank(message = "El codigo de recurso 3D es obligatorio.")
            String codigoRecurso3d,
            @NotNull(message = "La latitud RA es obligatoria.")
            @DecimalMin(value = "-90.0", message = "Latitud RA minima -90.")
            @DecimalMax(value = "90.0", message = "Latitud RA maxima 90.")
            BigDecimal latitudRa,
            @NotNull(message = "La longitud RA es obligatoria.")
            @DecimalMin(value = "-180.0", message = "Longitud RA minima -180.")
            @DecimalMax(value = "180.0", message = "Longitud RA maxima 180.")
            BigDecimal longitudRa,
            @NotNull(message = "La altitud al suelo es obligatoria.")
            BigDecimal altitudSuelo,
            @NotNull(message = "El azimut es obligatorio.")
            @DecimalMin(value = "0.0", message = "Azimut minimo 0.")
            @DecimalMax(value = "360.0", message = "Azimut maximo 360.")
            BigDecimal azimut,
            @NotNull(message = "La inclinacion es obligatoria.")
            BigDecimal inclinacion,
            @NotNull(message = "La rotacion es obligatoria.")
            BigDecimal rotacion,
            @NotNull(message = "El radio de activacion es obligatorio.")
            @DecimalMin(value = "0.01", message = "El radio de activacion debe ser mayor a 0.")
            BigDecimal radioActivacionM,
            @NotNull(message = "La escala visual es obligatoria.")
            @DecimalMin(value = "0.001", message = "La escala visual debe ser mayor a 0.")
            BigDecimal escalaVisual
    ) {
    }
}
