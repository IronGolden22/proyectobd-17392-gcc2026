CREATE OR REPLACE FUNCTION public.fn_trg_normalizar_promocion() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    NEW.codigo_promocional := public.fn_normalizar_codigo_promocional(NEW.codigo_promocional);
    RETURN NEW;
END $$;
