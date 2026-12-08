package com.proyectobd.backend.hitos;

import com.proyectobd.backend.hitos.HitoDtos.Distancia3dDto;
import com.proyectobd.backend.hitos.HitoDtos.HitoCercano3dDto;
import com.proyectobd.backend.security.AuthorizationService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;
import java.util.List;

/**
 * Controlador REST para calculos geodesicos 3D y busqueda de hitos cercanos en el espacio (HU-11).
 */
@RestController
@RequestMapping("/api/hitos")
public class HitoGeodesia3dController {

    private final HitoService hitoService;
    private final AuthorizationService authorizationService;

    public HitoGeodesia3dController(HitoService hitoService, AuthorizationService authorizationService) {
        this.hitoService = hitoService;
        this.authorizationService = authorizationService;
    }

    @GetMapping("/distancia-3d")
    public Distancia3dDto calcularDistancia3d(
            @RequestParam BigDecimal lat1,
            @RequestParam BigDecimal lon1,
            @RequestParam BigDecimal alt1,
            @RequestParam BigDecimal lat2,
            @RequestParam BigDecimal lon2,
            @RequestParam BigDecimal alt2
    ) {
        authorizationService.currentPrincipal();
        return hitoService.calcularDistancia3d(lat1, lon1, alt1, lat2, lon2, alt2);
    }

    @GetMapping("/cercanos-3d")
    public List<HitoCercano3dDto> buscarCercanos3d(
            @RequestParam BigDecimal latitud,
            @RequestParam BigDecimal longitud,
            @RequestParam BigDecimal altitudMsnm,
            @RequestParam(required = false, defaultValue = "1000") BigDecimal radioMaxM
    ) {
        authorizationService.currentPrincipal();
        return hitoService.buscarCercanos3d(latitud, longitud, altitudMsnm, radioMaxM);
    }
}
