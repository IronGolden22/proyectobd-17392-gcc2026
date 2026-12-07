-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE PROCEDURE public.ch_sp_reemplazar_pasos_ruta(p_estado text,p_municipio text,p_nombre text,p_pasos jsonb)
LANGUAGE plpgsql SET search_path = pg_catalog AS $$
DECLARE v_total integer;
BEGIN
    IF jsonb_typeof(p_pasos) IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'El itinerario debe ser una lista';
    END IF;
    v_total := jsonb_array_length(p_pasos);
    IF v_total NOT BETWEEN 1 AND 100 THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'El itinerario requiere de 1 a 100 pasos';
    END IF;

    PERFORM FROM jsonb_array_elements(p_pasos) AS e(paso)
        WHERE jsonb_typeof(paso) <> 'object'
            OR (paso->'hito' IS NOT NULL AND paso->'hito' <> 'null'::jsonb AND (
                jsonb_typeof(paso->'hito') <> 'object'
                OR nullif(btrim(paso #>> '{hito,estado}'), '') IS NULL
                OR nullif(btrim(paso #>> '{hito,municipio}'), '') IS NULL
                OR nullif(btrim(paso #>> '{hito,parroquia}'), '') IS NULL
                OR nullif(btrim(paso #>> '{hito,nombreHito}'), '') IS NULL));
    IF FOUND THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Objetivo de paso inválido';
    END IF;

    -- Una escritura SQL directa puede tener un paso bloqueado antes del padre.
    -- La sustitución ya posee el padre y debe resolver ese conflicto sin esperar.
    PERFORM FROM public.paso_itinerario WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
    ORDER BY nro_orden_secuencia FOR UPDATE NOWAIT;
    DELETE FROM public.paso_itinerario WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    INSERT INTO public.paso_itinerario (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,
        nro_orden_secuencia,tiempo_estancia_min,codigo_via,codigo_terminal,
        nombre_estado_hito,nombre_municipio_hito,nombre_parroquia_hito,nombre_hito)
    SELECT p_estado,p_municipio,p_nombre,p.orden,p."tiempoEstanciaMin",p."codigoVia",p."codigoTerminal",
           p.hito->>'estado',p.hito->>'municipio',p.hito->>'parroquia',p.hito->>'nombreHito'
    FROM jsonb_to_recordset(p_pasos) p(orden integer,"tiempoEstanciaMin" numeric,
        "codigoVia" text,"codigoTerminal" text,hito jsonb)
    ORDER BY p.orden;
EXCEPTION WHEN data_exception THEN
    RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Datos de pasos inválidos';
END;
$$;

CREATE OR REPLACE PROCEDURE public.ch_sp_guardar_cabecera_ruta(p_estado text,p_municipio text,p_nombre text,
    p_duracion numeric,p_hora time,p_dificultad text,p_categoria text,p_crear boolean)
LANGUAGE plpgsql SET search_path = pg_catalog AS $$
BEGIN
    IF p_duracion IS NULL OR p_duracion NOT BETWEEN 0.01 AND 999999.99 OR p_crear IS NULL THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Duración o tipo de escritura inválido';
    END IF;
    IF p_crear THEN
        INSERT INTO public.ruta_turistica (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,
            duracion_estimada,mejor_hora_inicio,nivel_dificultad,categoria_tematica)
        VALUES (p_estado,p_municipio,p_nombre,p_duracion,p_hora,p_dificultad,p_categoria);
    ELSE
        UPDATE public.ruta_turistica SET duracion_estimada = p_duracion, mejor_hora_inicio = p_hora,
            nivel_dificultad = p_dificultad,categoria_tematica = p_categoria
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    END IF;
END;
$$;

CREATE OR REPLACE PROCEDURE public.ch_sp_guardar_ruta_fija(
    IN p_estado text,IN p_municipio text,IN p_nombre text,IN p_duracion numeric,IN p_hora time,
    IN p_dificultad text,IN p_categoria text,IN p_fecha date,IN p_resena text,
    IN p_pasos jsonb,IN p_crear boolean,OUT guardada boolean
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    p_nombre := public.ch_fn_recortar_clave(p_nombre);
    guardada := false;
    IF NOT p_crear AND NOT public.ch_fn_ruta_autorizar(p_estado,p_municipio,p_nombre,'fijas',NULL,true) THEN
        RETURN;
    END IF;
    CALL public.ch_sp_guardar_cabecera_ruta(p_estado,p_municipio,p_nombre,p_duracion,p_hora,p_dificultad,p_categoria,p_crear);
    IF p_crear THEN
        INSERT INTO public.ruta_fija (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,fecha_curaduria,resena_experto)
        VALUES (p_estado,p_municipio,p_nombre,p_fecha,p_resena);
    ELSE
        PERFORM FROM public.ruta_fija WHERE
            (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
        FOR UPDATE NOWAIT;
        UPDATE public.ruta_fija SET fecha_curaduria = p_fecha,resena_experto = p_resena
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    END IF;
    CALL public.ch_sp_reemplazar_pasos_ruta(p_estado,p_municipio,p_nombre,p_pasos);
    guardada := true;
END;
$$;

CREATE OR REPLACE PROCEDURE public.ch_sp_guardar_ruta_dinamica(
    IN p_estado text,IN p_municipio text,IN p_nombre text,IN p_duracion numeric,IN p_hora time,
    IN p_dificultad text,IN p_categoria text,IN p_modo text,IN p_actor text,
    IN p_pasos jsonb,IN p_crear boolean,OUT guardada boolean
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    p_nombre := public.ch_fn_recortar_clave(p_nombre);
    guardada := false;
    IF NOT p_crear AND NOT public.ch_fn_ruta_autorizar(p_estado,p_municipio,p_nombre,'dinamicas',p_actor,true) THEN
        RETURN;
    END IF;
    CALL public.ch_sp_guardar_cabecera_ruta(p_estado,p_municipio,p_nombre,p_duracion,p_hora,p_dificultad,p_categoria,p_crear);
    IF p_crear THEN
        INSERT INTO public.ruta_dinamica (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,
            pref_transporte,fecha_generacion,cedula_pasaporte_creador)
        VALUES (p_estado,p_municipio,p_nombre,p_modo,CURRENT_TIMESTAMP AT TIME ZONE 'America/Caracas',p_actor);
    ELSE
        PERFORM FROM public.ruta_dinamica WHERE
            (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
        FOR UPDATE NOWAIT;
        UPDATE public.ruta_dinamica SET pref_transporte = p_modo
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    END IF;
    CALL public.ch_sp_reemplazar_pasos_ruta(p_estado,p_municipio,p_nombre,p_pasos);
    guardada := true;
END;
$$;

CREATE OR REPLACE PROCEDURE public.ch_sp_eliminar_ruta(IN p_estado text,IN p_municipio text,IN p_nombre text,
    IN p_tipo text,IN p_actor text,OUT eliminada boolean)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE v_constraint text;
BEGIN
    p_nombre := public.ch_fn_recortar_clave(p_nombre);
    eliminada := false;
    IF p_tipo IS NULL OR p_tipo NOT IN ('fijas','dinamicas') THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Tipo de ruta inválido';
    END IF;
    -- FOR UPDATE también excluye nuevas referencias FK mientras se verifica la baja.
    PERFORM FROM public.ruta_turistica WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
    FOR UPDATE;
    IF NOT FOUND OR NOT public.ch_fn_ruta_autorizar(p_estado,p_municipio,p_nombre,p_tipo,p_actor,false) THEN
        RETURN;
    END IF;

    PERFORM FROM public.acompana_ruta
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    IF FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '23503', CONSTRAINT = 'fk_acompana_ruta_ruta',
            MESSAGE = 'La ruta tiene guías asignados';
    END IF;
    PERFORM FROM public.paso_itinerario WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
    ORDER BY nro_orden_secuencia FOR UPDATE NOWAIT;
    PERFORM FROM public.ruta_fija WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
    FOR UPDATE NOWAIT;
    PERFORM FROM public.ruta_dinamica WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
    FOR UPDATE NOWAIT;
    DELETE FROM public.ruta_turistica WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    eliminada := FOUND;
EXCEPTION WHEN restrict_violation THEN
    GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
    RAISE EXCEPTION USING ERRCODE = '23503', CONSTRAINT = v_constraint,
        MESSAGE = 'La ruta tiene referencias que impiden eliminarla';
END;
$$;
