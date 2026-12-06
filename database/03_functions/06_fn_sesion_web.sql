-- Adaptadores de autenticación del login técnico web.
CREATE FUNCTION public.fn_iniciar_sesion_web(
    p_id varchar, p_contrasena text, p_licencia varchar
) RETURNS TABLE (tipo_actor varchar, nombre_mostrar varchar)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $$
    SELECT a.tipo_actor, a.nombre_mostrar
    FROM public.fn_autenticar_usuario(p_id, p_contrasena, p_licencia) a
    WHERE a.autenticado
$$;

CREATE FUNCTION public.fn_sesion_web_activa(p_tipo varchar, p_id varchar, p_licencia varchar)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $$
    SELECT CASE p_tipo
        WHEN 'VISITANTE' THEN EXISTS (
            SELECT FROM public.visitante WHERE cedula_pasaporte = p_id AND estado_cuenta = 'activa')
        WHEN 'GUIA_TURISTICO' THEN EXISTS (
            SELECT FROM public.guia_turistico WHERE nro_rtn = p_id AND cod_licencia = p_licencia
            AND estado_cuenta = 'activa')
        WHEN 'COMERCIO_ALIADO' THEN EXISTS (
            SELECT FROM public.comercio_aliado WHERE rif = p_id AND estado_cuenta = 'activa')
        WHEN 'ENTE_PUBLICO' THEN EXISTS (
            SELECT FROM public.ente_publico WHERE rif_gubernamental = p_id AND estado_cuenta = 'activa')
        ELSE false
    END
$$;
