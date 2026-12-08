-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/04_triggers/07_trg_credenciales_hu33_rm25.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Generación automática de código alfanumérico único de verificación
--           (HU-33) y validación de cupo máximo de grupo (RE-25, RM-25).
-- ============================================================================

CREATE OR REPLACE FUNCTION trg_fn_preparar_y_validar_credencial()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = pg_catalog, public
AS $$
DECLARE
    v_cupo_max INTEGER;
    v_codigo   VARCHAR(50);
    v_existe   BOOLEAN;
BEGIN
    IF NEW.codigo_verificacion IS NULL OR BTRIM(NEW.codigo_verificacion) = '' THEN
        LOOP
            v_codigo := 'RV-' || UPPER(SUBSTRING(MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT) FROM 1 FOR 10));
            SELECT EXISTS (
                SELECT 1 FROM credencial_acceso WHERE codigo_verificacion = v_codigo
            ) INTO v_existe;
            EXIT WHEN NOT v_existe;
        END LOOP;
        NEW.codigo_verificacion := v_codigo;
    ELSE
        NEW.codigo_verificacion := UPPER(BTRIM(NEW.codigo_verificacion));
    END IF;

    IF NEW.estado_pase IS NULL OR BTRIM(NEW.estado_pase) = '' THEN
        NEW.estado_pase := 'emitido';
    ELSE
        NEW.estado_pase := LOWER(BTRIM(NEW.estado_pase));
    END IF;

    IF NEW.titulo_experiencia IS NOT NULL AND NEW.fecha_activacion IS NOT NULL THEN
        SELECT cupo_max_grupo
        INTO v_cupo_max
        FROM experiencia_promocional
        WHERE titulo_experiencia = NEW.titulo_experiencia
          AND fecha_activacion = NEW.fecha_activacion;

        IF FOUND AND NEW.cantidad_beneficiarios > v_cupo_max THEN
            RAISE EXCEPTION 'RE-25 / RM-25 violada: cantidad_beneficiarios (%) excede cupo_max_grupo (%) de la experiencia.',
                NEW.cantidad_beneficiarios, v_cupo_max;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_credencial_acceso_hu33_rm25 ON credencial_acceso;
CREATE TRIGGER trg_credencial_acceso_hu33_rm25
    BEFORE INSERT OR UPDATE ON credencial_acceso
    FOR EACH ROW
    EXECUTE FUNCTION trg_fn_preparar_y_validar_credencial();