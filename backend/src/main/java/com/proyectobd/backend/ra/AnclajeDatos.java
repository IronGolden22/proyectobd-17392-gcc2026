// Christian Villera · HU-22 a HU-24.
package com.proyectobd.backend.ra;

import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;

public record AnclajeDatos(
    @NotNull @Digits(integer = 3, fraction = 6) BigDecimal latitud,
    @NotNull @Digits(integer = 3, fraction = 6) BigDecimal longitud,
    @NotNull @Digits(integer = 6, fraction = 2) BigDecimal altitudSueloM,
    @NotNull @Digits(integer = 4, fraction = 2) BigDecimal azimut,
    @NotNull @Digits(integer = 4, fraction = 2) BigDecimal inclinacion,
    @NotNull @Digits(integer = 4, fraction = 2) BigDecimal rotacion,
    @NotNull @Digits(integer = 6, fraction = 2) BigDecimal radioActivacionM,
    @NotNull @Digits(integer = 3, fraction = 3) BigDecimal escalaVisual,
    @Size(max = 80) @Pattern(regexp = "[A-Za-z0-9][A-Za-z0-9_-]*") String nuevoCodigoRecurso3d
) {}
