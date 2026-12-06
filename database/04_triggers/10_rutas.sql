CREATE FUNCTION public.fn_normalizar_via()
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

CREATE TRIGGER trg_normalizar_via
BEFORE INSERT OR UPDATE ON public.via
FOR EACH ROW EXECUTE FUNCTION public.fn_normalizar_via();
