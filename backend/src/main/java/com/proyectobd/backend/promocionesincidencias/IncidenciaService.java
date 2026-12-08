// Christian Villera · HU-28 (extendido para gestión global HU-29..HU-31).
package com.proyectobd.backend.promocionesincidencias;

import com.proyectobd.backend.shared.api.ApiException;
import com.proyectobd.backend.shared.auth.Actor;
import java.sql.SQLException;
import java.util.Locale;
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

    @Transactional(readOnly = true)
    public String detalle(Actor actor, int folio) {
        String resultado = repository.detalle(actor, folio);
        if (resultado == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "INCIDENCIA_NO_ENCONTRADA", "El reporte no está disponible.");
        }
        return resultado;
    }

    @Transactional(readOnly = true)
    public String listar(Actor actor, int page, int size, String q, String sort) {
        String[] orden = validarConsulta(page, size, q, sort, COLUMNAS);
        return repository.listar(actor, page, size, q.strip(), orden[0], "desc".equals(orden[1]));
    }

    @Transactional(readOnly = true)
    public String listarTodas(int page, int size, String q, String sort) {
        String[] orden = validarConsulta(page, size, q, sort, COLUMNAS);
        return repository.listarTodas(page, size, q.strip(), orden[0], "desc".equals(orden[1]));
    }

    @Transactional(readOnly = true)
    public String detalleGlobal(int folio) {
        String resultado = repository.detalleGlobal(folio);
        if (resultado == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "INCIDENCIA_NO_ENCONTRADA", "El reporte no está disponible.");
        }
        return resultado;
    }

    @Transactional
    public String cambiarEstado(Actor actor, int folio, String accion, String severidad,
                                String nuevaFechaEst, String prorrogaJustificada) {
        String severidadActual = repository.obtenerSeveridadActual(folio);
        if (severidadActual == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "INCIDENCIA_NO_ENCONTRADA", "El reporte no está disponible.");
        }
        String rifValidador = repository.resolverRifValidador(actor.identificador());
        if (rifValidador == null) {
            throw invalidar("ENTE_VALIDADOR_REQUERIDO",
                "No existe un ente público activo para validar o cerrar la incidencia.");
        }

        String accionNorm = accion == null ? "" : accion.strip().toLowerCase(Locale.ROOT);
        try {
            switch (accionNorm) {
                case "activar" -> {
                    String sev = (severidad == null || severidad.isBlank())
                        ? severidadActual
                        : severidad.strip().toLowerCase(Locale.ROOT);
                    repository.verificarActivar(folio, rifValidador, sev);
                }
                case "prorrogar" -> {
                    if (nuevaFechaEst == null || nuevaFechaEst.isBlank()
                        || prorrogaJustificada == null || prorrogaJustificada.isBlank()) {
                        throw invalidar("PRORROGA_INVALIDA",
                            "Debes indicar la nueva fecha estimada de resolución y la justificación de la prórroga.");
                    }
                    String fechaSql = normalizarTimestampSql(nuevaFechaEst);
                    repository.prorrogarIncidencia(folio, rifValidador, fechaSql, prorrogaJustificada.strip());
                }
                case "cerrar" -> repository.cerrarIncidencia(folio, rifValidador);
                default -> throw formato("Acción no válida. Usa activar, prorrogar o cerrar.");
            }
        } catch (DataAccessException error) {
            if (error.getMostSpecificCause() instanceof SQLException sql) {
                throw invalidar("REGLA_INCIDENCIA", sql.getMessage());
            }
            throw error;
        }
        return detalleGlobal(folio);
    }

    private static String normalizarTimestampSql(String isoOrLocal) {
        String trimmed = isoOrLocal.strip().replace('T', ' ');
        if (trimmed.endsWith("Z")) {
            trimmed = trimmed.substring(0, trimmed.length() - 1);
        }
        return trimmed.length() == 16 ? trimmed + ":00" : trimmed;
    }

    @Transactional(readOnly = true)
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
