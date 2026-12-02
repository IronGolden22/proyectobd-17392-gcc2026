package com.proyectobd.backend.usuarios;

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

    public EntePublicoController(EntePublicoService entePublicoService) {
        this.entePublicoService = entePublicoService;
    }

    @GetMapping
    public List<EntePublicoDto> listar(
            @RequestParam(required = false) String nivelCompetencia,
            @RequestParam(required = false) String q
    ) {
        return entePublicoService.listarEntes(nivelCompetencia, q);
    }

    @GetMapping("/{rifGubernamental}")
    public EntePublicoDto obtener(@PathVariable String rifGubernamental) {
        return entePublicoService.obtenerEnte(rifGubernamental);
    }

    @PostMapping
    public ResponseEntity<EntePublicoDto> registrar(@Valid @RequestBody EnteRegistroRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(entePublicoService.registrarEnte(req));
    }
}
