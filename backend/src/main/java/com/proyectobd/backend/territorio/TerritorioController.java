package com.proyectobd.backend.territorio;

import com.proyectobd.backend.territorio.TerritorioDtos.JerarquiaTerritorialDto;
import com.proyectobd.backend.territorio.TerritorioDtos.RegistrarJerarquiaRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controlador REST para la division politico-territorial (HU-09, RM-01, RM-02).
 */
@RestController
@RequestMapping("/api/territorio")
public class TerritorioController {

    private final TerritorioService territorioService;

    public TerritorioController(TerritorioService territorioService) {
        this.territorioService = territorioService;
    }

    @GetMapping("/jerarquia")
    public List<JerarquiaTerritorialDto> listarJerarquia(
            @RequestParam(required = false) String estado,
            @RequestParam(required = false) String municipio
    ) {
        return territorioService.listarJerarquia(estado, municipio);
    }

    @GetMapping("/estados")
    public List<String> listarEstados() {
        return territorioService.listarEstados();
    }

    @GetMapping("/municipios")
    public List<String> listarMunicipios(@RequestParam(required = false) String estado) {
        return territorioService.listarMunicipios(estado);
    }

    @GetMapping("/parroquias")
    public List<String> listarParroquias(
            @RequestParam String estado,
            @RequestParam String municipio
    ) {
        return territorioService.listarParroquias(estado, municipio);
    }

    @PostMapping("/jerarquia")
    public ResponseEntity<JerarquiaTerritorialDto> registrarJerarquia(
            @Valid @RequestBody RegistrarJerarquiaRequest req
    ) {
        return ResponseEntity.status(HttpStatus.CREATED).body(territorioService.registrarJerarquia(req));
    }
}
