// Christian Villera · HU-15 a HU-21.
package com.proyectobd.backend.rutas.service;

import com.proyectobd.backend.rutas.dto.RutasDtos.EstimacionEntrada;
import com.proyectobd.backend.rutas.dto.RutasDtos.ViaEntrada;
import com.proyectobd.backend.rutas.repository.RutasRepository;
import com.proyectobd.backend.shared.api.ApiException;
import java.util.Set;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.JsonNode;

@Service
public class RutasService {
    private static final Set<String> ORDEN_VIAS = Set.of("codigoVia", "nombreVia", "tipoVia",
        "condicionTerreno", "desnivelPendiente3d", "estadoVia", "modos");

    private final RutasRepository datos;

    public RutasService(RutasRepository datos) {
        this.datos = datos;
    }

    public JsonNode vias(int page, int size, String q, String sort, String tipo, String estado, String modo) {
        var orden = validarPagina(page, size, q, sort, ORDEN_VIAS);
        return datos.vias(page, size, q, orden[0], orden[1], tipo, estado, modo);
    }

    public JsonNode puntos(int page, int size, String q, String sort) {
        var orden = validarPagina(page, size, q, sort, Set.of("nombre"));
        return datos.puntos(page, size, q, orden[1].equals("desc"));
    }

    public JsonNode via(String codigo) {
        var via = datos.via(codigo);
        if (via == null) throw viaAusente();
        return via;
    }

    @Transactional
    public JsonNode guardar(ViaEntrada via, boolean crear) {
        String codigo = datos.guardar(via, crear);
        if (codigo == null) throw viaAusente();
        return via(codigo);
    }

    @Transactional
    public void eliminar(String codigo) {
        if (!datos.eliminar(codigo)) throw viaAusente();
    }

    public JsonNode estimar(EstimacionEntrada entrada) {
        return datos.estimar(entrada);
    }

    private static String[] validarPagina(int page, int size, String q, String sort, Set<String> campos) {
        String[] orden = sort.split(",", -1);
        if (page < 0 || size < 1 || size > 100 || (q != null && q.length() > 150)
            || orden.length != 2 || !campos.contains(orden[0])
            || !Set.of("asc", "desc").contains(orden[1])) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "PAGINA_INVALIDA", "Revisa búsqueda, paginación y orden.");
        }
        return orden;
    }

    private static ApiException viaAusente() {
        return new ApiException(HttpStatus.NOT_FOUND, "VIA_INEXISTENTE", "La vía solicitada no existe.");
    }
}
