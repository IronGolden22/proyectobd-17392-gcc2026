package com.proyectobd.backend.hitos;

import com.proyectobd.backend.hitos.HitoDtos.CoexistenciaVerticalGrupoDto;
import com.proyectobd.backend.security.AuthorizationService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * Controlador REST para consulta de hitos que comparten coordenadas horizontales a distinta elevacion (HU-13).
 */
@RestController
@RequestMapping("/api/hitos")
public class HitoCoexistenciaVerticalController {

    private final HitoService hitoService;
    private final AuthorizationService authorizationService;

    public HitoCoexistenciaVerticalController(
            HitoService hitoService,
            AuthorizationService authorizationService
    ) {
        this.hitoService = hitoService;
        this.authorizationService = authorizationService;
    }

    @GetMapping("/coexistencia-vertical")
    public List<CoexistenciaVerticalGrupoDto> listarCoexistenciaVertical() {
        authorizationService.currentPrincipal();
        return hitoService.listarCoexistenciaVertical();
    }
}
