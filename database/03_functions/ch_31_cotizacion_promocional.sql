-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_normalizar_codigo_promocional(p_codigo text)
RETURNS text LANGUAGE sql IMMUTABLE STRICT SET search_path = pg_catalog AS $$
    SELECT upper(public.ch_fn_recortar_clave(p_codigo));
$$;

-- La cotización es una lectura de la disponibilidad actual.
-- La futura reserva debe revalidar también los cambios de operación del itinerario.
CREATE OR REPLACE FUNCTION public.ch_fn_cotizar_experiencia(
    p_titulo text, p_activacion date, p_beneficiarios integer,
    p_programada date, p_codigo text DEFAULT NULL
) RETURNS TABLE (
    titulo_experiencia text, fecha_activacion date, fecha_programada date, beneficiarios integer,
    precio_base numeric, porcentaje_aplicado numeric, descuento numeric, total numeric
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    exp public.experiencia_promocional%ROWTYPE;
    hoy date := (statement_timestamp() AT TIME ZONE 'America/Caracas')::date;
    codigo text := public.ch_fn_normalizar_codigo_promocional(p_codigo);
    porcentaje numeric := 0.00;
    importe numeric;
BEGIN
    SELECT e.* INTO exp FROM public.experiencia_promocional e
    WHERE (e.titulo_experiencia, e.fecha_activacion) = (p_titulo, p_activacion);

    IF NOT FOUND THEN
        RAISE SQLSTATE 'RV025' USING MESSAGE = 'La experiencia no existe.';
    END IF;
    IF hoy NOT BETWEEN exp.fecha_activacion AND exp.fecha_vencimiento
        OR p_programada IS NULL OR NOT isfinite(p_programada)
        OR p_programada NOT BETWEEN hoy AND exp.fecha_vencimiento THEN
        RAISE SQLSTATE 'RV027' USING MESSAGE = 'La fecha programada o la operación quedan fuera de vigencia.';
    END IF;
    IF NOT public.ch_fn_ofertable_experiencia(p_titulo, p_activacion, exp.fecha_vencimiento) THEN
        RAISE SQLSTATE 'RV028' USING MESSAGE = 'La experiencia no está disponible.';
    END IF;
    IF p_beneficiarios IS NULL OR p_beneficiarios NOT BETWEEN 1 AND exp.cupo_max_grupo THEN
        RAISE SQLSTATE 'RV029' USING MESSAGE = 'La cantidad de beneficiarios queda fuera del cupo.';
    END IF;
    IF p_codigo IS NOT NULL AND (NOT public.ch_fn_clave_visible(codigo) OR codigo IS DISTINCT FROM exp.codigo_promocional) THEN
        RAISE SQLSTATE 'RV030' USING MESSAGE = 'El código no corresponde a la experiencia.';
    END IF;

    IF exp.codigo_promocional IS NULL OR codigo IS NOT NULL THEN
        porcentaje := exp.porcentaje_descuento;
    END IF;
    importe := round(exp.precio_total * (1 - porcentaje / 100), 2);
    RETURN QUERY SELECT p_titulo, p_activacion, p_programada, p_beneficiarios,
        exp.precio_total, porcentaje, exp.precio_total - importe, importe;
END $$;

-- Catálogo auxiliar de rutas fijas, guía adscrito e hitos utilizables.
CREATE OR REPLACE FUNCTION public.ch_fn_opciones_experiencia(
    p_tipo text, p_id text, p_licencia text,
    p_estado text, p_municipio text, p_ruta text,
    p_q text, p_page integer, p_size integer, p_desc boolean
) RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    desplazamiento bigint := coalesce(p_page::bigint * p_size, 0);
    respuesta jsonb;
BEGIN
    IF p_size < 0 THEN RAISE SQLSTATE '2201W' USING MESSAGE = 'LIMIT no puede ser negativo'; END IF;
    IF desplazamiento < 0 THEN RAISE SQLSTATE '2201X' USING MESSAGE = 'OFFSET no puede ser negativo'; END IF;

    WITH opciones AS (
        SELECT concat_ws(' · ', a.nombre_ruta, a.nombre_municipio_origen, a.nombre_estado_origen,
            a.nro_rtn, a.cod_licencia) AS etiqueta,
            jsonb_build_object('ruta', jsonb_build_object('estadoOrigen', a.nombre_estado_origen,
                'municipioOrigen', a.nombre_municipio_origen, 'nombreRuta', a.nombre_ruta),
                'guia', jsonb_build_object('nroRtn', a.nro_rtn, 'codLicencia', a.cod_licencia)) AS claves
        FROM public.acompana_ruta a
        JOIN public.ruta_fija f USING (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
        WHERE p_ruta IS NULL
        AND public.ch_fn_ruta_operativa(a.nombre_estado_origen,a.nombre_municipio_origen,a.nombre_ruta)
        AND (p_tipo = 'COMERCIO_ALIADO'
            OR (p_tipo = 'GUIA_TURISTICO' AND (a.nro_rtn, a.cod_licencia) = (p_id, p_licencia)))
        UNION ALL
        SELECT DISTINCT concat_ws(' · ', h.nombre_hito, h.nombre_parroquia, h.nombre_municipio, h.nombre_estado),
            jsonb_build_object('hito', jsonb_build_object('estado', h.nombre_estado,
                'municipio', h.nombre_municipio, 'parroquia', h.nombre_parroquia, 'nombreHito', h.nombre_hito))
        FROM public.paso_itinerario p
        JOIN public.ruta_fija f USING (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
        JOIN public.hito h ON (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre_hito) =
            (p.nombre_estado_hito, p.nombre_municipio_hito, p.nombre_parroquia_hito, p.nombre_hito)
        LEFT JOIN public.acompana_ruta a
          ON (a.nombre_estado_origen, a.nombre_municipio_origen, a.nombre_ruta) =
             (p.nombre_estado_origen, p.nombre_municipio_origen, p.nombre_ruta)
          AND (a.nro_rtn, a.cod_licencia) = (p_id, p_licencia)
        WHERE (p.nombre_estado_origen, p.nombre_municipio_origen, p.nombre_ruta) = (p_estado, p_municipio, p_ruta)
        AND public.ch_fn_ruta_operativa(p_estado,p_municipio,p_ruta)
        AND (p_tipo = 'COMERCIO_ALIADO' OR (p_tipo = 'GUIA_TURISTICO' AND a.nro_rtn IS NOT NULL))
    ), filtradas AS (
        SELECT o.*, row_number() OVER (ORDER BY CASE WHEN p_desc THEN etiqueta END DESC,
            etiqueta, claves) AS posicion
        FROM opciones o WHERE strpos(lower(o.etiqueta), lower(coalesce(p_q, ''))) > 0
        AND public.ch_fn_sesion_web_activa(p_tipo::varchar, p_id::varchar, p_licencia::varchar)
    )
    SELECT jsonb_build_object('page', p_page, 'size', p_size, 'totalElements', count(*),
        'items', coalesce(jsonb_agg(jsonb_build_object('etiqueta', etiqueta) || claves ORDER BY posicion)
            FILTER (WHERE posicion > desplazamiento
                AND (p_size IS NULL OR posicion <= desplazamiento + p_size)), '[]'::jsonb))
    INTO respuesta FROM filtradas;
    RETURN respuesta;
END;
$$;
