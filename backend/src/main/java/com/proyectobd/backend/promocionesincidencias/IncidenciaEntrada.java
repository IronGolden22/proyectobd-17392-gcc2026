// Christian Villera · HU-28.
package com.proyectobd.backend.promocionesincidencias;

import com.fasterxml.jackson.annotation.JsonAnySetter;
import com.proyectobd.backend.shared.api.Claves.HitoKey;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.time.OffsetDateTime;

public record IncidenciaEntrada(
    @NotNull OffsetDateTime deteccion,
    @NotNull OffsetDateTime resolucionEstimada,
    @NotBlank @Size(max = 4000) String descripcion,
    @NotNull @Pattern(regexp = "bajo|medio|critico") String severidad,
    @Size(max = 50) String codigoVia,
    HitoKey hito
) {
    @JsonAnySetter
    public void rechazarCampoDesconocido(String nombre, Object valor) {
        throw new IllegalArgumentException("El formulario incluye un campo no permitido.");
    }
}
