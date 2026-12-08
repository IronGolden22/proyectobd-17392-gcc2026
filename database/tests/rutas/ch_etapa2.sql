-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on
BEGIN;
SELECT set_config('rvz_test.pasos', '[
    {"orden":1,"codigoVia":"VIA-CCS-03","codigoTerminal":"TERM-CCS-CAP","tiempoEstanciaMin":5},
    {"orden":2,"codigoVia":"VIA-CCS-01","tiempoEstanciaMin":10,
     "hito":{"estado":"Distrito Capital","municipio":"Libertador","parroquia":"Catedral","nombreHito":"Plaza Bolívar de Caracas"}}
]', true);

SET LOCAL ROLE rvz_app;
CALL public.ch_sp_guardar_ruta_fija('Distrito Capital','Libertador','PRUEBA-TRAZADO',25,'09:00','bajo',
    'Patrimonio','2026-10-12','Circuito de prueba de Catedral',current_setting('rvz_test.pasos')::jsonb,true,NULL);
CALL public.ch_sp_guardar_ruta_fija('Mérida','Libertador','PRUEBA-TRAZADO',25,'09:00','bajo',
    'Patrimonio','2026-10-12','Homónima para comprobar clave territorial',current_setting('rvz_test.pasos')::jsonb,true,NULL);
CALL public.ch_sp_guardar_ruta_dinamica('Distrito Capital','Libertador','PRUEBA-DINAMICA',25,'09:00','bajo',
    'Patrimonio','vehiculo adaptado','V-28451902',current_setting('rvz_test.pasos')::jsonb,true,NULL);
SET CONSTRAINTS ALL IMMEDIATE;
SET CONSTRAINTS ALL DEFERRED;

DO $$
DECLARE
    v_guardada boolean;
    v_resultado jsonb;
    v_comprobacion_1 boolean;
BEGIN
    BEGIN
        UPDATE public.paso_itinerario SET tiempo_estancia_min = 7 WHERE nombre_ruta = 'PRUEBA-DINAMICA';
        RAISE EXCEPTION 'rvz_app tiene DML directo';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
    BEGIN
        CALL public.ch_sp_guardar_ruta_dinamica('Distrito Capital','Libertador','PRUEBA-DINAMICA',25,'09:00',
            'bajo','Patrimonio','a pie','V-30821466',current_setting('rvz_test.pasos')::jsonb,false,v_guardada);
        RAISE EXCEPTION 'Edición por otro visitante aceptada';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
    BEGIN
        CALL public.ch_sp_guardar_ruta_fija('Distrito Capital','Libertador','PRUEBA-ROLLBACK',25,'09:00','bajo',
            'Patrimonio','2026-10-12','Última vía inexistente',
            jsonb_set(current_setting('rvz_test.pasos')::jsonb,'{1,codigoVia}','"NO-EXISTE"'),true,v_guardada);
        RAISE EXCEPTION 'Alta con vía inexistente aceptada';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    PERFORM FROM public.ch_fn_detalle_ruta('fijas',NULL,'Distrito Capital','Libertador','PRUEBA-ROLLBACK');
    v_comprobacion_1 := FOUND;
    IF v_comprobacion_1 THEN
        RAISE EXCEPTION 'Cabecera persistió luego del fallo de FK';
    END IF;

    BEGIN
        CALL public.ch_sp_guardar_ruta_dinamica('Distrito Capital','Libertador','PRUEBA-DINAMICA',42,'09:00',
            'bajo','Patrimonio','vehiculo adaptado','V-28451902',
            jsonb_set(current_setting('rvz_test.pasos')::jsonb,'{1,codigoVia}','"VIA-CCS-02"'),false,v_guardada);
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Modo incompatible aceptado';
    EXCEPTION WHEN SQLSTATE 'RV001' THEN
        IF SQLERRM <> 'MODO_INCOMPATIBLE' THEN RAISE; END IF;
    END;
    SELECT resultado INTO v_resultado FROM
        public.ch_fn_detalle_ruta('dinamicas','V-28451902','Distrito Capital','Libertador','PRUEBA-DINAMICA');
    IF v_resultado->>'duracionEstimada' IS DISTINCT FROM '25.00'
        OR v_resultado #>> '{pasos,1,codigoVia}' IS DISTINCT FROM 'VIA-CCS-01' THEN
        RAISE EXCEPTION 'Edición parcial luego de fallo diferido: %', v_resultado;
    END IF;

    SELECT resultado INTO v_resultado FROM
        public.ch_fn_listar_rutas('fijas',NULL,0,1,'PRUEBA-TRAZADO','nombreRuta','asc',NULL,NULL,NULL);
    IF v_resultado->>'totalElements' IS DISTINCT FROM '2'
        OR v_resultado #>> '{items,0,estadoOrigen}' IS DISTINCT FROM 'Distrito Capital' THEN
        RAISE EXCEPTION 'Clave territorial o paginación incorrecta: %',v_resultado;
    END IF;
    SELECT resultado INTO v_resultado FROM
        public.ch_fn_historial_ruta('Distrito Capital','Libertador','Ruta Histórica Libertadora',NULL,0,20,NULL,'fechaInicio','desc');
    IF (v_resultado->>'totalElements')::int < 1 OR (v_resultado->'items'->0) ? 'cedulaPasaporte' THEN
        RAISE EXCEPTION 'Historial vacío o identidad privada expuesta: %',v_resultado;
    END IF;
END;
$$;

RESET ROLE;
DO $$
DECLARE
    v_guardada boolean;
    v_constraint text;
    v_pasos jsonb := current_setting('rvz_test.pasos')::jsonb;
    v_comprobacion_1 text;
    v_comprobacion_2 bigint;
    v_comprobacion_3 boolean;
BEGIN
    BEGIN
        INSERT INTO public.ruta_turistica VALUES ('Distrito Capital','Libertador','PRUEBA-HUERFANA',15,'09:00','bajo','Prueba');
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Ruta huérfana aceptada';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint <> 'ch_chk_ruta_especializacion' THEN RAISE; END IF;
    END;
    BEGIN
        INSERT INTO public.ruta_dinamica VALUES ('Distrito Capital','Libertador','PRUEBA-TRAZADO','a pie',
            '2026-12-01 09:00','V-28451902');
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Dos subtipos aceptados';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint <> 'ch_chk_ruta_especializacion' THEN RAISE; END IF;
    END;
    BEGIN
        DELETE FROM public.ruta_fija WHERE nombre_estado_origen = 'Distrito Capital' AND nombre_ruta = 'PRUEBA-TRAZADO';
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Baja del único subtipo aceptada';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint <> 'ch_chk_ruta_especializacion' THEN RAISE; END IF;
    END;
    BEGIN
        CALL public.ch_sp_guardar_ruta_fija('Distrito Capital','Libertador','PRUEBA-SIN-PASOS',25,'09:00','bajo',
            'Patrimonio','2026-10-12','Vacía','[]',true,v_guardada);
        RAISE EXCEPTION 'Ruta sin pasos aceptada';
    EXCEPTION WHEN SQLSTATE 'RV001' THEN NULL;
    END;
    BEGIN
        INSERT INTO public.ruta_turistica VALUES ('Distrito Capital','Libertador','PRUEBA-VACIA',15,'09:00','bajo','Prueba');
        INSERT INTO public.ruta_fija VALUES ('Distrito Capital','Libertador','PRUEBA-VACIA','2026-10-12','Sin pasos');
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Una ruta vacía con subtipo válido llegó al COMMIT';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint <> 'ch_chk_ruta_secuencia' THEN RAISE; END IF;
    END;
    BEGIN
        DELETE FROM public.paso_itinerario WHERE nombre_ruta = 'PRUEBA-DINAMICA';
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Baja del último paso aceptada';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint <> 'ch_chk_ruta_secuencia' THEN RAISE; END IF;
    END;
    BEGIN
        UPDATE public.paso_itinerario SET nro_orden_secuencia = 3
        WHERE nombre_ruta = 'PRUEBA-DINAMICA' AND nro_orden_secuencia = 2;
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Se aceptó un hueco';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint <> 'ch_chk_ruta_secuencia' THEN RAISE; END IF;
    END;
    BEGIN
        UPDATE public.paso_itinerario SET nombre_ruta = 'PRUEBA-TRAZADO',nro_orden_secuencia = 3
        WHERE nombre_ruta = 'PRUEBA-DINAMICA' AND nro_orden_secuencia = 1;
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Traslado dejó inválida la ruta de origen';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint <> 'ch_chk_ruta_secuencia' THEN RAISE; END IF;
    END;
    BEGIN
        UPDATE public.paso_itinerario SET nombre_estado_hito = NULL
        WHERE nombre_ruta = 'PRUEBA-DINAMICA' AND nro_orden_secuencia = 2;
        RAISE EXCEPTION 'Clave parcial de hito aceptada';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        UPDATE public.paso_itinerario SET codigo_via = 'VIA-CCS-04'
        WHERE nombre_ruta = 'PRUEBA-DINAMICA' AND nro_orden_secuencia = 2;
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Vía cerrada aceptada por SQL directo';
    EXCEPTION WHEN SQLSTATE 'RV001' THEN
        IF SQLERRM <> 'VIA_CERRADA' THEN RAISE; END IF;
    END;
    UPDATE public.parada_transporte SET estado_disponib = 'en mantenimiento' WHERE codigo_terminal = 'TERM-CCS-CAP';
    BEGIN
        CALL public.ch_sp_guardar_ruta_dinamica('Distrito Capital','Libertador','PRUEBA-DINAMICA',25,'09:00','bajo',
            'Patrimonio','vehiculo adaptado','V-28451902',v_pasos,false,v_guardada);
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Parada inactiva aceptada';
    EXCEPTION WHEN SQLSTATE 'RV001' THEN
        IF SQLERRM <> 'PARADA_INDISPONIBLE' THEN RAISE; END IF;
    END;
    UPDATE public.parada_transporte SET estado_disponib = 'activa' WHERE codigo_terminal = 'TERM-CCS-CAP';
    UPDATE public.hito SET estado_operativo = 'en restauracion' WHERE nombre_hito = 'Plaza Bolívar de Caracas';
    SELECT resultado->>'disponible' INTO v_comprobacion_1 FROM
        public.ch_fn_detalle_ruta('dinamicas','V-28451902','Distrito Capital','Libertador','PRUEBA-DINAMICA');
    IF v_comprobacion_1
        IS DISTINCT FROM 'false' THEN
        RAISE EXCEPTION 'La disponibilidad no se actualizó';
    END IF;
    BEGIN
        CALL public.ch_sp_guardar_ruta_dinamica('Distrito Capital','Libertador','PRUEBA-DINAMICA',25,'09:00','bajo',
            'Patrimonio','vehiculo adaptado','V-28451902',v_pasos,false,v_guardada);
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Hito indisponible aceptado';
    EXCEPTION WHEN SQLSTATE 'RV001' THEN
        IF SQLERRM <> 'HITO_INDISPONIBLE' THEN RAISE; END IF;
    END;
    UPDATE public.hito SET estado_operativo = 'disponible' WHERE nombre_hito = 'Plaza Bolívar de Caracas';

    UPDATE public.ruta_turistica SET nombre_ruta = 'PRUEBA-TRAZADO-CASCADA'
        WHERE nombre_estado_origen = 'Distrito Capital' AND nombre_ruta = 'PRUEBA-TRAZADO';
    SET CONSTRAINTS ALL IMMEDIATE;
    SELECT count(*) INTO v_comprobacion_2 FROM public.paso_itinerario WHERE nombre_ruta = 'PRUEBA-TRAZADO-CASCADA';
    IF v_comprobacion_2 <> 2 THEN
        RAISE EXCEPTION 'Cambio de clave SQL no propagó los pasos';
    END IF;
    SET CONSTRAINTS ALL DEFERRED;
    CALL public.ch_sp_eliminar_ruta('Distrito Capital','Libertador','PRUEBA-TRAZADO-CASCADA','fijas',NULL,v_guardada);
    SET CONSTRAINTS ALL IMMEDIATE;
    PERFORM FROM public.paso_itinerario WHERE nombre_ruta = 'PRUEBA-TRAZADO-CASCADA';
    v_comprobacion_3 := FOUND;
    IF NOT v_guardada OR v_comprobacion_3 THEN
        RAISE EXCEPTION 'Baja en cascada incompleta';
    END IF;
    BEGIN
        CALL public.ch_sp_eliminar_ruta('Distrito Capital','Libertador','Ruta Histórica Libertadora','fijas',NULL,v_guardada);
        RAISE EXCEPTION 'Ruta referenciada eliminada';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
END;
$$;
ROLLBACK;
\echo HU-15 y HU-16: especialización, secuencia, disponibilidad, rollback, titularidad y cascadas verificados.
EXPLAIN (COSTS OFF) SELECT fecha_hora_inicio FROM public.recorrido_realizado
WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) =
    ('Distrito Capital','Libertador','Ruta Histórica Libertadora') ORDER BY fecha_hora_inicio;

-- La semilla es pequeña. Esta consulta comprueba que el índice disponible
-- cubre el prefijo territorial y el orden, sin cambiar la configuración de la base.
BEGIN;
SET LOCAL enable_seqscan = off;
EXPLAIN (COSTS OFF) SELECT fecha_hora_inicio FROM public.recorrido_realizado
WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) =
    ('Distrito Capital','Libertador','Ruta Histórica Libertadora') ORDER BY fecha_hora_inicio;
ROLLBACK;
