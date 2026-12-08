-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE
    v_anclaje record;
    v_comprobacion_1 numeric;
    v_comprobacion_2 boolean;
    v_comprobacion_3 numeric;
    v_comprobacion_4 boolean;
    v_comprobacion_5 numeric;
    v_comprobacion_6 boolean;
BEGIN
    SELECT * INTO STRICT v_anclaje
    FROM public.ch_fn_buscar_anclajes_cercanos_3d(10.506082,-66.912688,909.8,25);
    ASSERT v_anclaje.codigo_recurso_3d = 'AR-CASA-NATAL-PATIO-01';
    ASSERT v_anclaje.altitud_suelo_m = 1.8 AND v_anclaje.altitud_msnm = 909.8;
    ASSERT v_anclaje.distancia_3d_m = 0 AND v_anclaje.azimut = 125.5;
    ASSERT v_anclaje.inclinacion = 5 AND v_anclaje.rotacion = 0 AND v_anclaje.escala_visual = 1;
    ASSERT v_anclaje.tipo_medio = 'model/obj' AND v_anclaje.url = '/ra/casa-natal.obj';
    RAISE NOTICE 'OK posición exacta, datum aproximado, transformación y archivo';

    SELECT distancia_3d_m INTO v_comprobacion_1 FROM public.ch_fn_buscar_anclajes_cercanos_3d(
        10.506082,-66.912688,934.8,100);
    ASSERT v_comprobacion_1 = 25;
    PERFORM FROM public.ch_fn_buscar_anclajes_cercanos_3d(
        10.506082,-66.912688,934.81,100);
    v_comprobacion_2 := FOUND;
    ASSERT NOT v_comprobacion_2;
    SELECT distancia_3d_m INTO v_comprobacion_3 FROM public.ch_fn_buscar_anclajes_cercanos_3d(
        10.506082,-66.912688,914.8,5);
    ASSERT v_comprobacion_3 = 5;
    PERFORM FROM public.ch_fn_buscar_anclajes_cercanos_3d(
        10.506082,-66.912688,914.8,4.99);
    v_comprobacion_4 := FOUND;
    ASSERT NOT v_comprobacion_4;
    RAISE NOTICE 'OK separación vertical, bordes inclusivos y mínimo de radios';

    SELECT distancia_3d_m INTO v_comprobacion_5 FROM public.ch_fn_buscar_anclajes_cercanos_3d(
        10.506082,-66.912588,913.8,25);
    ASSERT v_comprobacion_5 BETWEEN 11 AND 12;
    PERFORM FROM public.ch_fn_buscar_anclajes_cercanos_3d(
        10.506082,-66.911688,909.8,1000);
    v_comprobacion_6 := FOUND;
    ASSERT NOT v_comprobacion_6;
    RAISE NOTICE 'OK combinación horizontal y vertical, y exclusión horizontal';

    BEGIN
        PERFORM public.ch_fn_buscar_anclajes_cercanos_3d(91,0,0,1);
        RAISE EXCEPTION 'Se esperaba latitud inválida';
    EXCEPTION WHEN SQLSTATE 'RV001' THEN NULL;
    END;
    BEGIN
        PERFORM public.ch_fn_buscar_anclajes_cercanos_3d(0,0,'NaN',1);
        RAISE EXCEPTION 'Se esperaba altitud inválida';
    EXCEPTION WHEN SQLSTATE 'RV001' THEN NULL;
    END;
    BEGIN
        PERFORM public.ch_fn_buscar_anclajes_cercanos_3d(0,0,0,'Infinity');
        RAISE EXCEPTION 'Se esperaba radio no finito';
    EXCEPTION WHEN SQLSTATE 'RV001' THEN NULL;
    END;
    BEGIN
        PERFORM public.ch_fn_buscar_anclajes_cercanos_3d(0,0,0,0);
        RAISE EXCEPTION 'Se esperaba radio cero inválido';
    EXCEPTION WHEN SQLSTATE 'RV001' THEN NULL;
    END;
    BEGIN
        PERFORM public.ch_fn_buscar_anclajes_cercanos_3d(0,NULL,0,1);
        RAISE EXCEPTION 'Se esperaba longitud nula inválida';
    EXCEPTION WHEN SQLSTATE 'RV001' THEN NULL;
    END;
    RAISE NOTICE 'OK rechazos SQL de coordenada, nulo, NaN, infinito y radio cero';
END;
$$;

CALL public.ch_sp_guardar_anclaje_ra('Distrito Capital','Libertador','Catedral','Casa Natal del Libertador',
    'AR-BOLIVAR-EC-1874',10.506082,-66.912688,1.8,30,10,15,20,1.5,true,NULL);
CALL public.ch_sp_guardar_anclaje_ra('Distrito Capital','Libertador','Catedral','Casa Natal del Libertador',
    'AR-CASTILLO-CUMANA-3D',10.506082,-66.912688,0.8,270,0,15,20,0.8,true,NULL);

SET LOCAL ROLE rvz_app;
DO $$
DECLARE
    v_orden text[];
BEGIN
    SELECT array_agg(codigo_recurso_3d ORDER BY ordinality) INTO v_orden
    FROM public.ch_fn_buscar_anclajes_cercanos_3d(10.506082,-66.912688,909.8,25) WITH ORDINALITY;
    ASSERT v_orden = ARRAY['AR-BOLIVAR-EC-1874','AR-CASA-NATAL-PATIO-01','AR-CASTILLO-CUMANA-3D'];
    ASSERT NOT has_table_privilege(current_user, 'public.hito', 'SELECT');
    ASSERT NOT has_column_privilege(current_user, 'public.hito', 'altitud_msnm', 'SELECT');
    ASSERT NOT has_function_privilege(current_user,
        'public.fn_calcular_distancia_3d_m(numeric,numeric,numeric,numeric,numeric,numeric)', 'EXECUTE');
    RAISE NOTICE 'OK orden por distancia y clave completa, consulta encapsulada para rvz_app';
END;
$$;
RESET ROLE;

UPDATE public.hito SET altitud_msnm = 1000
WHERE (nombre_estado,nombre_municipio,nombre_parroquia,nombre_hito) =
      ('Distrito Capital','Libertador','Catedral','Casa Natal del Libertador');
DO $$
DECLARE
    v_comprobacion_1 boolean;
    v_comprobacion_2 boolean;
BEGIN
    PERFORM FROM public.ch_fn_buscar_anclajes_cercanos_3d(10.506082,-66.912688,1001.8,1)
        WHERE codigo_recurso_3d = 'AR-CASA-NATAL-PATIO-01' AND distancia_3d_m = 0;
    v_comprobacion_1 := FOUND;
    ASSERT v_comprobacion_1;
    PERFORM FROM public.ch_fn_buscar_anclajes_cercanos_3d(10.506082,-66.912688,909.8,25);
    v_comprobacion_2 := FOUND;
    ASSERT NOT v_comprobacion_2;
    RAISE NOTICE 'OK la altura absoluta se deriva de la altitud actual del hito';
END;
$$;

ROLLBACK;
