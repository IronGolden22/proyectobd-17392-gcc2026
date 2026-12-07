-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE PROCEDURE public.ch_sp_guardar_via(
    IN p_codigo text, IN p_nombre text, IN p_tipo text, IN p_terreno text,
    IN p_desnivel numeric, IN p_estado text, IN p_modos jsonb, IN p_crear boolean,
    OUT codigo_via_guardado text
)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
BEGIN
    IF p_crear IS NULL OR p_desnivel IS NULL OR p_desnivel NOT BETWEEN -9999.99 AND 9999.99
        OR jsonb_typeof(p_modos) IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Datos de vía inválidos';
    END IF;
    PERFORM FROM jsonb_array_elements(p_modos) AS m(valor) WHERE jsonb_typeof(valor) <> 'string';
    IF jsonb_array_length(p_modos) > 4 OR FOUND THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Lista de modos inválida';
    END IF;

    IF p_crear THEN
        INSERT INTO public.via VALUES (p_codigo, p_nombre, p_tipo, p_terreno, p_desnivel, p_estado);
    ELSE
        UPDATE public.via SET nombre_via = p_nombre, tipo_via = p_tipo,
            condicion_terreno = p_terreno, desnivel_pendiente_3d = p_desnivel, estado_via = p_estado
        WHERE codigo_via = p_codigo;
        IF NOT FOUND THEN
            RETURN;
        END IF;
        DELETE FROM public.modo_recorrido_via WHERE codigo_via = p_codigo;
    END IF;

    INSERT INTO public.modo_recorrido_via (codigo_via, modos_recorrido)
    SELECT p_codigo, modo FROM jsonb_array_elements_text(p_modos) AS m(modo) ORDER BY modo;
    codigo_via_guardado := p_codigo;
END;
$$;

CREATE OR REPLACE PROCEDURE public.ch_sp_eliminar_via(IN p_codigo text, OUT eliminada boolean)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    restriccion text;
BEGIN
    DELETE FROM public.via WHERE codigo_via = p_codigo;
    eliminada := FOUND;
EXCEPTION WHEN restrict_violation OR check_violation THEN
    GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
    -- PostgreSQL 19 distingue RESTRICT (23001) de otras violaciones de FK.
    -- El contrato web representa ambos como un conflicto de referencia.
    IF SQLSTATE = '23001' OR restriccion = 'chk_incidencia_afecta_al_menos_uno_rm22' THEN
        RAISE EXCEPTION USING ERRCODE = '23503', CONSTRAINT = restriccion,
            MESSAGE = 'La vía tiene referencias que impiden eliminarla';
    END IF;
    RAISE;
END;
$$;
