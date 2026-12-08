-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Retira objetos de la etapa 1 antes de desmontar las tablas base.
DROP FUNCTION IF EXISTS public.ch_fn_cotizar_experiencia(text,date,integer,date,text);
DROP FUNCTION IF EXISTS public.ch_fn_opciones_experiencia(text,text,text,text,text,text,text,integer,integer,boolean);
DROP TRIGGER IF EXISTS ch_trg_exp_integridad ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS ch_trg_exp_normalizar ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS ch_trg_exp_guardar_ruta ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS ch_trg_exp_bloquear ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS ch_trg_exp_hito_integridad ON public.experiencia_incluye_hito;
DROP TRIGGER IF EXISTS ch_trg_exp_hito_bloquear ON public.experiencia_incluye_hito;
DROP TRIGGER IF EXISTS ch_trg_exp_paso_integridad ON public.paso_itinerario;
DROP TRIGGER IF EXISTS trg_exp_paso_bloquear ON public.paso_itinerario;
DROP TRIGGER IF EXISTS trg_exp_estado_hito_bloquear ON public.hito;
DROP TRIGGER IF EXISTS ch_trg_exp_delegacion_bloquear ON public.autorizacion_guia_promocion;

DROP PROCEDURE IF EXISTS public.ch_sp_eliminar_experiencia(text,text,text,text,date);
DROP PROCEDURE IF EXISTS public.ch_sp_guardar_experiencia(text,text,text,boolean,text,date,date,text,numeric,
    numeric,integer,text,text,text,text,text,text,text,jsonb);
DROP FUNCTION IF EXISTS public.ch_fn_listar_experiencias(text,text,text,integer,integer,text,text,boolean,boolean);
DROP FUNCTION IF EXISTS public.ch_fn_detalle_experiencia(text,text,text,text,date);
DROP FUNCTION IF EXISTS public.ch_fn_json_experiencia(public.experiencia_promocional,boolean);
DROP FUNCTION IF EXISTS public.ch_fn_ofertable_experiencia(text,date,date);
DROP FUNCTION IF EXISTS public.ch_fn_puede_gestionar_experiencia(text,text,text,text,text,text);
DROP FUNCTION IF EXISTS public.ch_fn_trg_validar_promocion();
DROP FUNCTION IF EXISTS public.ch_fn_trg_normalizar_promocion();
DROP FUNCTION IF EXISTS public.ch_fn_normalizar_codigo_promocional(text);
DROP FUNCTION IF EXISTS public.ch_fn_trg_bloquear_promociones();
DROP FUNCTION IF EXISTS public.ch_fn_validar_experiencia(text,date,boolean);
DROP FUNCTION IF EXISTS public.ch_fn_bloquear_promociones();

ALTER TABLE public.experiencia_promocional
    DROP CONSTRAINT IF EXISTS ch_chk_exp_codigo_normalizado,
    DROP CONSTRAINT IF EXISTS ch_chk_exp_texto,
    DROP CONSTRAINT IF EXISTS ch_chk_exp_valores_finitos;
DROP INDEX IF EXISTS public.ch_ix_exp_ruta, public.ch_ix_exp_hito, public.ch_ix_paso_ruta_hito_promocion,
    public.ch_ix_exp_comercio, public.ch_ix_exp_guia;
DROP TABLE IF EXISTS public.autorizacion_guia_promocion, public.control_integridad_promocion;
