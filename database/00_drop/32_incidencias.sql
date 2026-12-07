-- Ejecutar antes del DROP de las tablas base en una instalación desechable.
DROP PROCEDURE IF EXISTS public.sp_registrar_incidencia(text,text,text,timestamptz,timestamptz,text,text,text,text,text,text,text);
DROP FUNCTION IF EXISTS public.fn_ubicaciones_incidencia(text,text,text,text,integer,integer,text,boolean);
DROP FUNCTION IF EXISTS public.fn_listar_incidencias_propias(text,text,text,integer,integer,text,text,boolean);
DROP FUNCTION IF EXISTS public.fn_detalle_incidencia_propia(text,text,text,integer);
DROP FUNCTION IF EXISTS public.fn_json_incidencia(public.reporte_incidencia);
DROP FUNCTION IF EXISTS public.fn_actor_incidencia_activo(text,text,text);
