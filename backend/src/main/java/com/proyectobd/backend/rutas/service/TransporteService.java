// Christian Villera · HU-15 a HU-21.
package com.proyectobd.backend.rutas.service;

import com.proyectobd.backend.rutas.dto.TransporteDtos.ParadaEntrada;
import com.proyectobd.backend.rutas.repository.TransporteRepository;
import com.proyectobd.backend.shared.api.ApiException;
import java.util.Set;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.JsonNode;

@Service
public class TransporteService {
    private static final Set<String> COLUMNAS = Set.of("codigoTerminal", "nombreDescriptivo", "modalidadTransporte",
        "tarifaBasicaBs", "nivelAccesibilidad", "latitud", "longitud", "altitudMsnm", "horaApertura", "horaCierre",
        "estadoDisponibilidad", "frecuenciaPasoMin", "capacidadMaxEspera", "tieneTecho", "iluminacionNocturna",
        "tieneTaquilla", "vigilanciaPermanente", "estacionamientoTransferencia", "codigoVia", "disponibleTransbordo");
    private static final Set<String> EQUIPAMIENTO = Set.of("tieneTecho", "iluminacionNocturna", "tieneTaquilla",
        "vigilanciaPermanente", "estacionamientoTransferencia");
    private final TransporteRepository datos;

    public TransporteService(TransporteRepository datos) {
        this.datos = datos;
    }

    public JsonNode listar(int page, int size, String q, String sort, String modalidad,
                           String accesibilidad, String equipamiento, Boolean disponible) {
        var orden = sort.split(",", -1);
        if (page < 0 || size < 1 || size > 100 || (q != null && q.length() > 150)
            || (accesibilidad != null && accesibilidad.length() > 60)
            || orden.length != 2 || !COLUMNAS.contains(orden[0]) || !Set.of("asc", "desc").contains(orden[1])
            || (equipamiento != null && !EQUIPAMIENTO.contains(equipamiento))) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "FILTRO_INVALIDO", "Revisa los filtros, la página y el orden.");
        }
        return datos.listar(page, size, q, orden[0], orden[1], modalidad, accesibilidad, equipamiento, disponible);
    }

    public JsonNode detalle(String codigo) {
        var salida = datos.detalle(codigo);
        if (salida == null) throw ausente();
        return salida;
    }

    @Transactional
    public JsonNode guardar(ParadaEntrada entrada, boolean crear) {
        String codigo = datos.guardar(entrada, crear);
        if (codigo == null) throw ausente();
        return detalle(codigo);
    }

    @Transactional
    public void eliminar(String codigo) {
        if (!datos.eliminar(codigo)) throw ausente();
    }

    private static ApiException ausente() {
        return new ApiException(HttpStatus.NOT_FOUND, "PARADA_INEXISTENTE", "La parada solicitada no existe.");
    }
}
