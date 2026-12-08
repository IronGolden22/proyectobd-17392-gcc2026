package com.proyectobd.backend.territorio;

import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthorizationService;
import com.proyectobd.backend.territorio.TerritorioDtos.JerarquiaTerritorialDto;
import com.proyectobd.backend.territorio.TerritorioDtos.RegistrarJerarquiaRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controlador REST para la division politico-territorial (HU-09, RM-01, RM-02).
 */
@RestController
@RequestMapping("/api/territorio")
public class TerritorioController {

    private final TerritorioService territorioService;
    private final AuthorizationService authorizationService;

    public TerritorioController(
            TerritorioService territorioService,
            AuthorizationService authorizationService
    ) {
        this.territorioService = territorioService;
        this.authorizationService = authorizationService;
    }

    @GetMapping("/jerarquia")
    public List<JerarquiaTerritorialDto> listarJerarquia(
            @RequestParam(required = false) String estado,
            @RequestParam(required = false) String municipio
    ) {
        authorizationService.currentPrincipal();
        return territorioService.listarJerarquia(estado, municipio);
    }

    @GetMapping("/estados")
    public List<String> listarEstados() {
        authorizationService.currentPrincipal();
        return territorioService.listarEstados();
    }

    @GetMapping("/municipios")
    public List<String> listarMunicipios(@RequestParam(required = false) String estado) {
        authorizationService.currentPrincipal();
        return territorioService.listarMunicipios(estado);
    }

    @GetMapping("/parroquias")
    public List<String> listarParroquias(
            @RequestParam String estado,
            @RequestParam String municipio
    ) {
        authorizationService.currentPrincipal();
        return territorioService.listarParroquias(estado, municipio);
    }

    @PostMapping("/jerarquia")
    public ResponseEntity<JerarquiaTerritorialDto> registrarJerarquia(
            @Valid @RequestBody RegistrarJerarquiaRequest req
    ) {
        authorizationService.requireRoles(
                ActorRole.ENTE_PUBLICO,
                ActorRole.ADMIN_PATRIMONIAL,
                ActorRole.ADMIN_SISTEMA
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(territorioService.registrarJerarquia(req));
    }

    @DeleteMapping("/jerarquia")
    public ResponseEntity<Void> eliminarParroquia(
            @RequestParam String estado,
            @RequestParam String municipio,
            @RequestParam String parroquia
    ) {
        authorizationService.requireRoles(ActorRole.ADMIN_PATRIMONIAL, ActorRole.ADMIN_SISTEMA);
        territorioService.eliminarParroquia(estado, municipio, parroquia);
        return ResponseEntity.noContent().build();
    }
}
