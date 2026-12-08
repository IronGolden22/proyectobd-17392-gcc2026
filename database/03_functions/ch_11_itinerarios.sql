-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Disponibilidad operativa actual. El esquema carece de topología vial.
CREATE OR REPLACE FUNCTION public.ch_fn_estado_paso_ruta(p public.paso_itinerario, p_modo text)
RETURNS text LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT CASE
        WHEN v.estado_via <> 'habilitada' THEN 'VIA_CERRADA'
        WHEN p_modo IS NOT NULL AND m.codigo_via IS NULL THEN 'MODO_INCOMPATIBLE'
        WHEN p.codigo_terminal IS NOT NULL AND NOT public.ch_fn_parada_disponible_transbordo(p.codigo_terminal) THEN 'PARADA_INDISPONIBLE'
        WHEN h.estado_operativo <> 'disponible' THEN 'HITO_INDISPONIBLE'
    END
    FROM public.via v
    LEFT JOIN public.modo_recorrido_via m ON m.codigo_via = v.codigo_via AND m.modos_recorrido = p_modo
    LEFT JOIN public.hito h ON (h.nombre_estado,h.nombre_municipio,h.nombre_parroquia,h.nombre_hito)
        = (p.nombre_estado_hito,p.nombre_municipio_hito,p.nombre_parroquia_hito,p.nombre_hito)
    WHERE v.codigo_via = p.codigo_via;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_validar_paso_ruta(p public.paso_itinerario, p_modo text)
RETURNS void LANGUAGE plpgsql SET search_path = pg_catalog AS $$
DECLARE
    v_estado text;
    v_adyacente varchar;
    v_adyacente_bloqueada varchar;
BEGIN
    -- Primero las vías en orden, después la parada. Detectar un traslado
    -- concurrente para no validar sobre una vía adyacente sin bloqueo.
    SELECT codigo_via INTO v_adyacente FROM public.parada_transporte WHERE codigo_terminal = p.codigo_terminal;
    PERFORM FROM public.via v WHERE v.codigo_via IN (p.codigo_via, v_adyacente)
        ORDER BY v.codigo_via FOR SHARE;
    SELECT codigo_via INTO v_adyacente_bloqueada
        FROM public.parada_transporte WHERE codigo_terminal = p.codigo_terminal FOR SHARE;
    IF v_adyacente IS DISTINCT FROM v_adyacente_bloqueada THEN
        RAISE EXCEPTION USING ERRCODE = '40001', MESSAGE = 'Cambió la vía adyacente de la parada';
    END IF;
    PERFORM FROM public.modo_recorrido_via WHERE codigo_via = p.codigo_via
        AND modos_recorrido = p_modo FOR SHARE;
    PERFORM FROM public.hito h WHERE (h.nombre_estado,h.nombre_municipio,h.nombre_parroquia,h.nombre_hito)
        = (p.nombre_estado_hito,p.nombre_municipio_hito,p.nombre_parroquia_hito,p.nombre_hito) FOR SHARE;
    v_estado := public.ch_fn_estado_paso_ruta(p,p_modo);
    -- RE-11 obliga a que los objetivos operativos de una dinámica estén disponibles.
    IF v_estado IS NOT NULL AND (p_modo IS NOT NULL OR v_estado IN ('VIA_CERRADA', 'PARADA_INDISPONIBLE')) THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = v_estado,
            CONSTRAINT = 'ch_chk_paso_ruta_operativo';
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_validar_estructura_ruta(p_estado text,p_municipio text,p_nombre text)
RETURNS void LANGUAGE plpgsql SET search_path = pg_catalog AS $$
DECLARE
    v_fija boolean;
    v_count bigint;
    v_max integer;
BEGIN
    PERFORM FROM public.ruta_turistica
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    IF NOT FOUND THEN RETURN; END IF;
    PERFORM FROM public.ruta_fija
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    v_fija := FOUND;
    PERFORM FROM public.ruta_dinamica
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    IF v_fija = FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '23514', CONSTRAINT = 'ch_chk_ruta_especializacion',
            MESSAGE = 'La ruta requiere exactamente un subtipo';
    END IF;
    SELECT count(*),max(nro_orden_secuencia) INTO v_count,v_max FROM public.paso_itinerario
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    IF v_count = 0 OR v_count <> v_max THEN
        RAISE EXCEPTION USING ERRCODE = '23514', CONSTRAINT = 'ch_chk_ruta_secuencia',
            MESSAGE = 'La ruta requiere pasos consecutivos desde 1';
    END IF;
END;
$$;

-- Llamada privada. Las dinámicas siempre requieren la identidad de su titular.
CREATE OR REPLACE FUNCTION public.ch_fn_ruta_autorizar(p_estado text,p_municipio text,p_nombre text,
    p_tipo text,p_actor text,p_bloquear boolean)
RETURNS boolean LANGUAGE plpgsql SET search_path = pg_catalog AS $$
DECLARE v_creador text;
BEGIN
    IF p_bloquear THEN
        PERFORM FROM public.ruta_turistica WHERE
            (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
        FOR NO KEY UPDATE;
        IF NOT FOUND THEN RETURN false; END IF;
    END IF;
    IF p_tipo = 'fijas' THEN
        PERFORM FROM public.ruta_fija WHERE
            (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
        RETURN FOUND;
    END IF;
    SELECT cedula_pasaporte_creador INTO v_creador FROM public.ruta_dinamica WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    IF NOT FOUND THEN RETURN false; END IF;
    IF p_actor IS DISTINCT FROM v_creador THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Ruta dinámica de otro visitante';
    END IF;
    RETURN true;
END;
$$;

-- Coordina la validación promocional con el escritor del itinerario.
-- El UPDATE crea una versión visible también para detectar snapshots antiguos.
CREATE OR REPLACE FUNCTION public.ch_fn_bloquear_ruta_promocional(p_estado text,p_municipio text,p_nombre text)
RETURNS void
LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    -- La escritura promocional puede poseer ya sus filas. No esperar en ese orden.
    PERFORM FROM public.ruta_turistica
    WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
    FOR NO KEY UPDATE NOWAIT;
    UPDATE public.ruta_turistica SET duracion_estimada = duracion_estimada
    WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_ruta_operativa(p_estado text,p_municipio text,p_nombre text)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    SELECT count(*) > 0
       AND coalesce(bool_and(public.ch_fn_estado_paso_ruta(p,d.pref_transporte) IS NULL),false)
    FROM public.paso_itinerario p
    LEFT JOIN public.ruta_dinamica d USING (nombre_estado_origen,nombre_municipio_origen,nombre_ruta)
    WHERE (p.nombre_estado_origen,p.nombre_municipio_origen,p.nombre_ruta) = (p_estado,p_municipio,p_nombre);
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_resumen_rutas(p_tipo text, p_actor text)
RETURNS TABLE ("estadoOrigen" varchar,"municipioOrigen" varchar,"nombreRuta" varchar,
    "duracionEstimada" numeric,"mejorHoraInicio" time,"nivelDificultad" varchar,
    "categoriaTematica" varchar, disponible boolean)
LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT r.nombre_estado_origen,r.nombre_municipio_origen,r.nombre_ruta,r.duracion_estimada,
        r.mejor_hora_inicio,r.nivel_dificultad,r.categoria_tematica,
        public.ch_fn_ruta_operativa(r.nombre_estado_origen,r.nombre_municipio_origen,r.nombre_ruta)
    FROM public.ruta_turistica r
    LEFT JOIN public.ruta_fija f USING (nombre_estado_origen,nombre_municipio_origen,nombre_ruta)
    LEFT JOIN public.ruta_dinamica d USING (nombre_estado_origen,nombre_municipio_origen,nombre_ruta)
    WHERE (p_tipo = 'fijas' AND f.nombre_ruta IS NOT NULL)
       OR (p_tipo = 'dinamicas' AND d.cedula_pasaporte_creador = p_actor);
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_listar_rutas(p_tipo text,p_actor text,p_page integer,p_size integer,
    p_q text,p_campo text,p_sentido text,p_estado text,p_municipio text,p_categoria text)
RETURNS TABLE (resultado jsonb)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    consulta text := $filtro$
        FROM public.ch_fn_resumen_rutas($1,$2) r
        WHERE ($3 IS NULL OR strpos(lower(concat_ws(' ', "estadoOrigen","municipioOrigen",
            "nombreRuta","categoriaTematica","nivelDificultad")), lower($3)) > 0)
            AND ($6 IS NULL OR "estadoOrigen" = $6) AND ($7 IS NULL OR "municipioOrigen" = $7)
            AND ($8 IS NULL OR "categoriaTematica" = $8)
    $filtro$;
    total bigint;
    fila jsonb;
    items jsonb := '[]';
BEGIN
    IF p_page IS NULL OR p_page < 0 OR p_size IS NULL OR p_size NOT BETWEEN 1 AND 100
        OR p_campo IS NULL OR p_campo NOT IN ('estadoOrigen','municipioOrigen','nombreRuta','duracionEstimada',
            'mejorHoraInicio','nivelDificultad','categoriaTematica','disponible')
        OR p_sentido IS NULL OR p_sentido NOT IN ('asc','desc') THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Paginación u orden inválido';
    END IF;
    EXECUTE 'SELECT count(*) ' || consulta
        INTO total USING p_tipo,p_actor,p_q,p_page,p_size,p_estado,p_municipio,p_categoria;
    FOR fila IN EXECUTE format(
        $pagina$SELECT to_jsonb(r) $pagina$ || consulta ||
        ' ORDER BY %I %s, "estadoOrigen","municipioOrigen","nombreRuta" LIMIT $5 OFFSET ($4::bigint * $5)',
        p_campo, p_sentido) USING p_tipo,p_actor,p_q,p_page,p_size,p_estado,p_municipio,p_categoria
    LOOP
        items := items || jsonb_build_array(fila);
    END LOOP;
    RETURN QUERY SELECT jsonb_build_object('page', p_page, 'size', p_size,
        'totalElements', total, 'items', items);
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_detalle_ruta(p_tipo text,p_actor text,p_estado text,p_municipio text,p_nombre text)
RETURNS TABLE (resultado jsonb)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    IF NOT public.ch_fn_ruta_autorizar(p_estado,p_municipio,p_nombre,p_tipo,p_actor,false) THEN
        RETURN;
    END IF;
    RETURN QUERY SELECT to_jsonb(r) || jsonb_build_object(
        'fechaCuraduria',f.fecha_curaduria,'resenaExperto',f.resena_experto,
        'preferenciaTransporte',d.pref_transporte,
        'fechaGeneracion',to_char((d.fecha_generacion AT TIME ZONE 'America/Caracas')
            AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US') || 'Z',
        'pasos', jsonb_agg(jsonb_build_object(
            'orden',p.nro_orden_secuencia,'codigoVia',p.codigo_via,'codigoTerminal',p.codigo_terminal,
            'tiempoEstanciaMin',p.tiempo_estancia_min,'estado',public.ch_fn_estado_paso_ruta(p,d.pref_transporte),
            'hito',CASE WHEN p.nombre_hito IS NOT NULL THEN jsonb_build_object(
                'estado',p.nombre_estado_hito,'municipio',p.nombre_municipio_hito,
                'parroquia',p.nombre_parroquia_hito,'nombreHito',p.nombre_hito) END
        ) ORDER BY p.nro_orden_secuencia) FILTER (WHERE p.nro_orden_secuencia IS NOT NULL)
    )
    FROM public.ch_fn_resumen_rutas(p_tipo,p_actor) r
    LEFT JOIN public.ruta_fija f ON (f.nombre_estado_origen,f.nombre_municipio_origen,f.nombre_ruta) =
        (r."estadoOrigen",r."municipioOrigen",r."nombreRuta")
    LEFT JOIN public.ruta_dinamica d ON (d.nombre_estado_origen,d.nombre_municipio_origen,d.nombre_ruta) =
        (r."estadoOrigen",r."municipioOrigen",r."nombreRuta")
    LEFT JOIN public.paso_itinerario p ON (p.nombre_estado_origen,p.nombre_municipio_origen,p.nombre_ruta) =
        (r."estadoOrigen",r."municipioOrigen",r."nombreRuta")
    WHERE (r."estadoOrigen",r."municipioOrigen",r."nombreRuta") = (p_estado,p_municipio,p_nombre)
    GROUP BY to_jsonb(r), f.fecha_curaduria, f.resena_experto, d.pref_transporte, d.fecha_generacion;
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_historial_ruta(p_estado text,p_municipio text,p_nombre text,p_actor text,
    p_page integer,p_size integer,p_q text,p_campo text,p_sentido text)
RETURNS TABLE (resultado jsonb)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    consulta text := $filtro$
        FROM public.recorrido_realizado
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = ($1,$2,$3)
            AND ($6 IS NULL OR strpos(concat_ws(' ',fecha_hora_inicio,fecha_hora_fin,
                CASE WHEN completado THEN 'completado' ELSE 'pendiente' END),lower($6)) > 0)
    $filtro$;
    total bigint;
    fila jsonb;
    items jsonb := '[]';
    completados bigint;
BEGIN
    IF p_page IS NULL OR p_page < 0 OR p_size IS NULL OR p_size NOT BETWEEN 1 AND 100
        OR p_campo IS NULL OR p_campo NOT IN ('fechaInicio','fechaFin','completado')
        OR p_sentido IS NULL OR p_sentido NOT IN ('asc','desc') THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Paginación u orden inválido';
    END IF;
    IF NOT public.ch_fn_ruta_autorizar(p_estado,p_municipio,p_nombre,'fijas',NULL,false)
        AND NOT public.ch_fn_ruta_autorizar(p_estado,p_municipio,p_nombre,'dinamicas',p_actor,false) THEN
        RETURN;
    END IF;
    EXECUTE 'SELECT count(*), count(*) FILTER (WHERE completado) ' || consulta
        INTO total, completados USING p_estado,p_municipio,p_nombre,p_page,p_size,p_q;
    FOR fila IN EXECUTE format(
        $pagina$SELECT jsonb_build_object(
            'fechaInicio',to_char((fecha_hora_inicio AT TIME ZONE 'America/Caracas') AT TIME ZONE 'UTC',
                'YYYY-MM-DD"T"HH24:MI:SS.US') || 'Z',
            'fechaFin',to_char((fecha_hora_fin AT TIME ZONE 'America/Caracas') AT TIME ZONE 'UTC',
                'YYYY-MM-DD"T"HH24:MI:SS.US') || 'Z',
            'completado',completado) $pagina$ || consulta ||
        ' ORDER BY %I %s, fecha_hora_inicio,cedula_pasaporte LIMIT $5 OFFSET ($4::bigint * $5)',
        CASE p_campo WHEN 'fechaInicio' THEN 'fecha_hora_inicio' WHEN 'fechaFin' THEN 'fecha_hora_fin' ELSE 'completado' END, p_sentido) USING p_estado,p_municipio,p_nombre,p_page,p_size,p_q
    LOOP
        items := items || jsonb_build_array(fila);
    END LOOP;
    RETURN QUERY SELECT jsonb_build_object('page', p_page, 'size', p_size,
        'totalElements', total, 'items', items, 'totalCompletados', completados);
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_listar_origenes_ruta(p_page integer,p_size integer,p_q text,p_desc boolean)
RETURNS TABLE (resultado jsonb)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    total bigint;
    fila record;
    items jsonb := '[]';
BEGIN
    IF (p_page >= 0 AND p_size BETWEEN 1 AND 100 AND p_desc IS NOT NULL) IS NOT TRUE THEN RETURN; END IF;
    SELECT count(*) INTO total FROM public.municipio
    WHERE p_q IS NULL OR strpos(lower(concat_ws(' ', nombre_municipio, nombre_estado)), lower(p_q)) > 0;
    FOR fila IN
        SELECT nombre_estado AS "estadoOrigen", nombre_municipio AS "municipioOrigen"
        FROM public.municipio
        WHERE p_q IS NULL OR strpos(lower(concat_ws(' ', nombre_municipio, nombre_estado)), lower(p_q)) > 0
        ORDER BY CASE WHEN p_desc THEN nombre_municipio END DESC,
            CASE WHEN NOT p_desc THEN nombre_municipio END, nombre_estado, nombre_municipio
        LIMIT p_size OFFSET (p_page::bigint * p_size)
    LOOP
        items := items || jsonb_build_array(to_jsonb(fila));
    END LOOP;
    RETURN QUERY SELECT jsonb_build_object('page', p_page, 'size', p_size,
        'totalElements', total, 'items', items);
END;
$$;
