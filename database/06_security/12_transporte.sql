GRANT CREATE ON SCHEMA public TO rvz_rutas_owner;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.parada_transporte, public.parada_cercana_hito TO rvz_rutas_owner;

ALTER FUNCTION public.fn_parada_disponible_transbordo(text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.fn_parada_disponible_transbordo(text) SECURITY DEFINER;
ALTER FUNCTION public.fn_controlar_parada_activa() OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.fn_desactivar_paradas_por_cierre() OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.fn_detalle_parada(text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.fn_listar_paradas(integer,integer,text,text,text,text,text,text,boolean) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.sp_guardar_parada(public.parada_transporte,jsonb,boolean) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.sp_eliminar_parada(text) OWNER TO rvz_rutas_owner;
REVOKE CREATE ON SCHEMA public FROM rvz_rutas_owner;

REVOKE EXECUTE ON FUNCTION public.fn_resumen_paradas(text),public.fn_detalle_parada(text),
    public.fn_listar_paradas(integer,integer,text,text,text,text,text,text,boolean),
    public.fn_controlar_parada_activa(),public.fn_desactivar_paradas_por_cierre(),
    public.fn_parada_disponible_transbordo(text) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE public.sp_guardar_parada(public.parada_transporte,jsonb,boolean),
    public.sp_eliminar_parada(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.fn_resumen_paradas(text) TO rvz_rutas_owner;
GRANT EXECUTE ON FUNCTION public.fn_detalle_parada(text),public.fn_parada_disponible_transbordo(text),
    public.fn_listar_paradas(integer,integer,text,text,text,text,text,text,boolean) TO rvz_app;
GRANT EXECUTE ON PROCEDURE public.sp_guardar_parada(public.parada_transporte,jsonb,boolean),
    public.sp_eliminar_parada(text) TO rvz_app;
