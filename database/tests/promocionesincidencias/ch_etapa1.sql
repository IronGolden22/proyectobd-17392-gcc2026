-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE
    titulo text := 'Cata de Barlovento en San Jacinto';
    caso record;
    restriccion text;
    paquete public.experiencia_promocional;
    detalle jsonb;
    v_comprobacion_1 boolean;
BEGIN
    SELECT * INTO STRICT paquete FROM public.experiencia_promocional WHERE titulo_experiencia = titulo;
    ASSERT paquete.codigo_promocional = 'CACAO-SAN-JACINTO';
    ASSERT public.ch_fn_ofertable_experiencia(titulo, paquete.fecha_activacion, paquete.fecha_vencimiento);
    detalle := public.ch_fn_detalle_experiencia('COMERCIO_ALIADO', 'J-40123456-7', NULL, titulo, paquete.fecha_activacion);
    ASSERT detalle->>'precioBase' = '640.00' AND jsonb_array_length(detalle->'hitos') = 2;
    ASSERT (public.ch_fn_listar_experiencias('COMERCIO_ALIADO', 'J-40123456-7', NULL,
        20, 1, 'barlovento', 'precioBase', true, true)->>'totalElements')::integer = 1;

    FOR caso IN SELECT * FROM (VALUES
        ('fecha_vencimiento = fecha_activacion', 'chk_exp_reglas_comerciales'),
        ('fecha_vencimiento = fecha_activacion - 1', 'chk_exp_reglas_comerciales'),
        ('fecha_vencimiento = ''infinity''', 'ch_chk_exp_valores_finitos'),
        ('cupo_max_grupo = 0', 'chk_exp_reglas_comerciales'),
        ('precio_total = -1', 'chk_exp_reglas_comerciales'),
        ('precio_total = ''NaN''', 'ch_chk_exp_valores_finitos'),
        ('porcentaje_descuento = -1', 'chk_exp_reglas_comerciales'),
        ('porcentaje_descuento = 101', 'chk_exp_reglas_comerciales'),
        ('codigo_promocional = ''   ''', 'ch_chk_exp_codigo_normalizado')
    ) AS casos(asignacion, esperado)
    LOOP
        BEGIN
            EXECUTE format('UPDATE public.experiencia_promocional SET %s WHERE titulo_experiencia = $1', caso.asignacion)
                USING titulo;
            RAISE EXCEPTION 'Se esperaba %', caso.esperado;
        EXCEPTION WHEN check_violation THEN
            GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
            ASSERT restriccion = caso.esperado;
            RAISE NOTICE '23514 %', restriccion;
        END;
    END LOOP;

    UPDATE public.experiencia_promocional SET precio_total = 0, cupo_max_grupo = 1, porcentaje_descuento = 0
        WHERE titulo_experiencia = titulo;
    UPDATE public.experiencia_promocional SET porcentaje_descuento = 100 WHERE titulo_experiencia = titulo;
    SET CONSTRAINTS ALL IMMEDIATE;
    SET CONSTRAINTS ALL DEFERRED;

    BEGIN
        DELETE FROM public.experiencia_incluye_hito WHERE titulo_experiencia = titulo;
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Se esperaba rechazo al borrar los hitos';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        ASSERT restriccion = 'ch_chk_exp_minimo_hitos';
        RAISE NOTICE '23514 %', restriccion;
    END;
    BEGIN
        -- Sustituir el objetivo sin crear un hueco que active antes el control de secuencia.
        UPDATE public.paso_itinerario
        SET codigo_terminal = 'TERM-CCS-CAP', nombre_estado_hito = NULL, nombre_municipio_hito = NULL,
            nombre_parroquia_hito = NULL, nombre_hito = NULL
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,nro_orden_secuencia) =
            (paquete.nombre_estado_origen,paquete.nombre_municipio_origen,paquete.nombre_ruta,1);
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Se esperaba rechazo al retirar el paso';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        ASSERT restriccion = 'ch_chk_exp_hito_itinerario';
        RAISE NOTICE '23514 %, cambio inverso de itinerario', restriccion;
    END;
    BEGIN
        CALL public.ch_sp_guardar_experiencia('GUIA_TURISTICO', 'RTN-CCS-1042', 'LIC-MINTUR-881', true,
            'Prueba de rollback', paquete.fecha_activacion, paquete.fecha_vencimiento, 'Visita y cata', 200, 10, 3, NULL,
            paquete.rif_comercio, paquete.nro_rtn_guia, paquete.cod_licencia_guia, paquete.nombre_estado_origen,
            paquete.nombre_municipio_origen, paquete.nombre_ruta,
            '[{"estado":"Distrito Capital","municipio":"Libertador","parroquia":"Catedral","nombreHito":"Plaza Bolívar de Caracas"},
              {"estado":"Distrito Capital","municipio":"Libertador","parroquia":"Catedral","nombreHito":"Hito inexistente"}]');
        RAISE EXCEPTION 'Se esperaba FK al insertar el último hito';
    EXCEPTION WHEN foreign_key_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        ASSERT restriccion = 'fk_exp_incluye_hito';
        PERFORM FROM public.experiencia_promocional WHERE titulo_experiencia = 'Prueba de rollback';
        v_comprobacion_1 := FOUND;
        ASSERT NOT v_comprobacion_1;
        RAISE NOTICE '23503 %, alta revertida', restriccion;
    END;
    BEGIN
        PERFORM public.ch_fn_bloquear_promociones();
        UPDATE public.hito SET estado_operativo = 'en restauracion'
        WHERE nombre_hito = 'Casa Natal del Libertador';
        ASSERT NOT public.ch_fn_ofertable_experiencia(titulo, paquete.fecha_activacion, paquete.fecha_vencimiento);
        UPDATE public.experiencia_promocional SET descripcion_detallada = 'Se intenta volver a guardar'
        WHERE titulo_experiencia = titulo;
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Se esperaba rechazo al volver a guardar con cierre previo';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        ASSERT restriccion = 'ch_chk_exp_hito_disponible';
        RAISE NOTICE '23514 %, cierre sobrevenido retira oferta', restriccion;
    END;
END $$;

SET ROLE rvz_app;
DO $$
BEGIN
    ASSERT NOT has_table_privilege(current_user, 'public.experiencia_promocional', 'SELECT,INSERT,UPDATE,DELETE,TRUNCATE');
    ASSERT NOT has_table_privilege(current_user, 'public.autorizacion_guia_promocion', 'INSERT,UPDATE');
    ASSERT NOT has_schema_privilege(current_user, 'public', 'CREATE');
    ASSERT jsonb_array_length(public.ch_fn_listar_experiencias('COMERCIO_ALIADO', 'J-40123456-7', NULL,
        0, 1, 'barlovento', 'precioBase', true, true)->'items') = 1;
    RAISE NOTICE 'Permisos rvz_app y SELECT de función comprobados';
END $$;
RESET ROLE;
ROLLBACK;
