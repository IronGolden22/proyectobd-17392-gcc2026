// Christian Villera · HU-25 a HU-27.
package com.proyectobd.backend.promocionesincidencias;

import com.proyectobd.backend.shared.api.Claves.ExperienciaKey;
import com.proyectobd.backend.shared.api.Claves.GuiaKey;
import com.proyectobd.backend.shared.api.Claves.HitoKey;
import com.proyectobd.backend.shared.api.Claves.RutaKey;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;
import java.util.List;

public record ExperienciaEntrada(
    @NotNull ExperienciaKey clave,
    @NotNull LocalDate fechaVencimiento,
    @NotBlank @Size(max = 10000) String descripcion,
    @NotNull @Pattern(regexp = "-?[0-9]{1,10}([.][0-9]{1,2})?") String precioBase,
    @NotNull @Pattern(regexp = "-?[0-9]{1,3}([.][0-9]{1,2})?") String porcentaje,
    @NotNull Integer cupo,
    @Size(max = 40) String codigo,
    @NotBlank @Size(max = 20) String rifComercio,
    @NotNull GuiaKey guia,
    @NotNull RutaKey ruta,
    @NotNull List<@NotNull HitoKey> hitos
) {}
