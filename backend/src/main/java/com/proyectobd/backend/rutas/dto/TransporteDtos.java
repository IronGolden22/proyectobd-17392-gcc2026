// Christian Villera · HU-15 a HU-21.
package com.proyectobd.backend.rutas.dto;

import com.proyectobd.backend.shared.api.Claves.HitoKey;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.LocalTime;
import java.util.List;

public final class TransporteDtos {
    private TransporteDtos() {}

    public record Cercania(@NotNull HitoKey hito,
                          @NotNull @Positive @Digits(integer = 6, fraction = 2) BigDecimal distanciaMetros) {}

    public record ParadaEntrada(
        @NotBlank @Pattern(regexp = "[A-Za-z0-9][A-Za-z0-9_.-]{0,49}") String codigoTerminal,
        @NotBlank @Size(max = 150) String nombreDescriptivo,
        @NotBlank @Size(max = 30) String modalidadTransporte,
        @NotBlank @Pattern(regexp = "-?[0-9]{1,10}(\\.[0-9]{1,2})?") String tarifaBasicaBs,
        @NotBlank @Size(max = 60) String nivelAccesibilidad,
        @NotNull @Digits(integer = 3, fraction = 6) BigDecimal latitud,
        @NotNull @Digits(integer = 3, fraction = 6) BigDecimal longitud,
        @NotNull @Digits(integer = 6, fraction = 2) BigDecimal altitudMsnm,
        @NotNull LocalTime horaApertura,
        @NotNull LocalTime horaCierre,
        @NotBlank @Size(max = 30) String estadoDisponibilidad,
        @NotNull @Digits(integer = 4, fraction = 2) BigDecimal frecuenciaPasoMin,
        @NotNull Integer capacidadMaxEspera,
        @NotNull Boolean tieneTecho,
        @NotNull Boolean iluminacionNocturna,
        @NotNull Boolean tieneTaquilla,
        @NotNull Boolean vigilanciaPermanente,
        @NotNull Boolean estacionamientoTransferencia,
        @NotBlank @Size(max = 50) String codigoVia,
        @NotNull @Size(max = 100) List<@NotNull @Valid Cercania> cercanias
    ) {}
}
