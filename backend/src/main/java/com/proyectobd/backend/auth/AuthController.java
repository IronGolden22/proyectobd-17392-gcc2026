package com.proyectobd.backend.auth;

import com.proyectobd.backend.security.AuthPrincipal;
import com.proyectobd.backend.security.AuthorizationService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Endpoints de autenticacion unificada para Visitante, Guia Turistico,
 * Comercio Aliado, Ente Publico, Admin Patrimonial y Admin de Sistema.
 */
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;
    private final AuthorizationService authorizationService;

    public AuthController(AuthService authService, AuthorizationService authorizationService) {
        this.authService = authService;
        this.authorizationService = authorizationService;
    }

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(@Valid @RequestBody LoginRequest request) {
        AuthResponse response = authService.autenticar(request);
        if (response.autenticado()) {
            return ResponseEntity.ok(response);
        }
        String estado = response.estadoCuenta();
        if ("suspendida".equalsIgnoreCase(estado) || "bloqueada".equalsIgnoreCase(estado)) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(response);
        }
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(response);
    }

    @GetMapping("/me")
    public AuthResponse me() {
        AuthPrincipal principal = authorizationService.currentPrincipal();
        return new AuthResponse(
                principal.role().name(),
                principal.identificador(),
                principal.codLicencia(),
                principal.nombreMostrar(),
                "activa",
                true,
                "Sesion valida.",
                null
        );
    }
}
