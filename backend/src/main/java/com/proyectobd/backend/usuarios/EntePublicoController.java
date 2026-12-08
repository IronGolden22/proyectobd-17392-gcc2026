package com.proyectobd.backend.usuarios;

import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthorizationService;
import com.proyectobd.backend.usuarios.UsuarioDtos.EntePublicoDto;
import com.proyectobd.backend.usuarios.UsuarioDtos.EnteRegistroRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controlador REST para entes publicos y fundaciones patrimoniales (HU-06, RE-16).
 */
@RestController
@RequestMapping("/api/entes")
public class EntePublicoController {

    private final EntePublicoService entePublicoService;
    private final AuthorizationService authorizationService;

    public EntePublicoController(
            EntePublicoService entePublicoService,
            AuthorizationService authorizationService
    ) {
        this.entePublicoService = entePublicoService;
        this.authorizationService = authorizationService;
    }

    @GetMapping
    public List<EntePublicoDto> listar(
            @RequestParam(required = false) String nivelCompetencia,
            @RequestParam(required = false) String q
    ) {
        authorizationService.requireAdminSistema();
        return entePublicoService.listarEntes(nivelCompetencia, q);
    }

    @GetMapping("/{rifGubernamental}")
    public EntePublicoDto obtener(@PathVariable String rifGubernamental) {
        authorizationService.requireSelfOrAdminSistema(ActorRole.ENTE_PUBLICO, rifGubernamental);
        return entePublicoService.obtenerEnte(rifGubernamental);
    }

    @PostMapping
    public ResponseEntity<EntePublicoDto> registrar(@Valid @RequestBody EnteRegistroRequest req) {
        authorizationService.requireAdminSistema();
        return ResponseEntity.status(HttpStatus.CREATED).body(entePublicoService.registrarEnte(req));
    }
}
