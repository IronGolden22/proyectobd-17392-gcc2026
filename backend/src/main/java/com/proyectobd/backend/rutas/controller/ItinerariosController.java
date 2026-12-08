// Christian Villera · HU-15 a HU-21.
package com.proyectobd.backend.rutas.controller;

import com.proyectobd.backend.rutas.dto.ItinerariosDtos.Entrada;
import com.proyectobd.backend.rutas.service.ItinerariosService;
import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthContextHolder;
import com.proyectobd.backend.security.AuthPrincipal;
import com.proyectobd.backend.shared.api.ApiErrors;
import com.proyectobd.backend.shared.api.ApiErrors.ErrorBody;
import com.proyectobd.backend.shared.api.ApiException;
import com.proyectobd.backend.shared.api.Claves.RutaKey;
import com.proyectobd.backend.shared.auth.Actor.Permiso;
import com.proyectobd.backend.shared.auth.Actor.Tipo;
import com.proyectobd.backend.shared.auth.SesionService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.io.IOException;
import java.sql.SQLException;
import org.springframework.http.CacheControl;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import java.util.Map;
import org.springframework.dao.DataAccessException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.transaction.TransactionSystemException;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.util.UriComponentsBuilder;
import tools.jackson.databind.JsonNode;

@RestController
@RequestMapping("/api/v1/rutas")
public class ItinerariosController {
    private static final String TIPOS = "/{tipo:fijas|dinamicas}";
    private static final String CLAVE = "/{estadoOrigen}/{municipioOrigen}/{nombreRuta}";
    private final ItinerariosService rutas;
    private final SesionService sesiones;
    private final ApiErrors errores;

    public ItinerariosController(ItinerariosService rutas, SesionService sesiones, ApiErrors errores) {
        this.rutas = rutas;
        this.sesiones = sesiones;
        this.errores = errores;
    }

    @GetMapping(TIPOS)
    public JsonNode listar(@PathVariable String tipo, @RequestParam(defaultValue = "0") int page,
        @RequestParam(defaultValue = "20") int size, @RequestParam(required = false) String q,
        @RequestParam(defaultValue = "nombreRuta,asc") String sort, @RequestParam(required = false) String estado,
        @RequestParam(required = false) String municipio, @RequestParam(required = false) String categoria,
        HttpServletRequest request) {
        return rutas.listar(tipo, actor(tipo, false, request), page, size, q, sort, estado, municipio, categoria);
    }

    @GetMapping(TIPOS + CLAVE)
    public JsonNode detalle(@PathVariable String tipo, @PathVariable String estadoOrigen,
        @PathVariable String municipioOrigen, @PathVariable String nombreRuta, HttpServletRequest request) {
        return rutas.detalle(tipo, actor(tipo, false, request), new RutaKey(estadoOrigen, municipioOrigen, nombreRuta));
    }

    @PostMapping(TIPOS)
    public ResponseEntity<JsonNode> crear(@PathVariable String tipo, @Valid @RequestBody Entrada entrada,
                                         HttpServletRequest request) {
        JsonNode resultado = rutas.guardar(tipo, actor(tipo, true, request), entrada, true);
        RutaKey k = entrada.clave();
        var uri = UriComponentsBuilder.fromPath("/api/v1/rutas")
            .pathSegment(tipo, "{estado}", "{municipio}", "{nombre}").encode()
            .buildAndExpand(k.estadoOrigen(), k.municipioOrigen(), k.nombreRuta()).toUri();
        return ResponseEntity.created(uri).body(resultado);
    }

    @PutMapping(TIPOS + CLAVE)
    public JsonNode editar(@PathVariable String tipo, @PathVariable String estadoOrigen,
        @PathVariable String municipioOrigen, @PathVariable String nombreRuta,
        @Valid @RequestBody Entrada entrada, HttpServletRequest request) {
        String titular = actor(tipo, true, request);
        if (!new RutaKey(estadoOrigen, municipioOrigen, nombreRuta).equals(entrada.clave())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "CLAVE_ESTABLE", "La clave de la ruta debe mantenerse.");
        }
        return rutas.guardar(tipo, titular, entrada, false);
    }

    @DeleteMapping(TIPOS + CLAVE)
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void eliminar(@PathVariable String tipo, @PathVariable String estadoOrigen,
        @PathVariable String municipioOrigen, @PathVariable String nombreRuta, HttpServletRequest request) {
        rutas.eliminar(tipo, actor(tipo, true, request), new RutaKey(estadoOrigen, municipioOrigen, nombreRuta));
    }

    @GetMapping(CLAVE + "/historial")
    public JsonNode historial(@PathVariable String estadoOrigen, @PathVariable String municipioOrigen,
        @PathVariable String nombreRuta, @RequestParam(defaultValue = "0") int page,
        @RequestParam(defaultValue = "20") int size, @RequestParam(required = false) String q,
        @RequestParam(defaultValue = "fechaInicio,desc") String sort, HttpServletRequest request) {
        return rutas.historial(new RutaKey(estadoOrigen, municipioOrigen, nombreRuta),
            titularHistorial(request), page, size, q, sort);
    }

    @GetMapping(CLAVE + "/historial/exportar/{formato:pdf|xlsx}")
    public ResponseEntity<byte[]> exportarHistorial(@PathVariable String estadoOrigen, @PathVariable String municipioOrigen,
        @PathVariable String nombreRuta, @PathVariable String formato, @RequestParam(required = false) String q,
        @RequestParam(defaultValue = "fechaInicio,desc") String sort, HttpServletRequest request) throws IOException {
        var reporte = rutas.reporteHistorial(new RutaKey(estadoOrigen, municipioOrigen, nombreRuta),
            titularHistorial(request), q, sort);
        boolean pdf = "pdf".equals(formato);
        var tipo = pdf ? MediaType.APPLICATION_PDF
            : MediaType.parseMediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        var nombre = ContentDisposition.attachment().filename("historial-recorridos." + formato).build();
        return ResponseEntity.ok().contentType(tipo).cacheControl(CacheControl.noStore())
            .header(HttpHeaders.CONTENT_DISPOSITION, nombre.toString()).body(pdf ? reporte.pdf() : reporte.excel());
    }

    private String titularHistorial(HttpServletRequest request) {
        AuthPrincipal principal = AuthContextHolder.get();
        if (principal != null && principal.isAuthenticated()) {
            return principal.role() == ActorRole.VISITANTE ? principal.identificador() : null;
        }
        if (request.getSession(false) == null) return null;
        var actor = sesiones.exigirActor(request);
        return actor.tipo() == Tipo.VISITANTE ? actor.identificador() : null;
    }

    @GetMapping("/origenes")
    public JsonNode origenes(@RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size,
        @RequestParam(required = false) String q, @RequestParam(defaultValue = "municipioOrigen,asc") String sort) {
        return rutas.origenes(page, size, q, sort);
    }

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ResponseEntity<ErrorBody> formato() {
        return errores.negocio(new ApiException(HttpStatus.BAD_REQUEST, "FORMATO_INVALIDO", "Revisa los parámetros."));
    }

    @ExceptionHandler({DataAccessException.class, TransactionSystemException.class})
    public ResponseEntity<ErrorBody> persistencia(RuntimeException error, HttpServletRequest request) {
        Throwable causa = error;
        while (causa != null && !(causa instanceof SQLException)) causa = causa.getCause();
        if (causa instanceof SQLException sql) {
            if ("42501".equals(sql.getSQLState())) {
                AuthPrincipal principal = AuthContextHolder.get();
                boolean autenticado = (principal != null && principal.isAuthenticated())
                    || request.getSession(false) != null;
                HttpStatus estado = autenticado ? HttpStatus.FORBIDDEN : HttpStatus.UNAUTHORIZED;
                return ResponseEntity.status(estado).body(new ErrorBody("ACCESO_DENEGADO",
                    "Se requiere una sesión del visitante titular.", Map.of()));
            }
            if ("RV001".equals(sql.getSQLState())) {
                String mensaje = sql.getMessage();
                for (var regla : Map.of("VIA_CERRADA", "El itinerario incluye una vía cerrada.",
                    "MODO_INCOMPATIBLE", "El modo elegido es incompatible con una vía del itinerario.",
                    "PARADA_INDISPONIBLE", "El itinerario incluye una parada fuera de servicio.",
                    "HITO_INDISPONIBLE", "El itinerario incluye un hito indisponible.").entrySet()) {
                    if (mensaje != null && mensaje.contains(regla.getKey())) {
                        HttpStatus estado = "MODO_INCOMPATIBLE".equals(regla.getKey())
                            ? HttpStatus.UNPROCESSABLE_CONTENT : HttpStatus.CONFLICT;
                        return errores.negocio(new ApiException(estado, regla.getKey(), regla.getValue()));
                    }
                }
            }
        }
        return errores.baseDatos(error);
    }

    private String actor(String tipo, boolean escritura, HttpServletRequest request) {
        if ("dinamicas".equals(tipo)) return sesiones.exigirTipo(request, Tipo.VISITANTE).identificador();
        if (escritura) sesiones.exigirPermiso(request, Permiso.ADMIN_PATRIMONIAL);
        return null;
    }
}
