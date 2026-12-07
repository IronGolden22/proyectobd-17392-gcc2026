-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
GRANT CREATE ON SCHEMA public TO rvz_rutas_owner;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.ruta_turistica, public.ruta_fija,
    public.ruta_dinamica,public.paso_itinerario TO rvz_rutas_owner;
GRANT SELECT ON public.municipio TO rvz_rutas_owner;
GRANT SELECT (nombre_estado_origen,nombre_municipio_origen,nombre_ruta)
    ON public.acompana_ruta TO rvz_rutas_owner;
GRANT SELECT (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,cedula_pasaporte,
    fecha_hora_inicio,fecha_hora_fin,completado) ON public.recorrido_realizado TO rvz_rutas_owner;
-- FOR SHARE requiere UPDATE sobre alguna columna de la relación.
GRANT UPDATE (estado_operativo) ON public.hito TO rvz_rutas_owner;
GRANT UPDATE (estado_disponib) ON public.parada_transporte TO rvz_rutas_owner;

ALTER FUNCTION public.ch_fn_controlar_agregado_ruta() OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_listar_rutas(text,text,integer,integer,text,text,text,text,text,text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_detalle_ruta(text,text,text,text,text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_historial_ruta(text,text,text,text,integer,integer,text,text,text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_listar_origenes_ruta(integer,integer,text,boolean) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.ch_sp_guardar_ruta_fija(text,text,text,numeric,time,text,text,date,text,jsonb,boolean) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.ch_sp_guardar_ruta_dinamica(text,text,text,numeric,time,text,text,text,text,jsonb,boolean) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.ch_sp_eliminar_ruta(text,text,text,text,text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_bloquear_ruta_promocional(text,text,text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_ruta_operativa(text,text,text) OWNER TO rvz_rutas_owner;
REVOKE EXECUTE ON FUNCTION public.ch_fn_bloquear_ruta_promocional(text,text,text),
    public.ch_fn_ruta_operativa(text,text,text) FROM PUBLIC;
REVOKE CREATE ON SCHEMA public FROM rvz_rutas_owner;

REVOKE EXECUTE ON FUNCTION public.ch_fn_estado_paso_ruta(public.paso_itinerario,text),
    public.ch_fn_validar_paso_ruta(public.paso_itinerario,text),public.ch_fn_validar_estructura_ruta(text,text,text),
    public.ch_fn_ruta_autorizar(text,text,text,text,text,boolean),public.ch_fn_resumen_rutas(text,text),
    public.ch_fn_serializar_hijo_ruta(),public.ch_fn_controlar_agregado_ruta(),
    public.ch_fn_listar_rutas(text,text,integer,integer,text,text,text,text,text,text),
    public.ch_fn_detalle_ruta(text,text,text,text,text),public.ch_fn_historial_ruta(text,text,text,text,integer,integer,text,text,text),
    public.ch_fn_listar_origenes_ruta(integer,integer,text,boolean) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE public.ch_sp_reemplazar_pasos_ruta(text,text,text,jsonb),
    public.ch_sp_guardar_cabecera_ruta(text,text,text,numeric,time,text,text,boolean),
    public.ch_sp_guardar_ruta_fija(text,text,text,numeric,time,text,text,date,text,jsonb,boolean),
    public.ch_sp_guardar_ruta_dinamica(text,text,text,numeric,time,text,text,text,text,jsonb,boolean),
    public.ch_sp_eliminar_ruta(text,text,text,text,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ch_fn_estado_paso_ruta(public.paso_itinerario,text),
    public.ch_fn_validar_paso_ruta(public.paso_itinerario,text),public.ch_fn_validar_estructura_ruta(text,text,text),
    public.ch_fn_ruta_autorizar(text,text,text,text,text,boolean),public.ch_fn_resumen_rutas(text,text),
    public.ch_fn_serializar_hijo_ruta() TO rvz_rutas_owner;
GRANT EXECUTE ON PROCEDURE public.ch_sp_reemplazar_pasos_ruta(text,text,text,jsonb),
    public.ch_sp_guardar_cabecera_ruta(text,text,text,numeric,time,text,text,boolean) TO rvz_rutas_owner;
GRANT EXECUTE ON FUNCTION public.ch_fn_listar_rutas(text,text,integer,integer,text,text,text,text,text,text),
    public.ch_fn_detalle_ruta(text,text,text,text,text),public.ch_fn_historial_ruta(text,text,text,text,integer,integer,text,text,text),
    public.ch_fn_listar_origenes_ruta(integer,integer,text,boolean) TO rvz_app;
GRANT EXECUTE ON PROCEDURE public.ch_sp_guardar_ruta_fija(text,text,text,numeric,time,text,text,date,text,jsonb,boolean),
    public.ch_sp_guardar_ruta_dinamica(text,text,text,numeric,time,text,text,text,text,jsonb,boolean),
    public.ch_sp_eliminar_ruta(text,text,text,text,text) TO rvz_app;
