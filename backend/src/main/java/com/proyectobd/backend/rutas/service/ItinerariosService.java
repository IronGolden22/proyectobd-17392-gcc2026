package com.proyectobd.backend.rutas.service;

import com.proyectobd.backend.rutas.dto.ItinerariosDtos.Entrada;
import com.proyectobd.backend.rutas.repository.ItinerariosRepository;
import com.proyectobd.backend.shared.api.ApiException;
import com.proyectobd.backend.shared.api.Claves;
import com.proyectobd.backend.shared.api.Claves.RutaKey;
import java.util.Set;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.JsonNode;

@Service
public class ItinerariosService {
    private static final Set<String> ORDEN_RUTAS = Set.of("estadoOrigen", "municipioOrigen", "nombreRuta",
        "duracionEstimada", "mejorHoraInicio", "nivelDificultad", "categoriaTematica", "disponible");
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
        var orden = orden(page, size, q, sort, Set.of("fechaInicio", "fechaFin", "completado"));
        validarClave(clave);
        return exigirRuta(datos.historial(clave, actor, page, size, q, orden));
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
