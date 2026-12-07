// Christian Villera · HU-15 a HU-21.
package com.proyectobd.backend.rutas.service;

import com.proyectobd.backend.rutas.dto.ItinerariosDtos.Entrada;
import com.proyectobd.backend.rutas.repository.ItinerariosRepository;
import com.proyectobd.backend.shared.api.ApiException;
import com.proyectobd.backend.shared.api.Claves;
import com.proyectobd.backend.shared.api.Claves.RutaKey;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Set;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.JsonNode;

@Service
public class ItinerariosService {
    private static final Set<String> ORDEN_RUTAS = Set.of("estadoOrigen", "municipioOrigen", "nombreRuta",
        "duracionEstimada", "mejorHoraInicio", "nivelDificultad", "categoriaTematica", "disponible");
    private static final Set<String> ORDEN_HISTORIAL = Set.of("fechaInicio", "fechaFin", "completado");
    private final ItinerariosRepository datos;

    public ItinerariosService(ItinerariosRepository datos) {
        this.datos = datos;
    }

    public JsonNode listar(String tipo, String actor, int page, int size, String q,
                           String sort, String estado, String municipio, String categoria) {
        var orden = orden(page, size, q, sort, ORDEN_RUTAS);
        return datos.listar(tipo, actor, page, size, q, orden, estado, municipio, categoria);
    }

    public JsonNode detalle(String tipo, String actor, RutaKey clave) {
        validarClave(clave);
        return exigirRuta(datos.detalle(tipo, actor, clave));
    }

    public JsonNode historial(RutaKey clave, String actor, int page, int size, String q, String sort) {
        var orden = orden(page, size, q, sort, ORDEN_HISTORIAL);
        validarClave(clave);
        return exigirRuta(datos.historial(clave, actor, page, size, q, orden));
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public ReporteHistorial reporteHistorial(RutaKey clave, String actor, String q, String sort) {
        var generado = ReporteHistorial.fechaLocal(Instant.now().toString());
        int tamano = 100;
        var orden = orden(0, tamano, q, sort, ORDEN_HISTORIAL);
        validarClave(clave);
        var pagina = exigirRuta(datos.historial(clave, actor, 0, tamano, q, orden));
        long total = pagina.get("totalElements").asLong();
        long completados = pagina.get("totalCompletados").asLong();
        var recorridos = new ArrayList<ReporteHistorial.Recorrido>();
        for (int numero = 0; ; numero++) {
            for (var item : pagina.get("items")) {
                var fin = item.get("fechaFin");
                recorridos.add(new ReporteHistorial.Recorrido(
                    ReporteHistorial.fechaLocal(item.get("fechaInicio").asText()),
                    fin.isNull() ? null : ReporteHistorial.fechaLocal(fin.asText()),
                    item.get("completado").asBoolean()));
            }
            if ((numero + 1L) * tamano >= total) break;
            pagina = exigirRuta(datos.historial(clave, actor, numero + 1, tamano, q, orden));
        }
        return new ReporteHistorial(clave, q, orden[0], orden[1], generado, completados, recorridos);
    }

    public JsonNode origenes(int page, int size, String q, String sort) {
        var orden = orden(page, size, q, sort, Set.of("municipioOrigen"));
        return datos.origenes(page, size, q, "desc".equals(orden[1]));
    }

    @Transactional
    public JsonNode guardar(String tipo, String actor, Entrada entrada, boolean crear) {
        RutaKey clave = entrada.clave();
        validarClave(clave);
        if ("fijas".equals(tipo) && (entrada.fechaCuraduria() == null
            || entrada.resenaExperto() == null || entrada.resenaExperto().isBlank())) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "CURADURIA_INCOMPLETA",
                "Indica la fecha y la reseña de curaduría.");
        }
        if ("dinamicas".equals(tipo) && entrada.preferenciaTransporte() == null) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "MODO_REQUERIDO",
                "Indica el modo de transporte preferido.");
        }
        if (!datos.guardar(entrada, tipo, actor, crear)) throw rutaAusente();
        return detalle(tipo, actor, clave);
    }

    @Transactional
    public void eliminar(String tipo, String actor, RutaKey clave) {
        validarClave(clave);
        if (!datos.eliminar(tipo, actor, clave)) throw rutaAusente();
    }

    private static String[] orden(int page, int size, String q, String sort, Set<String> campos) {
        String[] orden = sort.split(",", -1);
        if (page < 0 || size < 1 || size > 100 || (q != null && q.length() > 150)
            || orden.length != 2 || !campos.contains(orden[0]) || !Set.of("asc", "desc").contains(orden[1])) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "PAGINA_INVALIDA", "Revisa búsqueda, paginación y orden.");
        }
        return orden;
    }

    private static void validarClave(RutaKey clave) {
        validarSegmento(clave.estadoOrigen(), 100);
        validarSegmento(clave.municipioOrigen(), 100);
        validarSegmento(clave.nombreRuta(), 150);
    }

    private static void validarSegmento(String valor, int largo) {
        if (!Claves.segmentoVisible(valor) || valor.isBlank() || valor.length() > largo) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "CLAVE_INVALIDA", "Revisa los campos de la clave de ruta.");
        }
    }

    private static JsonNode exigirRuta(JsonNode salida) {
        if (salida == null) throw rutaAusente();
        return salida;
    }

    private static ApiException rutaAusente() {
        return new ApiException(HttpStatus.NOT_FOUND, "RUTA_INEXISTENTE", "La ruta solicitada no existe.");
    }
}
