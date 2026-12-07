CREATE OR REPLACE FUNCTION public.fn_bloquear_promociones() RETURNS void
LANGUAGE sql VOLATILE SET search_path = pg_catalog AS $$
    UPDATE public.control_integridad_promocion SET turno = NOT turno WHERE id;
$$;

CREATE OR REPLACE FUNCTION public.fn_validar_experiencia(
    p_titulo text, p_fecha date, p_disponibilidad boolean
) RETURNS void
LANGUAGE plpgsql SET search_path = pg_catalog AS $$
DECLARE
    exp public.experiencia_promocional%ROWTYPE;
BEGIN
    SELECT * INTO exp FROM public.experiencia_promocional
    WHERE (titulo_experiencia, fecha_activacion) = (p_titulo, p_fecha);
    IF NOT FOUND THEN RETURN; END IF;

    IF NOT EXISTS (
        SELECT FROM public.experiencia_incluye_hito i
        WHERE (i.titulo_experiencia, i.fecha_activacion) = (p_titulo, p_fecha)
    ) THEN
        RAISE check_violation USING CONSTRAINT = 'chk_exp_minimo_hitos', MESSAGE = 'Incluye al menos un hito.';
    END IF;

    IF EXISTS (
        SELECT FROM public.experiencia_incluye_hito i
        WHERE (i.titulo_experiencia, i.fecha_activacion) = (p_titulo, p_fecha)
        AND NOT EXISTS (
            SELECT FROM public.paso_itinerario p
            WHERE (p.nombre_estado_origen, p.nombre_municipio_origen, p.nombre_ruta) =
                (exp.nombre_estado_origen, exp.nombre_municipio_origen, exp.nombre_ruta)
            AND (p.nombre_estado_hito, p.nombre_municipio_hito, p.nombre_parroquia_hito, p.nombre_hito) =
                (i.nombre_estado, i.nombre_municipio, i.nombre_parroquia, i.nombre_hito)
        )
    ) THEN
        RAISE check_violation USING CONSTRAINT = 'chk_exp_hito_itinerario', MESSAGE = 'Los hitos deben pertenecer al itinerario.';
    END IF;

    IF p_disponibilidad THEN
        -- Comparte el bloqueo de los hitos con el guardado del itinerario.
        -- Un cambio concurrente del hito nunca espera por el cerrojo promocional.
        PERFORM FROM public.experiencia_incluye_hito i
        JOIN public.hito h USING (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
        WHERE (i.titulo_experiencia, i.fecha_activacion) = (p_titulo, p_fecha)
        ORDER BY h.nombre_estado,h.nombre_municipio,h.nombre_parroquia,h.nombre_hito
        FOR SHARE OF h NOWAIT;
    END IF;

    IF p_disponibilidad AND EXISTS (
        SELECT FROM public.experiencia_incluye_hito i
        JOIN public.hito h USING (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
        WHERE (i.titulo_experiencia, i.fecha_activacion) = (p_titulo, p_fecha)
        AND h.estado_operativo <> 'disponible'
    ) THEN
        RAISE check_violation USING CONSTRAINT = 'chk_exp_hito_disponible', MESSAGE = 'Los hitos deben estar disponibles al guardar.';
    END IF;
END $$;

CREATE OR REPLACE FUNCTION public.fn_puede_gestionar_experiencia(
    p_tipo text, p_id text, p_licencia text, p_rif text, p_rtn text, p_cod text
) RETURNS boolean
LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT public.fn_sesion_web_activa(p_tipo::varchar, p_id::varchar, p_licencia::varchar)
        AND COALESCE(CASE p_tipo
            WHEN 'COMERCIO_ALIADO' THEN p_id = p_rif
            WHEN 'GUIA_TURISTICO' THEN (p_id, p_licencia) = (p_rtn, p_cod) AND EXISTS (
                SELECT FROM public.autorizacion_guia_promocion a
                WHERE (a.rif_comercio, a.nro_rtn, a.cod_licencia) = (p_rif, p_rtn, p_cod)
            )
            ELSE false END, false);
$$;

CREATE OR REPLACE FUNCTION public.fn_ofertable_experiencia(p_titulo text, p_fecha date, p_fin date)
RETURNS boolean LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT (statement_timestamp() AT TIME ZONE 'America/Caracas')::date BETWEEN p_fecha AND p_fin
    AND EXISTS (
        SELECT FROM public.experiencia_promocional e
        WHERE (e.titulo_experiencia,e.fecha_activacion) = (p_titulo,p_fecha)
          AND public.fn_ruta_operativa(e.nombre_estado_origen,e.nombre_municipio_origen,e.nombre_ruta)
    );
$$;

CREATE OR REPLACE FUNCTION public.fn_json_experiencia(e public.experiencia_promocional, p_gestionable boolean)
RETURNS jsonb LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT jsonb_build_object(
        'clave', jsonb_build_object('titulo', e.titulo_experiencia, 'fechaActivacion', e.fecha_activacion),
        'fechaVencimiento', e.fecha_vencimiento, 'descripcion', e.descripcion_detallada,
        'precioBase', e.precio_total::text, 'porcentaje', e.porcentaje_descuento::text,
        'cupo', e.cupo_max_grupo, 'codigo', CASE WHEN p_gestionable THEN e.codigo_promocional END,
        'rifComercio', e.rif_comercio,
        'guia', jsonb_build_object('nroRtn', e.nro_rtn_guia, 'codLicencia', e.cod_licencia_guia),
        'ruta', jsonb_build_object('estadoOrigen', e.nombre_estado_origen,
            'municipioOrigen', e.nombre_municipio_origen, 'nombreRuta', e.nombre_ruta),
        'ofertable', public.fn_ofertable_experiencia(e.titulo_experiencia, e.fecha_activacion, e.fecha_vencimiento),
        'gestionable', p_gestionable
    );
$$;

CREATE OR REPLACE FUNCTION public.fn_detalle_experiencia(p_tipo text, p_id text, p_licencia text, p_titulo text, p_fecha date)
RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    SELECT public.fn_json_experiencia(e, acceso.gestionable) || jsonb_build_object('hitos', (
        SELECT COALESCE(jsonb_agg(jsonb_build_object('estado', i.nombre_estado, 'municipio', i.nombre_municipio,
            'parroquia', i.nombre_parroquia, 'nombreHito', i.nombre_hito)
            ORDER BY i.nombre_estado, i.nombre_municipio, i.nombre_parroquia, i.nombre_hito), '[]'::jsonb)
        FROM public.experiencia_incluye_hito i
        WHERE (i.titulo_experiencia, i.fecha_activacion) = (p_titulo, p_fecha)
    ))
    FROM public.experiencia_promocional e
    CROSS JOIN LATERAL (SELECT public.fn_puede_gestionar_experiencia(
        p_tipo, p_id, p_licencia, e.rif_comercio, e.nro_rtn_guia, e.cod_licencia_guia) AS gestionable) acceso
    WHERE (e.titulo_experiencia, e.fecha_activacion) = (p_titulo, p_fecha)
    AND (acceso.gestionable OR public.fn_ofertable_experiencia(e.titulo_experiencia, e.fecha_activacion, e.fecha_vencimiento));
$$;

CREATE OR REPLACE FUNCTION public.fn_listar_experiencias(
    p_tipo text, p_id text, p_licencia text, p_page integer, p_size integer, p_q text,
    p_sort text, p_desc boolean, p_mias boolean
) RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    columna text := CASE p_sort
        WHEN 'titulo' THEN 'titulo_experiencia'
        WHEN 'fechaActivacion' THEN 'fecha_activacion'
        WHEN 'fechaVencimiento' THEN 'fecha_vencimiento'
        WHEN 'precioBase' THEN 'precio_total'
        WHEN 'porcentaje' THEN 'porcentaje_descuento'
        WHEN 'cupo' THEN 'cupo_max_grupo'
        WHEN 'ruta' THEN 'nombre_ruta'
    END;
    resultado jsonb;
BEGIN
    IF columna IS NULL OR p_page IS NULL OR p_page < 0 OR p_size IS NULL OR p_size NOT BETWEEN 1 AND 100 THEN
        RAISE invalid_parameter_value USING MESSAGE = 'Paginación u orden inválidos.';
    END IF;
    EXECUTE format($consulta$
        WITH filtradas AS MATERIALIZED (
            SELECT e.*, acceso.gestionable FROM public.experiencia_promocional e
            CROSS JOIN LATERAL (SELECT public.fn_puede_gestionar_experiencia(
                $1, $2, $3, e.rif_comercio, e.nro_rtn_guia, e.cod_licencia_guia) AS gestionable) acceso
            WHERE (acceso.gestionable OR (NOT $9 AND public.fn_ofertable_experiencia(
                e.titulo_experiencia, e.fecha_activacion, e.fecha_vencimiento)))
            AND strpos(lower(concat_ws(' ', e.titulo_experiencia, e.descripcion_detallada, e.nombre_ruta)),
                lower(coalesce($6, ''))) > 0
        ), pagina AS (
            SELECT f.*, row_number() OVER (ORDER BY %1$I %2$s, titulo_experiencia, fecha_activacion) AS posicion
            FROM filtradas f ORDER BY posicion LIMIT $5 OFFSET ($4::bigint * $5)
        )
        SELECT jsonb_build_object('page', $4, 'size', $5, 'totalElements', (SELECT count(*) FROM filtradas),
            'items', coalesce(jsonb_agg(public.fn_json_experiencia(e, p.gestionable) ORDER BY p.posicion), '[]'::jsonb))
        FROM pagina p JOIN public.experiencia_promocional e USING (titulo_experiencia, fecha_activacion)
    $consulta$, columna, CASE WHEN p_desc THEN 'DESC' ELSE 'ASC' END)
    INTO resultado USING p_tipo, p_id, p_licencia, p_page, p_size, p_q, p_sort, p_desc, p_mias;
    RETURN resultado;
END $$;
