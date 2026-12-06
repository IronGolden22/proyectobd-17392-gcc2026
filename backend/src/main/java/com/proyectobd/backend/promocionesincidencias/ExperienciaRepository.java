package com.proyectobd.backend.promocionesincidencias;

import com.proyectobd.backend.shared.api.Claves.ExperienciaKey;
import com.proyectobd.backend.shared.auth.Actor;
import java.math.BigDecimal;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import tools.jackson.databind.json.JsonMapper;

@Repository
class ExperienciaRepository {
    private final JdbcTemplate jdbc;
    private final JsonMapper json;

    ExperienciaRepository(JdbcTemplate jdbc, JsonMapper json) {
        this.jdbc = jdbc;
        this.json = json;
    }

    void guardar(Actor actor, ExperienciaEntrada e, boolean alta) {
        ejecutar("""
            CALL public.sp_guardar_experiencia(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?::jsonb)
            """, actor.tipo().name(), actor.identificador(), actor.codigoLicencia(), alta,
            e.clave().titulo(), e.clave().fechaActivacion(), e.fechaVencimiento(), e.descripcion(),
            new BigDecimal(e.precioBase()), new BigDecimal(e.porcentaje()), e.cupo(), e.codigo(),
            e.rifComercio(), e.guia().nroRtn(), e.guia().codLicencia(), e.ruta().estadoOrigen(),
            e.ruta().municipioOrigen(), e.ruta().nombreRuta(), json.writeValueAsString(e.hitos()));
    }

    void eliminar(Actor actor, ExperienciaKey clave) {
        ejecutar("CALL public.sp_eliminar_experiencia(?, ?, ?, ?, ?)", actor.tipo().name(),
            actor.identificador(), actor.codigoLicencia(), clave.titulo(), clave.fechaActivacion());
    }

    private void ejecutar(String sql, Object... argumentos) {
        jdbc.update(sql, argumentos);
        jdbc.execute("""
            SET CONSTRAINTS public.trg_exp_integridad, public.trg_exp_hito_integridad IMMEDIATE
            """);
    }

    String detalle(Actor actor, ExperienciaKey clave) {
        return jdbc.queryForObject("""
            SELECT public.fn_detalle_experiencia(?, ?, ?, ?, ?)::text
            """, String.class, actor.tipo().name(), actor.identificador(), actor.codigoLicencia(),
            clave.titulo(), clave.fechaActivacion());
    }

    String listar(Actor actor, int page, int size, String q, String campo, boolean descendente, boolean mias) {
        return jdbc.queryForObject("""
            SELECT public.fn_listar_experiencias(?, ?, ?, ?, ?, ?, ?, ?, ?)::text
            """, String.class, actor.tipo().name(), actor.identificador(), actor.codigoLicencia(),
            page, size, q, campo, descendente, mias);
    }
}
