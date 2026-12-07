-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE PROCEDURE public.ch_sp_guardar_anclaje_ra(
    p_estado text, p_municipio text, p_parroquia text, p_hito text, p_codigo text,
    p_latitud numeric, p_longitud numeric, p_altitud numeric, p_azimut numeric,
    p_inclinacion numeric, p_rotacion numeric, p_radio numeric, p_escala numeric,
    p_crear boolean, p_codigo_nuevo text
)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
    -- Verifica los límites antes de que NUMERIC(p,s) redondee la entrada.
    IF NOT (p_latitud BETWEEN -90 AND 90 AND p_longitud BETWEEN -180 AND 180
            AND p_azimut BETWEEN 0 AND 360) THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Coordenadas u orientación fuera de rango';
    END IF;
    IF p_crear THEN
        INSERT INTO public.punto_anclaje_ra (
            nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, codigo_recurso_3d,
            latitud_ra, longitud_ra, altitud_suelo, azimut, inclinacion, rotacion,
            radio_activacion_m, escala_visual
        ) VALUES (
            p_estado, p_municipio, p_parroquia, p_hito, p_codigo,
            p_latitud, p_longitud, p_altitud, p_azimut, p_inclinacion, p_rotacion, p_radio, p_escala
        );
    ELSE
        UPDATE public.punto_anclaje_ra
        SET latitud_ra = p_latitud, longitud_ra = p_longitud, altitud_suelo = p_altitud,
            azimut = p_azimut, inclinacion = p_inclinacion, rotacion = p_rotacion,
            radio_activacion_m = p_radio, escala_visual = p_escala,
            codigo_recurso_3d = coalesce(p_codigo_nuevo, p_codigo)
        WHERE (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, codigo_recurso_3d)
            = (p_estado, p_municipio, p_parroquia, p_hito, p_codigo);
        IF NOT FOUND THEN
            RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'Anclaje inexistente';
        END IF;
    END IF;
END;
$$;

CREATE PROCEDURE public.ch_sp_eliminar_anclaje_ra(text, text, text, text, text)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
    DELETE FROM public.punto_anclaje_ra
    WHERE (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, codigo_recurso_3d)
        = ($1,$2,$3,$4,$5);
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'Anclaje inexistente';
    END IF;
END;
$$;
