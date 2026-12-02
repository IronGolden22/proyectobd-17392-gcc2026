package com.proyectobd.backend.usuarios;

import com.proyectobd.backend.usuarios.UsuarioDtos.GuiaDto;
import com.proyectobd.backend.usuarios.UsuarioDtos.GuiaParametrizacionRequest;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controlador REST para busqueda filtrada y parametrizacion de idiomas/zona de guias (HU-04).
 */
@RestController
@RequestMapping("/api/guias")
public class GuiaParametrizacionController {

    private final GuiaService guiaService;

    public GuiaParametrizacionController(GuiaService guiaService) {
        this.guiaService = guiaService;
    }

    @GetMapping
    public List<GuiaDto> buscar(
            @RequestParam(required = false) String idioma,
            @RequestParam(required = false) String estadoZona,
            @RequestParam(required = false) String municipioZona,
            @RequestParam(required = false) String especialidad,
            @RequestParam(defaultValue = "false") boolean incluirInactivos
    ) {
        return guiaService.buscarGuias(idioma, estadoZona, municipioZona, especialidad, incluirInactivos);
    }

    @PutMapping("/{nroRtn}/{codLicencia}/parametrizacion")
    public GuiaDto parametrizar(
            @PathVariable String nroRtn,
            @PathVariable String codLicencia,
            @Valid @RequestBody GuiaParametrizacionRequest req
    ) {
        return guiaService.parametrizarGuia(nroRtn, codLicencia, req);
    }
}
