// Christian Villera · HU-28.
package com.proyectobd.backend.promocionesincidencias;

import com.proyectobd.backend.shared.api.ApiException;
import com.proyectobd.backend.shared.auth.Actor;
import java.sql.SQLException;
import java.util.Set;
import org.springframework.dao.DataAccessException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class IncidenciaService {
    private static final Set<String> COLUMNAS = Set.of("nroReporte", "deteccion", "resolucionEstimada",
        "descripcion", "severidad", "estado", "ubicacion");
    private final IncidenciaRepository repository;

    public IncidenciaService(IncidenciaRepository repository) {
        this.repository = repository;
    }

    @Transactional
    public int registrar(Actor actor, IncidenciaEntrada entrada) {
        if (entrada.hito() != null) {
            var h = entrada.hito();
            if (!campoValido(h.estado(), 100) || !campoValido(h.municipio(), 100)
                || !campoValido(h.parroquia(), 100) || !campoValido(h.nombreHito(), 150)) {
                throw invalidar("UBICACION_INVALIDA", "Envía la clave territorial completa del hito.");
            }
        }
        if (entrada.codigoVia() != null && entrada.codigoVia().isBlank()) {
            throw invalidar("UBICACION_INVALIDA", "Selecciona una vía válida.");
        }
        try {
            return repository.registrar(actor, entrada);
        } catch (DataAccessException error) {
            if (error.getMostSpecificCause() instanceof SQLException sql) {
                switch (sql.getSQLState()) {
                    case "RV032" -> throw new ApiException(HttpStatus.FORBIDDEN, "ACCESO_DENEGADO",
                        "El registro requiere una cuenta activa de visitante o guía.");
                    case "23503" -> throw invalidar("UBICACION_INVALIDA", "Revisa que la vía y el hito seleccionados existan.");
                    case "23514" -> throw invalidar("INCIDENCIA_INVALIDA",
                        "Indica una ubicación y revisa la descripción, la severidad y las fechas. La resolución debe ser igual o posterior a la detección.");
                    default -> throw error;
                }
            }
            throw error;
        }
    }

    public String detalle(Actor actor, int folio) {
        String resultado = repository.detalle(actor, folio);
        if (resultado == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "INCIDENCIA_NO_ENCONTRADA", "El reporte no está disponible.");
        }
        return resultado;
    }

    public String listar(Actor actor, int page, int size, String q, String sort) {
        String[] orden = validarConsulta(page, size, q, sort, COLUMNAS);
        return repository.listar(actor, page, size, q.strip(), orden[0], "desc".equals(orden[1]));
    }

    public String ubicaciones(Actor actor, String tipo, int page, int size, String q, String sort) {
        String[] orden = validarConsulta(page, size, q, sort, Set.of("etiqueta"));
        if (!Set.of("via", "hito").contains(tipo)) throw formato("Selecciona vías o hitos.");
        return repository.ubicaciones(actor, tipo, page, size, q.strip(), "desc".equals(orden[1]));
    }

    private static String[] validarConsulta(int page, int size, String q, String sort, Set<String> columnas) {
        String[] orden = sort.split(",", -1);
        if (page < 0 || size < 1 || size > 100 || q.length() > 200 || orden.length != 2
            || !columnas.contains(orden[0]) || !Set.of("asc", "desc").contains(orden[1])) {
            throw formato("Revisa la búsqueda, la paginación y el orden.");
        }
        return orden;
    }

    private static boolean campoValido(String valor, int maximo) {
        return valor != null && !valor.isBlank() && valor.length() <= maximo;
    }

    private static ApiException invalidar(String codigo, String mensaje) {
        return new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, codigo, mensaje);
    }

    private static ApiException formato(String mensaje) {
        return new ApiException(HttpStatus.BAD_REQUEST, "FORMATO_INVALIDO", mensaje);
    }
}
