-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on
BEGIN;
CREATE TEMP VIEW control_vias AS
    SELECT jsonb_agg(to_jsonb(v) ORDER BY v.codigo_via) AS vias FROM public.via v;
CREATE TEMP VIEW control_hitos AS
    SELECT jsonb_agg(to_jsonb(h) ORDER BY h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre_hito)
        AS hitos FROM public.hito h;
CREATE TEMP VIEW control_paradas AS
    SELECT jsonb_agg(to_jsonb(p) ORDER BY p.codigo_terminal) AS paradas FROM public.parada_transporte p;
CREATE TEMP VIEW control_rutas AS
    SELECT jsonb_agg(to_jsonb(r) ORDER BY r.nombre_estado_origen, r.nombre_municipio_origen, r.nombre_ruta)
        AS rutas FROM public.ruta_turistica r;
CREATE TEMP VIEW estados_antes AS
    SELECT vias, hitos, paradas, rutas
    FROM control_vias CROSS JOIN control_hitos CROSS JOIN control_paradas CROSS JOIN control_rutas;
CREATE TEMP TABLE estados_control AS SELECT * FROM estados_antes;

DO $$
DECLARE
    folio_visitante integer;
    folio_guia integer;
    folio_ignorado integer;
    caso record;
    restriccion text;
    cantidad bigint;
    detalle jsonb;
    v_comprobacion_1 boolean;
    v_comprobacion_2 boolean;
    v_diferencias record;
    v_comprobacion_3 boolean;
    v_comprobacion_4 bigint;
    v_comprobacion_5 boolean;
BEGIN
    CALL public.ch_sp_registrar_incidencia('VISITANTE','V-28451902',NULL,'2026-12-01 10:00:00-04','2026-12-01 10:00:00-04',
        'Charco sobre el acceso al bulevar de San Jacinto.', 'medio', 'VIA-CCS-01', NULL,NULL,NULL,NULL,folio_visitante);
    CALL public.ch_sp_registrar_incidencia('GUIA_TURISTICO','RTN-CCS-1042','LIC-MINTUR-881',
        '2026-12-01 15:30:00+00','2026-12-02 12:00:00-04','Cinta de mantenimiento junto al acceso a Casa Natal.',
        'bajo','VIA-CCS-01','Distrito Capital','Libertador','Catedral','Casa Natal del Libertador',folio_guia);

    ASSERT folio_visitante <> folio_guia;
    PERFORM FROM public.reporte_incidencia WHERE nro_reporte = folio_visitante
        AND cedula_pasaporte_reporta = 'V-28451902' AND nro_rtn_reporta IS NULL AND estado_reporte = 'preliminar'
        AND rif_gub_validador IS NULL AND prorroga_justificada IS NULL;
    v_comprobacion_1 := FOUND;
    ASSERT v_comprobacion_1;
    PERFORM FROM public.reporte_incidencia WHERE nro_reporte = folio_guia
        AND nro_rtn_reporta = 'RTN-CCS-1042' AND cod_licencia_reporta = 'LIC-MINTUR-881'
        AND cedula_pasaporte_reporta IS NULL AND fecha_hora_deteccion = '2026-12-01 11:30:00';
    v_comprobacion_2 := FOUND;
    ASSERT v_comprobacion_2;
    detalle := public.ch_fn_detalle_incidencia_propia('GUIA_TURISTICO','RTN-CCS-1042','LIC-MINTUR-881',folio_guia);
    ASSERT detalle->>'deteccion' = '2026-12-01T15:30:00.000000Z' AND detalle->>'estado' = 'preliminar';
    ASSERT detalle->'hito'->>'nombreHito' = 'Casa Natal del Libertador';
    ASSERT public.ch_fn_detalle_incidencia_propia('VISITANTE','V-28451902',NULL,folio_guia) IS NULL;
    ASSERT public.ch_fn_detalle_incidencia_propia('GUIA_TURISTICO','RTN-CCS-1042','OTRA-LICENCIA',folio_guia) IS NULL;
    SELECT * INTO v_diferencias FROM estados_control EXCEPT SELECT * FROM estados_antes;
    v_comprobacion_3 := FOUND;
    ASSERT NOT v_comprobacion_3;
    SELECT count(*) INTO cantidad FROM public.reporte_incidencia;

    FOR caso IN SELECT * FROM (VALUES
        ('VISITANTE','V-28451902',NULL,'2026-12-02 08:00:00-04'::timestamptz,'Reporte inexistente','bajo',
            'SIN-VIA',NULL,NULL,NULL,NULL,'23503','fk_incidencia_via'),
        ('VISITANTE','V-28451902',NULL,'2026-12-02 08:00:00-04','Objetivo incompleto','bajo',
            'VIA-CCS-01','Distrito Capital',NULL,NULL,NULL,'23503','fk_incidencia_hito'),
        ('VISITANTE','V-28451902',NULL,'2026-12-02 08:00:00-04','Hito inexistente','bajo',
            NULL,'Distrito Capital','Libertador','Catedral','Hito inexistente','23503','fk_incidencia_hito'),
        ('VISITANTE','V-28451902',NULL,'2026-12-02 08:00:00-04','Sin ubicación','bajo',
            NULL,NULL,NULL,NULL,NULL,'23514','chk_incidencia_afecta_al_menos_uno_rm22'),
        ('VISITANTE','V-28451902',NULL,'2026-12-02 08:00:00-04',E' \t\n','bajo',
            'VIA-CCS-01',NULL,NULL,NULL,NULL,'23514','ch_chk_incidencia_narrativa'),
        ('VISITANTE','V-28451902',NULL,'2026-12-02 08:00:00-04',NULL,'bajo',
            'VIA-CCS-01',NULL,NULL,NULL,NULL,'23502',''),
        ('VISITANTE','V-28451902',NULL,'2026-12-01 13:00:00+00','Fecha anterior','bajo',
            'VIA-CCS-01',NULL,NULL,NULL,NULL,'23514','chk_incidencia_dominio'),
        ('VISITANTE','V-28451902',NULL,'infinity','Fecha no finita','bajo',
            'VIA-CCS-01',NULL,NULL,NULL,NULL,'23514','ch_chk_incidencia_fechas_finitas'),
        ('VISITANTE','V-28451902',NULL,'2026-12-02 08:00:00-04','Severidad ajena al catálogo','extremo',
            'VIA-CCS-01',NULL,NULL,NULL,NULL,'23514','chk_incidencia_dominio'),
        ('COMERCIO_ALIADO','J-40123456-7',NULL,'2026-12-02 08:00:00-04','Emisor comercio','bajo',
            'VIA-CCS-01',NULL,NULL,NULL,NULL,'RV032',''),
        ('GUIA_TURISTICO','RTN-CCS-1042','LIC-FALSA','2026-12-02 08:00:00-04','Emisor no válido','bajo',
            'VIA-CCS-01',NULL,NULL,NULL,NULL,'RV032','')
    ) AS t(tipo,id,licencia,resolucion,descripcion,severidad,via,estado,municipio,parroquia,hito,esperado,constraint_esperado)
    LOOP
        BEGIN
            CALL public.ch_sp_registrar_incidencia(caso.tipo,caso.id,caso.licencia,'2026-12-01 10:00:00-04',caso.resolucion,
                caso.descripcion,caso.severidad,caso.via,caso.estado,caso.municipio,caso.parroquia,caso.hito,folio_ignorado);
            RAISE EXCEPTION 'Se esperaba %', caso.esperado;
        EXCEPTION WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
            ASSERT SQLSTATE = caso.esperado AND restriccion = caso.constraint_esperado,
                SQLSTATE || ' / ' || restriccion;
            RAISE NOTICE 'Rechazo esperado % %', SQLSTATE, restriccion;
        END;
    END LOOP;
    SELECT count(*) INTO v_comprobacion_4 FROM public.reporte_incidencia;
    ASSERT v_comprobacion_4 = cantidad;
    BEGIN
        UPDATE public.reporte_incidencia SET rif_gub_validador = 'G-20009876-1' WHERE nro_reporte = folio_visitante;
        RAISE EXCEPTION 'El estado preliminar no admite validador';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
        ASSERT restriccion = 'ch_chk_incidencia_preliminar_sin_validador';
    END;
    ASSERT (public.ch_fn_listar_incidencias_propias('VISITANTE','V-28451902',NULL,4,1,'Charco sobre','nroReporte',false)
        ->>'totalElements')::int = 1;
    SELECT * INTO v_diferencias FROM estados_control EXCEPT SELECT * FROM estados_antes;
    v_comprobacion_5 := FOUND;
    ASSERT NOT v_comprobacion_5;
    RAISE NOTICE 'Vías, hitos, paradas y rutas sin cambios';
END $$;

SET ROLE rvz_app;
DO $$
BEGIN
    ASSERT NOT has_table_privilege(current_user, 'public.reporte_incidencia', 'SELECT,INSERT,UPDATE,DELETE,TRUNCATE');
    ASSERT NOT has_sequence_privilege(current_user, 'public.reporte_incidencia_nro_reporte_seq', 'USAGE,UPDATE');
    ASSERT NOT has_table_privilege('rol_visitante', 'public.reporte_incidencia', 'SELECT,INSERT');
    ASSERT NOT has_table_privilege('rol_guia_turistico', 'public.reporte_incidencia', 'SELECT,INSERT');
    ASSERT public.ch_fn_detalle_incidencia_propia('COMERCIO_ALIADO','J-40123456-7',NULL,1) IS NULL;
END $$;
RESET ROLE;
ROLLBACK;
