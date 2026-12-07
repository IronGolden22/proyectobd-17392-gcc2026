CREATE FUNCTION public.fn_trg_bloquear_promociones() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    PERFORM public.fn_bloquear_promociones();
    RETURN NULL;
END $$;

CREATE FUNCTION public.fn_trg_normalizar_promocion() RETURNS trigger
LANGUAGE plpgsql SET search_path = pg_catalog AS $$
BEGIN
    NEW.codigo_promocional := upper(btrim(NEW.codigo_promocional));
    RETURN NEW;
END $$;

CREATE FUNCTION public.fn_trg_validar_promocion() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    exp record;
BEGIN
    IF TG_TABLE_NAME = 'paso_itinerario' THEN
        -- La pérdida de pertenencia solo puede afectar la ruta del paso anterior.
        FOR exp IN SELECT e.titulo_experiencia, e.fecha_activacion FROM public.experiencia_promocional e
            WHERE (e.nombre_estado_origen, e.nombre_municipio_origen, e.nombre_ruta) =
                  (OLD.nombre_estado_origen, OLD.nombre_municipio_origen, OLD.nombre_ruta)
        LOOP
            PERFORM public.fn_validar_experiencia(exp.titulo_experiencia, exp.fecha_activacion, false);
        END LOOP;
        RETURN NULL;
    END IF;

    IF TG_OP <> 'INSERT' THEN
        PERFORM public.fn_validar_experiencia(OLD.titulo_experiencia, OLD.fecha_activacion, false);
    END IF;
    IF TG_OP <> 'DELETE' THEN
        PERFORM public.fn_validar_experiencia(NEW.titulo_experiencia, NEW.fecha_activacion, true);
    END IF;
    RETURN NULL;
END $$;

CREATE TRIGGER trg_exp_normalizar BEFORE INSERT OR UPDATE OF codigo_promocional
ON public.experiencia_promocional FOR EACH ROW EXECUTE FUNCTION public.fn_trg_normalizar_promocion();

CREATE TRIGGER trg_exp_bloquear BEFORE INSERT OR UPDATE OR DELETE ON public.experiencia_promocional
FOR EACH STATEMENT EXECUTE FUNCTION public.fn_trg_bloquear_promociones();
CREATE TRIGGER trg_exp_hito_bloquear BEFORE INSERT OR UPDATE OR DELETE ON public.experiencia_incluye_hito
FOR EACH STATEMENT EXECUTE FUNCTION public.fn_trg_bloquear_promociones();
CREATE TRIGGER trg_exp_paso_bloquear BEFORE UPDATE OR DELETE ON public.paso_itinerario
FOR EACH STATEMENT EXECUTE FUNCTION public.fn_trg_bloquear_promociones();
CREATE TRIGGER trg_exp_estado_hito_bloquear BEFORE UPDATE OF estado_operativo ON public.hito
FOR EACH STATEMENT EXECUTE FUNCTION public.fn_trg_bloquear_promociones();
CREATE TRIGGER trg_exp_delegacion_bloquear BEFORE INSERT OR UPDATE OR DELETE ON public.autorizacion_guia_promocion
FOR EACH STATEMENT EXECUTE FUNCTION public.fn_trg_bloquear_promociones();

CREATE CONSTRAINT TRIGGER trg_exp_integridad
AFTER INSERT OR UPDATE OR DELETE ON public.experiencia_promocional DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.fn_trg_validar_promocion();

CREATE CONSTRAINT TRIGGER trg_exp_hito_integridad
AFTER INSERT OR UPDATE OR DELETE ON public.experiencia_incluye_hito DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.fn_trg_validar_promocion();

CREATE CONSTRAINT TRIGGER trg_exp_paso_integridad
AFTER UPDATE OR DELETE ON public.paso_itinerario DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.fn_trg_validar_promocion();

-- Verificar pertenencia y participación de filas preexistentes. Los cierres previos se conservan.
DO $$
DECLARE exp record;
BEGIN
    FOR exp IN SELECT titulo_experiencia, fecha_activacion FROM public.experiencia_promocional LOOP
        PERFORM public.fn_validar_experiencia(exp.titulo_experiencia, exp.fecha_activacion, false);
    END LOOP;
END $$;
