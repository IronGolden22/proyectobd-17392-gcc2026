package com.proyectobd.backend.operacion;

import com.proyectobd.backend.operacion.OperacionDtos.*;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/operacion")
public class OperacionController {

    private final OperacionService service;

    public OperacionController(OperacionService service) {
        this.service = service;
    }

    // ================= CREDENCIALES (HU-32 .. HU-34) =================

    @GetMapping("/credenciales")
    public List<CredencialResumen> listarCredenciales() {
        return service.listarCredenciales();
    }

    @GetMapping("/credenciales/experiencias")
    public List<ExperienciaOfertaItem> listarExperienciasDisponibles() {
        return service.listarExperienciasDisponibles();
    }

    @PostMapping("/credenciales")
    @ResponseStatus(HttpStatus.CREATED)
    public AdquirirCredencialResponse adquirirCredencial(@Valid @RequestBody AdquirirCredencialRequest req) {
        return service.adquirirCredencial(req);
    }

    @PostMapping("/credenciales/{codigo}/canjear")
    public CredencialResumen canjearCredencial(@PathVariable String codigo) {
        return service.canjearCredencial(codigo);
    }

    @PostMapping("/credenciales/expirar")
    public ExpirarCredencialesResponse expirarVencidas() {
        return service.marcarCredencialesVencidas();
    }

    // ================= EVALUACIONES Y MODERACION (HU-35 .. HU-38) =================

    @GetMapping("/evaluaciones")
    public EvaluacionesConsultaResponse listarEvaluaciones() {
        return service.listarEvaluaciones();
    }

    @GetMapping("/evaluaciones/opciones")
    public OpcionesEvaluacionResponse listarOpcionesEvaluacion() {
        return service.listarOpcionesEvaluacion();
    }

    @PostMapping("/evaluaciones")
    @ResponseStatus(HttpStatus.CREATED)
    public RegistrarEvaluacionResponse registrarEvaluacion(@Valid @RequestBody RegistrarEvaluacionRequest req) {
        return service.registrarEvaluacion(req);
    }

    @PatchMapping("/evaluaciones/{codigo}/moderar")
    public Map<String, String> moderarEvaluacion(
            @PathVariable String codigo,
            @Valid @RequestBody ModerarEvaluacionRequest req
    ) {
        service.moderarEvaluacion(codigo, req);
        return Map.of("mensaje", "Acción de moderación '" + req.accion() + "' aplicada sobre " + codigo + ".");
    }

    // ================= REPORTES DE GESTION (HU-39 .. HU-42) =================

    @GetMapping("/reportes")
    public ReportesGestionResponse obtenerReportes(
            @RequestParam(defaultValue = "false") boolean soloCriticas
    ) {
        return service.obtenerReportesGestion(soloCriticas);
    }
}
