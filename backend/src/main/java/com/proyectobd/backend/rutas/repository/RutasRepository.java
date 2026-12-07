// Christian Villera · HU-15 a HU-21.
package com.proyectobd.backend.rutas.repository;

import com.proyectobd.backend.rutas.dto.RutasDtos.EstimacionEntrada;
import com.proyectobd.backend.rutas.dto.RutasDtos.ViaEntrada;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

@Repository
public class RutasRepository {
    private final JdbcTemplate jdbc;
    private final ObjectMapper json;

    public RutasRepository(JdbcTemplate jdbc, ObjectMapper json) {
        this.jdbc = jdbc;
        this.json = json;
    }

    private JsonNode consultar(String sql, Object... args) {
        return json.readTree(jdbc.queryForObject(sql, String.class, args));
    }

    public JsonNode vias(int page, int size, String q, String campo, String sentido,
                        String tipo, String estado, String modo) {
        return consultar("SELECT resultado::text FROM public.ch_fn_listar_vias(?,?,?,?,?,?,?,?)",
            page, size, q, campo, sentido, tipo, estado, modo);
    }

    public JsonNode puntos(int page, int size, String q, boolean descendente) {
        return consultar("SELECT resultado::text FROM public.ch_fn_listar_puntos_estimacion(?,?,?,?)",
            page, size, q, descendente);
    }

    public JsonNode via(String codigo) {
        return jdbc.query("""
            SELECT to_jsonb(v)::text FROM public.ch_fn_detalle_via(?) AS v
            """, rs -> rs.next() ? json.readTree(rs.getString(1)) : null, codigo);
    }

    public String guardar(ViaEntrada via, boolean crear) {
        return jdbc.queryForObject("CALL public.ch_sp_guardar_via(?,?,?,?,?,?,?::jsonb,?,NULL)",
            String.class, via.codigoVia(), via.nombreVia(), via.tipoVia(), via.condicionTerreno(),
            via.desnivelPendiente3d(), via.estadoVia(), json.writeValueAsString(via.modos()), crear);
    }

    public boolean eliminar(String codigo) {
        return Boolean.TRUE.equals(jdbc.queryForObject("CALL public.ch_sp_eliminar_via(?,NULL)", Boolean.class, codigo));
    }

    public JsonNode estimar(EstimacionEntrada entrada) {
        return consultar("SELECT resultado::text FROM public.ch_fn_estimar_trayecto_3d(?::jsonb,?)",
            json.writeValueAsString(entrada.pasos()), entrada.modo());
    }
}
