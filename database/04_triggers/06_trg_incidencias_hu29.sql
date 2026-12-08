-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/04_triggers/06_trg_incidencias_hu29.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Reglas de emisión, estado inicial preliminar y validación por ente
--           público en reporte_incidencia (HU-28, HU-29, RE-20, RE-22, RM-23).
-- ============================================================================

CREATE OR REPLACE FUNCTION trg_fn_gestionar_emision_incidencia()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = pg_catalog, public
AS $$
DECLARE
    v_es_comercio BOOLEAN;
    v_es_ente     BOOLEAN;
BEGIN
    IF NEW.codigo_via_afectada IS NOT NULL THEN
        NEW.codigo_via_afectada := BTRIM(NEW.codigo_via_afectada);
        IF NEW.codigo_via_afectada = '' THEN
            NEW.codigo_via_afectada := NULL;
        END IF;
    END IF;

    IF NEW.nombre_hito_afectado IS NOT NULL THEN
        NEW.nombre_hito_afectado := BTRIM(NEW.nombre_hito_afectado);
        IF NEW.nombre_hito_afectado = '' THEN
            NEW.nombre_hito_afectado := NULL;
        END IF;
    END IF;

    IF NEW.rif_gub_validador IS NOT NULL THEN
        NEW.rif_gub_validador := BTRIM(NEW.rif_gub_validador);
        IF NEW.rif_gub_validador = '' THEN
            NEW.rif_gub_validador := NULL;
        END IF;
    END IF;

    IF NEW.cedula_pasaporte_reporta IS NOT NULL THEN
        SELECT EXISTS (
            SELECT 1 FROM public.comercio_aliado WHERE rif = BTRIM(NEW.cedula_pasaporte_reporta)
        ) INTO v_es_comercio;
        IF v_es_comercio THEN
            RAISE EXCEPTION 'RE-20 violada: un comercio aliado no puede emitir reportes de incidencia.';
        END IF;
    END IF;

    v_es_ente := (NEW.rif_gub_reporta IS NOT NULL);

    IF TG_OP = 'INSERT' THEN
        IF v_es_ente THEN
            NEW.estado_reporte := 'activo';
        ELSE
            IF NEW.rif_gub_validador IS NULL THEN
                NEW.estado_reporte := 'preliminar';
            ELSIF NEW.estado_reporte NOT IN ('preliminar', 'activo', 'resuelto') THEN
                RAISE EXCEPTION 'Estado de incidencia no válido: %', NEW.estado_reporte;
            END IF;
        END IF;
    END IF;

    IF (NEW.cedula_pasaporte_reporta IS NOT NULL OR NEW.nro_rtn_reporta IS NOT NULL)
       AND NEW.estado_reporte IN ('activo', 'resuelto')
       AND NEW.rif_gub_validador IS NULL THEN
        RAISE EXCEPTION 'RE-22 / RM-23 violada: un reporte de usuario regular en estado % requiere rif_gub_validador.', NEW.estado_reporte;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_incidencias_hu29_emision ON reporte_incidencia;
CREATE TRIGGER trg_incidencias_hu29_emision
    BEFORE INSERT OR UPDATE ON reporte_incidencia
    FOR EACH ROW
    EXECUTE FUNCTION trg_fn_gestionar_emision_incidencia();