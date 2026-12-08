package com.proyectobd.backend.hitos;

import com.proyectobd.backend.hitos.HitoDtos.HitoFichaIntegralDto;
import com.proyectobd.backend.security.AuthorizationService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * Controlador REST para la ficha integral del hito: historia, horarios, agenda cultural, RA y paradas (HU-14).
 */
@RestController
@RequestMapping("/api/hitos")
public class HitoFichaIntegralController {

    private final HitoService hitoService;
    private final AuthorizationService authorizationService;

    public HitoFichaIntegralController(HitoService hitoService, AuthorizationService authorizationService) {
        this.hitoService = hitoService;
        this.authorizationService = authorizationService;
    }

    @GetMapping("/ficha")
    public HitoFichaIntegralDto ficha(
            @RequestParam String estado,
            @RequestParam String municipio,
            @RequestParam String parroquia,
            @RequestParam String nombreHito
    ) {
        authorizationService.currentPrincipal();
        return hitoService.consultarFichaIntegral(estado, municipio, parroquia, nombreHito);
    }
}
