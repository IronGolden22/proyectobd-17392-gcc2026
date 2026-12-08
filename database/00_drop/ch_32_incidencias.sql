-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Ejecutar antes del DROP de las tablas base en una instalación desechable.
DROP PROCEDURE IF EXISTS public.ch_sp_registrar_incidencia(text,text,text,timestamptz,timestamptz,text,text,text,text,text,text,text);
DROP FUNCTION IF EXISTS public.ch_fn_ubicaciones_incidencia(text,text,text,text,integer,integer,text,boolean);
DROP FUNCTION IF EXISTS public.ch_fn_listar_incidencias_propias(text,text,text,integer,integer,text,text,boolean);
DROP FUNCTION IF EXISTS public.ch_fn_detalle_incidencia_propia(text,text,text,integer);
DROP FUNCTION IF EXISTS public.ch_fn_json_incidencia(public.reporte_incidencia);
DROP FUNCTION IF EXISTS public.ch_fn_actor_incidencia_activo(text,text,text);
