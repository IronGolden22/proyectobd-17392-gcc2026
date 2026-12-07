-- Conserva los datos, sin cargar semillas de demostración.
-- Admite la infraestructura común o la instalación previa de los tres módulos.
\set ON_ERROR_STOP on
BEGIN;

\ir ch_renombrar_objetos.sql

DO $$
BEGIN
    IF to_regclass('public.ruta_turistica') IS NULL THEN
        RAISE EXCEPTION 'Instala primero la base común de Rutas Venezuela';
    END IF;
    IF (to_regclass('public.recurso_3d_ra') IS NOT NULL
        OR to_regclass('public.control_integridad_promocion') IS NOT NULL
        OR to_regprocedure('public.ch_fn_estado_paso_ruta(public.paso_itinerario,text)') IS NOT NULL)
       AND (to_regclass('public.recurso_3d_ra') IS NULL
        OR to_regclass('public.control_integridad_promocion') IS NULL
        OR to_regprocedure('public.ch_fn_estado_paso_ruta(public.paso_itinerario,text)') IS NULL
        OR to_regprocedure('public.ch_fn_buscar_anclajes_cercanos_3d(numeric,numeric,numeric,numeric)') IS NULL
        OR to_regprocedure('public.ch_fn_cotizar_experiencia(text,date,integer,date,text)') IS NULL
        OR to_regprocedure('public.ch_fn_detalle_incidencia_propia(text,text,text,integer)') IS NULL) THEN
        RAISE EXCEPTION 'La versión parcial requiere completar sus módulos antes de actualizar';
    END IF;
END;
$$;

SELECT to_regprocedure('public.ch_fn_sesion_web_activa(varchar,varchar,varchar)') IS NULL AS falta_sesion,
       to_regclass('public.recurso_3d_ra') IS NULL AS faltan_modulos
\gset

\ir 03_functions/ch_06_fn_sesion_web.sql
\if :falta_sesion
\ir 06_security/ch_02_sesion_web.sql
\endif

DROP TRIGGER IF EXISTS trg_exp_paso_bloquear ON public.paso_itinerario;
DROP TRIGGER IF EXISTS trg_exp_estado_hito_bloquear ON public.hito;

\if :faltan_modulos
\ir instalar_modulos.sql
\else
\ir 03_functions/ch_09_claves_textuales.sql
\ir 02_constraints/ch_09_claves_textuales.sql
\ir 04_triggers/ch_09_claves_textuales.sql
DROP TRIGGER IF EXISTS ch_trg_exp_integridad ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS ch_trg_exp_guardar_ruta ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS ch_trg_exp_normalizar ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS ch_trg_exp_bloquear ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS ch_trg_exp_hito_integridad ON public.experiencia_incluye_hito;
DROP TRIGGER IF EXISTS ch_trg_exp_hito_bloquear ON public.experiencia_incluye_hito;
DROP TRIGGER IF EXISTS ch_trg_exp_paso_integridad ON public.paso_itinerario;
DROP TRIGGER IF EXISTS ch_trg_exp_delegacion_bloquear ON public.autorizacion_guia_promocion;

\ir 03_functions/ch_10_rutas.sql
\ir 03_functions/ch_11_itinerarios.sql
\ir 03_functions/ch_12_transporte.sql
\ir 03_functions/ch_20_ra.sql
\ir 03_functions/ch_21_ra_cercanos.sql
\ir 03_functions/ch_32_incidencias.sql
\ir 05_procedures/ch_10_rutas.sql
\ir 05_procedures/ch_12_transporte.sql
\ir 03_functions/ch_30_promocionesincidencias.sql
\ir 03_functions/ch_31_cotizacion_promocional.sql
\ir 04_triggers/ch_30_promocionesincidencias.sql
\ir 04_triggers/ch_31_cotizacion_promocional.sql
\ir 05_procedures/ch_11_itinerarios.sql
\ir 05_procedures/ch_30_promocionesincidencias.sql
\ir 06_security/ch_11_itinerarios.sql
\ir 06_security/ch_30_promocionesincidencias.sql
\ir 06_security/ch_31_cotizacion_promocional.sql
\ir 06_security/ch_33_minimo_privilegio_hu15_hu28.sql
\endif

DO $$
DECLARE r record;
BEGIN
    FOR r IN SELECT nombre_estado_origen,nombre_municipio_origen,nombre_ruta FROM public.ruta_turistica LOOP
        PERFORM public.ch_fn_validar_estructura_ruta(r.nombre_estado_origen,r.nombre_municipio_origen,r.nombre_ruta);
    END LOOP;
    PERFORM FROM public.parada_transporte p JOIN public.via v USING (codigo_via)
               WHERE p.estado_disponib = 'activa' AND v.estado_via <> 'habilitada';
    IF FOUND THEN
        RAISE EXCEPTION 'Corrige las paradas activas sobre vías cerradas antes de actualizar';
    END IF;
END;
$$;
COMMIT;
