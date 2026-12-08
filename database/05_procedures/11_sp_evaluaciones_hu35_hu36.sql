-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/11_sp_evaluaciones_hu35_hu36.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Registro y consulta de evaluaciones verificadas sobre experiencias,
--           recorridos realizados e hitos (HU-35, HU-36).
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_registrar_evaluacion_verificada(
    p_cedula_pasaporte        VARCHAR,
    p_calif_estrellas         INTEGER,
    p_indice_seguridad        INTEGER,
    p_opinion_detallada       TEXT,
    p_fecha_hora_inicio_rec   TIMESTAMP DEFAULT NULL,
    p_nombre_estado_hito      VARCHAR DEFAULT NULL,
    p_nombre_municipio_hito   VARCHAR DEFAULT NULL,
    p_nombre_parroquia_hito   VARCHAR DEFAULT NULL,
    p_nombre_hito             VARCHAR DEFAULT NULL,
    INOUT p_codigo_resena     VARCHAR(50) DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ced         VARCHAR(30)  := BTRIM(p_cedula_pasaporte);
    v_opinion     TEXT         := NULLIF(BTRIM(p_opinion_detallada), '');
    v_tiene_hito  BOOLEAN      := p_nombre_hito IS NOT NULL AND BTRIM(p_nombre_hito) <> '';
    v_verificado  BOOLEAN      := FALSE;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM visitante WHERE cedula_pasaporte = v_ced) THEN
        RAISE EXCEPTION 'El visitante con documento % no existe.', v_ced;
    END IF;

    IF p_calif_estrellas IS NULL OR p_calif_estrellas < 1 OR p_calif_estrellas > 5 THEN
        RAISE EXCEPTION 'La calificación en estrellas debe estar entre 1 y 5 (recibido: %).', p_calif_estrellas;
    END IF;

    IF p_indice_seguridad IS NULL OR p_indice_seguridad < 1 OR p_indice_seguridad > 5 THEN
        RAISE EXCEPTION 'El índice de seguridad debe estar entre 1 y 5 (recibido: %).', p_indice_seguridad;
    END IF;

    IF v_opinion IS NULL THEN
        RAISE EXCEPTION 'Debe ingresar una opinión detallada para registrar la evaluación.';
    END IF;

    IF p_fecha_hora_inicio_rec IS NULL AND NOT v_tiene_hito THEN
        RAISE EXCEPTION 'Debe asociar la evaluación a un recorrido realizado o a un hito turístico.';
    END IF;

    -- Verificación HU-35: recorrido realizado propio, visita registrada al hito o credencial válida/canjeada
    IF p_fecha_hora_inicio_rec IS NOT NULL THEN
        SELECT EXISTS (
            SELECT 1
            FROM recorrido_realizado rr
            WHERE rr.cedula_pasaporte = v_ced
              AND rr.fecha_hora_inicio = p_fecha_hora_inicio_rec
        ) INTO v_verificado;

        IF NOT v_verificado THEN
            RAISE EXCEPTION 'HU-35: no existe un recorrido realizado del visitante % en la fecha indicada.', v_ced;
        END IF;
    END IF;

    IF v_tiene_hito THEN
        IF NOT EXISTS (
            SELECT 1
            FROM hito h
            WHERE h.nombre_estado = BTRIM(p_nombre_estado_hito)
              AND h.nombre_municipio = BTRIM(p_nombre_municipio_hito)
              AND h.nombre_parroquia = BTRIM(p_nombre_parroquia_hito)
              AND h.nombre_hito = BTRIM(p_nombre_hito)
        ) THEN
            RAISE EXCEPTION 'El hito indicado (%) no existe.', p_nombre_hito;
        END IF;

        IF NOT v_verificado THEN
            SELECT (
                EXISTS (
                    SELECT 1
                    FROM visita_hito vh
                    WHERE vh.cedula_pasaporte = v_ced
                      AND vh.nombre_estado = BTRIM(p_nombre_estado_hito)
                      AND vh.nombre_municipio = BTRIM(p_nombre_municipio_hito)
                      AND vh.nombre_parroquia = BTRIM(p_nombre_parroquia_hito)
                      AND vh.nombre_hito = BTRIM(p_nombre_hito)
                )
                OR EXISTS (
                    SELECT 1
                    FROM credencial_acceso ca
                    JOIN experiencia_incluye_hito eih
                      ON eih.titulo_experiencia = ca.titulo_experiencia
                     AND eih.fecha_activacion = ca.fecha_activacion
                    WHERE ca.cedula_pasaporte = v_ced
                      AND ca.estado_pase IN ('emitido', 'canjeado')
                      AND eih.nombre_estado = BTRIM(p_nombre_estado_hito)
                      AND eih.nombre_municipio = BTRIM(p_nombre_municipio_hito)
                      AND eih.nombre_parroquia = BTRIM(p_nombre_parroquia_hito)
                      AND eih.nombre_hito = BTRIM(p_nombre_hito)
                )
            ) INTO v_verificado;
        END IF;

        IF NOT v_verificado THEN
            RAISE EXCEPTION 'HU-35: el visitante % no posee visita verificada ni credencial activa/canjeada para el hito %.', v_ced, p_nombre_hito;
        END IF;
    END IF;

    IF p_codigo_resena IS NULL OR BTRIM(p_codigo_resena) = '' THEN
        p_codigo_resena := 'RES-' || EXTRACT(YEAR FROM CURRENT_DATE)::INT::TEXT || '-' ||
                           UPPER(SUBSTRING(MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT) FROM 1 FOR 6));
    ELSE
        p_codigo_resena := UPPER(BTRIM(p_codigo_resena));
    END IF;

    INSERT INTO evaluacion_experiencia (
        codigo_resena,
        calif_estrellas,
        indice_seguridad,
        fecha_emision,
        opinion_detallada,
        cedula_pasaporte,
        fecha_hora_inicio_rec,
        nombre_estado_hito,
        nombre_municipio_hito,
        nombre_parroquia_hito,
        nombre_hito
    ) VALUES (
        p_codigo_resena,
        p_calif_estrellas,
        p_indice_seguridad,
        CURRENT_TIMESTAMP,
        v_opinion,
        v_ced,
        p_fecha_hora_inicio_rec,
        CASE WHEN v_tiene_hito THEN BTRIM(p_nombre_estado_hito) ELSE NULL END,
        CASE WHEN v_tiene_hito THEN BTRIM(p_nombre_municipio_hito) ELSE NULL END,
        CASE WHEN v_tiene_hito THEN BTRIM(p_nombre_parroquia_hito) ELSE NULL END,
        CASE WHEN v_tiene_hito THEN BTRIM(p_nombre_hito) ELSE NULL END
    );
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
    SELECT ROUND(AVG(ev.calif_estrellas)::NUMERIC, 2)
    INTO v_promedio
    FROM evaluacion_experiencia ev
    JOIN experiencia_incluye_hito eih
      ON eih.nombre_estado = ev.nombre_estado_hito
     AND eih.nombre_municipio = ev.nombre_municipio_hito
     AND eih.nombre_parroquia = ev.nombre_parroquia_hito
     AND eih.nombre_hito = ev.nombre_hito
    WHERE eih.titulo_experiencia = v_titulo
      AND (p_fecha_activacion IS NULL OR eih.fecha_activacion = p_fecha_activacion);

    RETURN COALESCE(v_promedio, 0.00);
END;
$$;