// Christian Villera · HU-25 a HU-27.
package com.proyectobd.backend.promocionesincidencias;

import com.proyectobd.backend.shared.api.ApiException;
import com.proyectobd.backend.shared.api.Claves;
import com.proyectobd.backend.shared.api.Claves.ExperienciaKey;
import com.proyectobd.backend.shared.api.Claves.RutaKey;
import com.proyectobd.backend.shared.auth.Actor;
import java.sql.SQLException;
import java.util.Set;
import org.springframework.dao.DataAccessException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ExperienciaService {
    private static final Set<String> COLUMNAS = Set.of("titulo", "fechaActivacion", "fechaVencimiento",
        "precioBase", "porcentaje", "cupo", "ruta");
    private final ExperienciaRepository repository;

    public ExperienciaService(ExperienciaRepository repository) {
        this.repository = repository;
    }

    @Transactional
    public void guardar(Actor actor, ExperienciaEntrada e, ExperienciaKey url) {
        validarClave(e.clave());
        if (url != null && !url.equals(e.clave())) {
            throw formato("El título y la fecha de activación identifican la experiencia y deben conservarse.");
        }
        campo(e.guia().nroRtn(), 30);
        campo(e.guia().codLicencia(), 30);
        campo(e.ruta().estadoOrigen(), 100);
        campo(e.ruta().municipioOrigen(), 100);
        campo(e.ruta().nombreRuta(), 150);
        e.hitos().forEach(hito -> {
            campo(hito.estado(), 100);
            campo(hito.municipio(), 100);
            campo(hito.parroquia(), 100);
            campo(hito.nombreHito(), 150);
        });
        ejecutar(() -> repository.guardar(actor, e, url == null));
    }

    @Transactional
    public void eliminar(Actor actor, ExperienciaKey clave) {
        validarClave(clave);
        ejecutar(() -> repository.eliminar(actor, clave));
    }

    public String detalle(Actor actor, ExperienciaKey clave) {
        validarClave(clave);
        String detalle = repository.detalle(actor, clave);
        if (detalle == null) throw ausente();
        return detalle;
    }

    public String listar(Actor actor, int page, int size, String q, String sort, boolean mias) {
        String[] orden = sort.split(",", -1);
        if (page < 0 || size < 1 || size > 100 || q.length() > 200 || orden.length != 2
            || !COLUMNAS.contains(orden[0]) || !Set.of("asc", "desc").contains(orden[1])) {
            throw formato("Revisa la búsqueda, la paginación y el orden.");
        }
        return repository.listar(actor, page, size, q.strip(), orden[0], orden[1].equals("desc"), mias);
    }

    public String cotizar(ExperienciaKey clave, CotizacionEntrada entrada) {
        validarClave(clave);
        try {
            return repository.cotizar(clave, entrada);
        } catch (DataAccessException error) {
            if (error.getMostSpecificCause() instanceof SQLException sql) {
                switch (sql.getSQLState()) {
                    case "RV025" -> throw ausente();
                    case "RV027" -> throw reglaCotizacion("FUERA_DE_VIGENCIA",
                        "La experiencia debe estar vigente hoy y la fecha programada debe estar entre hoy y su vencimiento.");
                    case "RV028" -> throw reglaCotizacion("EXPERIENCIA_NO_DISPONIBLE",
                        "El itinerario de la experiencia no está disponible.");
                    case "RV029" -> throw reglaCotizacion("CUPO_INVALIDO",
                        "Indica al menos un beneficiario y respeta el cupo máximo del grupo.");
                    case "RV030" -> throw reglaCotizacion("CODIGO_INVALIDO",
                        "El código promocional no es válido para esta experiencia.");
                    default -> throw error;
                }
            }
            throw error;
        }
    }

    public String opciones(Actor actor, RutaKey ruta, int page, int size, String q, String sort) {
        if (page < 0 || size < 1 || size > 100 || q.length() > 200
            || !Set.of("etiqueta,asc", "etiqueta,desc").contains(sort)) {
            throw formato("Revisa la búsqueda, la paginación y el orden.");
        }
        if (ruta.estadoOrigen() != null || ruta.municipioOrigen() != null || ruta.nombreRuta() != null) {
            campo(ruta.estadoOrigen(), 100);
            campo(ruta.municipioOrigen(), 100);
            campo(ruta.nombreRuta(), 150);
        }
        return repository.opciones(actor, ruta, page, size, q.strip(), sort.endsWith(",desc"));
    }

    private static ApiException reglaCotizacion(String codigo, String mensaje) {
        return new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, codigo, mensaje);
    }

    private static void ejecutar(Runnable comando) {
        try {
            comando.run();
        } catch (DataAccessException error) {
            if (error.getMostSpecificCause() instanceof SQLException sql) {
                if ("RV025".equals(sql.getSQLState())) throw ausente();
                if ("RV026".equals(sql.getSQLState())) {
                    throw new ApiException(HttpStatus.FORBIDDEN, "ACCESO_DENEGADO",
                        "Esta operación requiere el comercio titular o el guía director autorizado.");
                }
                if ("23001".equals(sql.getSQLState())) {
                    throw new ApiException(HttpStatus.CONFLICT, "REFERENCIA",
                        "Hay registros relacionados que impiden eliminar la experiencia.");
                }
                if ("23514".equals(sql.getSQLState())) {
                    throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "REGLA_PROMOCIONAL",
                        "Revisa la vigencia, el cupo, los importes, el código y los hitos disponibles del itinerario.");
                }
            }
            throw error;
        }
    }

    private static void validarClave(ExperienciaKey clave) {
        campo(clave.titulo(), 150);
        if (!Claves.segmentoVisible(clave.titulo())) throw formato("El título contiene caracteres no permitidos.");
        if (clave.fechaActivacion() == null) throw formato("Indica la fecha de activación.");
    }

    private static void campo(String valor, int maximo) {
        if (valor == null || valor.isBlank() || valor.length() > maximo) {
            throw formato("Completa las claves de la experiencia, la ruta, el guía y los hitos.");
        }
    }

    private static ApiException formato(String mensaje) {
        return new ApiException(HttpStatus.BAD_REQUEST, "FORMATO_INVALIDO", mensaje);
    }

    private static ApiException ausente() {
        return new ApiException(HttpStatus.NOT_FOUND, "EXPERIENCIA_NO_ENCONTRADA", "La experiencia no está disponible.");
    }
}
