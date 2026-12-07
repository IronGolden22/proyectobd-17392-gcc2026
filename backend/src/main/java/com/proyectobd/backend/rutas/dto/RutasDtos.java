// Christian Villera · HU-15 a HU-21.
package com.proyectobd.backend.rutas.dto;

import com.proyectobd.backend.shared.api.Claves.HitoKey;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.util.List;

public final class RutasDtos {
    private RutasDtos() {}

    public record ViaEntrada(
        @NotBlank @Pattern(regexp = "(?!\\.{1,2}$)[A-Za-z0-9_.-]{1,50}") String codigoVia,
        @NotBlank @Size(max = 150) String nombreVia,
        @NotBlank @Size(max = 30) String tipoVia,
        @NotBlank @Size(max = 100) String condicionTerreno,
        @NotNull @Digits(integer = 4, fraction = 2) BigDecimal desnivelPendiente3d,
        @NotBlank @Size(max = 40) String estadoVia,
        @NotNull @Size(max = 4) List<@NotBlank @Size(max = 30) String> modos
    ) {}

    public record Paso(
        @NotNull @Min(1) Integer orden,
        @NotBlank @Size(max = 50) String codigoVia,
        @Size(max = 50) String codigoTerminal,
        HitoKey hito,
        @NotNull @PositiveOrZero @Digits(integer = 4, fraction = 2) BigDecimal tiempoEstanciaMin
    ) {}

    public record EstimacionEntrada(
        @NotBlank @Size(max = 30) String modo,
        @NotNull @Size(min = 2, max = 100) List<@NotNull @Valid Paso> pasos
    ) {}
}
