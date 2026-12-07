-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/09_sp_gestionar_incidencias_hu30_hu31.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Verificación, ratificación de severidad, prórrogas y cierre formal
--           de reportes de incidencia por ente público (HU-30, HU-31).
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_verificar_incidencia_ente(
    p_nro_reporte        INTEGER,
    p_rif_ente_validador VARCHAR,
    p_nivel_severidad    VARCHAR,
    p_aprobar_activa     BOOLEAN DEFAULT TRUE,
    p_nueva_fecha_est    TIMESTAMP DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_rif_val VARCHAR(20) := BTRIM(p_rif_ente_validador);
    v_sev     VARCHAR(20) := LOWER(BTRIM(p_nivel_severidad));
    v_actual  reporte_incidencia%ROWTYPE;
BEGIN
    SELECT * INTO v_actual
    FROM reporte_incidencia
    WHERE nro_reporte = p_nro_reporte;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No existe el reporte de incidencia Nro. %', p_nro_reporte;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM ente_publico WHERE rif_gubernamental = v_rif_val
    ) THEN
        RAISE EXCEPTION 'El RIF % no corresponde a un ente público registrado.', v_rif_val;
    END IF;

    IF v_sev NOT IN ('bajo', 'medio', 'critico') THEN
        RAISE EXCEPTION 'Nivel de severidad inválido: %. Use bajo, medio o critico.', p_nivel_severidad;
    END IF;

    IF p_nueva_fecha_est IS NOT NULL AND p_nueva_fecha_est < v_actual.fecha_hora_deteccion THEN
        RAISE EXCEPTION 'La fecha estimada de resolución no puede ser anterior a la fecha de detección.';
    END IF;

    UPDATE reporte_incidencia
    SET rif_gub_validador    = v_rif_val,
        nivel_severidad      = v_sev,
        estado_reporte       = CASE WHEN COALESCE(p_aprobar_activa, TRUE) THEN 'activo' ELSE 'preliminar' END,
        fecha_est_resolucion = COALESCE(p_nueva_fecha_est, fecha_est_resolucion)
    WHERE nro_reporte = p_nro_reporte;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_prorrogar_o_cerrar_incidencia(
    p_nro_reporte          INTEGER,
    p_rif_ente_validador   VARCHAR,
    p_accion               VARCHAR,
    p_nueva_fecha_est      TIMESTAMP DEFAULT NULL,
    p_prorroga_justificada TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_rif_val VARCHAR(20) := BTRIM(p_rif_ente_validador);
    v_accion  VARCHAR(20) := LOWER(BTRIM(p_accion));
    v_actual  reporte_incidencia%ROWTYPE;
BEGIN
    SELECT * INTO v_actual
    FROM reporte_incidencia
    WHERE nro_reporte = p_nro_reporte;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No existe el reporte de incidencia Nro. %', p_nro_reporte;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM ente_publico WHERE rif_gubernamental = v_rif_val
    ) THEN
        RAISE EXCEPTION 'El RIF % no corresponde a un ente público registrado.', v_rif_val;
    END IF;

    IF v_accion = 'prorrogar' THEN
        IF p_nueva_fecha_est IS NULL OR p_nueva_fecha_est < v_actual.fecha_est_resolucion THEN
            RAISE EXCEPTION 'Para prorrogar debe indicar una nueva fecha estimada mayor o igual a la actual.';
        END IF;
        IF p_prorroga_justificada IS NULL OR BTRIM(p_prorroga_justificada) = '' THEN
            RAISE EXCEPTION 'Debe registrar la justificación de la prórroga.';
        END IF;

        UPDATE reporte_incidencia
        SET rif_gub_validador    = v_rif_val,
            fecha_est_resolucion = p_nueva_fecha_est,
            prorroga_justificada = BTRIM(p_prorroga_justificada)
        WHERE nro_reporte = p_nro_reporte;

    ELSIF v_accion = 'cerrar' THEN
        UPDATE reporte_incidencia
        SET rif_gub_validador    = v_rif_val,
            estado_reporte       = 'resuelto',
            fecha_est_resolucion = COALESCE(p_nueva_fecha_est, GREATEST(fecha_est_resolucion, CURRENT_TIMESTAMP))
        WHERE nro_reporte = p_nro_reporte;

    ELSE
        RAISE EXCEPTION 'Acción no válida: %. Use ''prorrogar'' o ''cerrar''.', p_accion;
    END IF;
END;
$$;