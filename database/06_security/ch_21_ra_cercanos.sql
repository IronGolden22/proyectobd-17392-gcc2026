-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
GRANT SELECT (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, altitud_msnm)
    ON public.hito TO rvz_ra_owner;
GRANT EXECUTE ON FUNCTION public.ga_fn_calcular_distancia_3d_m(numeric,numeric,numeric,numeric,numeric,numeric)
    TO rvz_ra_owner;
ALTER FUNCTION public.ch_fn_buscar_anclajes_cercanos_3d(numeric,numeric,numeric,numeric) OWNER TO rvz_ra_owner;
REVOKE EXECUTE ON FUNCTION public.ch_fn_buscar_anclajes_cercanos_3d(numeric,numeric,numeric,numeric) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ch_fn_buscar_anclajes_cercanos_3d(numeric,numeric,numeric,numeric) TO rvz_app;
