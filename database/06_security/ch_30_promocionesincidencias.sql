-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
DO $$
BEGIN
    PERFORM FROM pg_roles WHERE rolname = 'rvz_promociones_owner';
    IF NOT FOUND THEN
        CREATE ROLE rvz_promociones_owner NOLOGIN;
    END IF;
END $$;

GRANT USAGE ON SCHEMA public TO rvz_promociones_owner;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.experiencia_promocional,
    public.experiencia_incluye_hito TO rvz_promociones_owner;
GRANT SELECT ON public.paso_itinerario, public.autorizacion_guia_promocion TO rvz_promociones_owner;
GRANT SELECT (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, estado_operativo)
    ON public.hito TO rvz_promociones_owner;
GRANT UPDATE (estado_operativo) ON public.hito TO rvz_promociones_owner;
GRANT EXECUTE ON FUNCTION public.ch_fn_bloquear_ruta_promocional(text,text,text),
    public.ch_fn_ruta_operativa(text,text,text) TO rvz_promociones_owner;
GRANT SELECT, UPDATE (turno) ON public.control_integridad_promocion TO rvz_promociones_owner;
GRANT EXECUTE ON FUNCTION public.ch_fn_sesion_web_activa(varchar, varchar, varchar) TO rvz_promociones_owner;

REVOKE ALL ON public.autorizacion_guia_promocion, public.control_integridad_promocion FROM PUBLIC, rvz_app;
REVOKE ALL ON public.experiencia_promocional, public.experiencia_incluye_hito FROM rvz_app;

ALTER FUNCTION public.ch_fn_bloquear_promociones() OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_validar_experiencia(text,date,boolean) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_trg_bloquear_promociones() OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_trg_validar_promocion() OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_trg_normalizar_promocion() OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_puede_gestionar_experiencia(text,text,text,text,text,text) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_ofertable_experiencia(text,date,date) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_json_experiencia(public.experiencia_promocional,boolean) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_detalle_experiencia(text,text,text,text,date) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_listar_experiencias(text,text,text,integer,integer,text,text,boolean,boolean)
    OWNER TO rvz_promociones_owner;
ALTER PROCEDURE public.ch_sp_guardar_experiencia(text,text,text,boolean,text,date,date,text,numeric,
    numeric,integer,text,text,text,text,text,text,text,jsonb) OWNER TO rvz_promociones_owner;
ALTER PROCEDURE public.ch_sp_eliminar_experiencia(text,text,text,text,date) OWNER TO rvz_promociones_owner;

REVOKE EXECUTE ON FUNCTION public.ch_fn_bloquear_promociones(), public.ch_fn_validar_experiencia(text,date,boolean),
    public.ch_fn_trg_bloquear_promociones(), public.ch_fn_trg_validar_promocion(), public.ch_fn_trg_normalizar_promocion(),
    public.ch_fn_puede_gestionar_experiencia(text,text,text,text,text,text),
    public.ch_fn_ofertable_experiencia(text,date,date), public.ch_fn_json_experiencia(public.experiencia_promocional,boolean),
    public.ch_fn_detalle_experiencia(text,text,text,text,date),
    public.ch_fn_listar_experiencias(text,text,text,integer,integer,text,text,boolean,boolean) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE public.ch_sp_guardar_experiencia(text,text,text,boolean,text,date,date,text,numeric,
    numeric,integer,text,text,text,text,text,text,text,jsonb), public.ch_sp_eliminar_experiencia(text,text,text,text,date)
    FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.ch_fn_detalle_experiencia(text,text,text,text,date),
    public.ch_fn_listar_experiencias(text,text,text,integer,integer,text,text,boolean,boolean) TO rvz_app;
GRANT EXECUTE ON PROCEDURE public.ch_sp_guardar_experiencia(text,text,text,boolean,text,date,date,text,numeric,
    numeric,integer,text,text,text,text,text,text,text,jsonb), public.ch_sp_eliminar_experiencia(text,text,text,text,date)
    TO rvz_app;
