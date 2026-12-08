package com.proyectobd.backend.territorio;

import jakarta.validation.constraints.NotBlank;

/**
 * DTOs para la jerarquia politico-territorial (HU-09, RM-01, RM-02).
 */
public final class TerritorioDtos {

    private TerritorioDtos() {
    }

    public record JerarquiaTerritorialDto(
            String nombreEstado,
            String nombreMunicipio,
            String nombreParroquia,
            long totalHitos,
            long hitosDisponibles
    ) {
    }

    public record RegistrarJerarquiaRequest(
            @NotBlank(message = "El nombre del estado es obligatorio.")
            String nombreEstado,
            @NotBlank(message = "El nombre del municipio es obligatorio.")
            String nombreMunicipio,
            @NotBlank(message = "El nombre de la parroquia es obligatorio.")
            String nombreParroquia
    ) {
    }
}
