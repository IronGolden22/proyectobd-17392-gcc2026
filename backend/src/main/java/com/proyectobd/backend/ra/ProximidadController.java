// Christian Villera · HU-22 a HU-24.
package com.proyectobd.backend.ra;

import com.proyectobd.backend.shared.api.ApiException;
import java.math.BigDecimal;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/ra")
public class ProximidadController {
    private final AnclajeRepository repository;

    public ProximidadController(AnclajeRepository repository) {
        this.repository = repository;
    }

    @GetMapping("/cercanos")
    public List<AnclajeCercano> consultar(
            @RequestParam(required = false) String latitud,
            @RequestParam(required = false) String longitud,
            @RequestParam(required = false) String altitudMsnm,
            @RequestParam(required = false) String radioMaxM) {
        return repository.cercanos(decimal(latitud), decimal(longitud), decimal(altitudMsnm), decimal(radioMaxM));
    }

    private static BigDecimal decimal(String valor) {
        try {
            if (valor != null && valor.length() <= 64) {
                BigDecimal numero = new BigDecimal(valor);
                if (Math.abs((long) numero.scale()) <= 64) return numero;
            }
        } catch (NumberFormatException error) {
            // El mismo contrato aplica para cualquier parámetro que no se pueda leer como decimal.
        }
        throw new ApiException(HttpStatus.BAD_REQUEST, "POSICION_FORMATO_INVALIDO",
            "Indica latitud, longitud, altitud y radio como números decimales.");
    }
}
