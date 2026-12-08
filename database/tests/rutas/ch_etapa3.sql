-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on
BEGIN;

SET LOCAL ROLE rvz_app;
DO $$
DECLARE
    p public.parada_transporte := ROW('PRUEBA-ESTACION','Parada de prueba San Jacinto','autobus superficial',
        15.50,'Rampa y zona para silla de ruedas',10.505400,-66.916200,902,'06:00','20:00','activa',8,66,
        true,true,true,false,false,'VIA-CCS-03')::public.parada_transporte;
    cerca jsonb := '[{"hito":{"estado":"Distrito Capital","municipio":"Libertador","parroquia":"Catedral",
        "nombreHito":"Plaza Bolívar de Caracas"},"distanciaMetros":170}]';
    salida jsonb;
    codigo text;
BEGIN
    CALL public.ch_sp_guardar_parada(p,cerca,true,codigo);
    IF codigo IS DISTINCT FROM p.codigo_terminal THEN RAISE EXCEPTION 'Alta sin identidad'; END IF;
    SELECT resultado INTO salida FROM public.ch_fn_detalle_parada(codigo);
    IF salida->>'tarifaBasicaBs' IS DISTINCT FROM '15.50' OR salida->>'capacidadMaxEspera' IS DISTINCT FROM '66'
        OR salida #>> '{cercanias,0,hito,nombreHito}' IS DISTINCT FROM 'Plaza Bolívar de Caracas'
        OR (salida->>'disponibleTransbordo')::boolean IS DISTINCT FROM true THEN
        RAISE EXCEPTION 'Ficha incorrecta: %',salida;
    END IF;
    SELECT resultado INTO salida FROM public.ch_fn_listar_paradas(0,1,'San Jacinto','capacidadMaxEspera','desc',
        'autobus superficial','silla','tieneTaquilla',true);
    IF salida->>'totalElements' IS DISTINCT FROM '1' OR salida #>> '{items,0,codigoTerminal}' IS DISTINCT FROM codigo THEN
        RAISE EXCEPTION 'Filtros combinados: %',salida;
    END IF;
    BEGIN
        UPDATE public.parada_transporte SET estado_disponib = 'activa' WHERE codigo_terminal = codigo;
        RAISE EXCEPTION 'rvz_app pudo editar la tabla directamente';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
    BEGIN
        CALL public.ch_sp_guardar_parada(p,cerca,true,codigo);
        RAISE EXCEPTION 'Duplicado aceptado';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;
    BEGIN
        p.nombre_descriptivo := 'Cambio a revertir';
        CALL public.ch_sp_guardar_parada(p, cerca || jsonb_set(cerca,'{0,hito,nombreHito}','"Hito inexistente"'),false,codigo);
        RAISE EXCEPTION 'Hito inexistente aceptado';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    SELECT resultado INTO salida FROM public.ch_fn_detalle_parada('PRUEBA-ESTACION');
    IF salida->>'nombreDescriptivo' IS DISTINCT FROM 'Parada de prueba San Jacinto'
        OR jsonb_array_length(salida->'cercanias') <> 1 THEN
        RAISE EXCEPTION 'Rollback parcial al reemplazar cercanías: %',salida;
    END IF;
END;
$$;

RESET ROLE;
DO $$
DECLARE
    v_constraint text;
    v_codigo text;
    v_guardada boolean;
    v_salida jsonb;
    v_pasos jsonb := '[{"orden":1,"codigoVia":"VIA-CCS-01","codigoTerminal":"TERM-CCS-CAP","tiempoEstanciaMin":1},
        {"orden":2,"codigoVia":"VIA-CCS-01","hito":{"estado":"Distrito Capital","municipio":"Libertador",
        "parroquia":"Catedral","nombreHito":"Plaza Bolívar de Caracas"},"tiempoEstanciaMin":2}]';
    v_comprobacion_1 bigint;
    v_comprobacion_2 text;
    v_comprobacion_3 text;
    v_comprobacion_4 boolean;
BEGIN
    BEGIN
        UPDATE public.parada_transporte SET hora_cierre = '04:00' WHERE codigo_terminal = 'PRUEBA-ESTACION';
        RAISE EXCEPTION 'Horario invertido';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint <> 'chk_parada_dominio_operativo' THEN RAISE; END IF;
    END;
    BEGIN
        UPDATE public.parada_transporte SET tarifa_basica_bs = -1 WHERE codigo_terminal = 'PRUEBA-ESTACION';
        RAISE EXCEPTION 'Tarifa negativa aceptada';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        UPDATE public.parada_transporte SET altitud_parada = 'NaN' WHERE codigo_terminal = 'PRUEBA-ESTACION';
        RAISE EXCEPTION 'Altitud NaN aceptada';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint <> 'ch_chk_parada_datos_finitos' THEN RAISE; END IF;
    END;
    BEGIN
        UPDATE public.parada_transporte SET codigo_via = 'INEXISTENTE' WHERE codigo_terminal = 'PRUEBA-ESTACION';
        RAISE EXCEPTION 'Vía inexistente aceptada';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        UPDATE public.parada_transporte SET codigo_via = 'VIA-CCS-04' WHERE codigo_terminal = 'PRUEBA-ESTACION';
        RAISE EXCEPTION 'Traslado activo hacia vía cerrada aceptado';
    EXCEPTION WHEN SQLSTATE 'RV001' THEN
        IF SQLERRM <> 'VIA_CERRADA' THEN RAISE; END IF;
    END;

    CALL public.ch_sp_guardar_ruta_fija('Distrito Capital','Libertador','PRUEBA-TRANSBORDO',25,'09:00',
        'bajo','Prueba','2026-10-12','Ruta con vía de paso distinta de la adyacente',v_pasos,true,v_guardada);
    SET CONSTRAINTS ALL IMMEDIATE;
    SET CONSTRAINTS ALL DEFERRED;

    INSERT INTO public.reporte_incidencia (fecha_hora_deteccion,fecha_est_resolucion,narrativa_evento,
        estado_reporte,nivel_severidad,cedula_pasaporte_reporta,codigo_via_afectada)
    VALUES ('2026-12-06 15:00','2026-12-07 15:00','Reporte de prueba','preliminar','bajo','V-28451902','VIA-CCS-03');
    IF NOT public.ch_fn_parada_disponible_transbordo('TERM-CCS-CAP') THEN
        RAISE EXCEPTION 'Un informe preliminar alteró el transbordo';
    END IF;

    BEGIN
        CALL public.ch_sp_guardar_via('VIA-CCS-03','Avenida Urdaneta','avenida','Asfalto',1,
            'cierre total por mantenimiento','["a pie","invalido"]',false,v_codigo);
        RAISE EXCEPTION 'Modo inválido aceptado';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    IF NOT public.ch_fn_parada_disponible_transbordo('TERM-CCS-CAP') THEN
        RAISE EXCEPTION 'Un cierre revertido dejó la parada inactiva';
    END IF;

    UPDATE public.parada_transporte SET estado_disponib = 'en mantenimiento' WHERE codigo_terminal = 'DEMO-CCS-PARADA';
    UPDATE public.via SET estado_via = 'cierre total por mantenimiento' WHERE codigo_via = 'VIA-CCS-03';
    SELECT count(*) INTO v_comprobacion_1 FROM public.parada_transporte
        WHERE codigo_terminal IN ('TERM-CCS-CAP','PRUEBA-ESTACION') AND estado_disponib = 'fuera de servicio';
    SELECT estado_disponib INTO v_comprobacion_2 FROM public.parada_transporte WHERE codigo_terminal='DEMO-CCS-PARADA';
    IF v_comprobacion_1 <> 2
        OR v_comprobacion_2
            IS DISTINCT FROM 'en mantenimiento'
        OR public.ch_fn_parada_disponible_transbordo('TERM-CCS-CAP') THEN
        RAISE EXCEPTION 'Desactivación en cascada incorrecta';
    END IF;
    SELECT resultado INTO v_salida FROM
        public.ch_fn_detalle_ruta('fijas',NULL,'Distrito Capital','Libertador','PRUEBA-TRANSBORDO');
    IF v_salida->>'disponible' IS DISTINCT FROM 'false'
        OR v_salida #>> '{pasos,0,estado}' IS DISTINCT FROM 'PARADA_INDISPONIBLE' THEN
        RAISE EXCEPTION 'El itinerario existente desapareció o sigue disponible: %',v_salida;
    END IF;
    SELECT resultado INTO v_salida FROM public.ch_fn_estimar_trayecto_3d(v_pasos,'a pie');
    IF v_salida #>> '{segmentos,0,estadoOrigen}' IS DISTINCT FROM 'PARADA_INDISPONIBLE'
        OR v_salida->>'minutosMarcha' IS NOT NULL THEN
        RAISE EXCEPTION 'La estimación ofrece un transbordo bloqueado: %',v_salida;
    END IF;
    SELECT resultado INTO v_salida FROM public.ch_fn_listar_puntos_estimacion(0,20,'TERM-CCS-CAP',false);
    IF v_salida->>'totalElements' IS DISTINCT FROM '0' THEN
        RAISE EXCEPTION 'Selector ofrece una parada indisponible';
    END IF;
    BEGIN
        UPDATE public.parada_transporte SET estado_disponib = 'activa' WHERE codigo_terminal = 'TERM-CCS-CAP';
        RAISE EXCEPTION 'Reactivación directa sobre cierre aceptada';
    EXCEPTION WHEN SQLSTATE 'RV001' THEN
        IF SQLERRM <> 'VIA_CERRADA' THEN RAISE; END IF;
    END;
    BEGIN
        CALL public.ch_sp_guardar_ruta_fija('Distrito Capital','Libertador','PRUEBA-NUEVA-TRASBORDO',25,'09:00',
            'bajo','Prueba','2026-10-12','Ruta incompatible',v_pasos,true,v_guardada);
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Nueva ruta fija incompatible aceptada';
    EXCEPTION WHEN SQLSTATE 'RV001' THEN
        IF SQLERRM <> 'PARADA_INDISPONIBLE' THEN RAISE; END IF;
    END;

    UPDATE public.via SET estado_via = 'habilitada' WHERE codigo_via = 'VIA-CCS-03';
    IF public.ch_fn_parada_disponible_transbordo('TERM-CCS-CAP') THEN
        RAISE EXCEPTION 'Reapertura reactivó la parada';
    END IF;
    UPDATE public.parada_transporte SET estado_disponib = 'activa' WHERE codigo_terminal = 'TERM-CCS-CAP';
    IF NOT public.ch_fn_parada_disponible_transbordo('TERM-CCS-CAP') THEN
        RAISE EXCEPTION 'Reactivación manual falló';
    END IF;
    BEGIN
        CALL public.ch_sp_eliminar_parada('TERM-CCS-CAP',v_guardada);
        RAISE EXCEPTION 'Se borró una parada referenciada';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    -- Las cascadas de clave existentes siguen funcionando incluso si
    -- un mismo UPDATE cambia el código de vía y la cierra.
    UPDATE public.via SET codigo_via = 'PRUEBA-VIA-CORO'
    WHERE codigo_via = 'VIA-FAL-01';
    SELECT codigo_via INTO v_comprobacion_3 FROM public.parada_transporte WHERE codigo_terminal = 'TERM-FAL-CORO';
    IF v_comprobacion_3
        IS DISTINCT FROM 'PRUEBA-VIA-CORO' OR NOT public.ch_fn_parada_disponible_transbordo('TERM-FAL-CORO') THEN
        RAISE EXCEPTION 'Cambio de clave de vía afectó una parada activa';
    END IF;
    UPDATE public.via SET codigo_via = 'PRUEBA-CIERRE-CORO', estado_via = 'cierre total por mantenimiento'
    WHERE codigo_via = 'PRUEBA-VIA-CORO';
    PERFORM FROM public.parada_transporte WHERE codigo_terminal = 'TERM-FAL-CORO'
        AND codigo_via = 'PRUEBA-CIERRE-CORO' AND estado_disponib = 'fuera de servicio';
    v_comprobacion_4 := FOUND;
    IF NOT v_comprobacion_4 THEN
        RAISE EXCEPTION 'Cambio de clave y cierre simultáneos incompletos';
    END IF;

END;
$$;
ROLLBACK;
\echo HU-19 a HU-21: CRUD, filtros, rollback, restricciones directas y cierre atómico verificados.
