// Christian Villera · HU-22 a HU-24.
package com.proyectobd.backend.ra;

import com.proyectobd.backend.shared.api.Claves.AnclajeKey;
import java.math.BigDecimal;

public record AnclajeCercano(
    AnclajeKey clave,
    String nombreRecurso, String tipoMedio, String url,
    BigDecimal latitud, BigDecimal longitud, BigDecimal altitudSueloM, BigDecimal altitudMsnm,
    BigDecimal azimut, BigDecimal inclinacion, BigDecimal rotacion, BigDecimal escalaVisual,
    BigDecimal radioActivacionM, BigDecimal distancia3dM
) {}
