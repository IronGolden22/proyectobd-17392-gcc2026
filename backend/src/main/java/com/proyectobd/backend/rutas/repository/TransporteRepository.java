// Christian Villera · HU-15 a HU-21.
package com.proyectobd.backend.rutas.repository;

import com.proyectobd.backend.rutas.dto.TransporteDtos.ParadaEntrada;
import java.math.BigDecimal;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

@Repository
public class TransporteRepository {
    private final JdbcTemplate jdbc;
    private final ObjectMapper json;

    public TransporteRepository(JdbcTemplate jdbc, ObjectMapper json) {
        this.jdbc = jdbc;
        this.json = json;
    }

    public JsonNode listar(int page, int size, String q, String campo, String sentido, String modalidad,
                           String accesibilidad, String equipamiento, Boolean disponible) {
        return jdbc.query("SELECT resultado::text FROM public.ch_fn_listar_paradas(?,?,?,?,?,?,?,?,?)",
            rs -> rs.next() ? json.readTree(rs.getString(1)) : null,
            page, size, q, campo, sentido, modalidad, accesibilidad, equipamiento, disponible);
    }

    public JsonNode detalle(String codigo) {
        return jdbc.query("SELECT resultado::text FROM public.ch_fn_detalle_parada(?)",
            rs -> rs.next() ? json.readTree(rs.getString(1)) : null, codigo);
    }

    public String guardar(ParadaEntrada p, boolean crear) {
        return jdbc.queryForObject("""
            CALL public.ch_sp_guardar_parada(
                ROW(?,?,?,?,?,?,?,?,?::time,?::time,?,?,?,?,?,?,?,?,?)::public.parada_transporte,
                ?::jsonb,?,NULL)
            """, String.class, p.codigoTerminal(), p.nombreDescriptivo(), p.modalidadTransporte(),
            new BigDecimal(p.tarifaBasicaBs()), p.nivelAccesibilidad(), p.latitud(), p.longitud(), p.altitudMsnm(),
            p.horaApertura().toString(), p.horaCierre().toString(), p.estadoDisponibilidad(), p.frecuenciaPasoMin(),
            p.capacidadMaxEspera(), p.tieneTecho(), p.iluminacionNocturna(), p.tieneTaquilla(),
            p.vigilanciaPermanente(), p.estacionamientoTransferencia(), p.codigoVia(),
            json.writeValueAsString(p.cercanias()), crear);
    }

    public boolean eliminar(String codigo) {
        return Boolean.TRUE.equals(jdbc.queryForObject("CALL public.ch_sp_eliminar_parada(?,NULL)",
            Boolean.class, codigo));
    }
}
