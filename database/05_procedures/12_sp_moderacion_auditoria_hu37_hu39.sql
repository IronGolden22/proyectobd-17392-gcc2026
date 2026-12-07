-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/12_sp_moderacion_auditoria_hu37_hu39.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Moderación de evaluaciones/reportes y consulta operativa de
--           seguimiento y auditoría de incidencias y credenciales (HU-37–HU-39).
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_moderar_evaluacion(
    p_cedula_pasaporte   VARCHAR,
    p_titulo_experiencia VARCHAR,
    p_fecha_activacion   DATE,
    p_accion             VARCHAR, -- 'ocultar' o 'restaurar' o 'eliminar'
    p_motivo             TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ced    VARCHAR(30)  := BTRIM(p_cedula_pasaporte);
    v_titulo VARCHAR(200) := BTRIM(p_titulo_experiencia);
    v_accion VARCHAR(20)  := LOWER(BTRIM(p_accion));
    v_motivo TEXT         := NULLIF(BTRIM(p_motivo), '');
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM evaluacion
        WHERE cedula_pasaporte = v_ced
          AND titulo_experiencia = v_titulo
          AND fecha_activacion = p_fecha_activacion
    ) THEN
        RAISE EXCEPTION 'No existe la evaluación indicada para moderar.';
    END IF;

    IF v_accion = 'eliminar' THEN
        DELETE FROM evaluacion
        WHERE cedula_pasaporte = v_ced
          AND titulo_experiencia = v_titulo
          AND fecha_activacion = p_fecha_activacion;
    ELSIF v_accion IN ('ocultar', 'restaurar') THEN
        UPDATE evaluacion
        SET comentario = CASE
                WHEN v_accion = 'ocultar' THEN
                    COALESCE('[OCULTO POR MODERACIÓN' || COALESCE(': ' || v_motivo, '') || '] ', '') || COALESCE(comentario, '')
                ELSE
                    REGEXP_REPLACE(COALESCE(comentario, ''), '^\[OCULTO POR MODERACIÓN[^\]]*\]\s*', '')
            END
        WHERE cedula_pasaporte = v_ced
          AND titulo_experiencia = v_titulo
          AND fecha_activacion = p_fecha_activacion;
    ELSE
        RAISE EXCEPTION 'Acción de moderación inválida: %. Use ocultar, restaurar o eliminar.', p_accion;
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION fn_resumen_incidencias_por_estado()
RETURNS TABLE (
    estado_reporte VARCHAR,
    total_reportes BIGINT,
    reportes_con_validador BIGINT,
    reportes_prorrogados BIGINT
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        COALESCE(r.estado_reporte, 'sin_estado')::VARCHAR AS estado_reporte,
        COUNT(*)::BIGINT AS total_reportes,
        COUNT(*) FILTER (WHERE r.rif_gub_validador IS NOT NULL)::BIGINT AS reportes_con_validador,
        COUNT(*) FILTER (WHERE r.prorroga_justificada IS NOT NULL AND BTRIM(r.prorroga_justificada) <> '')::BIGINT AS reportes_prorrogados
    FROM reporte_incidencia r
    GROUP BY r.estado_reporte
    ORDER BY r.estado_reporte;
END;
$$;

CREATE OR REPLACE FUNCTION fn_resumen_credenciales_por_estado()
RETURNS TABLE (
    estado_pase VARCHAR,
    total_credenciales BIGINT,
    total_beneficiarios BIGINT,
    monto_total_recaudado NUMERIC(12,2)
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        COALESCE(c.estado_pase, 'sin_estado')::VARCHAR AS estado_pase,
        COUNT(*)::BIGINT AS total_credenciales,
        COALESCE(SUM(c.cantidad_beneficiarios), 0)::BIGINT AS total_beneficiarios,
        COALESCE(SUM(c.monto_abonado), 0)::NUMERIC(12,2) AS monto_total_recaudado
    FROM credencial_acceso c
    GROUP BY c.estado_pase
    ORDER BY c.estado_pase;
END;
$$;