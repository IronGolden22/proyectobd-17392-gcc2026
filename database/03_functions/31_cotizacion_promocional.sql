CREATE OR REPLACE FUNCTION public.fn_ofertable_experiencia(p_titulo text, p_fecha date, p_fin date)
RETURNS boolean LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT (statement_timestamp() AT TIME ZONE 'America/Caracas')::date BETWEEN p_fecha AND p_fin
    AND NOT EXISTS (
        SELECT FROM public.experiencia_incluye_hito i
        JOIN public.hito h USING (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
        WHERE (i.titulo_experiencia, i.fecha_activacion) = (p_titulo, p_fecha)
        AND h.estado_operativo <> 'disponible'
    );
$$;

CREATE FUNCTION public.fn_normalizar_codigo_promocional(p_codigo text)
RETURNS text LANGUAGE sql IMMUTABLE STRICT SET search_path = pg_catalog AS $$
    SELECT upper(btrim(p_codigo));
$$;

-- Para reservar: adquirir el bloqueo de promociones antes de invocar la función
-- y conservarlo hasta confirmar la transacción que persista la reserva.
CREATE FUNCTION public.fn_cotizar_experiencia(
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
    codigo text := public.fn_normalizar_codigo_promocional(p_codigo);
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
    IF NOT public.fn_ofertable_experiencia(p_titulo, p_activacion, exp.fecha_vencimiento) THEN
        RAISE SQLSTATE 'RV028' USING MESSAGE = 'La experiencia no está disponible.';
    END IF;
    IF p_beneficiarios IS NULL OR p_beneficiarios NOT BETWEEN 1 AND exp.cupo_max_grupo THEN
        RAISE SQLSTATE 'RV029' USING MESSAGE = 'La cantidad de beneficiarios queda fuera del cupo.';
    END IF;
    IF p_codigo IS NOT NULL AND (codigo = '' OR codigo IS DISTINCT FROM exp.codigo_promocional) THEN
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
CREATE FUNCTION public.fn_opciones_experiencia(
    p_tipo text, p_id text, p_licencia text,
    p_estado text, p_municipio text, p_ruta text,
    p_q text, p_page integer, p_size integer, p_desc boolean
) RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    WITH opciones AS (
        SELECT concat_ws(' · ', a.nombre_ruta, a.nombre_municipio_origen, a.nombre_estado_origen,
            a.nro_rtn, a.cod_licencia) AS etiqueta,
            jsonb_build_object('ruta', jsonb_build_object('estadoOrigen', a.nombre_estado_origen,
                'municipioOrigen', a.nombre_municipio_origen, 'nombreRuta', a.nombre_ruta),
                'guia', jsonb_build_object('nroRtn', a.nro_rtn, 'codLicencia', a.cod_licencia)) AS claves
        FROM public.acompana_ruta a
        JOIN public.ruta_fija f USING (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
        WHERE p_ruta IS NULL AND (p_tipo = 'COMERCIO_ALIADO'
            OR (p_tipo = 'GUIA_TURISTICO' AND (a.nro_rtn, a.cod_licencia) = (p_id, p_licencia)))
        UNION ALL
        SELECT DISTINCT concat_ws(' · ', h.nombre_hito, h.nombre_parroquia, h.nombre_municipio, h.nombre_estado),
            jsonb_build_object('hito', jsonb_build_object('estado', h.nombre_estado,
                'municipio', h.nombre_municipio, 'parroquia', h.nombre_parroquia, 'nombreHito', h.nombre_hito))
        FROM public.paso_itinerario p
        JOIN public.ruta_fija f USING (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
        JOIN public.hito h ON (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre_hito) =
            (p.nombre_estado_hito, p.nombre_municipio_hito, p.nombre_parroquia_hito, p.nombre_hito)
        WHERE (p.nombre_estado_origen, p.nombre_municipio_origen, p.nombre_ruta) = (p_estado, p_municipio, p_ruta)
        AND h.estado_operativo = 'disponible'
        AND (p_tipo = 'COMERCIO_ALIADO' OR (p_tipo = 'GUIA_TURISTICO' AND EXISTS (
            SELECT FROM public.acompana_ruta a
            WHERE (a.nombre_estado_origen, a.nombre_municipio_origen, a.nombre_ruta) = (p_estado, p_municipio, p_ruta)
            AND (a.nro_rtn, a.cod_licencia) = (p_id, p_licencia)
        )))
    ), filtradas AS (
        SELECT o.* FROM opciones o WHERE strpos(lower(o.etiqueta), lower(coalesce(p_q, ''))) > 0
        AND public.fn_sesion_web_activa(p_tipo::varchar, p_id::varchar, p_licencia::varchar)
    ), pagina AS (
        SELECT f.*, row_number() OVER (
            ORDER BY CASE WHEN p_desc THEN etiqueta END DESC, etiqueta, claves
        ) AS posicion
        FROM filtradas f ORDER BY posicion LIMIT p_size OFFSET (p_page::bigint * p_size)
    )
    SELECT jsonb_build_object('page', p_page, 'size', p_size, 'totalElements', (SELECT count(*) FROM filtradas),
        'items', coalesce(jsonb_agg(jsonb_build_object('etiqueta', etiqueta) || claves ORDER BY posicion), '[]'::jsonb))
    FROM pagina;
$$;
