// Christian Villera · infraestructura común de HU-15 a HU-28.
package com.proyectobd.backend.shared.api;

import java.time.LocalDate;
import java.util.regex.Pattern;

public final class Claves {
    private static final String ESPACIOS = "[\\x09-\\x0D \u0085\u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000]";
    private static final Pattern EXTREMOS = Pattern.compile("^" + ESPACIOS + "+|" + ESPACIOS + "+$");
    private static final Pattern CONTROLES = Pattern.compile("\\p{Cc}");

    private Claves() {}

    private static String recortar(String valor) {
        return valor == null ? null : EXTREMOS.matcher(valor).replaceAll("");
    }

    public static boolean segmentoVisible(String valor) {
        return valor != null && !valor.isEmpty() && !CONTROLES.matcher(valor).find()
            && !valor.contains("/") && !valor.contains("\\") && !valor.equals(".") && !valor.equals("..");
    }

    public record RutaKey(String estadoOrigen, String municipioOrigen, String nombreRuta) {
        public RutaKey { nombreRuta = recortar(nombreRuta); }
    }
    public record HitoKey(String estado, String municipio, String parroquia, String nombreHito) {}
    public record ExperienciaKey(String titulo, LocalDate fechaActivacion) {
        public ExperienciaKey { titulo = recortar(titulo); }
    }
    public record AnclajeKey(HitoKey hito, String codigoRecurso3d) {}
    public record GuiaKey(String nroRtn, String codLicencia) {}
}
