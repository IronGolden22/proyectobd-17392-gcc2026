// Christian Villera · HU-25 a HU-27.
package com.proyectobd.backend.promocionesincidencias;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.LocalDate;

public record CotizacionEntrada(
    @NotNull @Digits(integer = 10, fraction = 0)
    @DecimalMin("-2147483648") @DecimalMax("2147483647") BigDecimal beneficiarios,
    @NotNull LocalDate fechaProgramada,
    @Size(max = 80) String codigo
) {}
