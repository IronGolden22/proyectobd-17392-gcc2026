-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/install_all.sql
-- Propósito: Orquestador maestro de instalación limpia de toda la base de
--            datos en PostgreSQL (HU-01 a HU-42: Gabriel, Christian, Caroline).
-- Uso:      psql -h localhost -U db_user -d proyectobd -v ON_ERROR_STOP=1 -f database/install_all.sql
-- ============================================================================

\set ON_ERROR_STOP on
BEGIN;

\ir 00_drop/00_drop_all.sql

-- 1. Esquema base y extensiones de módulo
\ir 01_schema/01_territorial_hitos_ra.sql
\ir 01_schema/02_vias_transporte_rutas.sql
\ir 01_schema/03_usuarios_operacion.sql
\ir 01_schema/ch_20_ra.sql
\ir 01_schema/ch_catalogo_recursos_ra.sql
\ir 01_schema/ch_30_promocionesincidencias.sql

-- 2. Funciones auxiliares requeridas por constraints de claves textuales
\ir 03_functions/ch_09_claves_textuales.sql

-- 3. Constraints e índices (FKs estructurales, dominio e integridad)
\ir 02_constraints/01_fk_estructurales_base.sql
\ir 02_constraints/ga_02_chk_dominio_usuarios_perfiles.sql
\ir 02_constraints/ga_03_chk_dominio_hitos_territorial.sql
\ir 02_constraints/04_chk_dominio_resto_esquema.sql
\ir 02_constraints/ch_09_claves_textuales.sql
\ir 02_constraints/ch_10_rutas.sql
\ir 02_constraints/ch_11_itinerarios.sql
\ir 02_constraints/ch_12_transporte.sql
\ir 02_constraints/ch_20_ra.sql
\ir 02_constraints/ch_30_promocionesincidencias.sql
\ir 02_constraints/ch_32_incidencias.sql

-- 4. Funciones de consulta, cálculo y reglas de negocio
\ir 03_functions/ga_01_fn_hash_y_autenticacion.sql
\ir 03_functions/ga_02_fn_consultar_perfil_usuario.sql
\ir 03_functions/ga_03_fn_jerarquia_territorial.sql
\ir 03_functions/ga_04_fn_distancia_3d_hitos.sql
\ir 03_functions/ga_05_fn_ficha_integral_hito.sql
\ir 03_functions/ch_06_fn_sesion_web.sql
\ir 03_functions/ch_10_rutas.sql
\ir 03_functions/ch_11_itinerarios.sql
\ir 03_functions/ch_12_transporte.sql
\ir 03_functions/ch_20_ra.sql
\ir 03_functions/ch_21_ra_cercanos.sql
\ir 03_functions/ch_30_promocionesincidencias.sql
\ir 03_functions/ch_31_cotizacion_promocional.sql
\ir 03_functions/ch_32_incidencias.sql

-- 5. Triggers (HU-01 a HU-42)
\ir 04_triggers/ga_01_trg_normalizar_y_hash_usuarios.sql
\ir 04_triggers/ga_02_trg_disyuncion_usuarios_rm12.sql
\ir 04_triggers/ga_03_trg_completitud_territorial_rm01_rm02.sql
\ir 04_triggers/ga_04_trg_guia_acompana_ruta_rm13.sql
\ir 04_triggers/ga_05_trg_coherencia_hito_acceso_estado.sql
\ir 04_triggers/ch_09_claves_textuales.sql
\ir 04_triggers/ch_10_rutas.sql
\ir 04_triggers/ch_11_itinerarios.sql
\ir 04_triggers/ch_12_transporte.sql
\ir 04_triggers/ch_20_ra.sql
\ir 04_triggers/ch_30_promocionesincidencias.sql
\ir 04_triggers/ch_31_cotizacion_promocional.sql
\ir 04_triggers/06_trg_incidencias_hu29.sql
\ir 04_triggers/07_trg_credenciales_hu33_rm25.sql

-- 6. Procedimientos almacenados y reportes (HU-01 a HU-42)
\ir 05_procedures/ga_01_sp_registrar_visitante.sql
\ir 05_procedures/ga_02_sp_registrar_guia_turistico.sql
\ir 05_procedures/ga_03_sp_registrar_comercio_aliado.sql
\ir 05_procedures/ga_04_sp_registrar_ente_publico.sql
\ir 05_procedures/ga_05_sp_gestionar_estado_cuenta.sql
\ir 05_procedures/ga_06_sp_actualizar_perfil_usuario.sql
\ir 05_procedures/ga_07_sp_registrar_territorio.sql
\ir 05_procedures/ga_08_sp_registrar_y_actualizar_hito.sql
\ir 05_procedures/ch_10_rutas.sql
\ir 05_procedures/ch_11_itinerarios.sql
\ir 05_procedures/ch_12_transporte.sql
\ir 05_procedures/ch_20_ra.sql
\ir 05_procedures/ch_30_promocionesincidencias.sql
\ir 05_procedures/ch_32_incidencias.sql
\ir 05_procedures/09_sp_gestionar_incidencias_hu30_hu31.sql
\ir 05_procedures/10_sp_credenciales_hu32_hu34.sql
\ir 05_procedures/11_sp_evaluaciones_hu35_hu36.sql
\ir 05_procedures/12_sp_moderacion_auditoria_hu37_hu39.sql
\ir 05_procedures/13_sp_reportes_gestion_hu40_hu42.sql

-- 7. Seguridad, roles y mínimo privilegio unificado
\ir 06_security/01_roles_y_privilegios.sql
\ir 06_security/ch_02_sesion_web.sql
\ir 06_security/ch_10_rutas.sql
\ir 06_security/ch_11_itinerarios.sql
\ir 06_security/ch_12_transporte.sql
\ir 06_security/ch_20_ra.sql
\ir 06_security/ch_21_ra_cercanos.sql
\ir 06_security/ch_30_promocionesincidencias.sql
\ir 06_security/ch_31_cotizacion_promocional.sql
\ir 06_security/ch_32_incidencias.sql
\ir 06_security/ch_33_minimo_privilegio_hu15_hu28.sql
\ir 06_security/02_integracion_privilegios_equipo.sql

-- 8. Datos semilla (manteniendo usuarios e inserts del main/Gabriel + módulos ch_*)
\ir 07_seeds/01_datos_prueba_venezuela.sql
\ir 07_seeds/ch_10_rutas.sql
\ir 07_seeds/ch_12_transporte.sql
\ir 07_seeds/ch_30_promocionesincidencias.sql
\ir 07_seeds/ch_32_incidencias.sql

COMMIT;
