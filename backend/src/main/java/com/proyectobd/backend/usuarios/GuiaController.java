package com.proyectobd.backend.usuarios;

import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthorizationService;
import com.proyectobd.backend.usuarios.UsuarioDtos.GuiaDto;
import com.proyectobd.backend.usuarios.UsuarioDtos.GuiaRegistroRequest;
import com.proyectobd.backend.usuarios.UsuarioDtos.GuiaRutaRequest;
import com.proyectobd.backend.usuarios.UsuarioDtos.RutaCatalogoDto;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controlador REST para registro de guias turisticos y gestion de rutas acompañadas (HU-03, RM-13).
 */
@RestController
@RequestMapping("/api/guias")
public class GuiaController {

    private final GuiaService guiaService;
    private final AuthorizationService authorizationService;

    public GuiaController(GuiaService guiaService, AuthorizationService authorizationService) {
        this.guiaService = guiaService;
        this.authorizationService = authorizationService;
    }

    @GetMapping("/rutas-catalogo")
    public List<RutaCatalogoDto> listarRutasCatalogo() {
        authorizationService.requireRoles(
                ActorRole.VISITANTE,
                ActorRole.GUIA_TURISTICO,
                ActorRole.ADMIN_SISTEMA
        );
        return guiaService.listarRutasCatalogo();
    }

    @GetMapping("/{nroRtn}/{codLicencia}")
    public GuiaDto obtener(@PathVariable String nroRtn, @PathVariable String codLicencia) {
        authorizationService.requireGuiaSelfOrAdminSistema(nroRtn, codLicencia);
        return guiaService.obtenerGuia(nroRtn, codLicencia);
    }

    @PostMapping
    public ResponseEntity<GuiaDto> registrar(@Valid @RequestBody GuiaRegistroRequest req) {
        authorizationService.requireAdminSistema();
        return ResponseEntity.status(HttpStatus.CREATED).body(guiaService.registrarGuia(req));
    }

    @PostMapping("/{nroRtn}/{codLicencia}/rutas")
    public GuiaDto asignarRuta(
            @PathVariable String nroRtn,
            @PathVariable String codLicencia,
            @Valid @RequestBody GuiaRutaRequest req
    ) {
        authorizationService.requireGuiaSelfOrAdminSistema(nroRtn, codLicencia);
        return guiaService.asignarRutaGuia(nroRtn, codLicencia, req);
    }

    @DeleteMapping("/{nroRtn}/{codLicencia}/rutas")
    public GuiaDto removerRuta(
            @PathVariable String nroRtn,
            @PathVariable String codLicencia,
            @RequestParam String estadoOrigen,
            @RequestParam String municipioOrigen,
            @RequestParam String nombreRuta
    ) {
        authorizationService.requireGuiaSelfOrAdminSistema(nroRtn, codLicencia);
        return guiaService.removerRutaGuia(nroRtn, codLicencia, estadoOrigen, municipioOrigen, nombreRuta);
    }
}
