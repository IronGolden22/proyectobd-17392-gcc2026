package com.proyectobd.backend.shared.api;

import java.time.LocalDate;

public final class Claves {
    private Claves() {}

    public record RutaKey(String estadoOrigen, String municipioOrigen, String nombreRuta) {}
    public record HitoKey(String estado, String municipio, String parroquia, String nombreHito) {}
    public record ExperienciaKey(String titulo, LocalDate fechaActivacion) {}
    public record AnclajeKey(HitoKey hito, String codigoRecurso3d) {}
    public record GuiaKey(String nroRtn, String codLicencia) {}
}
