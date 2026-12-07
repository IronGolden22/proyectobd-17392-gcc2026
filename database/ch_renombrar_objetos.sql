-- Christian Villera · transición de nombres de HU-15 a HU-28.
-- DDL transaccional. RENAME conserva las dependencias, propietarios y ACL.
DO $renombrar$
DECLARE
    objeto record;
    definicion text;
    identidad text;
    clase text;
    destino text;
    nuevos oid[] := ARRAY[]::oid[];
    rutina oid;
    nombres_rutinas text[] := ARRAY[
        'fn_actor_incidencia_activo', 'fn_bloquear_promociones', 'fn_bloquear_ruta_promocional',
        'fn_buscar_anclajes_cercanos_3d', 'fn_clave_de_ruta_http', 'fn_clave_visible',
        'fn_controlar_agregado_ruta', 'fn_controlar_parada_activa', 'fn_cotizar_experiencia',
        'fn_desactivar_paradas_por_cierre', 'fn_detalle_experiencia', 'fn_detalle_incidencia_propia',
        'fn_detalle_parada', 'fn_detalle_ruta', 'fn_detalle_via',
        'fn_estado_paso_ruta', 'fn_estimar_trayecto_3d', 'fn_historial_ruta',
        'fn_iniciar_sesion_web', 'fn_json_experiencia', 'fn_json_incidencia',
        'fn_listar_experiencias', 'fn_listar_incidencias_propias', 'fn_listar_origenes_ruta',
        'fn_listar_paradas', 'fn_listar_puntos_estimacion', 'fn_listar_rutas',
        'fn_listar_vias', 'fn_normalizar_codigo_promocional', 'fn_normalizar_via',
        'fn_ofertable_experiencia', 'fn_opciones_experiencia', 'fn_parada_disponible_transbordo',
        'fn_puede_gestionar_experiencia', 'fn_ra_detalle', 'fn_ra_listar',
        'fn_ra_registrar_cambio', 'fn_recortar_clave', 'fn_resumen_paradas',
        'fn_resumen_rutas', 'fn_ruta_autorizar', 'fn_ruta_operativa',
        'fn_serializar_hijo_ruta', 'fn_sesion_web_activa', 'fn_trg_bloquear_promociones',
        'fn_trg_normalizar_promocion', 'fn_trg_recortar_nombre', 'fn_trg_validar_promocion',
        'fn_ubicaciones_incidencia', 'fn_validar_estructura_ruta', 'fn_validar_experiencia',
        'fn_validar_paso_ruta', 'sp_eliminar_anclaje_ra', 'sp_eliminar_experiencia',
        'sp_eliminar_parada', 'sp_eliminar_ruta', 'sp_eliminar_via',
        'sp_guardar_anclaje_ra', 'sp_guardar_cabecera_ruta', 'sp_guardar_experiencia',
        'sp_guardar_parada', 'sp_guardar_ruta_dinamica', 'sp_guardar_ruta_fija',
        'sp_guardar_via', 'sp_reemplazar_pasos_ruta', 'sp_registrar_incidencia'
    ];
    etiquetas text[] := ARRAY['chk_exp_hito_disponible', 'chk_exp_hito_itinerario', 'chk_exp_minimo_hitos',
        'chk_parada_via_habilitada', 'chk_paso_ruta_operativo', 'chk_ruta_especializacion', 'chk_ruta_secuencia'];
    patron text;
BEGIN
    FOR objeto IN
        SELECT p.oid, p.proname, p.prokind
        FROM pg_catalog.pg_proc p
        JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public' AND p.proname = ANY(nombres_rutinas)
        ORDER BY p.proname
    LOOP
        identidad := pg_catalog.pg_get_function_identity_arguments(objeto.oid);
        clase := CASE objeto.prokind WHEN 'p' THEN 'PROCEDURE' ELSE 'FUNCTION' END;
        EXECUTE format('ALTER %s public.%I(%s) RENAME TO %I',
            clase, objeto.proname, identidad, 'ch_' || objeto.proname);
        nuevos := array_append(nuevos, objeto.oid);
    END LOOP;

    FOR objeto IN
        SELECT nombre, tipo, tabla, nombre_nuevo FROM (VALUES
        ('chk_exp_codigo_normalizado', 'constraint', 'experiencia_promocional', NULL::text),
        ('chk_exp_codigo_visible', 'constraint', 'experiencia_promocional', NULL::text),
        ('chk_exp_texto', 'constraint', 'experiencia_promocional', NULL::text),
        ('chk_exp_titulo_canonico', 'constraint', 'experiencia_promocional', NULL::text),
        ('chk_exp_valores_finitos', 'constraint', 'experiencia_promocional', NULL::text),
        ('chk_incidencia_fechas_finitas', 'constraint', 'reporte_incidencia', NULL::text),
        ('chk_incidencia_narrativa', 'constraint', 'reporte_incidencia', NULL::text),
        ('chk_incidencia_preliminar_sin_validador', 'constraint', 'reporte_incidencia', NULL::text),
        ('chk_parada_cercania_finita', 'constraint', 'parada_cercana_hito', NULL::text),
        ('chk_parada_codigo_api', 'constraint', 'parada_transporte', NULL::text),
        ('chk_parada_datos_finitos', 'constraint', 'parada_transporte', NULL::text),
        ('chk_paso_estancia_finita', 'constraint', 'paso_itinerario', NULL::text),
        ('chk_ra_parametros_finitos', 'constraint', 'punto_anclaje_ra', NULL::text),
        ('chk_ra_recurso_archivo', 'constraint', 'recurso_3d_ra', NULL::text),
        ('chk_ra_recurso_codigo', 'constraint', 'recurso_3d_ra', NULL::text),
        ('chk_ra_recurso_nombre', 'constraint', 'recurso_3d_ra', NULL::text),
        ('chk_ruta_datos_itinerario', 'constraint', 'ruta_turistica', NULL::text),
        ('chk_ruta_nombre_canonico', 'constraint', 'ruta_turistica', NULL::text),
        ('chk_ruta_preferencia_catalogo', 'constraint', 'ruta_dinamica', NULL::text),
        ('chk_ruta_resena_curaduria', 'constraint', 'ruta_fija', NULL::text),
        ('chk_via_codigo_api', 'constraint', 'via', NULL::text),
        ('chk_via_datos_tramo', 'constraint', 'via', NULL::text),
        ('fk_autorizacion_promocion_guia', 'constraint', 'autorizacion_guia_promocion', NULL::text),
        ('fk_ra_recurso', 'constraint', 'punto_anclaje_ra', NULL::text),
        ('ix_autorizacion_promocion_guia', 'index', NULL, NULL::text),
        ('ix_exp_comercio', 'index', NULL, NULL::text),
        ('ix_exp_guia', 'index', NULL, NULL::text),
        ('ix_exp_hito', 'index', NULL, NULL::text),
        ('ix_exp_ruta', 'index', NULL, NULL::text),
        ('ix_incidencia_ente_reporta', 'index', NULL, NULL::text),
        ('ix_incidencia_ente_validador', 'index', NULL, NULL::text),
        ('ix_incidencia_guia', 'index', NULL, NULL::text),
        ('ix_incidencia_hito', 'index', NULL, NULL::text),
        ('ix_incidencia_via', 'index', NULL, NULL::text),
        ('ix_incidencia_visitante', 'index', NULL, NULL::text),
        ('ix_parada_cercana_hito_clave', 'index', NULL, NULL::text),
        ('ix_parada_via', 'index', NULL, NULL::text),
        ('ix_paso_ruta_hito_promocion', 'index', NULL, NULL::text),
        ('ix_ra_anclaje_recurso', 'index', NULL, NULL::text),
        ('ix_recorrido_ruta_inicio', 'index', NULL, NULL::text),
        ('ix_ruta_dinamica_creador', 'index', NULL, NULL::text),
        ('trg_control_paso_itinerario', 'trigger', 'paso_itinerario', NULL::text),
        ('trg_control_ruta', 'trigger', 'ruta_turistica', NULL::text),
        ('trg_control_ruta_dinamica', 'trigger', 'ruta_dinamica', NULL::text),
        ('trg_control_ruta_fija', 'trigger', 'ruta_fija', NULL::text),
        ('trg_controlar_parada_activa', 'trigger', 'parada_transporte', NULL::text),
        ('trg_desactivar_paradas_por_cierre', 'trigger', 'via', NULL::text),
        ('trg_exp_bloquear', 'trigger', 'experiencia_promocional', NULL::text),
        ('trg_exp_delegacion_bloquear', 'trigger', 'autorizacion_guia_promocion', NULL::text),
        ('trg_exp_guardar_ruta', 'trigger', 'experiencia_promocional', NULL::text),
        ('trg_exp_hito_bloquear', 'trigger', 'experiencia_incluye_hito', NULL::text),
        ('trg_exp_hito_integridad', 'trigger', 'experiencia_incluye_hito', NULL::text),
        ('trg_exp_integridad', 'trigger', 'experiencia_promocional', NULL::text),
        ('trg_exp_normalizar', 'trigger', 'experiencia_promocional', NULL::text),
        ('trg_exp_paso_integridad', 'trigger', 'paso_itinerario', NULL::text),
        ('trg_normalizar_via', 'trigger', 'via', NULL::text),
        ('trg_ra_registrar_cambio', 'trigger', 'punto_anclaje_ra', NULL::text),
        ('trg_recortar_nombre_ruta', 'trigger', 'ruta_turistica', NULL::text),
        ('trg_recortar_titulo_experiencia', 'trigger', 'experiencia_promocional', NULL::text),
        ('trg_serializar_paso_ruta', 'trigger', 'paso_itinerario', NULL::text),
        ('trg_serializar_subtipo_dinamico', 'trigger', 'ruta_dinamica', NULL::text),
        ('trg_serializar_subtipo_fijo', 'trigger', 'ruta_fija', NULL::text),
        ('v_ra_anclajes', 'view', NULL, NULL::text),
        ('v_ra_hitos', 'view', NULL, NULL::text),
        ('v_ra_recursos', 'view', NULL, NULL::text)
        ,
        ('recurso_3d_ra_pkey', 'constraint', 'recurso_3d_ra', 'ch_pk_recurso_3d_ra'),
        ('recurso_3d_ra_url_key', 'constraint', 'recurso_3d_ra', 'ch_uq_recurso_3d_ra_url'),
        ('autorizacion_guia_promocion_pkey', 'constraint', 'autorizacion_guia_promocion', 'ch_pk_autorizacion_guia_promocion'),
        ('autorizacion_guia_promocion_rif_comercio_fkey', 'constraint', 'autorizacion_guia_promocion', 'ch_fk_autorizacion_promocion_comercio'),
        ('control_integridad_promocion_pkey', 'constraint', 'control_integridad_promocion', 'ch_pk_control_integridad_promocion'),
        ('control_integridad_promocion_id_check', 'constraint', 'control_integridad_promocion', 'ch_chk_control_integridad_promocion_id')
        ) nombres(nombre, tipo, tabla, nombre_nuevo)
    LOOP
        destino := coalesce(objeto.nombre_nuevo, 'ch_' || objeto.nombre);
        IF objeto.nombre_nuevo IS NULL THEN etiquetas := array_append(etiquetas, objeto.nombre); END IF;
        CASE objeto.tipo
        WHEN 'constraint' THEN
            PERFORM FROM pg_catalog.pg_constraint
            WHERE conrelid = to_regclass(format('public.%I', objeto.tabla)) AND conname = objeto.nombre;
            IF FOUND THEN
                EXECUTE format('ALTER TABLE public.%I RENAME CONSTRAINT %I TO %I',
                    objeto.tabla, objeto.nombre, destino);
            END IF;
        WHEN 'trigger' THEN
            PERFORM FROM pg_catalog.pg_trigger
            WHERE tgrelid = to_regclass(format('public.%I', objeto.tabla)) AND tgname = objeto.nombre;
            IF FOUND THEN
                EXECUTE format('ALTER TRIGGER %I ON public.%I RENAME TO %I', objeto.nombre, objeto.tabla, destino);
            END IF;
        ELSE
            IF to_regclass(format('public.%I', objeto.nombre)) IS NOT NULL THEN
                clase := CASE objeto.tipo WHEN 'view' THEN 'VIEW' ELSE 'INDEX' END;
                EXECUTE format('ALTER %s public.%I RENAME TO %I', clase, objeto.nombre, destino);
            END IF;
        END CASE;
    END LOOP;

    -- Los cuerpos en texto y el SQL dinámico no se reescriben al cambiar el nombre.
    patron := '\m(' || array_to_string(nombres_rutinas || etiquetas, '|') || ')\M';
    FOREACH rutina IN ARRAY nuevos LOOP
        definicion := pg_catalog.pg_get_functiondef(rutina);
        definicion := regexp_replace(definicion, patron, 'ch_\1', 'g');
        definicion := replace(definicion, '''v_ra_'' || p_lista', '''ch_v_ra_'' || p_lista');
        EXECUTE definicion;
    END LOOP;
END;
$renombrar$;
