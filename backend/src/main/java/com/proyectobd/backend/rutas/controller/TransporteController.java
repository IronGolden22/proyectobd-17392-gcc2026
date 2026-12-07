// Christian Villera · HU-15 a HU-21.
package com.proyectobd.backend.rutas.controller;

import com.proyectobd.backend.rutas.dto.TransporteDtos.ParadaEntrada;
import com.proyectobd.backend.rutas.service.TransporteService;
import com.proyectobd.backend.shared.api.ApiErrors;
import com.proyectobd.backend.shared.api.ApiErrors.ErrorBody;
import com.proyectobd.backend.shared.api.ApiException;
import com.proyectobd.backend.shared.auth.Actor.Permiso;
import com.proyectobd.backend.shared.auth.SesionService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.sql.SQLException;
import org.springframework.dao.DataAccessException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.transaction.TransactionSystemException;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.util.UriComponentsBuilder;
import tools.jackson.databind.JsonNode;

@RestController
@RequestMapping("/api/v1/paradas")
public class TransporteController {
    private final TransporteService transporte;
    private final SesionService sesiones;
    private final ApiErrors errores;

    public TransporteController(TransporteService transporte, SesionService sesiones, ApiErrors errores) {
        this.transporte = transporte;
        this.sesiones = sesiones;
        this.errores = errores;
    }

    @GetMapping
    public JsonNode listar(@RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size,
        @RequestParam(required = false) String q, @RequestParam(defaultValue = "codigoTerminal,asc") String sort,
        @RequestParam(required = false) String modalidad, @RequestParam(required = false) String accesibilidad,
        @RequestParam(required = false) String equipamiento, @RequestParam(required = false) Boolean disponible) {
        return transporte.listar(page, size, q, sort, modalidad, accesibilidad, equipamiento, disponible);
    }

    @GetMapping("/{codigo}")
    public JsonNode detalle(@PathVariable String codigo) {
        return transporte.detalle(codigo);
    }

    @PostMapping
    public ResponseEntity<JsonNode> crear(@Valid @RequestBody ParadaEntrada entrada, HttpServletRequest request) {
        sesiones.exigirPermiso(request, Permiso.OPERADOR_TRANSPORTE);
        var salida = transporte.guardar(entrada, true);
        var uri = UriComponentsBuilder.fromPath("/api/v1/paradas").pathSegment(entrada.codigoTerminal())
            .build().encode().toUri();
        return ResponseEntity.created(uri).body(salida);
    }

    @PutMapping("/{codigo}")
    public JsonNode editar(@PathVariable String codigo, @Valid @RequestBody ParadaEntrada entrada,
                            HttpServletRequest request) {
        sesiones.exigirPermiso(request, Permiso.OPERADOR_TRANSPORTE);
        if (!codigo.equals(entrada.codigoTerminal())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "CLAVE_ESTABLE", "El código de terminal debe mantenerse.");
        }
        return transporte.guardar(entrada, false);
    }

    @DeleteMapping("/{codigo}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void eliminar(@PathVariable String codigo, HttpServletRequest request) {
        sesiones.exigirPermiso(request, Permiso.OPERADOR_TRANSPORTE);
        transporte.eliminar(codigo);
    }

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ResponseEntity<ErrorBody> formato() {
        return errores.negocio(new ApiException(HttpStatus.BAD_REQUEST, "FORMATO_INVALIDO", "Revisa los parámetros."));
    }

    @ExceptionHandler({DataAccessException.class, TransactionSystemException.class})
    public ResponseEntity<ErrorBody> persistencia(RuntimeException error) {
        Throwable causa = error;
        while (causa != null && !(causa instanceof SQLException)) causa = causa.getCause();
        if (causa instanceof SQLException sql) {
            if ("RV001".equals(sql.getSQLState()) && sql.getMessage() != null && sql.getMessage().contains("VIA_CERRADA")) {
                return errores.negocio(new ApiException(HttpStatus.CONFLICT, "VIA_CERRADA",
                    "La vía adyacente debe estar habilitada para activar la parada."));
            }
            if ("55P03".equals(sql.getSQLState())) {
                return errores.negocio(new ApiException(HttpStatus.CONFLICT, "CONCURRENCIA",
                    "La vía está cambiando. Vuelve a consultar su estado."));
            }
        }
        return errores.baseDatos(error);
    }
}
