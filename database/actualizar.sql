-- Conserva los datos, sin cargar semillas de demostración.
-- Admite la infraestructura común o la instalación previa de los tres módulos.
\set ON_ERROR_STOP on
BEGIN;

DO $$
BEGIN
    IF to_regclass('public.ruta_turistica') IS NULL THEN
        RAISE EXCEPTION 'Instala primero la base común de Rutas Venezuela';
    END IF;
    IF (to_regclass('public.recurso_3d_ra') IS NOT NULL
        OR to_regclass('public.control_integridad_promocion') IS NOT NULL
        OR to_regprocedure('public.fn_estado_paso_ruta(public.paso_itinerario,text)') IS NOT NULL)
       AND (to_regclass('public.recurso_3d_ra') IS NULL
        OR to_regclass('public.control_integridad_promocion') IS NULL
        OR to_regprocedure('public.fn_estado_paso_ruta(public.paso_itinerario,text)') IS NULL
        OR to_regprocedure('public.fn_buscar_anclajes_cercanos_3d(numeric,numeric,numeric,numeric)') IS NULL
        OR to_regprocedure('public.fn_cotizar_experiencia(text,date,integer,date,text)') IS NULL
        OR to_regprocedure('public.fn_detalle_incidencia_propia(text,text,text,integer)') IS NULL) THEN
        RAISE EXCEPTION 'La versión parcial requiere completar sus módulos antes de actualizar';
    END IF;
END;
$$;

SELECT to_regprocedure('public.fn_sesion_web_activa(varchar,varchar,varchar)') IS NULL AS falta_sesion,
       to_regclass('public.recurso_3d_ra') IS NULL AS faltan_modulos
\gset

\ir 03_functions/06_fn_sesion_web.sql
\if :falta_sesion
\ir 06_security/02_sesion_web.sql
\endif

DROP TRIGGER IF EXISTS trg_exp_paso_bloquear ON public.paso_itinerario;
DROP TRIGGER IF EXISTS trg_exp_estado_hito_bloquear ON public.hito;

\if :faltan_modulos
\ir instalar_modulos.sql
\else
\ir 03_functions/09_claves_textuales.sql
\ir 02_constraints/09_claves_textuales.sql
\ir 04_triggers/09_claves_textuales.sql
DROP TRIGGER IF EXISTS trg_exp_integridad ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS trg_exp_guardar_ruta ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS trg_exp_normalizar ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS trg_exp_bloquear ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS trg_exp_hito_integridad ON public.experiencia_incluye_hito;
DROP TRIGGER IF EXISTS trg_exp_hito_bloquear ON public.experiencia_incluye_hito;
DROP TRIGGER IF EXISTS trg_exp_paso_integridad ON public.paso_itinerario;
DROP TRIGGER IF EXISTS trg_exp_delegacion_bloquear ON public.autorizacion_guia_promocion;

\ir 03_functions/10_rutas.sql
\ir 03_functions/11_itinerarios.sql
\ir 03_functions/12_transporte.sql
\ir 03_functions/20_ra.sql
\ir 03_functions/21_ra_cercanos.sql
\ir 03_functions/32_incidencias.sql
\ir 05_procedures/10_rutas.sql
\ir 05_procedures/12_transporte.sql
\ir 03_functions/30_promocionesincidencias.sql
\ir 03_functions/31_cotizacion_promocional.sql
\ir 04_triggers/30_promocionesincidencias.sql
\ir 04_triggers/31_cotizacion_promocional.sql
\ir 05_procedures/11_itinerarios.sql
\ir 05_procedures/30_promocionesincidencias.sql
\ir 06_security/11_itinerarios.sql
\ir 06_security/30_promocionesincidencias.sql
\ir 06_security/31_cotizacion_promocional.sql
\ir 06_security/33_minimo_privilegio_hu15_hu28.sql
\endif

DO $$
DECLARE r record;
BEGIN
    FOR r IN SELECT nombre_estado_origen,nombre_municipio_origen,nombre_ruta FROM public.ruta_turistica LOOP
        PERFORM public.fn_validar_estructura_ruta(r.nombre_estado_origen,r.nombre_municipio_origen,r.nombre_ruta);
    END LOOP;
    PERFORM FROM public.parada_transporte p JOIN public.via v USING (codigo_via)
               WHERE p.estado_disponib = 'activa' AND v.estado_via <> 'habilitada';
    IF FOUND THEN
        RAISE EXCEPTION 'Corrige las paradas activas sobre vías cerradas antes de actualizar';
    END IF;
END;
$$;
COMMIT;
