-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
GRANT SELECT ON public.acompana_ruta, public.ruta_fija TO rvz_promociones_owner;

-- Permite otorgar solo EXECUTE al futuro rol técnico de reserva.
ALTER FUNCTION public.ch_fn_bloquear_promociones() SECURITY DEFINER;
REVOKE EXECUTE ON FUNCTION public.ch_fn_bloquear_promociones() FROM PUBLIC, rvz_app;

ALTER FUNCTION public.ch_fn_normalizar_codigo_promocional(text) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_cotizar_experiencia(text,date,integer,date,text) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_opciones_experiencia(text,text,text,text,text,text,text,integer,integer,boolean)
    OWNER TO rvz_promociones_owner;

REVOKE EXECUTE ON FUNCTION public.ch_fn_normalizar_codigo_promocional(text),
    public.ch_fn_cotizar_experiencia(text,date,integer,date,text),
    public.ch_fn_opciones_experiencia(text,text,text,text,text,text,text,integer,integer,boolean) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ch_fn_cotizar_experiencia(text,date,integer,date,text),
    public.ch_fn_opciones_experiencia(text,text,text,text,text,text,text,integer,integer,boolean) TO rvz_app;
