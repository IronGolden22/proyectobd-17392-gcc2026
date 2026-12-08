-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on
-- Verifica ACL declaradas en una base de laboratorio sin asumir identidades web.
DO $$
DECLARE
    tabla text;
BEGIN
    IF current_database() <> 'rvz_correcciones' THEN
        RAISE EXCEPTION 'Usa una base desechable rvz_correcciones';
    END IF;
    FOR tabla IN SELECT unnest(ARRAY[
        'ruta_turistica','ruta_fija','ruta_dinamica','paso_itinerario','via',
        'modo_recorrido_via','parada_transporte','parada_cercana_hito','punto_anclaje_ra',
        'recurso_3d_ra','experiencia_promocional','experiencia_incluye_hito',
        'autorizacion_guia_promocion','control_integridad_promocion','reporte_incidencia'
    ]) LOOP
        IF has_table_privilege('rvz_app', 'public.' || tabla, 'SELECT,INSERT,UPDATE,DELETE,TRUNCATE')
            OR has_any_column_privilege('rvz_app', 'public.' || tabla, 'SELECT,INSERT,UPDATE') THEN
            RAISE EXCEPTION 'Acceso directo de rvz_app a %', tabla;
        END IF;
    END LOOP;
    IF has_schema_privilege('rvz_app', 'public', 'CREATE')
        OR has_sequence_privilege('rvz_app', 'public.reporte_incidencia_nro_reporte_seq', 'USAGE,SELECT,UPDATE')
        OR has_function_privilege('rvz_app', 'public.ch_fn_parada_disponible_transbordo(text)', 'EXECUTE')
        OR NOT has_function_privilege('rvz_rutas_owner', 'public.ch_fn_parada_disponible_transbordo(text)', 'EXECUTE')
        OR NOT has_function_privilege('rvz_app', 'public.ch_fn_listar_paradas(integer,integer,text,text,text,text,text,text,boolean)', 'EXECUTE') THEN
        RAISE EXCEPTION 'Privilegios técnicos inesperados';
    END IF;
    IF has_table_privilege('rol_visitante', 'public.ruta_dinamica', 'INSERT,UPDATE,DELETE')
        OR has_table_privilege('rol_visitante', 'public.paso_itinerario', 'INSERT,UPDATE,DELETE')
        OR has_table_privilege('rol_admin_patrimonial', 'public.punto_anclaje_ra', 'INSERT,UPDATE,DELETE')
        OR NOT has_table_privilege('rol_admin_patrimonial', 'public.punto_anclaje_ra', 'SELECT')
        OR NOT has_table_privilege('rol_ente_publico', 'public.reporte_incidencia', 'UPDATE')
        OR NOT has_table_privilege('rol_visitante', 'public.credencial_acceso', 'INSERT') THEN
        RAISE EXCEPTION 'Privilegios funcionales inesperados';
    END IF;
    IF has_table_privilege('rol_comercio_aliado', 'public.experiencia_promocional', 'SELECT,INSERT,UPDATE,DELETE')
        OR has_table_privilege('rol_guia_turistico', 'public.experiencia_promocional', 'SELECT')
        OR has_table_privilege('rol_visitante', 'public.experiencia_promocional', 'SELECT') THEN
        RAISE EXCEPTION 'Acceso directo a experiencias y códigos';
    END IF;
END;
$$;
\echo ACL de HU-15 a HU-28 verificadas sin efectuar DML.
