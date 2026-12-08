-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/00_drop/00_drop_all.sql
-- Autor:    Gabriel López (C.I. 30.821.466) — Consolidado HU-01 a HU-42
-- Propósito: Limpieza idempotente de objetos de la base de datos en orden
--            inverso de dependencia (triggers, procedimientos, funciones,
--            vistas y tablas del modelo completo).
-- ============================================================================

-- 0. Triggers de HU-15 a HU-42 sobre tablas base
DROP TRIGGER IF EXISTS ch_trg_recortar_nombre_ruta ON public.ruta_turistica;
DROP TRIGGER IF EXISTS ch_trg_recortar_titulo_experiencia ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS ch_trg_exp_normalizar ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS ch_trg_exp_bloquear ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS ch_trg_exp_guardar_ruta ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS ch_trg_exp_hito_bloquear ON public.experiencia_incluye_hito;
DROP TRIGGER IF EXISTS ch_trg_exp_delegacion_bloquear ON public.autorizacion_guia_promocion;
DROP TRIGGER IF EXISTS ch_trg_exp_integridad ON public.experiencia_promocional;
DROP TRIGGER IF EXISTS ch_trg_exp_hito_integridad ON public.experiencia_incluye_hito;
DROP TRIGGER IF EXISTS ch_trg_exp_paso_integridad ON public.paso_itinerario;
DROP TRIGGER IF EXISTS ch_trg_ra_registrar_cambio ON public.punto_anclaje_ra;
DROP TRIGGER IF EXISTS ch_trg_controlar_parada_activa ON public.parada_transporte;
DROP TRIGGER IF EXISTS ch_trg_desactivar_paradas_por_cierre ON public.via;
DROP TRIGGER IF EXISTS ch_trg_serializar_paso_ruta ON public.paso_itinerario;
DROP TRIGGER IF EXISTS ch_trg_serializar_subtipo_fijo ON public.ruta_fija;
DROP TRIGGER IF EXISTS ch_trg_serializar_subtipo_dinamico ON public.ruta_dinamica;
DROP TRIGGER IF EXISTS ch_trg_control_ruta ON public.ruta_turistica;
DROP TRIGGER IF EXISTS ch_trg_control_ruta_fija ON public.ruta_fija;
DROP TRIGGER IF EXISTS ch_trg_control_ruta_dinamica ON public.ruta_dinamica;
DROP TRIGGER IF EXISTS ch_trg_control_paso_itinerario ON public.paso_itinerario;
DROP TRIGGER IF EXISTS ch_trg_normalizar_via ON public.via;
DROP TRIGGER IF EXISTS trg_exp_paso_bloquear ON public.paso_itinerario;
DROP TRIGGER IF EXISTS trg_exp_estado_hito_bloquear ON public.hito;
DROP TRIGGER IF EXISTS trg_incidencias_hu29_emision ON public.reporte_incidencia;
DROP TRIGGER IF EXISTS trg_credencial_acceso_hu33_rm25 ON public.credencial_acceso;

-- 1. Procedimientos almacenados y funciones de HU-29 a HU-42 (Caroline)
DROP PROCEDURE IF EXISTS sp_marcar_credenciales_vencidas(TIMESTAMP, INTEGER);
DROP FUNCTION IF EXISTS fn_metricas_experiencias_credenciales();
DROP FUNCTION IF EXISTS fn_incidencias_activas_criticas(BOOLEAN);
DROP FUNCTION IF EXISTS fn_resumen_credenciales_por_estado();
DROP FUNCTION IF EXISTS fn_resumen_incidencias_por_estado();
DROP PROCEDURE IF EXISTS sp_moderar_evaluacion(VARCHAR, VARCHAR, DATE, VARCHAR, TEXT);
DROP FUNCTION IF EXISTS fn_promedio_evaluacion_experiencia(VARCHAR, DATE);
DROP PROCEDURE IF EXISTS sp_registrar_evaluacion_verificada(VARCHAR, VARCHAR, DATE, INTEGER, TEXT);
DROP PROCEDURE IF EXISTS sp_validar_y_canjear_credencial(VARCHAR, TIMESTAMP);
DROP PROCEDURE IF EXISTS sp_adquirir_credencial_acceso(VARCHAR, TIMESTAMP, INTEGER, NUMERIC, VARCHAR, DATE, VARCHAR, VARCHAR, NUMERIC);
DROP PROCEDURE IF EXISTS sp_prorrogar_o_cerrar_incidencia(INTEGER, VARCHAR, VARCHAR, TIMESTAMP, TEXT);
DROP PROCEDURE IF EXISTS sp_verificar_incidencia_ente(INTEGER, VARCHAR, VARCHAR, BOOLEAN, TIMESTAMP);
DROP FUNCTION IF EXISTS trg_fn_preparar_y_validar_credencial() CASCADE;
DROP FUNCTION IF EXISTS trg_fn_gestionar_emision_incidencia() CASCADE;

-- 2. Procedimientos y funciones de HU-15 a HU-28 (Christian)
DROP PROCEDURE IF EXISTS public.ch_sp_registrar_incidencia;
DROP PROCEDURE IF EXISTS public.ch_sp_eliminar_experiencia;
DROP PROCEDURE IF EXISTS public.ch_sp_guardar_experiencia;
DROP PROCEDURE IF EXISTS public.ch_sp_eliminar_anclaje_ra;
DROP PROCEDURE IF EXISTS public.ch_sp_guardar_anclaje_ra;
DROP PROCEDURE IF EXISTS public.ch_sp_eliminar_parada;
DROP PROCEDURE IF EXISTS public.ch_sp_guardar_parada;
DROP PROCEDURE IF EXISTS public.ch_sp_eliminar_ruta;
DROP PROCEDURE IF EXISTS public.ch_sp_guardar_ruta_dinamica;
DROP PROCEDURE IF EXISTS public.ch_sp_guardar_ruta_fija;
DROP PROCEDURE IF EXISTS public.ch_sp_guardar_cabecera_ruta;
DROP PROCEDURE IF EXISTS public.ch_sp_reemplazar_pasos_ruta;
DROP PROCEDURE IF EXISTS public.ch_sp_eliminar_via;
DROP PROCEDURE IF EXISTS public.ch_sp_guardar_via;
DROP FUNCTION IF EXISTS public.ch_fn_ubicaciones_incidencia;
DROP FUNCTION IF EXISTS public.ch_fn_listar_incidencias_propias;
DROP FUNCTION IF EXISTS public.ch_fn_detalle_incidencia_propia;
DROP FUNCTION IF EXISTS public.ch_fn_json_incidencia;
DROP FUNCTION IF EXISTS public.ch_fn_actor_incidencia_activo;
DROP FUNCTION IF EXISTS public.ch_fn_opciones_experiencia;
DROP FUNCTION IF EXISTS public.ch_fn_cotizar_experiencia;
DROP FUNCTION IF EXISTS public.ch_fn_normalizar_codigo_promocional;
DROP FUNCTION IF EXISTS public.ch_fn_listar_experiencias;
DROP FUNCTION IF EXISTS public.ch_fn_detalle_experiencia;
DROP FUNCTION IF EXISTS public.ch_fn_json_experiencia;
DROP FUNCTION IF EXISTS public.ch_fn_ofertable_experiencia;
DROP FUNCTION IF EXISTS public.ch_fn_puede_gestionar_experiencia;
DROP FUNCTION IF EXISTS public.ch_fn_validar_experiencia;
DROP FUNCTION IF EXISTS public.ch_fn_bloquear_promociones;
DROP FUNCTION IF EXISTS public.ch_fn_buscar_anclajes_cercanos_3d;
DROP FUNCTION IF EXISTS public.ch_fn_ra_detalle;
DROP FUNCTION IF EXISTS public.ch_fn_ra_listar;
DROP FUNCTION IF EXISTS public.ch_fn_listar_paradas;
DROP FUNCTION IF EXISTS public.ch_fn_detalle_parada;
DROP FUNCTION IF EXISTS public.ch_fn_resumen_paradas;
DROP FUNCTION IF EXISTS public.ch_fn_listar_origenes_ruta;
DROP FUNCTION IF EXISTS public.ch_fn_historial_ruta;
DROP FUNCTION IF EXISTS public.ch_fn_detalle_ruta;
DROP FUNCTION IF EXISTS public.ch_fn_listar_rutas;
DROP FUNCTION IF EXISTS public.ch_fn_resumen_rutas;
DROP FUNCTION IF EXISTS public.ch_fn_ruta_operativa;
DROP FUNCTION IF EXISTS public.ch_fn_bloquear_ruta_promocional;
DROP FUNCTION IF EXISTS public.ch_fn_ruta_autorizar;
DROP FUNCTION IF EXISTS public.ch_fn_validar_estructura_ruta;
DROP FUNCTION IF EXISTS public.ch_fn_validar_paso_ruta;
DROP FUNCTION IF EXISTS public.ch_fn_estado_paso_ruta;
DROP FUNCTION IF EXISTS public.ch_fn_listar_puntos_estimacion;
DROP FUNCTION IF EXISTS public.ch_fn_estimar_trayecto_3d;
DROP FUNCTION IF EXISTS public.ch_fn_listar_vias;
DROP FUNCTION IF EXISTS public.ch_fn_detalle_via;
DROP FUNCTION IF EXISTS public.ch_fn_parada_disponible_transbordo;
DROP FUNCTION IF EXISTS public.ch_fn_trg_normalizar_promocion;
DROP FUNCTION IF EXISTS public.ch_fn_trg_validar_promocion;
DROP FUNCTION IF EXISTS public.ch_fn_trg_bloquear_promociones;
DROP FUNCTION IF EXISTS public.ch_fn_ra_registrar_cambio;
DROP FUNCTION IF EXISTS public.ch_fn_desactivar_paradas_por_cierre;
DROP FUNCTION IF EXISTS public.ch_fn_controlar_parada_activa;
DROP FUNCTION IF EXISTS public.ch_fn_controlar_agregado_ruta;
DROP FUNCTION IF EXISTS public.ch_fn_serializar_hijo_ruta;
DROP FUNCTION IF EXISTS public.ch_fn_normalizar_via;
DROP FUNCTION IF EXISTS public.ch_fn_trg_recortar_nombre();
DROP FUNCTION IF EXISTS public.ch_fn_iniciar_sesion_web(VARCHAR, TEXT, VARCHAR);
DROP FUNCTION IF EXISTS public.ch_fn_sesion_web_activa(VARCHAR, VARCHAR, VARCHAR);

DROP VIEW IF EXISTS public.ch_v_ra_anclajes, public.ch_v_ra_hitos, public.ch_v_ra_recursos;
DROP TABLE IF EXISTS public.autorizacion_guia_promocion, public.control_integridad_promocion CASCADE;

-- 3. Procedimientos almacenados (HU-01 a HU-14, Gabriel)
DROP PROCEDURE IF EXISTS ga_sp_actualizar_estado_operativo_hito(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT, TEXT[]);
DROP PROCEDURE IF EXISTS ga_sp_registrar_hito_completo(VARCHAR, VARCHAR, VARCHAR, VARCHAR, NUMERIC, NUMERIC, NUMERIC, VARCHAR, BOOLEAN, TEXT, TEXT[], TEXT[], TEXT[]);
DROP PROCEDURE IF EXISTS ga_sp_registrar_jerarquia_territorial(VARCHAR, VARCHAR, VARCHAR);
DROP PROCEDURE IF EXISTS ga_sp_actualizar_contacto_actor(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT);
DROP PROCEDURE IF EXISTS ga_sp_actualizar_perfil_visitante(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT, TEXT[]);
DROP PROCEDURE IF EXISTS ga_sp_cambiar_estado_cuenta_usuario(VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT);
DROP PROCEDURE IF EXISTS ga_sp_registrar_ente_publico(VARCHAR, TEXT, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR);
DROP PROCEDURE IF EXISTS ga_sp_registrar_comercio_aliado(VARCHAR, TEXT, VARCHAR, VARCHAR, INTEGER, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR);
DROP PROCEDURE IF EXISTS ga_sp_parametrizar_idiomas_zona_guia(VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT[], TEXT[]);
DROP PROCEDURE IF EXISTS ga_sp_registrar_guia_turistico(VARCHAR, VARCHAR, TEXT, VARCHAR, VARCHAR, VARCHAR, INTEGER, NUMERIC, VARCHAR, VARCHAR, TEXT[], TEXT[], VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR);
DROP PROCEDURE IF EXISTS ga_sp_registrar_visitante(VARCHAR, TEXT, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT[]);

-- 4. Funciones de consulta, cálculo y triggers (HU-01 a HU-14, Gabriel)
DROP FUNCTION IF EXISTS ga_fn_catalogo_hitos(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS ga_fn_consultar_ficha_integral_hito(VARCHAR, VARCHAR, VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS ga_fn_buscar_hitos_cercanos_3d(NUMERIC, NUMERIC, NUMERIC, NUMERIC);
DROP FUNCTION IF EXISTS ga_fn_calcular_distancia_3d_m(NUMERIC, NUMERIC, NUMERIC, NUMERIC, NUMERIC, NUMERIC);
DROP FUNCTION IF EXISTS ga_fn_listar_jerarquia_territorial(VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS ga_fn_buscar_guias_disponibles(VARCHAR, VARCHAR, VARCHAR, VARCHAR);
DROP FUNCTION IF EXISTS ga_fn_obtener_perfil_visitante(VARCHAR);
DROP FUNCTION IF EXISTS ga_fn_autenticar_usuario(VARCHAR, TEXT, VARCHAR);
DROP FUNCTION IF EXISTS ga_fn_hash_contrasena(TEXT);

DROP FUNCTION IF EXISTS ga_trg_fn_validar_hito_horario_y_categoria() CASCADE;
DROP FUNCTION IF EXISTS ga_trg_fn_coherencia_hito_before() CASCADE;
DROP FUNCTION IF EXISTS ga_trg_fn_validar_rm13_guia_ruta() CASCADE;
DROP FUNCTION IF EXISTS ga_trg_fn_validar_rm02_municipio_parroquia() CASCADE;
DROP FUNCTION IF EXISTS ga_trg_fn_validar_rm01_estado_municipio() CASCADE;
DROP FUNCTION IF EXISTS ga_trg_fn_validar_disyuncion_usuarios() CASCADE;
DROP FUNCTION IF EXISTS ga_trg_fn_preparar_registro_usuario() CASCADE;

-- 5. Tablas en orden inverso de dependencias
DROP TABLE IF EXISTS reporte_incidencia CASCADE;
DROP TABLE IF EXISTS credencial_acceso CASCADE;
DROP TABLE IF EXISTS evaluacion_experiencia CASCADE;
DROP TABLE IF EXISTS recorrido_realizado CASCADE;
DROP TABLE IF EXISTS visita_hito CASCADE;
DROP TABLE IF EXISTS experiencia_incluye_hito CASCADE;
DROP TABLE IF EXISTS experiencia_promocional CASCADE;
DROP TABLE IF EXISTS acompana_ruta CASCADE;
DROP TABLE IF EXISTS idioma_guia CASCADE;
DROP TABLE IF EXISTS especialidad_guia CASCADE;
DROP TABLE IF EXISTS guia_turistico CASCADE;
DROP TABLE IF EXISTS accesibilidad_visitante CASCADE;
DROP TABLE IF EXISTS paso_itinerario CASCADE;
DROP TABLE IF EXISTS ruta_dinamica CASCADE;
DROP TABLE IF EXISTS ruta_fija CASCADE;
DROP TABLE IF EXISTS ruta_turistica CASCADE;
DROP TABLE IF EXISTS parada_cercana_hito CASCADE;
DROP TABLE IF EXISTS parada_transporte CASCADE;
DROP TABLE IF EXISTS modo_recorrido_via CASCADE;
DROP TABLE IF EXISTS via CASCADE;
DROP TABLE IF EXISTS punto_anclaje_ra CASCADE;
DROP TABLE IF EXISTS public.recurso_3d_ra CASCADE;
DROP TABLE IF EXISTS cronograma_evento_hito CASCADE;
DROP TABLE IF EXISTS horario_hito CASCADE;
DROP TABLE IF EXISTS categoria_hito CASCADE;
DROP TABLE IF EXISTS hito CASCADE;
DROP TABLE IF EXISTS parroquia CASCADE;
DROP TABLE IF EXISTS municipio CASCADE;
DROP TABLE IF EXISTS estado CASCADE;
DROP TABLE IF EXISTS administrador CASCADE;
DROP TABLE IF EXISTS ente_publico CASCADE;
DROP TABLE IF EXISTS comercio_aliado CASCADE;
DROP TABLE IF EXISTS visitante CASCADE;

DROP FUNCTION IF EXISTS public.ch_fn_clave_de_ruta_http(text);
DROP FUNCTION IF EXISTS public.ch_fn_clave_visible(text);
DROP FUNCTION IF EXISTS public.ch_fn_recortar_clave(text);
