DO $$
BEGIN
    PERFORM FROM pg_roles WHERE rolname = 'rvz_rutas_owner';
    IF NOT FOUND THEN
        CREATE ROLE rvz_rutas_owner NOLOGIN;
    END IF;
END
$$;

GRANT USAGE, CREATE ON SCHEMA public TO rvz_rutas_owner;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.via, public.modo_recorrido_via TO rvz_rutas_owner;
GRANT SELECT (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, latitud, longitud,
    altitud_msnm, estado_operativo) ON public.hito TO rvz_rutas_owner;
GRANT SELECT (codigo_terminal, nombre_descriptivo, codigo_via, latitud_parada, longitud_parada, altitud_parada,
    estado_disponib) ON public.parada_transporte TO rvz_rutas_owner;
GRANT EXECUTE ON FUNCTION public.fn_calcular_distancia_3d_m(numeric,numeric,numeric,numeric,numeric,numeric)
    TO rvz_rutas_owner;

ALTER FUNCTION public.fn_detalle_via(text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.fn_estimar_trayecto_3d(jsonb,text) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.sp_guardar_via(text,text,text,text,numeric,text,jsonb,boolean) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.sp_eliminar_via(text) OWNER TO rvz_rutas_owner;

REVOKE EXECUTE ON FUNCTION public.fn_normalizar_via(), public.fn_detalle_via(text),
    public.fn_listar_vias(integer,integer,text,text,text,text,text,text),
    public.fn_estimar_trayecto_3d(jsonb,text) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE public.sp_guardar_via(text,text,text,text,numeric,text,jsonb,boolean),
    public.sp_eliminar_via(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.fn_detalle_via(text),
    public.fn_listar_vias(integer,integer,text,text,text,text,text,text),
    public.fn_estimar_trayecto_3d(jsonb,text) TO rvz_app;
GRANT EXECUTE ON PROCEDURE public.sp_guardar_via(text,text,text,text,numeric,text,jsonb,boolean),
    public.sp_eliminar_via(text) TO rvz_app;

ALTER FUNCTION public.fn_listar_puntos_estimacion(integer,integer,text,boolean) OWNER TO rvz_rutas_owner;
REVOKE EXECUTE ON FUNCTION public.fn_listar_puntos_estimacion(integer,integer,text,boolean) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.fn_listar_puntos_estimacion(integer,integer,text,boolean) TO rvz_app;

REVOKE CREATE ON SCHEMA public FROM rvz_rutas_owner;

REVOKE EXECUTE ON FUNCTION public.fn_parada_disponible_transbordo(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.fn_parada_disponible_transbordo(text) TO rvz_rutas_owner;
