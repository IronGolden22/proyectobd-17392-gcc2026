package com.proyectobd.backend.usuarios;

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

    public ComercioController(ComercioService comercioService) {
        this.comercioService = comercioService;
    }

    @GetMapping
    public List<ComercioDto> listar(
            @RequestParam(required = false) String categoria,
            @RequestParam(required = false) String q
    ) {
        return comercioService.listarComercios(categoria, q);
    }

    @GetMapping("/{rif}")
    public ComercioDto obtener(@PathVariable String rif) {
        return comercioService.obtenerComercio(rif);
    }

    @PostMapping
    public ResponseEntity<ComercioDto> registrar(@Valid @RequestBody ComercioRegistroRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(comercioService.registrarComercio(req));
    }
}
