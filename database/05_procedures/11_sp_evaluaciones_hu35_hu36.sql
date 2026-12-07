-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/11_sp_evaluaciones_hu35_hu36.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Registro y consulta de evaluaciones verificadas sobre experiencias
--           promocionales / rutas (HU-35, HU-36).
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_registrar_evaluacion_verificada(
    p_cedula_pasaporte   VARCHAR,
    p_titulo_experiencia VARCHAR,
    p_fecha_activacion   DATE,
    p_puntuacion         INTEGER,
    p_comentario         TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ced         VARCHAR(30)  := BTRIM(p_cedula_pasaporte);
    v_titulo      VARCHAR(200) := BTRIM(p_titulo_experiencia);
    v_comentario  TEXT         := NULLIF(BTRIM(p_comentario), '');
    v_tiene_pase  BOOLEAN;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM visitante WHERE cedula_pasaporte = v_ced) THEN
        RAISE EXCEPTION 'El visitante con documento % no existe.', v_ced;
    END IF;

    IF p_puntuacion IS NULL OR p_puntuacion < 1 OR p_puntuacion > 5 THEN
        RAISE EXCEPTION 'La puntuación debe estar entre 1 y 5 (recibido: %).', p_puntuacion;
    END IF;

    SELECT EXISTS (
        SELECT 1
        FROM credencial_acceso
        WHERE cedula_pasaporte = v_ced
          AND titulo_experiencia = v_titulo
          AND fecha_activacion = p_fecha_activacion
          AND estado_pase IN ('emitido', 'canjeado')
    ) INTO v_tiene_pase;

    IF NOT v_tiene_pase THEN
        RAISE EXCEPTION 'HU-35: el visitante % no posee una credencial válida o canjeada para esta experiencia.', v_ced;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM evaluacion
        WHERE cedula_pasaporte = v_ced
          AND titulo_experiencia = v_titulo
          AND fecha_activacion = p_fecha_activacion
    ) THEN
        UPDATE evaluacion
        SET puntuacion = p_puntuacion,
            comentario = COALESCE(v_comentario, comentario),
            fecha_evaluacion = CURRENT_TIMESTAMP
        WHERE cedula_pasaporte = v_ced
          AND titulo_experiencia = v_titulo
          AND fecha_activacion = p_fecha_activacion;
    ELSE
        INSERT INTO evaluacion (
            cedula_pasaporte,
            titulo_experiencia,
            fecha_activacion,
            puntuacion,
            comentario,
            fecha_evaluacion
        ) VALUES (
            v_ced,
            v_titulo,
            p_fecha_activacion,
            p_puntuacion,
            v_comentario,
            CURRENT_TIMESTAMP
        );
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION fn_promedio_evaluacion_experiencia(
    p_titulo_experiencia VARCHAR,
    p_fecha_activacion   DATE DEFAULT NULL
)
RETURNS NUMERIC(4,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_titulo   VARCHAR(200) := BTRIM(p_titulo_experiencia);
    v_promedio NUMERIC(4,2);
BEGIN
    SELECT ROUND(AVG(e.puntuacion)::NUMERIC, 2)
    INTO v_promedio
    FROM evaluacion e
    WHERE e.titulo_experiencia = v_titulo
      AND (p_fecha_activacion IS NULL OR e.fecha_activacion = p_fecha_activacion);

    RETURN COALESCE(v_promedio, 0.00);
END;
$$;