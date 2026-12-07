-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on
SELECT version();
BEGIN;
INSERT INTO public.hito VALUES
    ('Sucre', 'Sucre', 'Santa Inés', 'Casa Natal del Libertador',
     10.467140, -64.165240, 24, 'disponible', true, 'Hito homónimo de prueba en Cumaná.');

CALL public.ch_sp_guardar_anclaje_ra('Sucre','Sucre','Santa Inés','Casa Natal del Libertador',
    'AR-CASA-NATAL-PATIO-01',90,-180,2,360,5,0,25,1,true,null);
DO $$
DECLARE
    v_pagina jsonb;
    v_constraint text;
    v_anterior timestamptz;
    v_comprobacion_1 numeric;
    v_comprobacion_2 boolean;
    v_comprobacion_3 boolean;
    v_comprobacion_4 boolean;
BEGIN
    v_pagina := public.ch_fn_ra_listar('anclajes', 0, 1, 'Casa Natal', 'latitud', 'desc',
        NULL,NULL,NULL,NULL);
    ASSERT (v_pagina->>'totalElements')::int = 2;
    ASSERT v_pagina #>> '{items,0,estado}' = 'Sucre';
    ASSERT v_pagina #>> '{items,0,latitud}' = '90.000000';
    ASSERT jsonb_array_length(public.ch_fn_ra_listar('anclajes', 50, 1, 'Casa Natal', 'latitud', 'asc',
        NULL,NULL,NULL,NULL)->'items') = 0;
    ASSERT public.ch_fn_ra_listar('anclajes', 0, 10, '', 'nombreHito', 'asc',
        'Sucre','Sucre','Santa Inés','Casa Natal del Libertador')->>'totalElements' = '1';
    RAISE NOTICE 'OK extremos, homónimos, código compartido, búsqueda, orden, paginación y filtro';

    BEGIN
        CALL public.ch_sp_guardar_anclaje_ra('Sucre','Sucre','Santa Inés','Casa Natal del Libertador',
            'AR-CASA-NATAL-PATIO-01',1,2,3,4,5,6,7,8,true,null);
        RAISE EXCEPTION 'Se esperaba duplicado';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'OK duplicado 23505';
    END;

    BEGIN
        CALL public.ch_sp_guardar_anclaje_ra('Sucre','Sucre','Santa Inés','Casa Natal del Libertador',
            'AR-CASA-NATAL-PATIO-01',1,2,3,4,5,6,7,8,false,'NO-AUTORIZADO');
        RAISE EXCEPTION 'Se esperaba rechazo de recurso';
    EXCEPTION WHEN foreign_key_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        ASSERT v_constraint = 'ch_fk_ra_recurso';
    END;
    SELECT latitud INTO v_comprobacion_1 FROM public.ch_fn_ra_detalle('Sucre','Sucre','Santa Inés',
        'Casa Natal del Libertador','AR-CASA-NATAL-PATIO-01');
    ASSERT v_comprobacion_1 = 90;
    RAISE NOTICE 'OK recurso sin catálogo 23503 y rollback de coordenadas y clave';

    BEGIN
        CALL public.ch_sp_guardar_anclaje_ra('Sucre','Sucre','Santa Inés','Hito inexistente',
            'AR-CASA-NATAL-PATIO-01',1,2,3,4,5,6,7,8,true,null);
        RAISE EXCEPTION 'Se esperaba hito inválido';
    EXCEPTION WHEN foreign_key_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        ASSERT v_constraint = 'fk_punto_anclaje_hito';
        RAISE NOTICE 'OK FK compuesta de hito 23503';
    END;

    BEGIN
        UPDATE public.punto_anclaje_ra SET radio_activacion_m = 'NaN'
        WHERE codigo_recurso_3d = 'AR-CASA-NATAL-PATIO-01';
        RAISE EXCEPTION 'Se esperaba rechazo de NaN';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        ASSERT v_constraint = 'ch_chk_ra_parametros_finitos';
        RAISE NOTICE 'OK NaN por DML directo 23514';
    END;
    BEGIN
        UPDATE public.punto_anclaje_ra SET escala_visual = 0
        WHERE codigo_recurso_3d = 'AR-CASA-NATAL-PATIO-01';
        RAISE EXCEPTION 'Se esperaba rechazo de escala cero';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        ASSERT v_constraint = 'chk_ra_coordenadas_y_parametros';
        RAISE NOTICE 'OK escala cero por DML directo 23514';
    END;

    BEGIN
        DELETE FROM public.recurso_3d_ra WHERE codigo_recurso_3d = 'AR-BOLIVAR-EC-1874';
        RAISE EXCEPTION 'Se esperaba referencia restringida';
    EXCEPTION WHEN foreign_key_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        ASSERT v_constraint = 'ch_fk_ra_recurso';
        RAISE NOTICE 'OK recurso referenciado protegido 23503';
    END;

    SELECT "actualizadoEn" INTO STRICT v_anterior FROM public.ch_fn_ra_detalle(
        'Sucre','Sucre','Santa Inés','Casa Natal del Libertador','AR-CASA-NATAL-PATIO-01');
    CALL public.ch_sp_guardar_anclaje_ra('Sucre','Sucre','Santa Inés','Casa Natal del Libertador',
        'AR-CASA-NATAL-PATIO-01',10.467140,-64.165240,1,22,5,-6,15,0.750,false,'AR-CASTILLO-CUMANA-3D');
    PERFORM FROM public.ch_fn_ra_detalle('Sucre','Sucre','Santa Inés',
        'Casa Natal del Libertador','AR-CASA-NATAL-PATIO-01');
    v_comprobacion_2 := FOUND;
    ASSERT NOT v_comprobacion_2;
    PERFORM FROM public.ch_fn_ra_detalle('Sucre','Sucre','Santa Inés',
        'Casa Natal del Libertador','AR-CASTILLO-CUMANA-3D')
        WHERE url = '/ra/castillo-cumana.obj' AND "actualizadoEn" > v_anterior;
    v_comprobacion_3 := FOUND;
    ASSERT v_comprobacion_3;
    CALL public.ch_sp_eliminar_anclaje_ra('Sucre','Sucre','Santa Inés',
        'Casa Natal del Libertador','AR-CASTILLO-CUMANA-3D');
    PERFORM FROM public.ch_fn_ra_detalle('Sucre','Sucre','Santa Inés',
        'Casa Natal del Libertador','AR-CASTILLO-CUMANA-3D');
    v_comprobacion_4 := FOUND;
    ASSERT NOT v_comprobacion_4;
    RAISE NOTICE 'OK reasociación, marca temporal, consulta de archivo y baja';
END;
$$;

EXPLAIN SELECT * FROM public.punto_anclaje_ra
WHERE codigo_recurso_3d = 'AR-CASTILLO-CUMANA-3D';

SET LOCAL ROLE rvz_app;
DO $$
BEGIN
    ASSERT (public.ch_fn_ra_listar('hitos', 0, 20, '', 'nombreHito', 'asc',
        NULL,NULL,NULL,NULL)->>'totalElements')::int > 0;
    BEGIN
        PERFORM 1 FROM public.punto_anclaje_ra;
        RAISE EXCEPTION 'Se esperaba permiso insuficiente';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'OK rvz_app puede listar por rutina y carece de SELECT directo 42501';
    END;
    ASSERT NOT has_table_privilege(current_user, 'public.punto_anclaje_ra', 'INSERT,UPDATE,DELETE,TRUNCATE');
    ASSERT NOT has_schema_privilege(current_user, 'public', 'CREATE');
END;
$$;
ROLLBACK;
