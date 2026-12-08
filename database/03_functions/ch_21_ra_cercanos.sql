-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_buscar_anclajes_cercanos_3d(
    p_latitud numeric, p_longitud numeric, p_altitud_msnm numeric, p_radio_max_m numeric
)
RETURNS TABLE (
    estado varchar, municipio varchar, parroquia varchar, nombre_hito varchar,
    codigo_recurso_3d varchar, nombre_recurso varchar, tipo_medio text, url text,
    latitud numeric, longitud numeric, altitud_suelo_m numeric, altitud_msnm numeric,
    azimut numeric, inclinacion numeric, rotacion numeric, escala_visual numeric,
    radio_activacion_m numeric, distancia_3d_m numeric
)
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    m record;
BEGIN
    -- La envolvente vertical cubre el rango representable del hito más la altura relativa.
    IF (p_latitud BETWEEN -90 AND 90 AND p_longitud BETWEEN -180 AND 180
        AND p_altitud_msnm BETWEEN -1010000 AND 1010000
        AND p_radio_max_m > 0 AND p_radio_max_m < 'Infinity'::numeric) IS NOT TRUE THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Posición o radio de consulta inválidos';
    END IF;

    FOR m IN
        SELECT a.*, h.altitud_msnm + a."altitudSueloM" AS altura_absoluta,
               public.ga_fn_calcular_distancia_3d_m(
                   p_latitud, p_longitud, p_altitud_msnm,
                   a.latitud, a.longitud, h.altitud_msnm + a."altitudSueloM"
               ) AS distancia
        FROM public.ch_v_ra_anclajes a
        JOIN public.hito h
          ON (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre_hito)
           = (a.estado, a.municipio, a.parroquia, a."nombreHito")
        -- La separación vertical es una cota inferior de la distancia 3D.
        WHERE round(abs(p_altitud_msnm - (h.altitud_msnm + a."altitudSueloM")), 2)
             <= least(p_radio_max_m, a."radioActivacionM")
        ORDER BY distancia, a.estado, a.municipio, a.parroquia, a."nombreHito", a."codigoRecurso3d"
    LOOP
        IF m.distancia <= least(p_radio_max_m, m."radioActivacionM") THEN
            RETURN QUERY SELECT m.estado, m.municipio, m.parroquia, m."nombreHito", m."codigoRecurso3d",
           m."nombreRecurso", m."tipoMedio", m.url,
           m.latitud, m.longitud, m."altitudSueloM", m.altura_absoluta,
           m.azimut, m.inclinacion, m.rotacion, m."escalaVisual", m."radioActivacionM", m.distancia;
        END IF;
    END LOOP;
END;
$$;
