-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE PROCEDURE public.ch_sp_registrar_incidencia(
    IN p_tipo text, IN p_id text, IN p_licencia text,
    IN p_deteccion timestamptz, IN p_resolucion timestamptz, IN p_descripcion text, IN p_severidad text,
    IN p_via text, IN p_estado_hito text, IN p_municipio_hito text, IN p_parroquia_hito text, IN p_nombre_hito text,
    OUT p_folio integer
) LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    IF NOT public.ch_fn_actor_incidencia_activo(p_tipo, p_id, p_licencia) THEN
        RAISE SQLSTATE 'RV032' USING MESSAGE = 'Se requiere un visitante o un guía con cuenta activa.';
    END IF;
    IF p_resolucion < p_deteccion THEN
        RAISE check_violation USING CONSTRAINT = 'chk_incidencia_dominio',
            MESSAGE = 'La resolución estimada debe ser igual o posterior a la detección.';
    END IF;
    INSERT INTO public.reporte_incidencia (
        fecha_hora_deteccion, fecha_est_resolucion, narrativa_evento, nivel_severidad, estado_reporte,
        cedula_pasaporte_reporta, nro_rtn_reporta, cod_licencia_reporta,
        codigo_via_afectada, nombre_estado_hito, nombre_municipio_hito, nombre_parroquia_hito, nombre_hito_afectado
    ) VALUES (
        p_deteccion AT TIME ZONE 'America/Caracas', p_resolucion AT TIME ZONE 'America/Caracas',
        btrim(p_descripcion), p_severidad, 'preliminar',
        CASE WHEN p_tipo = 'VISITANTE' THEN p_id END,
        CASE WHEN p_tipo = 'GUIA_TURISTICO' THEN p_id END,
        CASE WHEN p_tipo = 'GUIA_TURISTICO' THEN p_licencia END,
        p_via, p_estado_hito, p_municipio_hito, p_parroquia_hito, p_nombre_hito
    ) RETURNING nro_reporte INTO p_folio;
END $$;
