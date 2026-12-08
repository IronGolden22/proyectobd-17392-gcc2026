package com.proyectobd.backend.usuarios;

import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthorizationService;
import com.proyectobd.backend.usuarios.UsuarioDtos.VisitantePerfilDto;
import com.proyectobd.backend.usuarios.UsuarioDtos.VisitanteRegistroRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controlador REST para registro y consulta de visitantes (HU-01).
 */
@RestController
@RequestMapping("/api/visitantes")
public class VisitanteController {

    private final VisitanteService visitanteService;
    private final AuthorizationService authorizationService;

    public VisitanteController(VisitanteService visitanteService, AuthorizationService authorizationService) {
        this.visitanteService = visitanteService;
        this.authorizationService = authorizationService;
    }

    @GetMapping
    public List<VisitantePerfilDto> listar() {
        authorizationService.requireAdminSistema();
        return visitanteService.listarVisitantes();
    }

    @GetMapping("/{cedula}")
    public VisitantePerfilDto obtener(@PathVariable String cedula) {
        authorizationService.requireSelfOrAdminSistema(ActorRole.VISITANTE, cedula);
        return visitanteService.obtenerPerfilVisitante(cedula);
    }

    @PostMapping
    public ResponseEntity<VisitantePerfilDto> registrar(@Valid @RequestBody VisitanteRegistroRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(visitanteService.registrarVisitante(req));
    }
}
