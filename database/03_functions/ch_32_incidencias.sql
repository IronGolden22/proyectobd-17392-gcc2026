-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_actor_incidencia_activo(p_tipo text, p_id text, p_licencia text)
RETURNS boolean LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT COALESCE(p_tipo IN ('VISITANTE', 'GUIA_TURISTICO')
        AND public.ch_fn_sesion_web_activa(p_tipo::varchar, p_id::varchar, p_licencia::varchar), false);
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_json_incidencia(r public.reporte_incidencia)
RETURNS jsonb LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT jsonb_build_object(
        'nroReporte', r.nro_reporte, 'descripcion', r.narrativa_evento,
        'deteccion', to_char((r.fecha_hora_deteccion AT TIME ZONE 'America/Caracas') AT TIME ZONE 'UTC',
            'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
        'resolucionEstimada', to_char((r.fecha_est_resolucion AT TIME ZONE 'America/Caracas') AT TIME ZONE 'UTC',
            'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
        'severidad', r.nivel_severidad, 'estado', r.estado_reporte, 'codigoVia', r.codigo_via_afectada,
        'hito', CASE WHEN r.nombre_hito_afectado IS NOT NULL THEN jsonb_build_object(
            'estado', r.nombre_estado_hito, 'municipio', r.nombre_municipio_hito,
            'parroquia', r.nombre_parroquia_hito, 'nombreHito', r.nombre_hito_afectado) END
    );
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_detalle_incidencia_propia(p_tipo text, p_id text, p_licencia text, p_folio integer)
RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    SELECT public.ch_fn_json_incidencia(r) FROM public.reporte_incidencia r
    WHERE r.nro_reporte = p_folio AND public.ch_fn_actor_incidencia_activo(p_tipo, p_id, p_licencia)
    AND ((p_tipo = 'VISITANTE' AND r.cedula_pasaporte_reporta = p_id)
        OR (p_tipo = 'GUIA_TURISTICO' AND (r.nro_rtn_reporta, r.cod_licencia_reporta) = (p_id, p_licencia)));
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_listar_incidencias_propias(
    p_tipo text, p_id text, p_licencia text, p_page integer, p_size integer, p_q text, p_sort text, p_desc boolean
) RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    columna text := CASE p_sort WHEN 'nroReporte' THEN 'nro_reporte'
        WHEN 'deteccion' THEN 'fecha_hora_deteccion' WHEN 'resolucionEstimada' THEN 'fecha_est_resolucion'
        WHEN 'descripcion' THEN 'narrativa_evento' WHEN 'severidad' THEN 'orden_severidad'
        WHEN 'estado' THEN 'estado_reporte' WHEN 'ubicacion' THEN 'ubicacion' END;
    ubicacion text := $exp$concat_ws(' · ', r.codigo_via_afectada, r.nombre_hito_afectado,
        r.nombre_parroquia_hito, r.nombre_municipio_hito, r.nombre_estado_hito)$exp$;
    consulta text;
    total bigint;
    fila jsonb;
    items jsonb := '[]';
BEGIN
    IF columna IS NULL OR p_page IS NULL OR p_page < 0 OR p_size IS NULL OR p_size NOT BETWEEN 1 AND 100 THEN
        RAISE invalid_parameter_value USING MESSAGE = 'Paginación u orden inválidos.';
    END IF;
    consulta := format($filtro$
        FROM public.reporte_incidencia r
        WHERE public.ch_fn_actor_incidencia_activo($1, $2, $3)
            AND (($1 = 'VISITANTE' AND r.cedula_pasaporte_reporta = $2)
                OR ($1 = 'GUIA_TURISTICO' AND (r.nro_rtn_reporta, r.cod_licencia_reporta) = ($2, $3)))
            AND strpos(lower(concat_ws(' ', nro_reporte, narrativa_evento, nivel_severidad, estado_reporte,
                CASE WHEN estado_reporte = 'preliminar' THEN 'Por verificar' END, %s)),
                lower(coalesce($6, ''))) > 0
    $filtro$, ubicacion);
    columna := CASE columna
        WHEN 'ubicacion' THEN ubicacion
        WHEN 'orden_severidad' THEN 'CASE nivel_severidad WHEN ''bajo'' THEN 1 WHEN ''medio'' THEN 2 ELSE 3 END'
        ELSE quote_ident(columna) END;
    EXECUTE 'SELECT count(*) ' || consulta INTO total USING p_tipo, p_id, p_licencia, p_page, p_size, p_q;
    FOR fila IN EXECUTE format('SELECT public.ch_fn_json_incidencia(r) ' || consulta ||
        ' ORDER BY %s %s, nro_reporte LIMIT $5 OFFSET ($4::bigint * $5)',
        columna, CASE WHEN p_desc THEN 'DESC' ELSE 'ASC' END)
        USING p_tipo, p_id, p_licencia, p_page, p_size, p_q
    LOOP
        items := items || jsonb_build_array(fila);
    END LOOP;
    RETURN jsonb_build_object('page', p_page, 'size', p_size, 'totalElements', total, 'items', items);
END $$;

CREATE OR REPLACE FUNCTION public.ch_fn_ubicaciones_incidencia(
    p_tipo text, p_id text, p_licencia text, p_ubicacion text, p_page integer, p_size integer, p_q text, p_desc boolean
) RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    WITH ubicaciones AS (
        SELECT concat_ws(' · ', v.nombre_via, v.codigo_via) AS etiqueta,
            jsonb_build_object('codigoVia', v.codigo_via) AS clave
        FROM public.via v WHERE p_ubicacion = 'via'
        UNION ALL
        SELECT concat_ws(' · ', h.nombre_hito, h.nombre_parroquia, h.nombre_municipio, h.nombre_estado),
            jsonb_build_object('hito', jsonb_build_object('estado', h.nombre_estado, 'municipio', h.nombre_municipio,
                'parroquia', h.nombre_parroquia, 'nombreHito', h.nombre_hito))
        FROM public.hito h WHERE p_ubicacion = 'hito'
    ), filtradas AS (
        SELECT u.*, row_number() OVER (ORDER BY CASE WHEN p_desc THEN etiqueta END DESC, etiqueta, clave) AS posicion
        FROM ubicaciones u WHERE public.ch_fn_actor_incidencia_activo(p_tipo, p_id, p_licencia)
            AND strpos(lower(etiqueta), lower(coalesce(p_q, ''))) > 0
    )
    SELECT jsonb_build_object('page', p_page, 'size', p_size, 'totalElements', count(*),
        'items', coalesce(jsonb_agg(jsonb_build_object('etiqueta', etiqueta) || clave ORDER BY posicion)
            FILTER (WHERE posicion > greatest(p_page, 0)::bigint * least(greatest(p_size, 1), 100)
                AND posicion <= (greatest(p_page, 0)::bigint + 1) * least(greatest(p_size, 1), 100)), '[]'::jsonb))
    FROM filtradas;
$$;
