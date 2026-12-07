-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_trg_recortar_nombre()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog AS $$
BEGIN
    IF TG_TABLE_NAME = 'ruta_turistica' THEN
        NEW.nombre_ruta := public.ch_fn_recortar_clave(NEW.nombre_ruta);
    ELSE
        NEW.titulo_experiencia := public.ch_fn_recortar_clave(NEW.titulo_experiencia);
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER ch_trg_recortar_nombre_ruta
BEFORE INSERT OR UPDATE OF nombre_ruta ON public.ruta_turistica
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_trg_recortar_nombre();
CREATE OR REPLACE TRIGGER ch_trg_recortar_titulo_experiencia
BEFORE INSERT OR UPDATE OF titulo_experiencia ON public.experiencia_promocional
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_trg_recortar_nombre();
