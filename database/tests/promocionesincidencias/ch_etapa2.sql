-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE
    hoy date := (statement_timestamp() AT TIME ZONE 'America/Caracas')::date;
    modelo public.experiencia_promocional%ROWTYPE;
    titulo text := 'Cata de Chuao · prueba SQL de cotización';
    fila record;
    caso record;
BEGIN
    SELECT * INTO STRICT modelo FROM public.experiencia_promocional
        WHERE titulo_experiencia = 'Cata de Barlovento en San Jacinto';
    FOR caso IN SELECT * FROM (VALUES
        (titulo, hoy - 1, hoy + 10, 'CATA-CHUAO-QA'),
        (titulo || ' vencida', hoy - 5, hoy - 2, 'CATA-VENCIDA-QA'),
        (titulo || ' futura', hoy + 1, hoy + 5, 'CATA-FUTURA-QA')
    ) AS t(nombre, inicio, fin, codigo) LOOP
        INSERT INTO public.experiencia_promocional VALUES (
            caso.nombre, caso.inicio, 'Degustación de cacao acompañada en Catedral', 10.05, 3, 50, caso.fin,
            caso.codigo, modelo.rif_comercio, modelo.nro_rtn_guia, modelo.cod_licencia_guia,
            modelo.nombre_estado_origen, modelo.nombre_municipio_origen, modelo.nombre_ruta);
        INSERT INTO public.experiencia_incluye_hito
        SELECT caso.nombre, caso.inicio, nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito
        FROM public.experiencia_incluye_hito
        WHERE (titulo_experiencia, fecha_activacion) = (modelo.titulo_experiencia, modelo.fecha_activacion);
    END LOOP;
    SET CONSTRAINTS ALL IMMEDIATE;
    SET CONSTRAINTS ALL DEFERRED;

    SELECT * INTO STRICT fila FROM public.ch_fn_cotizar_experiencia(titulo, hoy - 1, 3, hoy + 10, ' cata-chuao-qa ');
    ASSERT fila.precio_base = 10.05 AND fila.porcentaje_aplicado = 50 AND fila.total = 5.03 AND fila.descuento = 5.02;
    ASSERT fila.beneficiarios = 3 AND fila.fecha_programada = hoy + 10;
    SELECT * INTO STRICT fila FROM public.ch_fn_cotizar_experiencia(titulo, hoy - 1, 1, hoy);
    ASSERT fila.total = 10.05 AND fila.descuento = 0 AND fila.porcentaje_aplicado = 0;

    FOR caso IN SELECT * FROM (VALUES
        (titulo, hoy - 1, 1, hoy, 'INCORRECTO', 'RV030'),
        (titulo, hoy - 1, 1, hoy, modelo.codigo_promocional::text, 'RV030'),
        (titulo, hoy - 1, 1, hoy, '   ', 'RV030'),
        (titulo, hoy - 1, 0, hoy, NULL, 'RV029'),
        (titulo, hoy - 1, 4, hoy, NULL, 'RV029'),
        (titulo, hoy - 1, NULL, hoy, NULL, 'RV029'),
        (titulo, hoy - 1, 1, hoy - 1, NULL, 'RV027'),
        (titulo, hoy - 1, 1, hoy + 11, NULL, 'RV027'),
        (titulo, hoy - 1, 1, 'infinity'::date, NULL, 'RV027'),
        (titulo || ' vencida', hoy - 5, 1, hoy - 3, 'CATA-VENCIDA-QA', 'RV027'),
        (titulo || ' futura', hoy + 1, 1, hoy + 2, 'CATA-FUTURA-QA', 'RV027'),
        (titulo || ' ausente', hoy, 1, hoy, NULL, 'RV025')
    ) AS t(nombre, inicio, grupo, programada, codigo, esperado) LOOP
        BEGIN
            PERFORM * FROM public.ch_fn_cotizar_experiencia(caso.nombre, caso.inicio, caso.grupo, caso.programada, caso.codigo);
            RAISE EXCEPTION 'Se esperaba %', caso.esperado;
        EXCEPTION WHEN OTHERS THEN
            ASSERT SQLSTATE = caso.esperado, SQLSTATE || ' en ' || caso.nombre;
            RAISE NOTICE 'Rechazo esperado %', SQLSTATE;
        END;
    END LOOP;

    UPDATE public.experiencia_promocional SET porcentaje_descuento = 100 WHERE titulo_experiencia = titulo;
    SELECT * INTO STRICT fila FROM public.ch_fn_cotizar_experiencia(titulo, hoy - 1, 1, hoy, 'CATA-CHUAO-QA');
    ASSERT fila.total = 0 AND fila.descuento = 10.05 AND fila.porcentaje_aplicado = 100;
    UPDATE public.experiencia_promocional SET porcentaje_descuento = 0 WHERE titulo_experiencia = titulo;
    SELECT * INTO STRICT fila FROM public.ch_fn_cotizar_experiencia(titulo, hoy - 1, 1, hoy, 'CATA-CHUAO-QA');
    ASSERT fila.total = 10.05 AND fila.descuento = 0 AND fila.porcentaje_aplicado = 0;
    UPDATE public.experiencia_promocional SET codigo_promocional = NULL, porcentaje_descuento = 50
        WHERE titulo_experiencia = titulo;
    SELECT * INTO STRICT fila FROM public.ch_fn_cotizar_experiencia(titulo, hoy - 1, 1, hoy);
    ASSERT fila.total = 5.03 AND fila.porcentaje_aplicado = 50;
    SET CONSTRAINTS ALL IMMEDIATE;

    UPDATE public.hito SET estado_operativo = 'en restauracion' WHERE nombre_hito = 'Casa Natal del Libertador';
    BEGIN
        PERFORM * FROM public.ch_fn_cotizar_experiencia(titulo, hoy - 1, 1, hoy);
        RAISE EXCEPTION 'Se esperaba rechazo por indisponibilidad';
    EXCEPTION WHEN SQLSTATE 'RV028' THEN
        RAISE NOTICE 'RV028 con un hito en restauración';
    END;
END $$;

SET ROLE rvz_app;
DO $$
BEGIN
    ASSERT has_function_privilege(current_user, 'public.ch_fn_cotizar_experiencia(text,date,integer,date,text)', 'EXECUTE');
    ASSERT NOT has_function_privilege(current_user, 'public.ch_fn_bloquear_promociones()', 'EXECUTE');
    ASSERT NOT has_table_privilege(current_user, 'public.experiencia_promocional', 'SELECT,INSERT,UPDATE,DELETE');
END $$;
RESET ROLE;
ROLLBACK;
