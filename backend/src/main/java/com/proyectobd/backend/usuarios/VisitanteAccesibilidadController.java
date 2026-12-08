package com.proyectobd.backend.usuarios;

import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthorizationService;
import com.proyectobd.backend.usuarios.UsuarioDtos.AccesibilidadRequest;
import com.proyectobd.backend.usuarios.UsuarioDtos.VisitantePerfilDto;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

/**
 * Controlador REST para parametrizacion de requerimientos de accesibilidad del visitante (HU-02).
 */
@RestController
@RequestMapping("/api/visitantes")
public class VisitanteAccesibilidadController {

    private final VisitanteService visitanteService;
    private final AuthorizationService authorizationService;

    public VisitanteAccesibilidadController(
            VisitanteService visitanteService,
            AuthorizationService authorizationService
    ) {
        this.visitanteService = visitanteService;
        this.authorizationService = authorizationService;
    }

    @PutMapping("/{cedula}/accesibilidad")
    public VisitantePerfilDto actualizarAccesibilidad(
            @PathVariable String cedula,
            @Valid @RequestBody AccesibilidadRequest req
    ) {
        authorizationService.requireSelfOrAdminSistema(ActorRole.VISITANTE, cedula);
        return visitanteService.actualizarAccesibilidadVisitante(cedula, req.accesibilidades());
    }
}
