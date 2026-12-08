-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_trg_bloquear_promociones() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    ruta record;
BEGIN
    IF TG_LEVEL = 'STATEMENT' THEN
        PERFORM public.ch_fn_bloquear_promociones();
        RETURN NULL;
    END IF;

    -- Antes de las FK: un cambio de clave de la ruta puede estar en cascada
    -- y esperar el control promocional. El bloqueo por ruta no debe esperar.
    FOR ruta IN
        SELECT DISTINCT * FROM (VALUES
            (OLD.nombre_estado_origen,OLD.nombre_municipio_origen,OLD.nombre_ruta),
            (NEW.nombre_estado_origen,NEW.nombre_municipio_origen,NEW.nombre_ruta)
        ) AS claves(estado,municipio,nombre)
        WHERE estado IS NOT NULL
        ORDER BY 1,2,3
    LOOP
        PERFORM public.ch_fn_bloquear_ruta_promocional(ruta.estado,ruta.municipio,ruta.nombre);
    END LOOP;
    RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION public.ch_fn_trg_normalizar_promocion() RETURNS trigger
LANGUAGE plpgsql SET search_path = pg_catalog AS $$
BEGIN
    NEW.codigo_promocional := upper(btrim(NEW.codigo_promocional));
    RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION public.ch_fn_trg_validar_promocion() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    exp record;
    ruta record;
    titulo_anterior text;
    fecha_anterior date;
    titulo_nuevo text;
    fecha_nueva date;
BEGIN
    IF TG_TABLE_NAME = 'paso_itinerario' THEN
        -- La pérdida de pertenencia solo puede afectar la ruta del paso anterior.
        FOR exp IN SELECT e.titulo_experiencia, e.fecha_activacion FROM public.experiencia_promocional e
            WHERE (e.nombre_estado_origen, e.nombre_municipio_origen, e.nombre_ruta) =
                  (OLD.nombre_estado_origen, OLD.nombre_municipio_origen, OLD.nombre_ruta)
        LOOP
            PERFORM public.ch_fn_validar_experiencia(exp.titulo_experiencia, exp.fecha_activacion, false);
        END LOOP;
        RETURN NULL;
    END IF;

    IF TG_OP <> 'INSERT' THEN
        titulo_anterior := OLD.titulo_experiencia;
        fecha_anterior := OLD.fecha_activacion;
    END IF;
    IF TG_OP <> 'DELETE' THEN
        titulo_nuevo := NEW.titulo_experiencia;
        fecha_nueva := NEW.fecha_activacion;
    END IF;

    -- El paso ya toma la fila de su ruta. Solo la escritura promocional
    -- necesita coordinar su validación con esa misma fila.
    IF TG_TABLE_NAME = 'experiencia_incluye_hito' THEN
        FOR ruta IN
            SELECT DISTINCT e.nombre_estado_origen,e.nombre_municipio_origen,e.nombre_ruta
            FROM public.experiencia_promocional e
            WHERE (e.titulo_experiencia,e.fecha_activacion) IN
                ((titulo_anterior,fecha_anterior),(titulo_nuevo,fecha_nueva))
            ORDER BY 1,2,3
        LOOP
            PERFORM public.ch_fn_bloquear_ruta_promocional(
                ruta.nombre_estado_origen,ruta.nombre_municipio_origen,ruta.nombre_ruta);
        END LOOP;
    END IF;

    IF TG_OP <> 'INSERT' THEN
        PERFORM public.ch_fn_validar_experiencia(titulo_anterior, fecha_anterior, false);
    END IF;
    IF TG_OP <> 'DELETE' THEN
        PERFORM public.ch_fn_validar_experiencia(titulo_nuevo, fecha_nueva, true);
    END IF;
    RETURN NULL;
END $$;

CREATE TRIGGER ch_trg_exp_normalizar BEFORE INSERT OR UPDATE OF codigo_promocional
ON public.experiencia_promocional FOR EACH ROW EXECUTE FUNCTION public.ch_fn_trg_normalizar_promocion();

CREATE TRIGGER ch_trg_exp_bloquear BEFORE INSERT OR UPDATE OR DELETE ON public.experiencia_promocional
FOR EACH STATEMENT EXECUTE FUNCTION public.ch_fn_trg_bloquear_promociones();
CREATE TRIGGER ch_trg_exp_guardar_ruta BEFORE INSERT OR UPDATE ON public.experiencia_promocional
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_trg_bloquear_promociones();
CREATE TRIGGER ch_trg_exp_hito_bloquear BEFORE INSERT OR UPDATE OR DELETE ON public.experiencia_incluye_hito
FOR EACH STATEMENT EXECUTE FUNCTION public.ch_fn_trg_bloquear_promociones();
CREATE TRIGGER ch_trg_exp_delegacion_bloquear BEFORE INSERT OR UPDATE OR DELETE ON public.autorizacion_guia_promocion
FOR EACH STATEMENT EXECUTE FUNCTION public.ch_fn_trg_bloquear_promociones();

CREATE CONSTRAINT TRIGGER ch_trg_exp_integridad
AFTER INSERT OR UPDATE OR DELETE ON public.experiencia_promocional DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_trg_validar_promocion();

CREATE CONSTRAINT TRIGGER ch_trg_exp_hito_integridad
AFTER INSERT OR UPDATE OR DELETE ON public.experiencia_incluye_hito DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_trg_validar_promocion();

CREATE CONSTRAINT TRIGGER ch_trg_exp_paso_integridad
AFTER UPDATE OR DELETE ON public.paso_itinerario DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_trg_validar_promocion();

-- Verificar pertenencia y participación de filas preexistentes. Los cierres previos se conservan.
DO $$
DECLARE exp record;
BEGIN
    FOR exp IN SELECT titulo_experiencia, fecha_activacion FROM public.experiencia_promocional LOOP
        PERFORM public.ch_fn_validar_experiencia(exp.titulo_experiencia, exp.fecha_activacion, false);
    END LOOP;
END $$;
