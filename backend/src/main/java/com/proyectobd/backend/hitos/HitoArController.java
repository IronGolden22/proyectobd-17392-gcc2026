package com.proyectobd.backend.hitos;

import com.proyectobd.backend.hitos.HitoDtos.AnclajeRaAdminDto;
import com.proyectobd.backend.hitos.HitoDtos.AnclajeRaRequest;
import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthorizationService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controlador REST para gestion de puntos de anclaje de Realidad Aumentada (AR) sobre hitos 3D.
 * Escritura exclusiva de Admin Patrimonial y Admin de Sistema.
 */
@RestController
@RequestMapping("/api/hitos/ar")
public class HitoArController {

    private final HitoService hitoService;
    private final AuthorizationService authorizationService;

    public HitoArController(HitoService hitoService, AuthorizationService authorizationService) {
        this.hitoService = hitoService;
        this.authorizationService = authorizationService;
    }

    @GetMapping
    public List<AnclajeRaAdminDto> listar(
            @RequestParam(required = false) String estado,
            @RequestParam(required = false) String municipio,
            @RequestParam(required = false) String parroquia,
            @RequestParam(required = false) String nombreHito
    ) {
        authorizationService.currentPrincipal();
        return hitoService.listarAnclajesRa(estado, municipio, parroquia, nombreHito);
    }

    @PostMapping
    public ResponseEntity<AnclajeRaAdminDto> crear(@Valid @RequestBody AnclajeRaRequest req) {
        authorizationService.requireRoles(ActorRole.ADMIN_PATRIMONIAL, ActorRole.ADMIN_SISTEMA);
        return ResponseEntity.status(HttpStatus.CREATED).body(hitoService.crearAnclajeRa(req));
    }

    @PutMapping
    public AnclajeRaAdminDto actualizar(@Valid @RequestBody AnclajeRaRequest req) {
        authorizationService.requireRoles(ActorRole.ADMIN_PATRIMONIAL, ActorRole.ADMIN_SISTEMA);
        return hitoService.actualizarAnclajeRa(req);
    }

    @DeleteMapping
    public ResponseEntity<Void> eliminar(
            @RequestParam String estado,
            @RequestParam String municipio,
            @RequestParam String parroquia,
            @RequestParam String nombreHito,
            @RequestParam String codigoRecurso3d
    ) {
        authorizationService.requireRoles(ActorRole.ADMIN_PATRIMONIAL, ActorRole.ADMIN_SISTEMA);
        hitoService.eliminarAnclajeRa(estado, municipio, parroquia, nombreHito, codigoRecurso3d);
        return ResponseEntity.noContent().build();
    }
}
