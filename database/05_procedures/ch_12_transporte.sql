-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE PROCEDURE public.ch_sp_guardar_parada(IN p public.parada_transporte, IN p_cercanias jsonb,
    IN p_crear boolean, OUT guardada text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    IF p_crear IS NULL OR jsonb_typeof(p_cercanias) IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Datos de parada o cercanías inválidos';
    END IF;
    PERFORM FROM jsonb_array_elements(p_cercanias) AS e(valor)
        WHERE jsonb_typeof(valor) <> 'object' OR jsonb_typeof(valor->'hito') IS DISTINCT FROM 'object';
    IF jsonb_array_length(p_cercanias) > 100 OR FOUND THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Cercanías inválidas';
    END IF;

    -- Orden para escrituras por API: vía de destino y luego parada. Tomar
    -- directamente NO KEY UPDATE evita escalar dos bloqueos SHARE concurrentes.
    IF p.estado_disponib = 'activa' THEN
        PERFORM FROM public.via WHERE codigo_via = p.codigo_via FOR NO KEY UPDATE;
    END IF;
    IF p_crear THEN
        INSERT INTO public.parada_transporte SELECT (p).*;
    ELSE
        UPDATE public.parada_transporte SET
            nombre_descriptivo = p.nombre_descriptivo, modalidad_transp = p.modalidad_transp,
            tarifa_basica_bs = p.tarifa_basica_bs, nivel_accesibilidad = p.nivel_accesibilidad,
            latitud_parada = p.latitud_parada, longitud_parada = p.longitud_parada, altitud_parada = p.altitud_parada,
            hora_apertura = p.hora_apertura, hora_cierre = p.hora_cierre, estado_disponib = p.estado_disponib,
            frecuencia_paso_min = p.frecuencia_paso_min, capacidad_max_espera = p.capacidad_max_espera,
            tiene_techo = p.tiene_techo, iluminacion_nocturna = p.iluminacion_nocturna,
            tiene_taquilla = p.tiene_taquilla, vigilancia_permanente = p.vigilancia_permanente,
            estacionamiento_transferencia = p.estacionamiento_transferencia, codigo_via = p.codigo_via
        WHERE codigo_terminal = p.codigo_terminal;
        IF NOT FOUND THEN RETURN; END IF;
        DELETE FROM public.parada_cercana_hito WHERE codigo_terminal = p.codigo_terminal;
    END IF;
    INSERT INTO public.parada_cercana_hito (codigo_terminal,nombre_estado,nombre_municipio,nombre_parroquia,nombre_hito,distancia_metros)
    SELECT p.codigo_terminal, c.hito->>'estado', c.hito->>'municipio', c.hito->>'parroquia',
        c.hito->>'nombreHito', c."distanciaMetros"
    FROM jsonb_to_recordset(p_cercanias) c(hito jsonb, "distanciaMetros" numeric)
    ORDER BY c.hito->>'estado',c.hito->>'municipio',c.hito->>'parroquia',c.hito->>'nombreHito';
    guardada := p.codigo_terminal;
EXCEPTION WHEN data_exception THEN
    RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Datos de parada o cercanías inválidos';
END;
$$;

CREATE OR REPLACE PROCEDURE public.ch_sp_eliminar_parada(IN p_codigo text, OUT eliminada boolean)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE v_constraint text;
BEGIN
    DELETE FROM public.parada_transporte WHERE codigo_terminal = p_codigo;
    eliminada := FOUND;
EXCEPTION WHEN restrict_violation THEN
    GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
    RAISE EXCEPTION USING ERRCODE = '23503', CONSTRAINT = v_constraint,
        MESSAGE = 'La parada tiene itinerarios asociados';
END;
$$;
