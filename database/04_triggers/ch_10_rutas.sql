-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE FUNCTION public.ch_fn_normalizar_via()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog
AS $$
BEGIN
    NEW.nombre_via := btrim(NEW.nombre_via);
    NEW.condicion_terreno := btrim(NEW.condicion_terreno);
    RETURN NEW;
END;
$$;

CREATE TRIGGER ch_trg_normalizar_via
BEFORE INSERT OR UPDATE ON public.via
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_normalizar_via();
