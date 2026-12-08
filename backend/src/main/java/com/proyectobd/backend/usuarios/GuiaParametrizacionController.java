package com.proyectobd.backend.usuarios;

import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthPrincipal;
import com.proyectobd.backend.security.AuthorizationService;
import com.proyectobd.backend.usuarios.UsuarioDtos.GuiaDto;
import com.proyectobd.backend.usuarios.UsuarioDtos.GuiaParametrizacionRequest;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controlador REST para busqueda filtrada y parametrizacion de idiomas/zona de guias (HU-04).
 */
@RestController
@RequestMapping("/api/guias")
public class GuiaParametrizacionController {

    private final GuiaService guiaService;
    private final AuthorizationService authorizationService;

    public GuiaParametrizacionController(
            GuiaService guiaService,
            AuthorizationService authorizationService
    ) {
        this.guiaService = guiaService;
        this.authorizationService = authorizationService;
    }

    @GetMapping
    public List<GuiaDto> buscar(
            @RequestParam(required = false) String idioma,
            @RequestParam(required = false) String estadoZona,
            @RequestParam(required = false) String municipioZona,
            @RequestParam(required = false) String especialidad,
            @RequestParam(defaultValue = "false") boolean incluirInactivos
    ) {
        AuthPrincipal principal = authorizationService.requireRoles(
                ActorRole.VISITANTE,
                ActorRole.GUIA_TURISTICO,
                ActorRole.ADMIN_SISTEMA
        );
        boolean puedeVerInactivos = principal.isAdminSistema() && incluirInactivos;
        return guiaService.buscarGuias(idioma, estadoZona, municipioZona, especialidad, puedeVerInactivos);
    }

    @PutMapping("/{nroRtn}/{codLicencia}/parametrizacion")
    public GuiaDto parametrizar(
            @PathVariable String nroRtn,
            @PathVariable String codLicencia,
            @Valid @RequestBody GuiaParametrizacionRequest req
    ) {
        authorizationService.requireGuiaSelfOrAdminSistema(nroRtn, codLicencia);
        return guiaService.parametrizarGuia(nroRtn, codLicencia, req);
    }
}
