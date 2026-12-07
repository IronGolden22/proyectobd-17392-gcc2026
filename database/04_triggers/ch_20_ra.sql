-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE FUNCTION public.ch_fn_ra_registrar_cambio()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
    -- Conserva la fecha en escrituras sin cambios y protege la fecha en DML directo.
    IF TG_OP = 'UPDATE' THEN
        IF (to_jsonb(OLD) - 'actualizado_en') = (to_jsonb(NEW) - 'actualizado_en') THEN
            NEW.actualizado_en := OLD.actualizado_en;
            RETURN NEW;
        END IF;
    END IF;
    NEW.actualizado_en := statement_timestamp();
    RETURN NEW;
END;
$$;

CREATE TRIGGER ch_trg_ra_registrar_cambio
    BEFORE INSERT OR UPDATE ON public.punto_anclaje_ra
    FOR EACH ROW EXECUTE FUNCTION public.ch_fn_ra_registrar_cambio();
