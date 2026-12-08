-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_resumen_paradas(p_codigo text)
RETURNS TABLE ("codigoTerminal" varchar, "nombreDescriptivo" varchar, "modalidadTransporte" varchar,
    "tarifaBasicaBs" numeric, "nivelAccesibilidad" varchar, "latitud" numeric, "longitud" numeric,
    "altitudMsnm" numeric, "horaApertura" time, "horaCierre" time, "estadoDisponibilidad" varchar,
    "frecuenciaPasoMin" numeric, "capacidadMaxEspera" integer, "tieneTecho" boolean,
    "iluminacionNocturna" boolean, "tieneTaquilla" boolean, "vigilanciaPermanente" boolean,
    "estacionamientoTransferencia" boolean, "codigoVia" varchar, "disponibleTransbordo" boolean)
LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT p.codigo_terminal, p.nombre_descriptivo, p.modalidad_transp, p.tarifa_basica_bs,
        p.nivel_accesibilidad, p.latitud_parada, p.longitud_parada, p.altitud_parada, p.hora_apertura,
        p.hora_cierre, p.estado_disponib, p.frecuencia_paso_min, p.capacidad_max_espera,
        p.tiene_techo, p.iluminacion_nocturna, p.tiene_taquilla, p.vigilancia_permanente,
        p.estacionamiento_transferencia, p.codigo_via, public.ch_fn_parada_disponible_transbordo(p.codigo_terminal)
    FROM public.parada_transporte p
    WHERE p_codigo IS NULL OR p.codigo_terminal = p_codigo;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_detalle_parada(p_codigo text)
RETURNS TABLE (resultado jsonb)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    SELECT to_jsonb(p) || jsonb_build_object('tarifaBasicaBs', p."tarifaBasicaBs"::text,
        'cercanias', coalesce(jsonb_agg(jsonb_build_object(
            'hito', jsonb_build_object('estado', c.nombre_estado, 'municipio', c.nombre_municipio,
                'parroquia', c.nombre_parroquia, 'nombreHito', c.nombre_hito),
            'distanciaMetros', c.distancia_metros
        ) ORDER BY c.nombre_estado, c.nombre_municipio, c.nombre_parroquia, c.nombre_hito)
        FILTER (WHERE c.codigo_terminal IS NOT NULL), '[]'::jsonb))
    FROM public.ch_fn_resumen_paradas(p_codigo) p
    LEFT JOIN public.parada_cercana_hito c ON c.codigo_terminal = p."codigoTerminal"
    GROUP BY to_jsonb(p), p."tarifaBasicaBs";
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_listar_paradas(p_page integer, p_size integer, p_q text,
    p_columna text, p_sentido text, p_modalidad text, p_accesibilidad text,
    p_equipamiento text, p_disponible boolean)
RETURNS TABLE (resultado jsonb)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    consulta text := $filtro$
        FROM public.ch_fn_resumen_paradas(NULL) p
        WHERE ($1 IS NULL OR strpos(lower(concat_ws(' ', "codigoTerminal","nombreDescriptivo",
            "modalidadTransporte","nivelAccesibilidad","codigoVia","estadoDisponibilidad")), lower($1)) > 0)
            AND ($4 IS NULL OR "modalidadTransporte" = $4)
            AND ($5 IS NULL OR strpos(lower("nivelAccesibilidad"), lower($5)) > 0)
            AND ($6 IS NULL OR (to_jsonb(p)->>$6)::boolean)
            AND ($7 IS NULL OR "disponibleTransbordo" = $7)
    $filtro$;
    total bigint;
    fila jsonb;
    items jsonb := '[]';
BEGIN
    IF p_page IS NULL OR p_page < 0 OR p_size IS NULL OR p_size NOT BETWEEN 1 AND 100
        OR p_columna IS NULL OR p_columna NOT IN ('codigoTerminal','nombreDescriptivo','modalidadTransporte',
            'tarifaBasicaBs','nivelAccesibilidad','latitud','longitud','altitudMsnm','horaApertura','horaCierre',
            'estadoDisponibilidad','frecuenciaPasoMin','capacidadMaxEspera','tieneTecho','iluminacionNocturna',
            'tieneTaquilla','vigilanciaPermanente','estacionamientoTransferencia','codigoVia','disponibleTransbordo')
        OR p_sentido IS NULL OR p_sentido NOT IN ('asc','desc')
        OR (p_equipamiento IS NOT NULL AND p_equipamiento NOT IN ('tieneTecho','iluminacionNocturna',
            'tieneTaquilla','vigilanciaPermanente','estacionamientoTransferencia')) THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Paginación, orden o equipamiento inválido';
    END IF;
    EXECUTE 'SELECT count(*) ' || consulta
        INTO total USING p_q,p_size,p_page,p_modalidad,p_accesibilidad,p_equipamiento,p_disponible;
    FOR fila IN EXECUTE format(
        $pagina$SELECT to_jsonb(p) || jsonb_build_object('tarifaBasicaBs', p."tarifaBasicaBs"::text) $pagina$ || consulta ||
        ' ORDER BY %I %s, "codigoTerminal" LIMIT $2 OFFSET ($3::bigint * $2)',
        p_columna, p_sentido) USING p_q,p_size,p_page,p_modalidad,p_accesibilidad,p_equipamiento,p_disponible
    LOOP
        items := items || jsonb_build_array(fila);
    END LOOP;
    RETURN QUERY SELECT jsonb_build_object('page', p_page, 'size', p_size,
        'totalElements', total, 'items', items);
END;
$$;
