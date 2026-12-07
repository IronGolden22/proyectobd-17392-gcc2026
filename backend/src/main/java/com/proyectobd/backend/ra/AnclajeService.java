// Christian Villera · HU-22 a HU-24.
package com.proyectobd.backend.ra;

import com.proyectobd.backend.shared.api.ApiException;
import com.proyectobd.backend.shared.api.Claves.AnclajeKey;
import com.proyectobd.backend.shared.api.Claves.HitoKey;
import java.sql.SQLException;
import java.util.stream.Stream;
import org.springframework.dao.DataAccessException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
class AnclajeService {
    private final AnclajeRepository repo;

    AnclajeService(AnclajeRepository repo) {
        this.repo = repo;
    }

    String listar(String lista, int page, int size, String q, String sort, HitoKey hito) {
        String[] orden = sort.split(",", -1);
        long componentes = Stream.of(hito.estado(), hito.municipio(), hito.parroquia(), hito.nombreHito())
            .filter(valor -> valor != null && !valor.isBlank()).count();
        if (orden.length != 2 || q.length() > 200
                || (componentes != 0 && componentes != 4)) {
            throw listadoInvalido();
        }
        try {
            return repo.listar(lista, page, size, q.strip(), orden[0], orden[1], hito);
        } catch (DataAccessException error) {
            if ("22023".equals(estadoSql(error))) throw listadoInvalido();
            throw error;
        }
    }

    String detalle(AnclajeKey clave) {
        return repo.detalle(clave).stream().findFirst().orElseThrow(AnclajeService::noEncontrado);
    }

    @Transactional
    public String guardar(AnclajeKey clave, AnclajeDatos datos, boolean crear) {
        validarClave(clave);
        if (crear && datos.nuevoCodigoRecurso3d() != null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "CLAVE_INVALIDA",
                "Indica el recurso en la clave del alta.");
        }
        try {
            repo.guardar(clave, datos, crear);
        } catch (DataAccessException error) {
            throw traducir(error);
        }
        String codigo = datos.nuevoCodigoRecurso3d();
        return detalle(codigo == null ? clave : new AnclajeKey(clave.hito(), codigo));
    }

    @Transactional
    public void eliminar(AnclajeKey clave) {
        try {
            repo.eliminar(clave);
        } catch (DataAccessException error) {
            throw traducir(error);
        }
    }

    private static void validarClave(AnclajeKey clave) {
        HitoKey h = clave.hito();
        if (h == null || !texto(h.estado(), 100) || !texto(h.municipio(), 100)
                || !texto(h.parroquia(), 100) || !texto(h.nombreHito(), 150)
                || !texto(clave.codigoRecurso3d(), 80)
                || !clave.codigoRecurso3d().matches("[A-Za-z0-9][A-Za-z0-9_-]*")) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "CLAVE_INVALIDA", "Indica un hito y un código válidos.");
        }
    }

    private static boolean texto(String valor, int max) {
        return valor != null && !valor.isBlank() && valor.length() <= max;
    }

    private static RuntimeException traducir(DataAccessException error) {
        return switch (estadoSql(error)) {
            case "P0002" -> noEncontrado();
            case "23503" -> new ApiException(HttpStatus.CONFLICT, "REFERENCIA_RA",
                "El hito o recurso indicado no existe, o el anclaje conserva referencias.");
            case "23514", "RV001", "22003" -> new ApiException(HttpStatus.UNPROCESSABLE_CONTENT,
                "PARAMETROS_RA", "Revisa las coordenadas, los ángulos, el radio positivo y la escala positiva.");
            default -> error;
        };
    }

    private static String estadoSql(DataAccessException error) {
        if (error.getMostSpecificCause() instanceof SQLException sql && sql.getSQLState() != null) {
            return sql.getSQLState();
        }
        return "";
    }

    private static ApiException listadoInvalido() {
        return new ApiException(HttpStatus.BAD_REQUEST, "LISTADO_INVALIDO",
            "Revisa la página, el orden y los componentes del filtro de hito.");
    }

    private static ApiException noEncontrado() {
        return new ApiException(HttpStatus.NOT_FOUND, "ANCLAJE_INEXISTENTE", "El anclaje no existe.");
    }
}
