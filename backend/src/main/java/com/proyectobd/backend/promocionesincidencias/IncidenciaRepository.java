// Christian Villera · HU-28 (extendido para gestión global HU-29..HU-31).
package com.proyectobd.backend.promocionesincidencias;

import com.proyectobd.backend.shared.auth.Actor;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
class IncidenciaRepository {
    private static final String JSON_INCIDENCIA_GLOBAL = """
        jsonb_build_object(
            'nroReporte', r.nro_reporte,
            'descripcion', r.narrativa_evento,
            'deteccion', to_char((r.fecha_hora_deteccion AT TIME ZONE 'America/Caracas') AT TIME ZONE 'UTC',
                'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
            'resolucionEstimada', to_char((r.fecha_est_resolucion AT TIME ZONE 'America/Caracas') AT TIME ZONE 'UTC',
                'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
            'severidad', r.nivel_severidad,
            'estado', r.estado_reporte,
            'codigoVia', r.codigo_via_afectada,
            'hito', CASE WHEN r.nombre_hito_afectado IS NOT NULL THEN jsonb_build_object(
                'estado', r.nombre_estado_hito,
                'municipio', r.nombre_municipio_hito,
                'parroquia', r.nombre_parroquia_hito,
                'nombreHito', r.nombre_hito_afectado) END,
            'reportante', COALESCE(
                r.cedula_pasaporte_reporta,
                NULLIF(concat_ws(' / ', r.nro_rtn_reporta, r.cod_licencia_reporta), ''),
                r.rif_gub_reporta),
            'validador', r.rif_gub_validador,
            'prorrogaJustificada', r.prorroga_justificada
        )
        """;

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

    String listarTodas(int page, int size, String q, String campo, boolean descendente) {
        String ubicacionExpr = "concat_ws(' · ', r.codigo_via_afectada, r.nombre_hito_afectado, " +
            "r.nombre_parroquia_hito, r.nombre_municipio_hito, r.nombre_estado_hito)";
        String ordenExpr = switch (campo) {
            case "nroReporte" -> "r.nro_reporte";
            case "deteccion" -> "r.fecha_hora_deteccion";
            case "resolucionEstimada" -> "r.fecha_est_resolucion";
            case "descripcion" -> "r.narrativa_evento";
            case "severidad" -> "CASE r.nivel_severidad WHEN 'bajo' THEN 1 WHEN 'medio' THEN 2 ELSE 3 END";
            case "estado" -> "r.estado_reporte";
            case "ubicacion" -> ubicacionExpr;
            default -> "r.fecha_hora_deteccion";
        };
        String dir = descendente ? "DESC" : "ASC";

        String filtroSql = """
            FROM public.reporte_incidencia r
            WHERE strpos(lower(concat_ws(' ',
                r.nro_reporte,
                r.narrativa_evento,
                r.nivel_severidad,
                r.estado_reporte,
                CASE WHEN r.estado_reporte = 'preliminar' THEN 'Por verificar' END,
                r.cedula_pasaporte_reporta,
                r.nro_rtn_reporta,
                r.rif_gub_reporta,
                %s
            )), lower(coalesce(?::text, ''))) > 0
            """.formatted(ubicacionExpr);

        Long total = jdbc.queryForObject("SELECT count(*) " + filtroSql, Long.class, q);
        long totalCount = total == null ? 0L : total;

        String sql = """
            SELECT jsonb_build_object(
                'page', ?,
                'size', ?,
                'totalElements', ?,
                'items', coalesce((
                    SELECT jsonb_agg(item)
                    FROM (
                        SELECT %s AS item
                        %s
                        ORDER BY %s %s, r.nro_reporte ASC
                        LIMIT ? OFFSET ?
                    ) sub
                ), '[]'::jsonb)
            )::text
            """.formatted(JSON_INCIDENCIA_GLOBAL, filtroSql, ordenExpr, dir);

        return jdbc.queryForObject(sql, String.class,
            page, size, totalCount, q, size, (long) page * size);
    }

    String detalleGlobal(int folio) {
        List<String> rows = jdbc.query("""
            SELECT (%s)::text
            FROM public.reporte_incidencia r
            WHERE r.nro_reporte = ?
            """.formatted(JSON_INCIDENCIA_GLOBAL),
            (rs, rowNum) -> rs.getString(1), folio);
        return rows.isEmpty() ? null : rows.get(0);
    }

    String resolverRifValidador(String identificador) {
        if (identificador != null && !identificador.isBlank()) {
            List<String> propios = jdbc.query("""
                SELECT rif_gubernamental
                FROM public.ente_publico
                WHERE UPPER(BTRIM(rif_gubernamental)) = UPPER(BTRIM(?))
                  AND estado_cuenta = 'activa'
                LIMIT 1
                """, (rs, rowNum) -> rs.getString(1), identificador);
            if (!propios.isEmpty()) {
                return propios.get(0);
            }
        }
        List<String> activos = jdbc.query("""
            SELECT rif_gubernamental
            FROM public.ente_publico
            WHERE estado_cuenta = 'activa'
            ORDER BY rif_gubernamental
            LIMIT 1
            """, (rs, rowNum) -> rs.getString(1));
        return activos.isEmpty() ? null : activos.get(0);
    }

    String obtenerSeveridadActual(int folio) {
        List<String> rows = jdbc.query("""
            SELECT nivel_severidad
            FROM public.reporte_incidencia
            WHERE nro_reporte = ?
            """, (rs, rowNum) -> rs.getString(1), folio);
        return rows.isEmpty() ? null : rows.get(0);
    }

    void verificarActivar(int folio, String rifValidador, String severidad) {
        jdbc.update("""
            CALL public.sp_verificar_incidencia_ente(?, ?, ?, TRUE, NULL)
            """, folio, rifValidador, severidad);
    }

    void prorrogarIncidencia(int folio, String rifValidador, String nuevaFechaEst, String justificacion) {
        jdbc.update("""
            CALL public.sp_prorrogar_o_cerrar_incidencia(?, ?, 'prorrogar', ?::timestamp, ?)
            """, folio, rifValidador, nuevaFechaEst, justificacion);
    }

    void cerrarIncidencia(int folio, String rifValidador) {
        jdbc.update("""
            CALL public.sp_prorrogar_o_cerrar_incidencia(?, ?, 'cerrar', NULL, NULL)
            """, folio, rifValidador);
    }
}
