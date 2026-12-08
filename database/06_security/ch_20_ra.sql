-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
DO $$
BEGIN
    PERFORM FROM pg_roles WHERE rolname = 'rvz_ra_owner';
    IF NOT FOUND THEN
        CREATE ROLE rvz_ra_owner NOLOGIN;
    END IF;
END;
$$;

GRANT USAGE ON SCHEMA public TO rvz_ra_owner;
GRANT SELECT ON public.ch_v_ra_anclajes, public.ch_v_ra_hitos, public.ch_v_ra_recursos TO rvz_ra_owner;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.punto_anclaje_ra TO rvz_ra_owner;

ALTER FUNCTION public.ch_fn_ra_listar(text,integer,integer,text,text,text,text,text,text,text)
    OWNER TO rvz_ra_owner;
ALTER FUNCTION public.ch_fn_ra_detalle(text,text,text,text,text) OWNER TO rvz_ra_owner;
ALTER PROCEDURE public.ch_sp_guardar_anclaje_ra(text,text,text,text,text,numeric,numeric,numeric,numeric,numeric,numeric,numeric,numeric,boolean,text)
    OWNER TO rvz_ra_owner;
ALTER PROCEDURE public.ch_sp_eliminar_anclaje_ra(text,text,text,text,text) OWNER TO rvz_ra_owner;

REVOKE ALL ON public.punto_anclaje_ra, public.recurso_3d_ra,
    public.ch_v_ra_anclajes, public.ch_v_ra_hitos, public.ch_v_ra_recursos FROM PUBLIC, rvz_app;
REVOKE EXECUTE ON FUNCTION public.ch_fn_ra_registrar_cambio() FROM PUBLIC, rvz_app;
REVOKE EXECUTE ON FUNCTION public.ch_fn_ra_listar(text,integer,integer,text,text,text,text,text,text,text),
    public.ch_fn_ra_detalle(text,text,text,text,text) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE
    public.ch_sp_guardar_anclaje_ra(text,text,text,text,text,numeric,numeric,numeric,numeric,numeric,numeric,numeric,numeric,boolean,text),
    public.ch_sp_eliminar_anclaje_ra(text,text,text,text,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ch_fn_ra_listar(text,integer,integer,text,text,text,text,text,text,text),
    public.ch_fn_ra_detalle(text,text,text,text,text) TO rvz_app;
GRANT EXECUTE ON PROCEDURE
    public.ch_sp_guardar_anclaje_ra(text,text,text,text,text,numeric,numeric,numeric,numeric,numeric,numeric,numeric,numeric,boolean,text),
    public.ch_sp_eliminar_anclaje_ra(text,text,text,text,text) TO rvz_app;
