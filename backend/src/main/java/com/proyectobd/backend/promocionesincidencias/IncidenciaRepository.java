// Christian Villera · HU-28.
package com.proyectobd.backend.promocionesincidencias;

import com.proyectobd.backend.shared.auth.Actor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
class IncidenciaRepository {
    private final JdbcTemplate jdbc;

    IncidenciaRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    int registrar(Actor actor, IncidenciaEntrada entrada) {
        var hito = entrada.hito();
        return jdbc.queryForObject("""
            CALL public.ch_sp_registrar_incidencia(?, ?, ?, ?::timestamptz, ?::timestamptz, ?, ?, ?, ?, ?, ?, ?, NULL)
            """, Integer.class, actor.tipo().name(), actor.identificador(), actor.codigoLicencia(),
            entrada.deteccion(), entrada.resolucionEstimada(), entrada.descripcion(), entrada.severidad(),
            entrada.codigoVia(), hito == null ? null : hito.estado(), hito == null ? null : hito.municipio(),
            hito == null ? null : hito.parroquia(), hito == null ? null : hito.nombreHito());
    }

    String listar(Actor actor, int page, int size, String q, String campo, boolean descendente) {
        return jdbc.queryForObject("""
            SELECT public.ch_fn_listar_incidencias_propias(?, ?, ?, ?, ?, ?, ?, ?)::text
            """, String.class, actor.tipo().name(), actor.identificador(), actor.codigoLicencia(),
            page, size, q, campo, descendente);
    }

    String detalle(Actor actor, int folio) {
        return jdbc.queryForObject("""
            SELECT public.ch_fn_detalle_incidencia_propia(?, ?, ?, ?)::text
            """, String.class, actor.tipo().name(), actor.identificador(), actor.codigoLicencia(), folio);
    }

    String ubicaciones(Actor actor, String tipo, int page, int size, String q, boolean descendente) {
        return jdbc.queryForObject("""
            SELECT public.ch_fn_ubicaciones_incidencia(?, ?, ?, ?, ?, ?, ?, ?)::text
            """, String.class, actor.tipo().name(), actor.identificador(), actor.codigoLicencia(),
            tipo, page, size, q, descendente);
    }
}
