// Christian Villera · HU-25 a HU-27.
package com.proyectobd.backend.promocionesincidencias;

import com.proyectobd.backend.shared.api.Claves.ExperienciaKey;
import com.proyectobd.backend.shared.api.Claves.RutaKey;
import com.proyectobd.backend.shared.auth.Actor;
import com.proyectobd.backend.shared.auth.SesionService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.time.LocalDate;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.util.UriComponentsBuilder;

@RestController
@RequestMapping(path = "/api/v1/experiencias", produces = "application/json")
public class ExperienciaController {
    private final ExperienciaService experiencias;
    private final SesionService sesiones;

    public ExperienciaController(ExperienciaService experiencias, SesionService sesiones) {
        this.experiencias = experiencias;
        this.sesiones = sesiones;
    }

    @GetMapping
    public String listar(HttpServletRequest request, @RequestParam(defaultValue = "0") int page,
                         @RequestParam(defaultValue = "20") int size, @RequestParam(defaultValue = "") String q,
                         @RequestParam(defaultValue = "titulo,asc") String sort,
                         @RequestParam(defaultValue = "false") boolean mias) {
        return experiencias.listar(sesiones.exigirActor(request), page, size, q, sort, mias);
    }

    @GetMapping("/{titulo}/{fechaActivacion}")
    public String detalle(HttpServletRequest request, @PathVariable String titulo, @PathVariable LocalDate fechaActivacion) {
        return experiencias.detalle(sesiones.exigirActor(request), new ExperienciaKey(titulo, fechaActivacion));
    }

    @PostMapping("/{titulo}/{fechaActivacion}/cotizaciones")
    public String cotizar(HttpServletRequest request, @PathVariable String titulo, @PathVariable LocalDate fechaActivacion,
                          @Valid @RequestBody CotizacionEntrada entrada) {
        sesiones.exigirTipo(request, Actor.Tipo.VISITANTE);
        return experiencias.cotizar(new ExperienciaKey(titulo, fechaActivacion), entrada);
    }

    @GetMapping("/opciones")
    public String opciones(HttpServletRequest request, @RequestParam(required = false) String estadoOrigen,
                           @RequestParam(required = false) String municipioOrigen, @RequestParam(required = false) String nombreRuta,
                           @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size,
                           @RequestParam(defaultValue = "") String q, @RequestParam(defaultValue = "etiqueta,asc") String sort) {
        var ruta = new RutaKey(estadoOrigen, municipioOrigen, nombreRuta);
        return experiencias.opciones(editor(request), ruta, page, size, q, sort);
    }

    @PostMapping
    public ResponseEntity<ExperienciaKey> crear(HttpServletRequest request, @Valid @RequestBody ExperienciaEntrada entrada) {
        experiencias.guardar(editor(request), entrada, null);
        var clave = entrada.clave();
        var destino = UriComponentsBuilder.fromPath("/api/v1/experiencias")
            .pathSegment(clave.titulo(), clave.fechaActivacion().toString()).build().encode().toUri();
        return ResponseEntity.created(destino).body(clave);
    }

    @PutMapping("/{titulo}/{fechaActivacion}")
    public ExperienciaKey actualizar(HttpServletRequest request, @PathVariable String titulo,
                                     @PathVariable LocalDate fechaActivacion, @Valid @RequestBody ExperienciaEntrada entrada) {
        var clave = new ExperienciaKey(titulo, fechaActivacion);
        experiencias.guardar(editor(request), entrada, clave);
        return clave;
    }

    @DeleteMapping("/{titulo}/{fechaActivacion}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void eliminar(HttpServletRequest request, @PathVariable String titulo, @PathVariable LocalDate fechaActivacion) {
        experiencias.eliminar(editor(request), new ExperienciaKey(titulo, fechaActivacion));
    }

    private Actor editor(HttpServletRequest request) {
        return sesiones.exigirTipo(request, Actor.Tipo.COMERCIO_ALIADO, Actor.Tipo.GUIA_TURISTICO);
    }
}
