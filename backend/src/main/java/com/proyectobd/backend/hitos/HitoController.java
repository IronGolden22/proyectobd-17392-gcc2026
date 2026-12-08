package com.proyectobd.backend.hitos;

import com.proyectobd.backend.hitos.HitoDtos.*;
import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthorizationService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controlador REST para catalogo, registro con categorias, estado operativo y eliminacion de hitos (HU-10).
 */
@RestController
@RequestMapping("/api/hitos")
public class HitoController {

    private final HitoService hitoService;
    private final AuthorizationService authorizationService;

    public HitoController(HitoService hitoService, AuthorizationService authorizationService) {
        this.hitoService = hitoService;
        this.authorizationService = authorizationService;
    }

    @GetMapping
    public List<HitoCatalogoDto> listar(
            @RequestParam(required = false) String estado,
            @RequestParam(required = false) String municipio,
            @RequestParam(required = false) String parroquia,
            @RequestParam(required = false) String categoria,
            @RequestParam(required = false) String estadoOperativo
    ) {
        authorizationService.currentPrincipal();
        return hitoService.listarCatalogo(estado, municipio, parroquia, categoria, estadoOperativo);
    }

    @PostMapping
    public ResponseEntity<HitoFichaIntegralDto> registrar(@Valid @RequestBody RegistrarHitoRequest req) {
        authorizationService.requireRoles(
                ActorRole.ENTE_PUBLICO,
                ActorRole.ADMIN_PATRIMONIAL,
                ActorRole.ADMIN_SISTEMA
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(hitoService.registrarHito(req));
    }

    @PatchMapping("/estado-operativo")
    public HitoFichaIntegralDto actualizarEstadoOperativo(@Valid @RequestBody ActualizarEstadoHitoRequest req) {
        authorizationService.requireRoles(
                ActorRole.ENTE_PUBLICO,
                ActorRole.ADMIN_PATRIMONIAL,
                ActorRole.ADMIN_SISTEMA
        );
        return hitoService.actualizarEstadoOperativo(req);
    }

    @DeleteMapping
    public ResponseEntity<Void> eliminar(
            @RequestParam String estado,
            @RequestParam String municipio,
            @RequestParam String parroquia,
            @RequestParam String nombreHito
    ) {
        authorizationService.requireRoles(ActorRole.ADMIN_PATRIMONIAL, ActorRole.ADMIN_SISTEMA);
        hitoService.eliminarHito(estado, municipio, parroquia, nombreHito);
        return ResponseEntity.noContent().build();
    }
}
