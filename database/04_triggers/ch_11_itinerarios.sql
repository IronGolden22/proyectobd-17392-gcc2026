-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Escribir una nueva versión del padre antes de cambiar cualquiera de sus hijos.
-- En READ COMMITTED los cambios se serializan; en REPEATABLE READ, un escritor
-- con una versión anterior recibe 40001. El orden de claves cubre traslados.
CREATE FUNCTION public.ch_fn_serializar_hijo_ruta()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog AS $$
DECLARE k record;
BEGIN
    FOR k IN
        SELECT DISTINCT *
        FROM (VALUES
            (OLD.nombre_estado_origen,OLD.nombre_municipio_origen,OLD.nombre_ruta),
            (NEW.nombre_estado_origen,NEW.nombre_municipio_origen,NEW.nombre_ruta)
        ) AS claves(estado,municipio,nombre)
        WHERE estado IS NOT NULL
        ORDER BY estado,municipio,nombre
    LOOP
        UPDATE public.ruta_turistica SET duracion_estimada = duracion_estimada
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (k.estado,k.municipio,k.nombre);
    END LOOP;
    IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
    RETURN NEW;
END;
$$;

CREATE FUNCTION public.ch_fn_controlar_agregado_ruta()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE v_paso public.paso_itinerario;
        v_modo text;
BEGIN
    IF TG_OP <> 'INSERT' THEN
        PERFORM public.ch_fn_validar_estructura_ruta(OLD.nombre_estado_origen,OLD.nombre_municipio_origen,OLD.nombre_ruta);
    END IF;
    IF TG_OP = 'DELETE' THEN RETURN NULL; END IF;

    PERFORM public.ch_fn_validar_estructura_ruta(NEW.nombre_estado_origen,NEW.nombre_municipio_origen,NEW.nombre_ruta);
    IF TG_TABLE_NAME = 'paso_itinerario' THEN
        SELECT p.* INTO v_paso FROM public.paso_itinerario p WHERE
            (p.nombre_estado_origen,p.nombre_municipio_origen,p.nombre_ruta,p.nro_orden_secuencia) =
            (NEW.nombre_estado_origen,NEW.nombre_municipio_origen,NEW.nombre_ruta,NEW.nro_orden_secuencia);
        IF FOUND THEN
            SELECT pref_transporte INTO v_modo FROM public.ruta_dinamica WHERE
                (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) =
                (v_paso.nombre_estado_origen,v_paso.nombre_municipio_origen,v_paso.nombre_ruta);
            PERFORM public.ch_fn_validar_paso_ruta(v_paso,v_modo);
        END IF;
    ELSIF TG_TABLE_NAME = 'ruta_dinamica' THEN
        SELECT pref_transporte INTO v_modo FROM public.ruta_dinamica WHERE
            (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) =
            (NEW.nombre_estado_origen,NEW.nombre_municipio_origen,NEW.nombre_ruta);
        IF FOUND THEN
            FOR v_paso IN SELECT p.* FROM public.paso_itinerario p WHERE
                (p.nombre_estado_origen,p.nombre_municipio_origen,p.nombre_ruta) =
                (NEW.nombre_estado_origen,NEW.nombre_municipio_origen,NEW.nombre_ruta)
                ORDER BY p.nro_orden_secuencia
            LOOP
                PERFORM public.ch_fn_validar_paso_ruta(v_paso,v_modo);
            END LOOP;
        END IF;
    END IF;
    RETURN NULL;
END;
$$;

CREATE TRIGGER ch_trg_serializar_paso_ruta BEFORE INSERT OR UPDATE OR DELETE ON public.paso_itinerario
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_serializar_hijo_ruta();
CREATE TRIGGER ch_trg_serializar_subtipo_fijo BEFORE INSERT OR UPDATE OR DELETE ON public.ruta_fija
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_serializar_hijo_ruta();
CREATE TRIGGER ch_trg_serializar_subtipo_dinamico BEFORE INSERT OR UPDATE OR DELETE ON public.ruta_dinamica
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_serializar_hijo_ruta();

CREATE CONSTRAINT TRIGGER ch_trg_control_ruta AFTER INSERT OR UPDATE OF
    nombre_estado_origen,nombre_municipio_origen,nombre_ruta OR DELETE ON public.ruta_turistica
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.ch_fn_controlar_agregado_ruta();
CREATE CONSTRAINT TRIGGER ch_trg_control_ruta_fija AFTER INSERT OR UPDATE OR DELETE ON public.ruta_fija
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.ch_fn_controlar_agregado_ruta();
CREATE CONSTRAINT TRIGGER ch_trg_control_ruta_dinamica AFTER INSERT OR UPDATE OR DELETE ON public.ruta_dinamica
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.ch_fn_controlar_agregado_ruta();
CREATE CONSTRAINT TRIGGER ch_trg_control_paso_itinerario AFTER INSERT OR UPDATE OR DELETE ON public.paso_itinerario
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.ch_fn_controlar_agregado_ruta();
