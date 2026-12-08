package com.proyectobd.backend.usuarios;

import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthorizationService;
import com.proyectobd.backend.usuarios.UsuarioDtos.ActualizarContactoRequest;
import com.proyectobd.backend.usuarios.UsuarioDtos.CuentaResumenDto;
import com.proyectobd.backend.usuarios.UsuarioDtos.VisitanteActualizacionRequest;
import com.proyectobd.backend.usuarios.UsuarioDtos.VisitantePerfilDto;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

/**
 * Controlador REST para actualizacion de perfil de visitante, contacto, emergencia y contraseña (HU-08).
 */
@RestController
@RequestMapping("/api")
public class PerfilContactoController {

    private final ModeracionCuentaService moderacionCuentaService;
    private final VisitanteService visitanteService;
    private final AuthorizationService authorizationService;

    public PerfilContactoController(
            ModeracionCuentaService moderacionCuentaService,
            VisitanteService visitanteService,
            AuthorizationService authorizationService
    ) {
        this.moderacionCuentaService = moderacionCuentaService;
        this.visitanteService = visitanteService;
        this.authorizationService = authorizationService;
    }

    @PutMapping("/cuentas/contacto")
    public CuentaResumenDto actualizarContacto(@Valid @RequestBody ActualizarContactoRequest req) {
        authorizationService.requireContactoUpdatePermission(
                req.tipoActor(), req.identificador(), req.codLicencia()
        );
        return moderacionCuentaService.actualizarContactoActor(req);
    }

    @PutMapping("/visitantes/{cedula}")
    public VisitantePerfilDto actualizarPerfilVisitante(
            @PathVariable String cedula,
            @Valid @RequestBody VisitanteActualizacionRequest req
    ) {
        authorizationService.requireSelfOrAdminSistema(ActorRole.VISITANTE, cedula);
        return visitanteService.actualizarPerfilVisitante(cedula, req);
    }
}
