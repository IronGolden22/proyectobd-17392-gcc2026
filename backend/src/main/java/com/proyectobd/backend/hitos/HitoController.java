package com.proyectobd.backend.hitos;

import com.proyectobd.backend.hitos.HitoDtos.*;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controlador REST para catalogo, registro con categorias y estado operativo de hitos (HU-10).
 */
@RestController
@RequestMapping("/api/hitos")
public class HitoController {

    private final HitoService hitoService;

    public HitoController(HitoService hitoService) {
        this.hitoService = hitoService;
    }

    @GetMapping
    public List<HitoCatalogoDto> listar(
            @RequestParam(required = false) String estado,
            @RequestParam(required = false) String municipio,
            @RequestParam(required = false) String parroquia,
            @RequestParam(required = false) String categoria,
            @RequestParam(required = false) String estadoOperativo
    ) {
        return hitoService.listarCatalogo(estado, municipio, parroquia, categoria, estadoOperativo);
    }

    @PostMapping
    public ResponseEntity<HitoFichaIntegralDto> registrar(@Valid @RequestBody RegistrarHitoRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(hitoService.registrarHito(req));
    }

    @PatchMapping("/estado-operativo")
    public HitoFichaIntegralDto actualizarEstadoOperativo(@Valid @RequestBody ActualizarEstadoHitoRequest req) {
        return hitoService.actualizarEstadoOperativo(req);
    }
}
