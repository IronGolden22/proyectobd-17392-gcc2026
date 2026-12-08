-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Adaptadores de autenticación del login técnico web.
CREATE OR REPLACE FUNCTION public.ch_fn_iniciar_sesion_web(
    p_id varchar, p_contrasena text, p_licencia varchar
) RETURNS TABLE (tipo_actor varchar, nombre_mostrar varchar)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $$
    SELECT a.tipo_actor, a.nombre_mostrar
    FROM public.ga_fn_autenticar_usuario(p_id, p_contrasena, p_licencia) a
    WHERE a.autenticado
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_sesion_web_activa(p_tipo varchar, p_id varchar, p_licencia varchar)
RETURNS boolean
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $$
BEGIN
    CASE p_tipo
        WHEN 'VISITANTE' THEN
            PERFORM FROM public.visitante WHERE cedula_pasaporte = p_id AND estado_cuenta = 'activa';
        WHEN 'GUIA_TURISTICO' THEN
            PERFORM FROM public.guia_turistico WHERE nro_rtn = p_id AND cod_licencia = p_licencia
                AND estado_cuenta = 'activa';
        WHEN 'COMERCIO_ALIADO' THEN
            PERFORM FROM public.comercio_aliado WHERE rif = p_id AND estado_cuenta = 'activa';
        WHEN 'ENTE_PUBLICO' THEN
            PERFORM FROM public.ente_publico WHERE rif_gubernamental = p_id AND estado_cuenta = 'activa';
        ELSE RETURN false;
    END CASE;
    RETURN FOUND;
END;
$$;
