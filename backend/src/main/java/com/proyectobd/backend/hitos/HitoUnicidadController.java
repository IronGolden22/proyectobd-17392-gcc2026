package com.proyectobd.backend.hitos;

import com.proyectobd.backend.hitos.HitoDtos.ValidacionUnicidadHitoDto;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;

/**
 * Controlador REST para verificacion preventiva de unicidad normalizada de nombres por parroquia (HU-12).
 */
@RestController
@RequestMapping("/api/hitos")
public class HitoUnicidadController {

    private final HitoService hitoService;

    public HitoUnicidadController(HitoService hitoService) {
        this.hitoService = hitoService;
    }

    @GetMapping("/validar-unicidad")
    public ValidacionUnicidadHitoDto validarUnicidad(
            @RequestParam(required = false) String estado,
            @RequestParam(required = false) String municipio,
            @RequestParam(required = false) String parroquia,
            @RequestParam(required = false) String nombreHito,
            @RequestParam(required = false) BigDecimal latitud,
            @RequestParam(required = false) BigDecimal longitud,
            @RequestParam(required = false) BigDecimal altitudMsnm
    ) {
        return hitoService.validarUnicidad(estado, municipio, parroquia, nombreHito, latitud, longitud, altitudMsnm);
    }
}
