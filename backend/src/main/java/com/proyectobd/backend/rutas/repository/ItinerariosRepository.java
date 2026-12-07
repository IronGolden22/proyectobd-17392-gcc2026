package com.proyectobd.backend.rutas.repository;

import com.proyectobd.backend.rutas.dto.ItinerariosDtos.Entrada;
import com.proyectobd.backend.shared.api.Claves.RutaKey;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

@Repository
public class ItinerariosRepository {
    private final JdbcTemplate jdbc;
    private final ObjectMapper json;

    public ItinerariosRepository(JdbcTemplate jdbc, ObjectMapper json) {
        this.jdbc = jdbc;
        this.json = json;
    }

    private JsonNode consultar(String sql, Object... args) {
        return jdbc.query(sql, rs -> rs.next() ? json.readTree(rs.getString(1)) : null, args);
    }

    public JsonNode listar(String tipo, String actor, int page, int size, String q,
                           String[] orden, String estado, String municipio, String categoria) {
        return consultar("SELECT resultado::text FROM public.fn_listar_rutas(?,?,?,?,?,?,?,?,?,?)",
            tipo, actor, page, size, q, orden[0], orden[1], estado, municipio, categoria);
    }

    public JsonNode detalle(String tipo, String actor, RutaKey clave) {
        return consultar("SELECT resultado::text FROM public.fn_detalle_ruta(?,?,?,?,?)",
            tipo, actor, clave.estadoOrigen(), clave.municipioOrigen(), clave.nombreRuta());
    }

    public JsonNode historial(RutaKey clave, String actor, int page, int size, String q, String[] orden) {
        return consultar("SELECT resultado::text FROM public.fn_historial_ruta(?,?,?,?,?,?,?,?,?)",
            clave.estadoOrigen(), clave.municipioOrigen(), clave.nombreRuta(), actor, page, size, q, orden[0], orden[1]);
    }

    public JsonNode origenes(int page, int size, String q, boolean descendente) {
        return consultar("SELECT resultado::text FROM public.fn_listar_origenes_ruta(?,?,?,?)",
            page, size, q, descendente);
    }

    public boolean guardar(Entrada entrada, String tipo, String actor, boolean crear) {
        RutaKey clave = entrada.clave();
        String pasos = json.writeValueAsString(entrada.pasos());
        if ("fijas".equals(tipo)) {
            return Boolean.TRUE.equals(jdbc.queryForObject("""
                CALL public.sp_guardar_ruta_fija(?,?,?,?,?::time,?,?,?::date,?,?::jsonb,?,NULL)
                """, Boolean.class, clave.estadoOrigen(), clave.municipioOrigen(), clave.nombreRuta(),
                entrada.duracionEstimada(), entrada.mejorHoraInicio().toString(), entrada.nivelDificultad(),
                entrada.categoriaTematica(), entrada.fechaCuraduria().toString(), entrada.resenaExperto(), pasos, crear));
        }
        return Boolean.TRUE.equals(jdbc.queryForObject("""
            CALL public.sp_guardar_ruta_dinamica(?,?,?,?,?::time,?,?,?,?,?::jsonb,?,NULL)
            """, Boolean.class, clave.estadoOrigen(), clave.municipioOrigen(), clave.nombreRuta(),
            entrada.duracionEstimada(), entrada.mejorHoraInicio().toString(), entrada.nivelDificultad(),
            entrada.categoriaTematica(), entrada.preferenciaTransporte(), actor, pasos, crear));
    }

    public boolean eliminar(String tipo, String actor, RutaKey clave) {
        return Boolean.TRUE.equals(jdbc.queryForObject("CALL public.sp_eliminar_ruta(?,?,?,?,?,NULL)",
            Boolean.class, clave.estadoOrigen(), clave.municipioOrigen(), clave.nombreRuta(), tipo, actor));
    }
}
