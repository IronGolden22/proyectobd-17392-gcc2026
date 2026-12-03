package com.proyectobd.backend.usuarios;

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

    public PerfilContactoController(
            ModeracionCuentaService moderacionCuentaService,
            VisitanteService visitanteService
    ) {
        this.moderacionCuentaService = moderacionCuentaService;
        this.visitanteService = visitanteService;
    }

    @PutMapping("/cuentas/contacto")
    public CuentaResumenDto actualizarContacto(@Valid @RequestBody ActualizarContactoRequest req) {
        return moderacionCuentaService.actualizarContactoActor(req);
    }

    @PutMapping("/visitantes/{cedula}")
    public VisitantePerfilDto actualizarPerfilVisitante(
            @PathVariable String cedula,
            @Valid @RequestBody VisitanteActualizacionRequest req
    ) {
        return visitanteService.actualizarPerfilVisitante(cedula, req);
    }
}
