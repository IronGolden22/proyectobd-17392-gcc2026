package com.proyectobd.backend.hitos;

import com.proyectobd.backend.hitos.HitoDtos.CoexistenciaVerticalGrupoDto;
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

    public HitoCoexistenciaVerticalController(HitoService hitoService) {
        this.hitoService = hitoService;
    }

    @GetMapping("/coexistencia-vertical")
    public List<CoexistenciaVerticalGrupoDto> listarCoexistenciaVertical() {
        return hitoService.listarCoexistenciaVertical();
    }
}
