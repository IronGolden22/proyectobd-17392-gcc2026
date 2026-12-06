package com.proyectobd.backend.promocionesincidencias;

import com.proyectobd.backend.shared.api.ApiException;
import com.proyectobd.backend.shared.api.Claves.ExperienciaKey;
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
