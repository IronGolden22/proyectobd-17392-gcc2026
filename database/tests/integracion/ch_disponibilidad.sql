-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on

BEGIN;
SET LOCAL statement_timeout = '10s';

DO $$
DECLARE
    exp public.experiencia_promocional%ROWTYPE;
    hoy date := (statement_timestamp() AT TIME ZONE 'America/Caracas')::date;
    ruta text := 'Catedral y cacao en San Jacinto';
    codigo text := 'CACAO-SAN-JACINTO';
    primera_via text := 'VIA-CCS-02';
    adyacente text := 'VIA-CCS-03';
    parada text := 'TERM-CCS-CAP';
    folio integer;
    v_comprobacion_1 numeric;
    v_comprobacion_2 text;
    v_comprobacion_3 numeric;
    v_comprobacion_4 bigint;
BEGIN
    IF current_database() <> 'rvz_correcciones' THEN
        RAISE EXCEPTION 'Usa exclusivamente la base desechable rvz_correcciones';
    END IF;
    SELECT * INTO STRICT exp FROM public.experiencia_promocional
    WHERE titulo_experiencia = 'Cata de Barlovento en San Jacinto';

    UPDATE public.paso_itinerario SET codigo_terminal = parada
    WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,nro_orden_secuencia) =
        ('Distrito Capital','Libertador',ruta,1);
    -- El paso extra no forma parte de los hitos incluidos en la experiencia.
    INSERT INTO public.paso_itinerario (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,
        nro_orden_secuencia,tiempo_estancia_min,codigo_via,nombre_estado_hito,nombre_municipio_hito,nombre_parroquia_hito,nombre_hito)
    VALUES ('Distrito Capital','Libertador',ruta,3,10,'VIA-CCS-01','Distrito Capital','Libertador','Altagracia','Panteón Nacional');
    SET CONSTRAINTS ALL IMMEDIATE;
    SET CONSTRAINTS ALL DEFERRED;
    ASSERT public.ch_fn_ruta_operativa('Distrito Capital','Libertador',ruta);
    ASSERT public.ch_fn_ofertable_experiencia(exp.titulo_experiencia,exp.fecha_activacion,exp.fecha_vencimiento);
    SELECT total INTO v_comprobacion_1 FROM public.ch_fn_cotizar_experiencia(exp.titulo_experiencia,exp.fecha_activacion,1,hoy,codigo);
    ASSERT v_comprobacion_1 = 544;

    CALL public.ch_sp_registrar_incidencia('VISITANTE','V-28451902',NULL,
        now(),now() + interval '1 day','Reporte preliminar de prueba','bajo',
        primera_via,NULL,NULL,NULL,NULL,folio);
    SELECT estado_reporte INTO v_comprobacion_2 FROM public.reporte_incidencia WHERE nro_reporte = folio;
    ASSERT v_comprobacion_2 = 'preliminar';
    ASSERT public.ch_fn_ruta_operativa('Distrito Capital','Libertador',ruta);

    FOR i IN 1..5 LOOP
        CASE i
            WHEN 1 THEN
                UPDATE public.via SET estado_via = 'cierre total por mantenimiento' WHERE codigo_via = primera_via;
            WHEN 2 THEN
                UPDATE public.via SET estado_via = 'cierre total por mantenimiento' WHERE codigo_via = adyacente;
            WHEN 3 THEN
                UPDATE public.hito SET estado_operativo = 'en restauracion'
                WHERE nombre_hito = 'Casa Natal del Libertador';
            WHEN 4 THEN
                UPDATE public.parada_transporte SET estado_disponib = 'en mantenimiento' WHERE codigo_terminal = parada;
            WHEN 5 THEN
                UPDATE public.hito SET estado_operativo = 'en restauracion'
                WHERE nombre_hito = 'Panteón Nacional';
        END CASE;
        ASSERT NOT public.ch_fn_ruta_operativa('Distrito Capital','Libertador',ruta);
        ASSERT NOT public.ch_fn_ofertable_experiencia(exp.titulo_experiencia,exp.fecha_activacion,exp.fecha_vencimiento);
        ASSERT (public.ch_fn_opciones_experiencia('COMERCIO_ALIADO','J-40123456-7',NULL,
            NULL,NULL,NULL,ruta,0,20,false)->>'totalElements')::int = 0;
        ASSERT (public.ch_fn_opciones_experiencia('COMERCIO_ALIADO','J-40123456-7',NULL,
            'Distrito Capital','Libertador',ruta,NULL,0,20,false)->>'totalElements')::int = 0;
        ASSERT public.ch_fn_detalle_experiencia('VISITANTE','V-28451902',NULL,
            exp.titulo_experiencia,exp.fecha_activacion) IS NULL;
        ASSERT (public.ch_fn_detalle_experiencia('COMERCIO_ALIADO','J-40123456-7',NULL,
            exp.titulo_experiencia,exp.fecha_activacion)->>'ofertable')::boolean = false;
        BEGIN
            PERFORM public.ch_fn_cotizar_experiencia(exp.titulo_experiencia,exp.fecha_activacion,1,hoy,codigo);
            RAISE EXCEPTION 'Cotización incorrectamente disponible en caso %', i;
        EXCEPTION WHEN SQLSTATE 'RV028' THEN
            NULL;
        END;

        CASE i
            WHEN 1 THEN
                UPDATE public.via SET estado_via = 'habilitada' WHERE codigo_via = primera_via;
            WHEN 2 THEN
                UPDATE public.via SET estado_via = 'habilitada' WHERE codigo_via = adyacente;
                ASSERT NOT public.ch_fn_ruta_operativa('Distrito Capital','Libertador',ruta);
                UPDATE public.parada_transporte SET estado_disponib = 'activa' WHERE codigo_terminal = parada;
            WHEN 3 THEN
                UPDATE public.hito SET estado_operativo = 'disponible'
                WHERE nombre_hito = 'Casa Natal del Libertador';
            WHEN 4 THEN
                UPDATE public.parada_transporte SET estado_disponib = 'activa' WHERE codigo_terminal = parada;
            WHEN 5 THEN
                UPDATE public.hito SET estado_operativo = 'disponible'
                WHERE nombre_hito = 'Panteón Nacional';
        END CASE;
        ASSERT public.ch_fn_ruta_operativa('Distrito Capital','Libertador',ruta);
        ASSERT public.ch_fn_ofertable_experiencia(exp.titulo_experiencia,exp.fecha_activacion,exp.fecha_vencimiento);
        SELECT total INTO v_comprobacion_3 FROM public.ch_fn_cotizar_experiencia(exp.titulo_experiencia,exp.fecha_activacion,1,hoy,codigo);
        ASSERT v_comprobacion_3 = 544;
    END LOOP;
    SELECT count(*) INTO v_comprobacion_4 FROM public.paso_itinerario WHERE nombre_ruta = ruta;
    ASSERT v_comprobacion_4 = 3;
END;
$$;
ROLLBACK;
\echo Disponibilidad cruzada verificada. Cambios de prueba revertidos.
