-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_controlar_parada_activa()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE v_estado text;
BEGIN
    IF NEW.estado_disponib <> 'activa' THEN RETURN NEW; END IF;
    -- El DML directo de UPDATE ya puede tener la parada bloqueada. NOWAIT
    -- evita invertir el orden mientras otra transacción cierra su vía.
    SELECT estado_via INTO v_estado FROM public.via
    WHERE codigo_via = NEW.codigo_via FOR NO KEY UPDATE NOWAIT;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '23503', CONSTRAINT = 'fk_parada_transporte_via',
            MESSAGE = 'VIA_INEXISTENTE';
    END IF;
    IF v_estado <> 'habilitada' THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', CONSTRAINT = 'ch_chk_parada_via_habilitada',
            MESSAGE = 'VIA_CERRADA';
    END IF;
    -- Una nueva versión de la vía también protege a un cierre que opere con
    -- una instantánea REPEATABLE READ anterior al alta o reactivación.
    UPDATE public.via SET estado_via = estado_via WHERE codigo_via = NEW.codigo_via;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_desactivar_paradas_por_cierre()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    UPDATE public.parada_transporte SET estado_disponib = 'fuera de servicio'
    WHERE codigo_via = OLD.codigo_via AND estado_disponib = 'activa';
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER ch_trg_controlar_parada_activa
BEFORE INSERT OR UPDATE ON public.parada_transporte
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_controlar_parada_activa();

CREATE OR REPLACE TRIGGER ch_trg_desactivar_paradas_por_cierre
BEFORE UPDATE OF estado_via ON public.via FOR EACH ROW
WHEN (OLD.estado_via IS DISTINCT FROM NEW.estado_via AND NEW.estado_via = 'cierre total por mantenimiento')
EXECUTE FUNCTION public.ch_fn_desactivar_paradas_por_cierre();
