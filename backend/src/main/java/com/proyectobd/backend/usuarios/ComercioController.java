package com.proyectobd.backend.usuarios;

import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthorizationService;
import com.proyectobd.backend.usuarios.UsuarioDtos.ComercioDto;
import com.proyectobd.backend.usuarios.UsuarioDtos.ComercioRegistroRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controlador REST para comercios aliados (HU-05, RE-15).
 */
@RestController
@RequestMapping("/api/comercios")
public class ComercioController {

    private final ComercioService comercioService;
    private final AuthorizationService authorizationService;

    public ComercioController(ComercioService comercioService, AuthorizationService authorizationService) {
        this.comercioService = comercioService;
        this.authorizationService = authorizationService;
    }

    @GetMapping
    public List<ComercioDto> listar(
            @RequestParam(required = false) String categoria,
            @RequestParam(required = false) String q
    ) {
        authorizationService.requireAdminSistema();
        return comercioService.listarComercios(categoria, q);
    }

    @GetMapping("/{rif}")
    public ComercioDto obtener(@PathVariable String rif) {
        authorizationService.requireSelfOrAdminSistema(ActorRole.COMERCIO_ALIADO, rif);
        return comercioService.obtenerComercio(rif);
    }

    @PostMapping
    public ResponseEntity<ComercioDto> registrar(@Valid @RequestBody ComercioRegistroRequest req) {
        authorizationService.requireAdminSistema();
        return ResponseEntity.status(HttpStatus.CREATED).body(comercioService.registrarComercio(req));
    }
}
