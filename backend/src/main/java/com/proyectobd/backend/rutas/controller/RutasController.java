// Christian Villera · HU-15 a HU-21.
package com.proyectobd.backend.rutas.controller;

import com.proyectobd.backend.rutas.dto.RutasDtos.EstimacionEntrada;
import com.proyectobd.backend.rutas.dto.RutasDtos.ViaEntrada;
import com.proyectobd.backend.rutas.service.RutasService;
import com.proyectobd.backend.shared.api.ApiException;
import com.proyectobd.backend.shared.auth.Actor.Permiso;
import com.proyectobd.backend.shared.auth.SesionService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.util.UriComponentsBuilder;
import tools.jackson.databind.JsonNode;

@RestController
@RequestMapping("/api/v1")
public class RutasController {
    private final RutasService rutas;
    private final SesionService sesiones;

    public RutasController(RutasService rutas, SesionService sesiones) {
        this.rutas = rutas;
        this.sesiones = sesiones;
    }

    @GetMapping("/vias")
    public JsonNode vias(@RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size,
                         @RequestParam(required = false) String q,
                         @RequestParam(defaultValue = "codigoVia,asc") String sort,
                         @RequestParam(required = false) String tipo, @RequestParam(required = false) String estado,
                         @RequestParam(required = false) String modo) {
        return rutas.vias(page, size, q, sort, tipo, estado, modo);
    }

    @GetMapping("/vias/{codigo}")
    public JsonNode via(@PathVariable String codigo) {
        return rutas.via(codigo);
    }

    @PostMapping("/vias")
    public ResponseEntity<JsonNode> crear(@Valid @RequestBody ViaEntrada entrada, HttpServletRequest request) {
        sesiones.exigirPermiso(request, Permiso.OPERADOR_TRANSPORTE);
        var via = rutas.guardar(entrada, true);
        var uri = UriComponentsBuilder.fromPath("/api/v1/vias").pathSegment(entrada.codigoVia()).build().encode().toUri();
        return ResponseEntity.created(uri).body(via);
    }

    @PutMapping("/vias/{codigo}")
    public JsonNode editar(@PathVariable String codigo, @Valid @RequestBody ViaEntrada entrada,
                           HttpServletRequest request) {
        sesiones.exigirPermiso(request, Permiso.OPERADOR_TRANSPORTE);
        if (!codigo.equals(entrada.codigoVia())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "CLAVE_ESTABLE", "El código de la vía debe mantenerse.");
        }
        return rutas.guardar(entrada, false);
    }

    @DeleteMapping("/vias/{codigo}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void eliminar(@PathVariable String codigo, HttpServletRequest request) {
        sesiones.exigirPermiso(request, Permiso.OPERADOR_TRANSPORTE);
        rutas.eliminar(codigo);
    }

    @GetMapping("/trayectos/puntos")
    public JsonNode puntos(@RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size,
                           @RequestParam(required = false) String q,
                           @RequestParam(defaultValue = "nombre,asc") String sort) {
        return rutas.puntos(page, size, q, sort);
    }

    @PostMapping("/trayectos/estimacion")
    public JsonNode estimar(@Valid @RequestBody EstimacionEntrada entrada) {
        return rutas.estimar(entrada);
    }
}
