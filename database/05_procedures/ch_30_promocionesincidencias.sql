-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE PROCEDURE public.ch_sp_guardar_experiencia(
    p_tipo text, p_id text, p_licencia text, p_crear boolean,
    p_titulo text, p_fecha date, p_fin date, p_descripcion text, p_precio numeric,
    p_porcentaje numeric, p_cupo integer, p_codigo text, p_rif text,
    p_rtn text, p_cod text, p_estado text, p_municipio text, p_ruta text, p_hitos jsonb
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE anterior public.experiencia_promocional%ROWTYPE;
BEGIN
    p_titulo := public.ch_fn_recortar_clave(p_titulo);
    PERFORM public.ch_fn_bloquear_promociones();
    IF NOT p_crear THEN
        SELECT * INTO anterior FROM public.experiencia_promocional
        WHERE (titulo_experiencia, fecha_activacion) = (p_titulo, p_fecha) FOR UPDATE;
        IF NOT FOUND THEN
            RAISE SQLSTATE 'RV025' USING MESSAGE = 'La experiencia no existe.';
        END IF;
        IF anterior.rif_comercio IS DISTINCT FROM p_rif OR NOT public.ch_fn_puede_gestionar_experiencia(
            p_tipo, p_id, p_licencia, anterior.rif_comercio, anterior.nro_rtn_guia, anterior.cod_licencia_guia
        ) THEN
            RAISE SQLSTATE 'RV026' USING MESSAGE = 'El actor no puede editar la experiencia.';
        END IF;
    END IF;

    IF NOT public.ch_fn_puede_gestionar_experiencia(p_tipo, p_id, p_licencia, p_rif, p_rtn, p_cod) THEN
        RAISE SQLSTATE 'RV026' USING MESSAGE = 'El actor no tiene autorización del comercio.';
    END IF;
    IF jsonb_typeof(p_hitos) IS DISTINCT FROM 'array' THEN
        RAISE SQLSTATE 'RV001' USING MESSAGE = 'Envía una lista de hitos.';
    END IF;
    PERFORM FROM jsonb_array_elements(p_hitos) x WHERE jsonb_typeof(x) <> 'object';
    IF FOUND THEN
        RAISE SQLSTATE 'RV001' USING MESSAGE = 'Cada hito debe tener su clave territorial.';
    END IF;
    IF p_porcentaje NOT BETWEEN 0 AND 100 OR p_precio < 0 OR p_precio >= 10000000000
        OR p_precio <> round(p_precio, 2) OR p_porcentaje <> round(p_porcentaje, 2) THEN
        RAISE check_violation USING CONSTRAINT = 'chk_exp_reglas_comerciales',
            MESSAGE = 'Precio o porcentaje fuera de rango o con más de dos decimales.';
    END IF;

    IF p_crear THEN
        INSERT INTO public.experiencia_promocional (
            titulo_experiencia, fecha_activacion, fecha_vencimiento, descripcion_detallada, precio_total,
            porcentaje_descuento, cupo_max_grupo, codigo_promocional, rif_comercio, nro_rtn_guia,
            cod_licencia_guia, nombre_estado_origen, nombre_municipio_origen, nombre_ruta
        ) VALUES (p_titulo, p_fecha, p_fin, p_descripcion, p_precio, p_porcentaje, p_cupo, p_codigo,
            p_rif, p_rtn, p_cod, p_estado, p_municipio, p_ruta);
    ELSE
        UPDATE public.experiencia_promocional SET
            fecha_vencimiento = p_fin, descripcion_detallada = p_descripcion, precio_total = p_precio,
            porcentaje_descuento = p_porcentaje, cupo_max_grupo = p_cupo, codigo_promocional = p_codigo,
            nro_rtn_guia = p_rtn, cod_licencia_guia = p_cod, nombre_estado_origen = p_estado,
            nombre_municipio_origen = p_municipio, nombre_ruta = p_ruta
        WHERE (titulo_experiencia, fecha_activacion) = (p_titulo, p_fecha);
        DELETE FROM public.experiencia_incluye_hito
        WHERE (titulo_experiencia, fecha_activacion) = (p_titulo, p_fecha);
    END IF;

    INSERT INTO public.experiencia_incluye_hito (
        titulo_experiencia, fecha_activacion, nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito
    )
    SELECT p_titulo, p_fecha, h.estado, h.municipio, h.parroquia, h."nombreHito"
    FROM jsonb_to_recordset(p_hitos) AS h(estado text, municipio text, parroquia text, "nombreHito" text);
END $$;

CREATE OR REPLACE PROCEDURE public.ch_sp_eliminar_experiencia(
    p_tipo text, p_id text, p_licencia text, p_titulo text, p_fecha date
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE exp public.experiencia_promocional%ROWTYPE;
BEGIN
    p_titulo := public.ch_fn_recortar_clave(p_titulo);
    PERFORM public.ch_fn_bloquear_promociones();
    SELECT * INTO exp FROM public.experiencia_promocional
    WHERE (titulo_experiencia, fecha_activacion) = (p_titulo, p_fecha) FOR UPDATE;
    IF NOT FOUND THEN
        RAISE SQLSTATE 'RV025' USING MESSAGE = 'La experiencia no existe.';
    END IF;
    IF NOT public.ch_fn_puede_gestionar_experiencia(p_tipo, p_id, p_licencia, exp.rif_comercio,
        exp.nro_rtn_guia, exp.cod_licencia_guia) THEN
        RAISE SQLSTATE 'RV026' USING MESSAGE = 'El actor no puede eliminar la experiencia.';
    END IF;
    DELETE FROM public.experiencia_promocional WHERE (titulo_experiencia, fecha_activacion) = (p_titulo, p_fecha);
END $$;
