GRANT SELECT ON public.acompana_ruta, public.ruta_fija TO rvz_promociones_owner;

-- Permite otorgar solo EXECUTE al futuro rol técnico de reserva.
ALTER FUNCTION public.fn_bloquear_promociones() SECURITY DEFINER;
REVOKE EXECUTE ON FUNCTION public.fn_bloquear_promociones() FROM PUBLIC, rvz_app;

ALTER FUNCTION public.fn_normalizar_codigo_promocional(text) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.fn_cotizar_experiencia(text,date,integer,date,text) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.fn_opciones_experiencia(text,text,text,text,text,text,text,integer,integer,boolean)
    OWNER TO rvz_promociones_owner;

REVOKE EXECUTE ON FUNCTION public.fn_normalizar_codigo_promocional(text),
    public.fn_cotizar_experiencia(text,date,integer,date,text),
    public.fn_opciones_experiencia(text,text,text,text,text,text,text,integer,integer,boolean) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.fn_cotizar_experiencia(text,date,integer,date,text),
    public.fn_opciones_experiencia(text,text,text,text,text,text,text,integer,integer,boolean) TO rvz_app;
