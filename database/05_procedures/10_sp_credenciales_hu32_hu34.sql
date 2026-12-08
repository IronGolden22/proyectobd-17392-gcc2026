-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/10_sp_credenciales_hu32_hu34.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Emisión de credenciales digitales con aplicación de promociones
--           (HU-32, HU-33) y validación/canje de uso único (HU-34).
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_adquirir_credencial_acceso(
    p_cedula_pasaporte        VARCHAR,
    p_fecha_hora_programada   TIMESTAMP,
    p_cantidad_beneficiarios  INTEGER,
    p_monto_base_unitario     NUMERIC,
    p_titulo_experiencia      VARCHAR DEFAULT NULL,
    p_fecha_activacion        DATE DEFAULT NULL,
    p_codigo_promocional      VARCHAR DEFAULT NULL,
    INOUT p_codigo_verificacion VARCHAR(50) DEFAULT NULL,
    INOUT p_monto_abonado       NUMERIC(12,2) DEFAULT NULL
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_ced           VARCHAR(30) := BTRIM(p_cedula_pasaporte);
    v_exp           experiencia_promocional%ROWTYPE;
    v_descuento     NUMERIC(5,2) := 0;
    v_subtotal      NUMERIC(12,2);
    v_cod_ingresado VARCHAR(40);
BEGIN
    IF NOT EXISTS (SELECT 1 FROM visitante WHERE cedula_pasaporte = v_ced) THEN
        RAISE EXCEPTION 'El visitante con documento % no existe.', v_ced;
    END IF;

    IF p_cantidad_beneficiarios IS NULL OR p_cantidad_beneficiarios < 1 THEN
        RAISE EXCEPTION 'La cantidad de beneficiarios debe ser mayor o igual a 1.';
    END IF;

    IF p_titulo_experiencia IS NOT NULL AND p_fecha_activacion IS NOT NULL THEN
        SELECT *
        INTO v_exp
        FROM experiencia_promocional
        WHERE titulo_experiencia = BTRIM(p_titulo_experiencia)
          AND fecha_activacion = p_fecha_activacion;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'No existe la experiencia promocional indicada.';
        END IF;

        IF p_cantidad_beneficiarios > v_exp.cupo_max_grupo THEN
            RAISE EXCEPTION 'El cupo máximo de grupo (%) es menor que los beneficiarios solicitados (%).',
                v_exp.cupo_max_grupo, p_cantidad_beneficiarios;
        END IF;

        v_subtotal := ROUND((COALESCE(p_monto_base_unitario, v_exp.precio_total) * p_cantidad_beneficiarios)::NUMERIC, 2);

        IF p_codigo_promocional IS NOT NULL AND BTRIM(p_codigo_promocional) <> '' THEN
            v_cod_ingresado := UPPER(BTRIM(p_codigo_promocional));
            IF v_exp.codigo_promocional IS NULL OR UPPER(BTRIM(v_exp.codigo_promocional)) <> v_cod_ingresado THEN
                RAISE EXCEPTION 'El código promocional % no aplica a esta experiencia.', p_codigo_promocional;
            END IF;
            IF CURRENT_DATE < v_exp.fecha_activacion OR CURRENT_DATE > v_exp.fecha_vencimiento THEN
                RAISE EXCEPTION 'El código promocional % está fuera de vigencia.', p_codigo_promocional;
            END IF;
            v_descuento := COALESCE(v_exp.porcentaje_descuento, 0);
        END IF;
    ELSE
        IF p_monto_base_unitario IS NULL OR p_monto_base_unitario < 0 THEN
            RAISE EXCEPTION 'Debe indicar un monto base válido mayor o igual a 0.';
        END IF;
        v_subtotal := ROUND((p_monto_base_unitario * p_cantidad_beneficiarios)::NUMERIC, 2);
    END IF;

    p_monto_abonado := ROUND((v_subtotal * (1 - (v_descuento / 100.0)))::NUMERIC, 2);

    IF p_codigo_verificacion IS NULL OR BTRIM(p_codigo_verificacion) = '' THEN
        p_codigo_verificacion := 'RV-' || UPPER(SUBSTRING(MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT) FROM 1 FOR 10));
    ELSE
        p_codigo_verificacion := UPPER(BTRIM(p_codigo_verificacion));
    END IF;

    INSERT INTO credencial_acceso (
        codigo_verificacion,
        fecha_hora_programada,
        monto_abonado,
        cantidad_beneficiarios,
        estado_pase,
        cedula_pasaporte,
        titulo_experiencia,
        fecha_activacion
    ) VALUES (
        p_codigo_verificacion,
        p_fecha_hora_programada,
        p_monto_abonado,
        p_cantidad_beneficiarios,
        'emitido',
        v_ced,
        CASE WHEN p_titulo_experiencia IS NOT NULL THEN BTRIM(p_titulo_experiencia) ELSE NULL END,
        p_fecha_activacion
    );
END;
$$;

CREATE OR REPLACE PROCEDURE sp_validar_y_canjear_credencial(
    p_codigo_verificacion VARCHAR,
    p_fecha_validacion    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_cod  VARCHAR(50) := UPPER(BTRIM(p_codigo_verificacion));
    v_cred credencial_acceso%ROWTYPE;
BEGIN
    SELECT *
    INTO v_cred
    FROM credencial_acceso
    WHERE codigo_verificacion = v_cod;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Credencial % no encontrada.', v_cod;
    END IF;

    IF v_cred.estado_pase = 'canjeado' THEN
        RAISE EXCEPTION 'HU-34: la credencial % ya fue canjeada anteriormente (uso único).', v_cod;
    END IF;

    IF v_cred.estado_pase = 'cancelado' THEN
        RAISE EXCEPTION 'La credencial % se encuentra cancelada.', v_cod;
    END IF;

    IF v_cred.estado_pase = 'vencido' OR p_fecha_validacion::DATE > v_cred.fecha_hora_programada::DATE THEN
        UPDATE credencial_acceso
        SET estado_pase = 'vencido'
        WHERE codigo_verificacion = v_cod;
        RAISE EXCEPTION 'La credencial % está vencida para la fecha programada (%).', v_cod, v_cred.fecha_hora_programada;
    END IF;

    UPDATE credencial_acceso
    SET estado_pase = 'canjeado'
    WHERE codigo_verificacion = v_cod;
END;
$$;