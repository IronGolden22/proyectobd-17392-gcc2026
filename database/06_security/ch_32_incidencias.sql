-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
DO $$
BEGIN
    PERFORM FROM pg_roles WHERE rolname = 'rvz_incidencias_owner';
    IF NOT FOUND THEN
        CREATE ROLE rvz_incidencias_owner NOLOGIN;
    END IF;
END $$;

GRANT USAGE ON SCHEMA public TO rvz_incidencias_owner;
GRANT SELECT, INSERT ON public.reporte_incidencia TO rvz_incidencias_owner;
GRANT USAGE ON SEQUENCE public.reporte_incidencia_nro_reporte_seq TO rvz_incidencias_owner;
GRANT SELECT (codigo_via, nombre_via) ON public.via TO rvz_incidencias_owner;
GRANT SELECT (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito) ON public.hito TO rvz_incidencias_owner;
GRANT EXECUTE ON FUNCTION public.ch_fn_sesion_web_activa(varchar,varchar,varchar) TO rvz_incidencias_owner;

REVOKE ALL ON public.reporte_incidencia FROM PUBLIC, rvz_app, rol_visitante, rol_guia_turistico;
REVOKE ALL ON SEQUENCE public.reporte_incidencia_nro_reporte_seq FROM PUBLIC, rvz_app, rol_visitante, rol_guia_turistico;

ALTER FUNCTION public.ch_fn_actor_incidencia_activo(text,text,text) OWNER TO rvz_incidencias_owner;
ALTER FUNCTION public.ch_fn_json_incidencia(public.reporte_incidencia) OWNER TO rvz_incidencias_owner;
ALTER FUNCTION public.ch_fn_detalle_incidencia_propia(text,text,text,integer) OWNER TO rvz_incidencias_owner;
ALTER FUNCTION public.ch_fn_listar_incidencias_propias(text,text,text,integer,integer,text,text,boolean)
    OWNER TO rvz_incidencias_owner;
ALTER FUNCTION public.ch_fn_ubicaciones_incidencia(text,text,text,text,integer,integer,text,boolean)
    OWNER TO rvz_incidencias_owner;
ALTER PROCEDURE public.ch_sp_registrar_incidencia(text,text,text,timestamptz,timestamptz,text,text,text,text,text,text,text)
    OWNER TO rvz_incidencias_owner;

REVOKE EXECUTE ON FUNCTION public.ch_fn_actor_incidencia_activo(text,text,text),
    public.ch_fn_json_incidencia(public.reporte_incidencia), public.ch_fn_detalle_incidencia_propia(text,text,text,integer),
    public.ch_fn_listar_incidencias_propias(text,text,text,integer,integer,text,text,boolean),
    public.ch_fn_ubicaciones_incidencia(text,text,text,text,integer,integer,text,boolean) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE public.ch_sp_registrar_incidencia(text,text,text,timestamptz,timestamptz,text,text,text,text,text,text,text)
    FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.ch_fn_detalle_incidencia_propia(text,text,text,integer),
    public.ch_fn_listar_incidencias_propias(text,text,text,integer,integer,text,text,boolean),
    public.ch_fn_ubicaciones_incidencia(text,text,text,text,integer,integer,text,boolean) TO rvz_app;
GRANT EXECUTE ON PROCEDURE public.ch_sp_registrar_incidencia(text,text,text,timestamptz,timestamptz,text,text,text,text,text,text,text)
    TO rvz_app;
