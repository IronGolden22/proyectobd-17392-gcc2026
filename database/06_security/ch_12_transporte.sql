-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
GRANT CREATE ON SCHEMA public TO rvz_rutas_owner;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.parada_transporte, public.parada_cercana_hito TO rvz_rutas_owner;

ALTER FUNCTION public.ch_fn_parada_disponible_transbordo(text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_parada_disponible_transbordo(text) SECURITY DEFINER;
ALTER FUNCTION public.ch_fn_controlar_parada_activa() OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_desactivar_paradas_por_cierre() OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_detalle_parada(text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_listar_paradas(integer,integer,text,text,text,text,text,text,boolean) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.ch_sp_guardar_parada(public.parada_transporte,jsonb,boolean) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.ch_sp_eliminar_parada(text) OWNER TO rvz_rutas_owner;
REVOKE CREATE ON SCHEMA public FROM rvz_rutas_owner;

REVOKE EXECUTE ON FUNCTION public.ch_fn_resumen_paradas(text),public.ch_fn_detalle_parada(text),
    public.ch_fn_listar_paradas(integer,integer,text,text,text,text,text,text,boolean),
    public.ch_fn_controlar_parada_activa(),public.ch_fn_desactivar_paradas_por_cierre(),
    public.ch_fn_parada_disponible_transbordo(text) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE public.ch_sp_guardar_parada(public.parada_transporte,jsonb,boolean),
    public.ch_sp_eliminar_parada(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ch_fn_resumen_paradas(text) TO rvz_rutas_owner;
GRANT EXECUTE ON FUNCTION public.ch_fn_detalle_parada(text),
    public.ch_fn_listar_paradas(integer,integer,text,text,text,text,text,text,boolean) TO rvz_app;
GRANT EXECUTE ON PROCEDURE public.ch_sp_guardar_parada(public.parada_transporte,jsonb,boolean),
    public.ch_sp_eliminar_parada(text) TO rvz_app;
