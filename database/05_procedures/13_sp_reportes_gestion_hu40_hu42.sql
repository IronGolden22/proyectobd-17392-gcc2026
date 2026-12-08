-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/13_sp_reportes_gestion_hu40_hu42.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Consultas de seguimiento de incidencias críticas/activas,
--           métricas de experiencias/credenciales y expiración de pases
--           vencidos (HU-40, HU-41, HU-42).
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_incidencias_activas_criticas(
    p_solo_criticas BOOLEAN DEFAULT FALSE
)
RETURNS TABLE (
    nro_reporte          INTEGER,
    estado_reporte       VARCHAR,
    nivel_severidad      VARCHAR,
    codigo_via_afectada  VARCHAR,
    nombre_hito_afectado VARCHAR,
    fecha_hora_deteccion TIMESTAMP,
    fecha_est_resolucion TIMESTAMP,
    rif_gub_validador    VARCHAR,
    tiene_prorroga       BOOLEAN
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        r.nro_reporte,
        r.estado_reporte,
        r.nivel_severidad,
        r.codigo_via_afectada,
        r.nombre_hito_afectado,
        r.fecha_hora_deteccion,
        r.fecha_est_resolucion,
        r.rif_gub_validador,
        (r.prorroga_justificada IS NOT NULL AND BTRIM(r.prorroga_justificada) <> '') AS tiene_prorroga
    FROM reporte_incidencia r
    WHERE r.estado_reporte IN ('preliminar', 'activo')
      AND (NOT COALESCE(p_solo_criticas, FALSE) OR LOWER(COALESCE(r.nivel_severidad, '')) = 'critico')
    ORDER BY
        CASE LOWER(COALESCE(r.nivel_severidad, ''))
            WHEN 'critico' THEN 1
            WHEN 'medio'   THEN 2
            WHEN 'bajo'    THEN 3
            ELSE 4
        END,
        r.fecha_hora_deteccion ASC;
END;
$$;

CREATE OR REPLACE FUNCTION fn_metricas_experiencias_credenciales()
RETURNS TABLE (
    titulo_experiencia    VARCHAR,
    fecha_activacion      DATE,
    cupo_max_grupo        INTEGER,
    pases_emitidos        BIGINT,
    pases_canjeados       BIGINT,
    beneficiarios_totales BIGINT,
    ingresos_totales      NUMERIC(12,2),
    promedio_evaluacion   NUMERIC(4,2)
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        ep.titulo_experiencia,
        ep.fecha_activacion,
        ep.cupo_max_grupo,
        COUNT(ca.codigo_verificacion) FILTER (WHERE ca.estado_pase = 'emitido')::BIGINT AS pases_emitidos,
        COUNT(ca.codigo_verificacion) FILTER (WHERE ca.estado_pase = 'canjeado')::BIGINT AS pases_canjeados,
        COALESCE(SUM(ca.cantidad_beneficiarios), 0)::BIGINT AS beneficiarios_totales,
        COALESCE(SUM(ca.monto_abonado), 0)::NUMERIC(12,2) AS ingresos_totales,
        COALESCE((
            SELECT ROUND(AVG(ev.calif_estrellas)::NUMERIC, 2)
            FROM evaluacion_experiencia ev
            JOIN experiencia_incluye_hito eih
              ON eih.nombre_estado = ev.nombre_estado_hito
             AND eih.nombre_municipio = ev.nombre_municipio_hito
             AND eih.nombre_parroquia = ev.nombre_parroquia_hito
             AND eih.nombre_hito = ev.nombre_hito
            WHERE eih.titulo_experiencia = ep.titulo_experiencia
              AND eih.fecha_activacion = ep.fecha_activacion
        ), 0.00)::NUMERIC(4,2) AS promedio_evaluacion
    FROM experiencia_promocional ep
    LEFT JOIN credencial_acceso ca
           ON ca.titulo_experiencia = ep.titulo_experiencia
          AND ca.fecha_activacion = ep.fecha_activacion
    GROUP BY
        ep.titulo_experiencia,
        ep.fecha_activacion,
        ep.cupo_max_grupo
    ORDER BY
        ep.fecha_activacion DESC,
        ep.titulo_experiencia ASC;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_marcar_credenciales_vencidas(
    p_fecha_referencia TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INOUT p_total_vencidas INTEGER DEFAULT 0
)
LANGUAGE plpgsql
AS $$
BEGIN
    WITH actualizadas AS (
        UPDATE credencial_acceso
        SET estado_pase = 'vencido'
        WHERE estado_pase = 'emitido'
          AND fecha_hora_programada < p_fecha_referencia
        RETURNING 1
    )
    SELECT COUNT(*)::INTEGER INTO p_total_vencidas FROM actualizadas;
END;
$$;