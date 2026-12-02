package com.proyectobd.backend.usuarios;

import com.proyectobd.backend.usuarios.UsuarioDtos.CambiarEstadoCuentaRequest;
import com.proyectobd.backend.usuarios.UsuarioDtos.CuentaResumenDto;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controlador REST para moderacion de estado de cuenta multi-actor (HU-07).
 */
@RestController
@RequestMapping("/api/cuentas")
public class CuentaController {

    private final ModeracionCuentaService moderacionCuentaService;

    public CuentaController(ModeracionCuentaService moderacionCuentaService) {
        this.moderacionCuentaService = moderacionCuentaService;
    }

    @GetMapping
    public List<CuentaResumenDto> listar(
            @RequestParam(required = false) String tipoActor,
            @RequestParam(required = false) String estadoCuenta,
            @RequestParam(required = false) String q
    ) {
        return moderacionCuentaService.listarCuentas(tipoActor, estadoCuenta, q);
    }

    @PatchMapping("/estado")
    public CuentaResumenDto cambiarEstado(@Valid @RequestBody CambiarEstadoCuentaRequest req) {
        return moderacionCuentaService.cambiarEstadoCuenta(req);
    }
}
