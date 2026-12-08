-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL plpgsql.check_asserts = on;
DO $$
DECLARE
    ruta public.ruta_turistica%ROWTYPE;
    exp public.experiencia_promocional%ROWTYPE;
    nombre text;
    restriccion text;
    v_comprobacion_1 bigint;
    v_comprobacion_2 numeric;
BEGIN
    IF current_database() <> 'rvz_correcciones' THEN
        RAISE EXCEPTION 'Usa una base desechable rvz_correcciones';
    END IF;
    SELECT * INTO STRICT ruta FROM public.ruta_turistica
    WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) =
        ('Distrito Capital','Libertador','Ruta Histórica Libertadora');

    INSERT INTO public.ruta_turistica
    SELECT (jsonb_populate_record(ruta, jsonb_build_object('nombre_ruta', U&'\00A0Ruta SQL  con espacios\0009'))).*
    RETURNING nombre_ruta INTO nombre;
    ASSERT nombre = 'Ruta SQL  con espacios';
    INSERT INTO public.ruta_fija (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,
        fecha_curaduria,resena_experto)
    VALUES (ruta.nombre_estado_origen,ruta.nombre_municipio_origen,nombre,current_date,'Prueba de clave');
    INSERT INTO public.paso_itinerario (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,
        nro_orden_secuencia,tiempo_estancia_min,codigo_via,codigo_terminal)
    VALUES (ruta.nombre_estado_origen,ruta.nombre_municipio_origen,nombre,1,5,'VIA-CCS-03','TERM-CCS-CAP');
    SET CONSTRAINTS ALL IMMEDIATE;
    SET CONSTRAINTS ALL DEFERRED;

    BEGIN
        INSERT INTO public.ruta_turistica
        SELECT (jsonb_populate_record(ruta, jsonb_build_object('nombre_ruta', ' ' || nombre || chr(9)))).*;
        RAISE EXCEPTION 'Se admitió una ruta canónica duplicada';
    EXCEPTION WHEN unique_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        ASSERT restriccion = 'ruta_turistica_pkey';
    END;
    BEGIN
        INSERT INTO public.ruta_turistica
        SELECT (jsonb_populate_record(ruta, jsonb_build_object('nombre_ruta', 'Ruta' || chr(9) || 'interna'))).*;
        RAISE EXCEPTION 'Se admitió un control interior en la ruta';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        ASSERT restriccion = 'ch_chk_ruta_nombre_canonico';
    END;
    SELECT count(*) INTO v_comprobacion_1 FROM public.ruta_turistica WHERE nombre_ruta = ruta.nombre_ruta;
    ASSERT v_comprobacion_1 = 2;

    SELECT * INTO STRICT exp FROM public.experiencia_promocional
    WHERE titulo_experiencia = 'Cata de Barlovento en San Jacinto';
    BEGIN
        INSERT INTO public.experiencia_promocional
        SELECT (jsonb_populate_record(exp,jsonb_build_object(
            'titulo_experiencia',exp.titulo_experiencia || chr(9),'codigo_promocional',NULL))).*;
        RAISE EXCEPTION 'Se admitió un título canónico duplicado';
    EXCEPTION WHEN unique_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        ASSERT restriccion = 'experiencia_promocional_pkey';
    END;
    BEGIN
        UPDATE public.experiencia_promocional SET codigo_promocional = 'CACAO' || chr(9) || 'INTERNO'
        WHERE (titulo_experiencia,fecha_activacion) = (exp.titulo_experiencia,exp.fecha_activacion);
        RAISE EXCEPTION 'Se admitió un control interior en el código';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        ASSERT restriccion = 'ch_chk_exp_codigo_visible';
    END;
    BEGIN
        UPDATE public.experiencia_promocional SET codigo_promocional = chr(9) || lower(exp.codigo_promocional) || ' '
        WHERE titulo_experiencia = 'Combo Bolívar y Cacao Mantuanos';
        RAISE EXCEPTION 'Se admitió un código promocional canónico duplicado';
    EXCEPTION WHEN unique_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        ASSERT restriccion = 'uq_exp_codigo_promocional';
    END;
    SELECT total INTO v_comprobacion_2 FROM public.ch_fn_cotizar_experiencia(exp.titulo_experiencia,exp.fecha_activacion,1,
        (statement_timestamp() AT TIME ZONE 'America/Caracas')::date, chr(9) || lower(exp.codigo_promocional));
    ASSERT v_comprobacion_2 = 544;

    BEGIN
        UPDATE public.via SET codigo_via = codigo_via || chr(9) WHERE codigo_via = 'DEMO-CCS-SANAGUSTIN';
        RAISE EXCEPTION 'Se admitió una vía inaccesible por API';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        ASSERT restriccion = 'ch_chk_via_codigo_api';
    END;
    BEGIN
        UPDATE public.parada_transporte SET codigo_terminal = ' ' || codigo_terminal
        WHERE codigo_terminal = 'DEMO-CCS-PARADA';
        RAISE EXCEPTION 'Se admitió una parada inaccesible por API';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        ASSERT restriccion = 'ch_chk_parada_codigo_api';
    END;
END;
$$;
ROLLBACK;
\echo Claves canónicas, unicidad, FK, códigos y rollback verificados.
