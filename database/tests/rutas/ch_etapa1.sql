-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on
-- Ejecutar como rvz_owner en rvz_a1 con las semillas base y del módulo.
BEGIN;

CALL public.ch_sp_guardar_via('PRUEBA-VIA', '  Tramo urbano de prueba  ', 'avenida',
    'Asfalto con rampas niveladas', 1.5, 'habilitada',
    '["a pie","bicicleta","transporte publico","vehiculo adaptado"]', true, NULL);

DO $$
DECLARE
    restriccion text;
    salida_codigo text;
    v_comprobacion_1 boolean;
    v_comprobacion_2 boolean;
BEGIN
    PERFORM FROM public.ch_fn_detalle_via('PRUEBA-VIA')
        WHERE "nombreVia" = 'Tramo urbano de prueba' AND cardinality(modos) = 4;
    v_comprobacion_1 := FOUND;
    IF NOT v_comprobacion_1 THEN
        RAISE EXCEPTION 'Alta, normalización o modos incompletos';
    END IF;

    BEGIN
        CALL public.ch_sp_guardar_via('PRUEBA-VIA', 'Cambio que debe revertirse', 'avenida',
            'Asfalto', 0, 'habilitada', '["a pie","z inválido"]', false, salida_codigo);
        RAISE EXCEPTION 'La edición debía fallar';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        IF restriccion <> 'chk_modo_recorrido_catalogo' THEN RAISE; END IF;
    END;
    PERFORM FROM public.ch_fn_detalle_via('PRUEBA-VIA')
        WHERE "nombreVia" = 'Tramo urbano de prueba' AND cardinality(modos) = 4;
    v_comprobacion_2 := FOUND;
    IF NOT v_comprobacion_2 THEN
        RAISE EXCEPTION 'Rollback incompleto';
    END IF;

    BEGIN
        UPDATE public.via SET desnivel_pendiente_3d = 'NaN' WHERE codigo_via = 'PRUEBA-VIA';
        RAISE EXCEPTION 'NaN debía fallar';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        IF restriccion <> 'ch_chk_via_datos_tramo' THEN RAISE; END IF;
    END;
    BEGIN
        UPDATE public.via SET tipo_via = 'escalinata' WHERE codigo_via = 'PRUEBA-VIA';
        RAISE EXCEPTION 'Tipo fuera de catálogo';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        IF restriccion <> 'chk_via_tipo_y_estado' THEN RAISE; END IF;
    END;
    BEGIN
        INSERT INTO public.modo_recorrido_via VALUES ('NO-EXISTE', 'bicicleta');
        RAISE EXCEPTION 'Se aceptó modo huérfano';
    EXCEPTION WHEN foreign_key_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        IF restriccion <> 'fk_modo_recorrido_via' THEN RAISE; END IF;
    END;
    BEGIN
        DELETE FROM public.via WHERE codigo_via = 'VIA-CCS-03';
        RAISE EXCEPTION 'Se eliminó una vía referenciada';
    EXCEPTION WHEN restrict_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        IF restriccion NOT IN ('fk_paso_itinerario_via', 'fk_parada_transporte_via') THEN RAISE; END IF;
    END;
    RAISE NOTICE 'HU-17: alta, cuatro modos, catálogo, NaN, FK y rollback verificados';
END;
$$;

-- Punto controlado con igual altura y distinta posición respecto a Plaza Bolívar.
INSERT INTO public.hito (nombre_estado,nombre_municipio,nombre_parroquia,nombre_hito,
    latitud,longitud,altitud_msnm,estado_operativo,libre_acceso,historia)
VALUES ('Distrito Capital','Libertador','Catedral','Punto geodésico de prueba',
    10.506180,-66.913630,910,'disponible',true,'Coordenada de control para prueba horizontal');

SET LOCAL ROLE rvz_app;
DO $$
DECLARE
    pasos jsonb := '[
        {"orden":1,"codigoVia":"PRUEBA-VIA","tiempoEstanciaMin":5,
         "hito":{"estado":"Distrito Capital","municipio":"Libertador","parroquia":"Catedral","nombreHito":"Plaza Bolívar de Caracas"}},
        {"orden":2,"codigoVia":"PRUEBA-VIA","tiempoEstanciaMin":10,
         "hito":{"estado":"Distrito Capital","municipio":"Libertador","parroquia":"Catedral","nombreHito":"Estatua Ecuestre del Libertador"}}
    ]';
    salida jsonb;
    horizontal jsonb;
    regreso jsonb;
BEGIN
    BEGIN
        DELETE FROM public.via WHERE codigo_via = 'PRUEBA-VIA';
        RAISE EXCEPTION 'rvz_app recibió DML directo';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;

    SELECT resultado INTO salida FROM public.ch_fn_listar_vias(0,1,'escalinata','nombreVia','asc',NULL,NULL,'a pie');
    IF (salida->>'totalElements')::int < 2 OR jsonb_array_length(salida->'items') <> 1 THEN
        RAISE EXCEPTION 'Búsqueda o paginación inválida: %', salida;
    END IF;
    SELECT resultado INTO salida FROM public.ch_fn_listar_vias(999,1,NULL,'codigoVia','asc',NULL,NULL,NULL);
    IF salida->'items' <> '[]'::jsonb OR (salida->>'totalElements')::int = 0 THEN
        RAISE EXCEPTION 'Página vacía perdió el total';
    END IF;
    SELECT resultado INTO salida FROM public.ch_fn_estimar_trayecto_3d(pasos,'a pie');
    IF (salida #>> '{segmentos,0,distanciaHorizontalM}')::numeric IS DISTINCT FROM 0
        OR (salida #>> '{segmentos,0,diferenciaAltitudM}')::numeric IS DISTINCT FROM 4.50
        OR (salida #>> '{segmentos,0,distancia3dM}')::numeric IS DISTINCT FROM 4.50
        OR (salida->>'minutosMarcha')::numeric IS DISTINCT FROM 0.06
        OR (salida->>'minutosTotal')::numeric IS DISTINCT FROM 15.06
        OR (salida #>> '{segmentos,0,conexionVerificada}')::boolean IS DISTINCT FROM false THEN
        RAISE EXCEPTION 'Estimación vertical incorrecta: %', salida;
    END IF;

    pasos := jsonb_set(pasos,'{1,hito,nombreHito}','"Punto geodésico de prueba"');
    SELECT resultado INTO horizontal FROM public.ch_fn_estimar_trayecto_3d(pasos,'a pie');
    SELECT resultado INTO regreso FROM public.ch_fn_estimar_trayecto_3d(
        jsonb_set(jsonb_set(pasos,'{0,hito}',pasos #> '{1,hito}'),'{1,hito}',pasos #> '{0,hito}'),'a pie');
    IF (horizontal #>> '{segmentos,0,diferenciaAltitudM}')::numeric IS DISTINCT FROM 0
        OR (horizontal #>> '{segmentos,0,distancia3dM}')::numeric IS DISTINCT FROM 109.33
        OR horizontal #> '{segmentos,0,distanciaHorizontalM}' IS DISTINCT FROM horizontal #> '{segmentos,0,distancia3dM}'
        OR horizontal #> '{segmentos,0,distancia3dM}' IS DISTINCT FROM regreso #> '{segmentos,0,distancia3dM}' THEN
        RAISE EXCEPTION 'Control horizontal o simetría: %, %', horizontal, regreso;
    END IF;

    SELECT resultado INTO salida FROM public.ch_fn_estimar_trayecto_3d(
        jsonb_set(pasos,'{1,codigoVia}','"VIA-CCS-04"'),'a pie');
    IF salida #>> '{segmentos,0,estadoDestino}' IS DISTINCT FROM 'VIA_CERRADA'
        OR salida->>'minutosMarcha' IS NOT NULL THEN
        RAISE EXCEPTION 'La vía cerrada recibió tiempo de marcha: %', salida;
    END IF;

    SELECT resultado INTO salida FROM public.ch_fn_estimar_trayecto_3d(
        jsonb_set(pasos,'{1,codigoVia}','"VIA-MIR-01"'),'bicicleta');
    IF salida #>> '{segmentos,0,estadoDestino}' IS DISTINCT FROM 'MODO_INCOMPATIBLE'
        OR salida->>'minutosMarcha' IS NOT NULL THEN
        RAISE EXCEPTION 'El modo incompatible recibió tiempo de marcha: %', salida;
    END IF;

    SELECT resultado INTO salida FROM public.ch_fn_estimar_trayecto_3d(
        jsonb_set(pasos,'{1,hito,nombreHito}','"Hito inexistente"'),'a pie');
    IF salida #>> '{segmentos,0,estadoDestino}' IS DISTINCT FROM 'HITO_INEXISTENTE' THEN
        RAISE EXCEPTION 'No se informó referencia inexistente: %', salida;
    END IF;

    BEGIN
        PERFORM * FROM public.ch_fn_estimar_trayecto_3d(jsonb_set(pasos,'{1,orden}','3'),'a pie');
        RAISE EXCEPTION 'Se aceptó una secuencia con huecos';
    EXCEPTION WHEN SQLSTATE 'RV001' THEN NULL;
    END;
    RAISE NOTICE 'HU-18: vertical 4.50 m, horizontal 109.33 m, simetría, total 15.06 min, bloqueos y secuencia';
END;
$$;
ROLLBACK;

EXPLAIN (COSTS OFF)
SELECT modos_recorrido FROM public.modo_recorrido_via
WHERE codigo_via = 'VIA-CCS-03' ORDER BY modos_recorrido;
