// Christian Villera · HU-15 a HU-21.
package com.proyectobd.backend.rutas.dto;

import com.proyectobd.backend.rutas.dto.RutasDtos.Paso;
import com.proyectobd.backend.shared.api.Claves.RutaKey;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

public final class ItinerariosDtos {
    private ItinerariosDtos() {}

    public record Entrada(
        @NotNull RutaKey clave,
        @NotNull @Positive @Digits(integer = 6, fraction = 2) BigDecimal duracionEstimada,
        @NotNull LocalTime mejorHoraInicio,
        @NotBlank @Size(max = 20) String nivelDificultad,
        @NotBlank @Size(max = 60) String categoriaTematica,
        LocalDate fechaCuraduria,
        @Size(max = 10000) String resenaExperto,
        @Size(max = 40) String preferenciaTransporte,
        @NotNull @Size(min = 1, max = 100) List<@NotNull @Valid Paso> pasos
    ) {}
}
