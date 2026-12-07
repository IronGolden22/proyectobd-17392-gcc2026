// Christian Villera · HU-28.
package com.proyectobd.backend.promocionesincidencias;

import com.proyectobd.backend.shared.auth.Actor;
import com.proyectobd.backend.shared.auth.SesionService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.net.URI;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping(path = "/api/v1/incidencias", produces = "application/json")
public class IncidenciaController {
    private final IncidenciaService incidencias;
    private final SesionService sesiones;

    public IncidenciaController(IncidenciaService incidencias, SesionService sesiones) {
        this.incidencias = incidencias;
        this.sesiones = sesiones;
    }

    @PostMapping
    public ResponseEntity<AltaIncidencia> registrar(HttpServletRequest request, @Valid @RequestBody IncidenciaEntrada entrada) {
        int folio = incidencias.registrar(reportante(request), entrada);
        return ResponseEntity.created(URI.create("/api/v1/incidencias/" + folio))
            .body(new AltaIncidencia(folio, "preliminar"));
    }

    @GetMapping("/mias")
    public String listar(HttpServletRequest request, @RequestParam(defaultValue = "0") int page,
                         @RequestParam(defaultValue = "20") int size, @RequestParam(defaultValue = "") String q,
                         @RequestParam(defaultValue = "deteccion,desc") String sort) {
        return incidencias.listar(reportante(request), page, size, q, sort);
    }

    @GetMapping("/{nroReporte}")
    public String detalle(HttpServletRequest request, @PathVariable int nroReporte) {
        return incidencias.detalle(reportante(request), nroReporte);
    }

    @GetMapping("/ubicaciones")
    public String ubicaciones(HttpServletRequest request, @RequestParam String tipo,
                              @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size,
                              @RequestParam(defaultValue = "") String q, @RequestParam(defaultValue = "etiqueta,asc") String sort) {
        return incidencias.ubicaciones(reportante(request), tipo, page, size, q, sort);
    }

    private Actor reportante(HttpServletRequest request) {
        return sesiones.exigirTipo(request, Actor.Tipo.VISITANTE, Actor.Tipo.GUIA_TURISTICO);
    }

    public record AltaIncidencia(int nroReporte, String estado) {}
}
