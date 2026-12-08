-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- RE-08: una parada se ofrece si está activa y su vía adyacente habilitada.
CREATE OR REPLACE FUNCTION public.ch_fn_parada_disponible_transbordo(p_codigo text)
RETURNS boolean LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT count(*) > 0 FROM public.parada_transporte p
        JOIN public.via v ON v.codigo_via = p.codigo_via
        WHERE p.codigo_terminal = p_codigo AND p.estado_disponib = 'activa' AND v.estado_via = 'habilitada';
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_detalle_via(p_codigo text)
RETURNS TABLE (
    "codigoVia" varchar, "nombreVia" varchar, "tipoVia" varchar,
    "condicionTerreno" varchar, "desnivelPendiente3d" numeric, "estadoVia" varchar, modos text[]
)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog
AS $$
    SELECT v.codigo_via, v.nombre_via, v.tipo_via, v.condicion_terreno,
           v.desnivel_pendiente_3d, v.estado_via,
           coalesce(array_agg(m.modos_recorrido::text ORDER BY m.modos_recorrido)
               FILTER (WHERE m.codigo_via IS NOT NULL), ARRAY[]::text[])
    FROM public.via v LEFT JOIN public.modo_recorrido_via m USING (codigo_via)
    WHERE p_codigo IS NULL OR v.codigo_via = p_codigo
    GROUP BY v.codigo_via;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_listar_vias(
    p_page integer, p_size integer, p_q text, p_columna text, p_sentido text,
    p_tipo text, p_estado text, p_modo text
)
RETURNS TABLE (resultado jsonb)
LANGUAGE plpgsql STABLE
SET search_path = pg_catalog
AS $$
DECLARE
    consulta text := $filtro$
        FROM public.ch_fn_detalle_via(NULL) v
        WHERE ($1 IS NULL OR strpos(lower(concat_ws(' ', "codigoVia", "nombreVia",
            "tipoVia", "condicionTerreno", "estadoVia", modos::text)), lower($1)) > 0)
            AND ($4 IS NULL OR "tipoVia" = $4) AND ($5 IS NULL OR "estadoVia" = $5)
            AND ($6 IS NULL OR $6 = ANY(modos))
    $filtro$;
    total bigint;
    fila jsonb;
    items jsonb := '[]';
BEGIN
    IF p_page IS NULL OR p_page < 0 OR p_size IS NULL OR p_size NOT BETWEEN 1 AND 100
        OR p_columna IS NULL OR p_columna NOT IN ('codigoVia','nombreVia','tipoVia',
            'condicionTerreno','desnivelPendiente3d','estadoVia','modos')
        OR p_sentido IS NULL OR p_sentido NOT IN ('asc','desc') THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Paginación u orden inválido';
    END IF;
    EXECUTE 'SELECT count(*) ' || consulta
        INTO total USING p_q, p_size, p_page, p_tipo, p_estado, p_modo;
    FOR fila IN EXECUTE format(
        $pagina$SELECT to_jsonb(v) $pagina$ || consulta ||
        ' ORDER BY %I %s, "codigoVia" LIMIT $2 OFFSET ($3::bigint * $2)',
        p_columna, p_sentido) USING p_q, p_size, p_page, p_tipo, p_estado, p_modo
    LOOP
        items := items || jsonb_build_array(fila);
    END LOOP;
    RETURN QUERY SELECT jsonb_build_object('page', p_page, 'size', p_size,
        'totalElements', total, 'items', items);
END;
$$;

-- La vía del paso de destino se declara en el itinerario. El esquema no puede
-- certificar que sus extremos correspondan a los dos puntos seleccionados.
CREATE OR REPLACE FUNCTION public.ch_fn_estimar_trayecto_3d(p_pasos jsonb, p_modo text)
RETURNS TABLE (resultado jsonb)
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    velocidad_m_min numeric;
    paso record;
    punto record;
    anterior_lat numeric;
    anterior_lon numeric;
    anterior_alt numeric;
    anterior_problema text;
    horizontal numeric;
    diferencia numeric;
    distancia numeric;
    minutos numeric;
    marcha numeric := 0;
    estancia numeric := 0;
    esperado integer := 1;
    segmentos jsonb := '[]';
BEGIN
    velocidad_m_min := CASE p_modo WHEN 'a pie' THEN 75 WHEN 'bicicleta' THEN 250
        WHEN 'transporte publico' THEN 400 WHEN 'vehiculo adaptado' THEN 300 END;
    IF velocidad_m_min IS NULL OR jsonb_typeof(p_pasos) IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Modo o lista de pasos inválidos';
    END IF;
    IF jsonb_array_length(p_pasos) NOT BETWEEN 2 AND 100 THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Se requieren de 2 a 100 pasos';
    END IF;

    FOR paso IN SELECT * FROM jsonb_to_recordset(p_pasos) AS entrada(
        orden integer, "codigoVia" text, "codigoTerminal" text, hito jsonb, "tiempoEstanciaMin" numeric
    ) ORDER BY orden LOOP
        IF paso.orden IS DISTINCT FROM esperado OR paso."codigoVia" IS NULL
            OR paso."tiempoEstanciaMin" IS NULL OR paso."tiempoEstanciaMin" NOT BETWEEN 0 AND 9999.99
            OR (paso.hito IS NULL AND paso."codigoTerminal" IS NULL)
            OR (paso.hito IS NOT NULL AND (jsonb_typeof(paso.hito) <> 'object'
                OR nullif(btrim(paso.hito->>'estado'), '') IS NULL
                OR nullif(btrim(paso.hito->>'municipio'), '') IS NULL
                OR nullif(btrim(paso.hito->>'parroquia'), '') IS NULL
                OR nullif(btrim(paso.hito->>'nombreHito'), '') IS NULL)) THEN
            RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Paso inválido o secuencia incompleta';
        END IF;

        SELECT coalesce(h.latitud, t.latitud_parada) AS lat,
               coalesce(h.longitud, t.longitud_parada) AS lon,
               coalesce(h.altitud_msnm, t.altitud_parada) AS alt,
               CASE
                   WHEN v.codigo_via IS NULL THEN 'VIA_INEXISTENTE'
                   WHEN v.estado_via <> 'habilitada' THEN 'VIA_CERRADA'
                   WHEN m.codigo_via IS NULL THEN 'MODO_INCOMPATIBLE'
                   WHEN paso.hito IS NOT NULL AND h.nombre_hito IS NULL THEN 'HITO_INEXISTENTE'
                   WHEN paso."codigoTerminal" IS NOT NULL AND t.codigo_terminal IS NULL THEN 'PARADA_INEXISTENTE'
                   WHEN h.estado_operativo <> 'disponible' THEN 'HITO_INDISPONIBLE'
                   WHEN t.codigo_terminal IS NOT NULL AND NOT public.ch_fn_parada_disponible_transbordo(t.codigo_terminal)
                       THEN 'PARADA_INDISPONIBLE'
               END AS problema
        INTO punto
        FROM (VALUES (1)) AS origen
        LEFT JOIN public.via v ON v.codigo_via = paso."codigoVia"
        LEFT JOIN public.modo_recorrido_via m ON m.codigo_via = v.codigo_via AND m.modos_recorrido = p_modo
        LEFT JOIN public.hito h ON (h.nombre_estado,h.nombre_municipio,h.nombre_parroquia,h.nombre_hito)
            = (paso.hito->>'estado',paso.hito->>'municipio',paso.hito->>'parroquia',paso.hito->>'nombreHito')
        LEFT JOIN public.parada_transporte t ON t.codigo_terminal = paso."codigoTerminal";

        estancia := estancia + paso."tiempoEstanciaMin";
        IF esperado > 1 THEN
            horizontal := public.ga_fn_calcular_distancia_3d_m(anterior_lat, anterior_lon, 0, punto.lat, punto.lon, 0);
            diferencia := punto.alt - anterior_alt;
            distancia := public.ga_fn_calcular_distancia_3d_m(anterior_lat, anterior_lon, anterior_alt,
                punto.lat, punto.lon, punto.alt);
            minutos := CASE WHEN anterior_problema IS NULL AND punto.problema IS NULL
                THEN round(distancia / velocidad_m_min, 2) END;
            marcha := marcha + minutos;
            segmentos := segmentos || jsonb_build_array(jsonb_build_object(
                'desdeOrden', esperado - 1, 'hastaOrden', esperado, 'codigoVia', paso."codigoVia",
                'distanciaHorizontalM', horizontal, 'diferenciaAltitudM', diferencia,
                'distancia3dM', distancia, 'minutosMarcha', minutos,
                'conexionVerificada', false, 'estadoOrigen', anterior_problema,
                'estadoDestino', punto.problema));
        END IF;
        anterior_lat := punto.lat;
        anterior_lon := punto.lon;
        anterior_alt := punto.alt;
        anterior_problema := punto.problema;
        esperado := esperado + 1;
    END LOOP;

    RETURN QUERY SELECT jsonb_build_object('segmentos', segmentos, 'minutosMarcha', marcha,
        'minutosEstancia', estancia, 'minutosTotal', marcha + estancia);
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_listar_puntos_estimacion(p_page integer, p_size integer, p_q text, p_desc boolean)
RETURNS TABLE (resultado jsonb)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog
AS $$
    WITH puntos AS (
        SELECT h.nombre_hito AS nombre, concat_ws(' / ', h.nombre_estado, h.nombre_municipio,
            h.nombre_parroquia, h.nombre_hito) AS clave,
            jsonb_build_object('estado', h.nombre_estado, 'municipio', h.nombre_municipio,
                'parroquia', h.nombre_parroquia, 'nombreHito', h.nombre_hito) AS hito,
            NULL::varchar AS "codigoTerminal"
        FROM public.hito h
        UNION ALL
        SELECT t.nombre_descriptivo, t.codigo_terminal, NULL, t.codigo_terminal
        FROM public.parada_transporte t
        WHERE public.ch_fn_parada_disponible_transbordo(t.codigo_terminal)
    ), filtrados AS (
        SELECT *, row_number() OVER (ORDER BY
            CASE WHEN p_desc THEN nombre END DESC, CASE WHEN NOT p_desc THEN nombre END,
            "codigoTerminal" NULLS FIRST, clave, hito) AS posicion
        FROM puntos
        WHERE p_q IS NULL OR strpos(lower(nombre || ' ' || clave), lower(p_q)) > 0
    )
    SELECT jsonb_build_object('items', coalesce(
        jsonb_agg(to_jsonb(f) - 'posicion' ORDER BY posicion) FILTER (
            WHERE posicion > p_page::bigint * p_size AND posicion <= (p_page::bigint + 1) * p_size),
        '[]'::jsonb), 'page', p_page, 'size', p_size, 'totalElements', count(*))
    FROM filtrados f
    HAVING p_page >= 0 AND p_size BETWEEN 1 AND 100 AND p_desc IS NOT NULL;
$$;
