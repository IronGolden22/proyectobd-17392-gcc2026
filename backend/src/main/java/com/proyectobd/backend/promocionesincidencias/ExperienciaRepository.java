// Christian Villera · HU-25 a HU-27.
package com.proyectobd.backend.promocionesincidencias;

import com.proyectobd.backend.shared.api.Claves.ExperienciaKey;
import com.proyectobd.backend.shared.api.Claves.RutaKey;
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
            CALL public.ch_sp_guardar_experiencia(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?::jsonb)
            """, actor.tipo().name(), actor.identificador(), actor.codigoLicencia(), alta,
            e.clave().titulo(), e.clave().fechaActivacion(), e.fechaVencimiento(), e.descripcion(),
            new BigDecimal(e.precioBase()), new BigDecimal(e.porcentaje()), e.cupo(), e.codigo(),
            e.rifComercio(), e.guia().nroRtn(), e.guia().codLicencia(), e.ruta().estadoOrigen(),
            e.ruta().municipioOrigen(), e.ruta().nombreRuta(), json.writeValueAsString(e.hitos()));
    }

    void eliminar(Actor actor, ExperienciaKey clave) {
        ejecutar("CALL public.ch_sp_eliminar_experiencia(?, ?, ?, ?, ?)", actor.tipo().name(),
            actor.identificador(), actor.codigoLicencia(), clave.titulo(), clave.fechaActivacion());
    }

    String cotizar(ExperienciaKey clave, CotizacionEntrada entrada) {
        return jdbc.queryForObject("""
            SELECT jsonb_build_object(
                'clave', jsonb_build_object('titulo', c.titulo_experiencia, 'fechaActivacion', c.fecha_activacion),
                'fechaProgramada', c.fecha_programada, 'beneficiarios', c.beneficiarios, 'moneda', 'Bs',
                'precioBase', c.precio_base::text, 'porcentajeAplicado', c.porcentaje_aplicado::text,
                'descuento', c.descuento::text, 'total', c.total::text)::text
            FROM public.ch_fn_cotizar_experiencia(?, ?, ?, ?, ?) c
            """, String.class, clave.titulo(), clave.fechaActivacion(), entrada.beneficiarios().intValueExact(),
            entrada.fechaProgramada(), entrada.codigo());
    }

    String opciones(Actor actor, RutaKey ruta, int page, int size, String q, boolean descendente) {
        return jdbc.queryForObject("""
            SELECT public.ch_fn_opciones_experiencia(?, ?, ?, ?, ?, ?, ?, ?, ?, ?)::text
            """, String.class, actor.tipo().name(), actor.identificador(), actor.codigoLicencia(),
            ruta.estadoOrigen(), ruta.municipioOrigen(), ruta.nombreRuta(), q, page, size, descendente);
    }

    private void ejecutar(String sql, Object... argumentos) {
        jdbc.update(sql, argumentos);
        jdbc.execute("""
            SET CONSTRAINTS public.ch_trg_exp_integridad, public.ch_trg_exp_hito_integridad IMMEDIATE
            """);
    }

    String detalle(Actor actor, ExperienciaKey clave) {
        return jdbc.queryForObject("""
            SELECT public.ch_fn_detalle_experiencia(?, ?, ?, ?, ?)::text
            """, String.class, actor.tipo().name(), actor.identificador(), actor.codigoLicencia(),
            clave.titulo(), clave.fechaActivacion());
    }

    String listar(Actor actor, int page, int size, String q, String campo, boolean descendente, boolean mias) {
        return jdbc.queryForObject("""
            SELECT public.ch_fn_listar_experiencias(?, ?, ?, ?, ?, ?, ?, ?, ?)::text
            """, String.class, actor.tipo().name(), actor.identificador(), actor.codigoLicencia(),
            page, size, q, campo, descendente, mias);
    }
}
