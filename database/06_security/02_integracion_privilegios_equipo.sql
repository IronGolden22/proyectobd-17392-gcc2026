-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/06_security/02_integracion_privilegios_equipo.sql
-- Propósito: Armonizar los privilegios de roles funcionales (rol_*) de HU-01..HU-14
--            con los módulos HU-15..HU-28 (Christian) y HU-29..HU-42 (Caroline),
--            para ejecución unificada mediante SET LOCAL ROLE desde db_user.
-- ============================================================================

-- 1. Restaurar gestión directa de punto_anclaje_ra y catálogo recurso_3d_ra para HitoArController (HU-14)
GRANT SELECT, INSERT, UPDATE, DELETE ON public.punto_anclaje_ra
    TO rol_admin_patrimonial, rol_admin_sistema;
GRANT SELECT, INSERT ON public.recurso_3d_ra
    TO rol_admin_patrimonial, rol_admin_sistema;

-- 1a. Restaurar SELECT sin codigo_promocional en experiencia_promocional para consultas de dominio (HU-05)
GRANT SELECT (
    titulo_experiencia, fecha_activacion, descripcion_detallada, precio_total,
    cupo_max_grupo, porcentaje_descuento, fecha_vencimiento, rif_comercio,
    nro_rtn_guia, cod_licencia_guia, nombre_estado_origen, nombre_municipio_origen, nombre_ruta
) ON public.experiencia_promocional
    TO rol_comercio_aliado, rol_visitante, rol_guia_turistico;

-- 1b. Habilitar funciones puras de validación de claves textuales para constraints y triggers
GRANT EXECUTE ON FUNCTION
    public.ch_fn_recortar_clave(text),
    public.ch_fn_clave_visible(text),
    public.ch_fn_clave_de_ruta_http(text)
TO PUBLIC;

-- 1c. Permitir que el trigger trg_fn_gestionar_emision_incidencia valide RE-20
--     tanto desde ch_sp_registrar_incidencia como al verificar/cerrar incidencias
GRANT SELECT (rif) ON public.comercio_aliado
    TO rvz_incidencias_owner, rol_ente_publico, rol_admin_patrimonial, rol_admin_sistema;

-- 1d. Permitir a supervisores (Admin Sistema, Admin Patrimonial) consultar y gestionar incidencias
GRANT SELECT, UPDATE ON public.reporte_incidencia
    TO rol_admin_patrimonial, rol_admin_sistema;
GRANT SELECT (rif_gubernamental, estado_cuenta) ON public.ente_publico
    TO rol_admin_patrimonial;

-- 2. Permitir verificación de sesión web a todos los roles (incluyendo rol_anonimo)
GRANT EXECUTE ON FUNCTION
    public.ch_fn_iniciar_sesion_web(varchar, text, varchar),
    public.ch_fn_sesion_web_activa(varchar, varchar, varchar)
TO rol_anonimo, rol_visitante, rol_guia_turistico, rol_comercio_aliado,
   rol_ente_publico, rol_admin_patrimonial, rol_admin_sistema;

-- 3. Habilitar ejecución de funciones y procedimientos de HU-15 a HU-28 (ch_*)
--    para los roles funcionales usados por PgRoleConfiguration (SET LOCAL ROLE)
GRANT EXECUTE ON FUNCTION
    public.ch_fn_detalle_via(text),
    public.ch_fn_listar_vias(integer, integer, text, text, text, text, text, text),
    public.ch_fn_estimar_trayecto_3d(jsonb, text),
    public.ch_fn_listar_puntos_estimacion(integer, integer, text, boolean),
    public.ch_fn_listar_rutas(text, text, integer, integer, text, text, text, text, text, text),
    public.ch_fn_detalle_ruta(text, text, text, text, text),
    public.ch_fn_historial_ruta(text, text, text, text, integer, integer, text, text, text),
    public.ch_fn_listar_origenes_ruta(integer, integer, text, boolean),
    public.ch_fn_detalle_parada(text),
    public.ch_fn_listar_paradas(integer, integer, text, text, text, text, text, text, boolean),
    public.ch_fn_ra_listar(text, integer, integer, text, text, text, text, text, text, text),
    public.ch_fn_ra_detalle(text, text, text, text, text),
    public.ch_fn_buscar_anclajes_cercanos_3d(numeric, numeric, numeric, numeric),
    public.ch_fn_detalle_experiencia(text, text, text, text, date),
    public.ch_fn_listar_experiencias(text, text, text, integer, integer, text, text, boolean, boolean),
    public.ch_fn_cotizar_experiencia(text, date, integer, date, text),
    public.ch_fn_opciones_experiencia(text, text, text, text, text, text, text, integer, integer, boolean),
    public.ch_fn_detalle_incidencia_propia(text, text, text, integer),
    public.ch_fn_listar_incidencias_propias(text, text, text, integer, integer, text, text, boolean),
    public.ch_fn_ubicaciones_incidencia(text, text, text, text, integer, integer, text, boolean)
TO rol_visitante, rol_guia_turistico, rol_comercio_aliado,
   rol_ente_publico, rol_admin_patrimonial, rol_admin_sistema;

GRANT EXECUTE ON PROCEDURE
    public.ch_sp_guardar_via(text, text, text, text, numeric, text, jsonb, boolean),
    public.ch_sp_eliminar_via(text),
    public.ch_sp_guardar_ruta_fija(text, text, text, numeric, time, text, text, date, text, jsonb, boolean),
    public.ch_sp_guardar_ruta_dinamica(text, text, text, numeric, time, text, text, text, text, jsonb, boolean),
    public.ch_sp_eliminar_ruta(text, text, text, text, text),
    public.ch_sp_guardar_parada(public.parada_transporte, jsonb, boolean),
    public.ch_sp_eliminar_parada(text),
    public.ch_sp_guardar_anclaje_ra(text, text, text, text, text, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, boolean, text),
    public.ch_sp_eliminar_anclaje_ra(text, text, text, text, text),
    public.ch_sp_guardar_experiencia(text, text, text, boolean, text, date, date, text, numeric, numeric, integer, text, text, text, text, text, text, text, jsonb),
    public.ch_sp_eliminar_experiencia(text, text, text, text, date),
    public.ch_sp_registrar_incidencia(text, text, text, timestamptz, timestamptz, text, text, text, text, text, text, text)
TO rol_visitante, rol_guia_turistico, rol_comercio_aliado,
   rol_ente_publico, rol_admin_patrimonial, rol_admin_sistema;

-- 4. Habilitar ejecución de funciones y procedimientos de HU-29 a HU-42 (Caroline)
GRANT EXECUTE ON PROCEDURE
    public.sp_verificar_incidencia_ente(integer, varchar, varchar, boolean, timestamp),
    public.sp_prorrogar_o_cerrar_incidencia(integer, varchar, varchar, timestamp, text)
TO rol_ente_publico, rol_admin_patrimonial, rol_admin_sistema;

GRANT EXECUTE ON PROCEDURE
    public.sp_adquirir_credencial_acceso(varchar, timestamp, integer, numeric, varchar, date, varchar, varchar, numeric),
    public.sp_registrar_evaluacion_verificada(varchar, integer, integer, text, timestamp, varchar, varchar, varchar, varchar, varchar)
TO rol_visitante, rol_admin_sistema;

GRANT EXECUTE ON PROCEDURE
    public.sp_validar_y_canjear_credencial(varchar, timestamp)
TO rol_guia_turistico, rol_comercio_aliado, rol_ente_publico, rol_admin_sistema;

GRANT EXECUTE ON PROCEDURE
    public.sp_moderar_evaluacion(varchar, varchar, text),
    public.sp_marcar_credenciales_vencidas(timestamp, integer)
TO rol_admin_patrimonial, rol_admin_sistema;

GRANT EXECUTE ON FUNCTION
    public.fn_promedio_evaluacion_experiencia(varchar, date)
TO rol_visitante, rol_guia_turistico, rol_comercio_aliado,
   rol_ente_publico, rol_admin_patrimonial, rol_admin_sistema;

GRANT EXECUTE ON FUNCTION
    public.fn_resumen_incidencias_por_estado(),
    public.fn_resumen_credenciales_por_estado(),
    public.fn_incidencias_activas_criticas(boolean),
    public.fn_metricas_experiencias_credenciales()
TO rol_ente_publico, rol_admin_patrimonial, rol_admin_sistema;

-- 4b. Privilegios mínimos sobre tablas de operación (HU-32 a HU-42) para SET LOCAL ROLE
GRANT SELECT ON public.credencial_acceso
    TO rol_visitante, rol_guia_turistico, rol_comercio_aliado,
       rol_ente_publico, rol_admin_patrimonial, rol_admin_sistema;
GRANT INSERT ON public.credencial_acceso
    TO rol_visitante, rol_admin_sistema;
GRANT UPDATE ON public.credencial_acceso
    TO rol_guia_turistico, rol_comercio_aliado, rol_ente_publico,
       rol_admin_patrimonial, rol_admin_sistema;

GRANT SELECT ON public.evaluacion_experiencia
    TO rol_visitante, rol_guia_turistico, rol_comercio_aliado,
       rol_ente_publico, rol_admin_patrimonial, rol_admin_sistema;
GRANT INSERT, UPDATE ON public.evaluacion_experiencia
    TO rol_visitante, rol_admin_sistema;
GRANT UPDATE, DELETE ON public.evaluacion_experiencia
    TO rol_admin_patrimonial, rol_admin_sistema;

GRANT SELECT ON public.recorrido_realizado, public.visita_hito, public.experiencia_incluye_hito
    TO rol_visitante, rol_guia_turistico, rol_comercio_aliado,
       rol_ente_publico, rol_admin_patrimonial, rol_admin_sistema;

GRANT SELECT ON public.experiencia_promocional
    TO rol_ente_publico, rol_admin_patrimonial, rol_admin_sistema;

-- 5. Garantizar acceso completo al usuario técnico de la aplicación (db_user)
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO db_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO db_user;
GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public TO db_user;
GRANT ALL PRIVILEGES ON ALL PROCEDURES IN SCHEMA public TO db_user;
