// Christian Villera · HU-22 a HU-24.
package com.proyectobd.backend.ra;

import com.proyectobd.backend.shared.api.Claves.AnclajeKey;
import com.proyectobd.backend.shared.api.Claves.HitoKey;
import com.proyectobd.backend.shared.auth.Actor.Permiso;
import com.proyectobd.backend.shared.auth.SesionService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.util.UriComponentsBuilder;

@RestController
@RequestMapping(value = "/api/v1/ra", produces = "application/json")
public class AnclajeController {
    private static final String IDENTIDAD = "/anclajes/{estado}/{municipio}/{parroquia}/{hito}/{codigo}";
    private static final HitoKey SIN_FILTRO = new HitoKey(null, null, null, null);
    private final SesionService sesion;
    private final AnclajeService servicio;

    public AnclajeController(SesionService sesion, AnclajeService servicio) {
        this.sesion = sesion;
        this.servicio = servicio;
    }

    public record Alta(@NotNull AnclajeKey clave, @NotNull @Valid AnclajeDatos datos) {}

    @GetMapping("/anclajes")
    public String listar(HttpServletRequest request,
                         @RequestParam(defaultValue = "0") int page,
                         @RequestParam(defaultValue = "20") int size,
                         @RequestParam(defaultValue = "") String q,
                         @RequestParam(defaultValue = "nombreHito,asc") String sort,
                         @RequestParam(required = false) String estado,
                         @RequestParam(required = false) String municipio,
                         @RequestParam(required = false) String parroquia,
                         @RequestParam(required = false) String nombreHito) {
        autorizar(request);
        return servicio.listar("anclajes", page, size, q, sort, new HitoKey(estado, municipio, parroquia, nombreHito));
    }

    @GetMapping("/hitos")
    public String hitos(HttpServletRequest request, @RequestParam(defaultValue = "0") int page,
                        @RequestParam(defaultValue = "20") int size, @RequestParam(defaultValue = "") String q,
                        @RequestParam(defaultValue = "nombreHito,asc") String sort) {
        autorizar(request);
        return servicio.listar("hitos", page, size, q, sort, SIN_FILTRO);
    }

    @GetMapping("/recursos")
    public String recursos(HttpServletRequest request, @RequestParam(defaultValue = "0") int page,
                           @RequestParam(defaultValue = "20") int size, @RequestParam(defaultValue = "") String q,
                           @RequestParam(defaultValue = "nombreRecurso,asc") String sort) {
        autorizar(request);
        return servicio.listar("recursos", page, size, q, sort, SIN_FILTRO);
    }

    @GetMapping(IDENTIDAD)
    public String detalle(HttpServletRequest request, @PathVariable String estado, @PathVariable String municipio,
                          @PathVariable String parroquia, @PathVariable String hito, @PathVariable String codigo) {
        autorizar(request);
        return servicio.detalle(clave(estado, municipio, parroquia, hito, codigo));
    }

    @PostMapping("/anclajes")
    public ResponseEntity<String> crear(HttpServletRequest request, @Valid @RequestBody Alta alta) {
        autorizar(request);
        String resultado = servicio.guardar(alta.clave(), alta.datos(), true);
        HitoKey h = alta.clave().hito();
        var lugar = UriComponentsBuilder.fromPath("/api/v1/ra" + IDENTIDAD).encode()
            .buildAndExpand(h.estado(), h.municipio(), h.parroquia(), h.nombreHito(), alta.clave().codigoRecurso3d()).toUri();
        return ResponseEntity.created(lugar).body(resultado);
    }

    @PutMapping(IDENTIDAD)
    public String actualizar(HttpServletRequest request, @PathVariable String estado, @PathVariable String municipio,
                             @PathVariable String parroquia, @PathVariable String hito, @PathVariable String codigo,
                             @Valid @RequestBody AnclajeDatos datos) {
        autorizar(request);
        return servicio.guardar(clave(estado, municipio, parroquia, hito, codigo), datos, false);
    }

    @DeleteMapping(IDENTIDAD)
    public ResponseEntity<Void> eliminar(HttpServletRequest request, @PathVariable String estado,
                                         @PathVariable String municipio, @PathVariable String parroquia,
                                         @PathVariable String hito, @PathVariable String codigo) {
        autorizar(request);
        servicio.eliminar(clave(estado, municipio, parroquia, hito, codigo));
        return ResponseEntity.noContent().build();
    }

    private void autorizar(HttpServletRequest request) {
        sesion.exigirPermiso(request, Permiso.ADMIN_PATRIMONIAL);
    }

    private static AnclajeKey clave(String estado, String municipio, String parroquia, String hito, String codigo) {
        return new AnclajeKey(new HitoKey(estado, municipio, parroquia, hito), codigo);
    }
}
