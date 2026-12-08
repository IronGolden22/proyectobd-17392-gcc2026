-- ============================================================================
-- Script consolidado de inicialización para Docker / PostgreSQL (HU-01 a HU-42)
-- Generado automáticamente a partir de database/install_all.sql
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- Fuente: database/00_drop/00_drop_all.sql
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- Fuente: database/01_schema/01_territorial_hitos_ra.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/01_schema/01_territorial_hitos_ra.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Subsistema 2.1 - División Político-Territorial, Hitos y RA
--           (Historias de Usuario HU-09 a HU-14).
-- Nota:     Las coordenadas 3D emplean tipos numéricos decimales primitivos
--           sin extensiones espaciales, cumpliendo el enunciado del curso.
-- ============================================================================

CREATE TABLE estado (
    nombre_estado VARCHAR(100) PRIMARY KEY
);

CREATE TABLE municipio (
    nombre_estado    VARCHAR(100) NOT NULL,
    nombre_municipio VARCHAR(100) NOT NULL,
    PRIMARY KEY (nombre_estado, nombre_municipio)
);

CREATE TABLE parroquia (
    nombre_estado    VARCHAR(100) NOT NULL,
    nombre_municipio VARCHAR(100) NOT NULL,
    nombre_parroquia VARCHAR(100) NOT NULL,
    PRIMARY KEY (nombre_estado, nombre_municipio, nombre_parroquia)
);

CREATE TABLE hito (
    nombre_estado    VARCHAR(100)  NOT NULL,
    nombre_municipio VARCHAR(100)  NOT NULL,
    nombre_parroquia VARCHAR(100)  NOT NULL,
    nombre_hito      VARCHAR(150)  NOT NULL,
    latitud          NUMERIC(9,6)  NOT NULL,
    longitud         NUMERIC(9,6)  NOT NULL,
    altitud_msnm     NUMERIC(8,2)  NOT NULL,
    estado_operativo VARCHAR(30)   NOT NULL,
    libre_acceso     BOOLEAN       NOT NULL DEFAULT TRUE,
    historia         TEXT          NOT NULL,
    PRIMARY KEY (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
);

CREATE TABLE categoria_hito (
    nombre_estado    VARCHAR(100) NOT NULL,
    nombre_municipio VARCHAR(100) NOT NULL,
    nombre_parroquia VARCHAR(100) NOT NULL,
    nombre_hito      VARCHAR(150) NOT NULL,
    categoria_hito   VARCHAR(30)  NOT NULL,
    PRIMARY KEY (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, categoria_hito)
);

CREATE TABLE horario_hito (
    nombre_estado    VARCHAR(100) NOT NULL,
    nombre_municipio VARCHAR(100) NOT NULL,
    nombre_parroquia VARCHAR(100) NOT NULL,
    nombre_hito      VARCHAR(150) NOT NULL,
    horario_visita   VARCHAR(120) NOT NULL,
    PRIMARY KEY (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, horario_visita)
);

CREATE TABLE cronograma_evento_hito (
    nombre_estado      VARCHAR(100) NOT NULL,
    nombre_municipio   VARCHAR(100) NOT NULL,
    nombre_parroquia   VARCHAR(100) NOT NULL,
    nombre_hito        VARCHAR(150) NOT NULL,
    cronograma_eventos VARCHAR(250) NOT NULL,
    PRIMARY KEY (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, cronograma_eventos)
);

CREATE TABLE punto_anclaje_ra (
    nombre_estado      VARCHAR(100)  NOT NULL,
    nombre_municipio   VARCHAR(100)  NOT NULL,
    nombre_parroquia   VARCHAR(100)  NOT NULL,
    nombre_hito        VARCHAR(150)  NOT NULL,
    codigo_recurso_3d  VARCHAR(80)   NOT NULL,
    latitud_ra         NUMERIC(9,6)  NOT NULL,
    longitud_ra        NUMERIC(9,6)  NOT NULL,
    altitud_suelo      NUMERIC(8,2)  NOT NULL,
    azimut             NUMERIC(6,2)  NOT NULL,
    inclinacion        NUMERIC(6,2)  NOT NULL,
    rotacion           NUMERIC(6,2)  NOT NULL,
    radio_activacion_m NUMERIC(8,2)  NOT NULL,
    escala_visual      NUMERIC(6,3)  NOT NULL,
    PRIMARY KEY (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, codigo_recurso_3d)
);

-- ----------------------------------------------------------------------------
-- Fuente: database/01_schema/02_vias_transporte_rutas.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/01_schema/02_vias_transporte_rutas.sql
-- Autor:    Gabriel López (C.I. 30.821.466) - Estructura base compartida
--           para el equipo (Caroline Corniells / Christian Villera).
-- Alcance:  Subsistema 2.2 - Infraestructura Vial, Transporte y Rutas Turísticas.
-- ============================================================================

CREATE TABLE via (
    codigo_via            VARCHAR(50)  PRIMARY KEY,
    nombre_via            VARCHAR(150) NOT NULL,
    tipo_via              VARCHAR(30)  NOT NULL,
    condicion_terreno     VARCHAR(100) NOT NULL,
    desnivel_pendiente_3d NUMERIC(6,2) NOT NULL DEFAULT 0,
    estado_via            VARCHAR(40)  NOT NULL
);

CREATE TABLE modo_recorrido_via (
    codigo_via      VARCHAR(50) NOT NULL,
    modos_recorrido VARCHAR(30) NOT NULL,
    PRIMARY KEY (codigo_via, modos_recorrido)
);

CREATE TABLE parada_transporte (
    codigo_terminal               VARCHAR(50)   PRIMARY KEY,
    nombre_descriptivo            VARCHAR(150)  NOT NULL,
    modalidad_transp              VARCHAR(30)   NOT NULL,
    tarifa_basica_bs              NUMERIC(12,2) NOT NULL,
    nivel_accesibilidad           VARCHAR(60)   NOT NULL,
    latitud_parada                NUMERIC(9,6)  NOT NULL,
    longitud_parada               NUMERIC(9,6)  NOT NULL,
    altitud_parada                NUMERIC(8,2)  NOT NULL,
    hora_apertura                 TIME          NOT NULL,
    hora_cierre                   TIME          NOT NULL,
    estado_disponib               VARCHAR(30)   NOT NULL,
    frecuencia_paso_min           NUMERIC(6,2)  NOT NULL,
    capacidad_max_espera          INTEGER       NOT NULL,
    tiene_techo                   BOOLEAN       NOT NULL DEFAULT FALSE,
    iluminacion_nocturna          BOOLEAN       NOT NULL DEFAULT FALSE,
    tiene_taquilla                BOOLEAN       NOT NULL DEFAULT FALSE,
    vigilancia_permanente         BOOLEAN       NOT NULL DEFAULT FALSE,
    estacionamiento_transferencia BOOLEAN       NOT NULL DEFAULT FALSE,
    codigo_via                    VARCHAR(50)   NOT NULL
);

CREATE TABLE parada_cercana_hito (
    codigo_terminal  VARCHAR(50)  NOT NULL,
    nombre_estado    VARCHAR(100) NOT NULL,
    nombre_municipio VARCHAR(100) NOT NULL,
    nombre_parroquia VARCHAR(100) NOT NULL,
    nombre_hito      VARCHAR(150) NOT NULL,
    distancia_metros NUMERIC(8,2) NOT NULL,
    PRIMARY KEY (codigo_terminal, nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
);

CREATE TABLE ruta_turistica (
    nombre_estado_origen    VARCHAR(100) NOT NULL,
    nombre_municipio_origen VARCHAR(100) NOT NULL,
    nombre_ruta             VARCHAR(150) NOT NULL,
    duracion_estimada       NUMERIC(8,2) NOT NULL,
    mejor_hora_inicio       TIME         NOT NULL,
    nivel_dificultad        VARCHAR(20)  NOT NULL,
    categoria_tematica      VARCHAR(60)  NOT NULL,
    PRIMARY KEY (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
);

CREATE TABLE ruta_fija (
    nombre_estado_origen    VARCHAR(100) NOT NULL,
    nombre_municipio_origen VARCHAR(100) NOT NULL,
    nombre_ruta             VARCHAR(150) NOT NULL,
    fecha_curaduria         DATE         NOT NULL,
    resena_experto          TEXT         NOT NULL,
    PRIMARY KEY (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
);

CREATE TABLE ruta_dinamica (
    nombre_estado_origen     VARCHAR(100) NOT NULL,
    nombre_municipio_origen  VARCHAR(100) NOT NULL,
    nombre_ruta              VARCHAR(150) NOT NULL,
    pref_transporte          VARCHAR(40)  NOT NULL,
    fecha_generacion         TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    cedula_pasaporte_creador VARCHAR(30)  NOT NULL,
    PRIMARY KEY (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
);

CREATE TABLE paso_itinerario (
    nombre_estado_origen    VARCHAR(100) NOT NULL,
    nombre_municipio_origen VARCHAR(100) NOT NULL,
    nombre_ruta             VARCHAR(150) NOT NULL,
    nro_orden_secuencia     INTEGER      NOT NULL,
    tiempo_estancia_min     NUMERIC(6,2) NOT NULL DEFAULT 0,
    codigo_via              VARCHAR(50)  NOT NULL,
    codigo_terminal         VARCHAR(50)  NULL,
    nombre_estado_hito      VARCHAR(100) NULL,
    nombre_municipio_hito   VARCHAR(100) NULL,
    nombre_parroquia_hito   VARCHAR(100) NULL,
    nombre_hito             VARCHAR(150) NULL,
    PRIMARY KEY (nombre_estado_origen, nombre_municipio_origen, nombre_ruta, nro_orden_secuencia)
);

-- ----------------------------------------------------------------------------
-- Fuente: database/01_schema/03_usuarios_operacion.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/01_schema/03_usuarios_operacion.sql
-- Autor:    Gabriel López (C.I. 30.821.466) - Subsistema de Usuarios/Perfiles
--           (HU-01 a HU-08) y estructura base de operación turística.
-- Alcance:  Subsistema 2.3 - Actores, Experiencias, Visitas, Evaluaciones,
--           Credenciales de Acceso e Incidencias.
-- ============================================================================

-- Tablas de Actores y Perfiles (HU-01 a HU-08 - Gabriel López)
CREATE TABLE visitante (
    cedula_pasaporte    VARCHAR(30)  PRIMARY KEY,
    contrasena          VARCHAR(255) NOT NULL,
    nombres             VARCHAR(100) NOT NULL,
    apellidos           VARCHAR(100) NOT NULL,
    pais_origen         VARCHAR(80)  NOT NULL,
    idioma_nativo       VARCHAR(50)  NOT NULL,
    telefono_emergencia VARCHAR(30)  NOT NULL,
    grupo_sanguineo     VARCHAR(5)   NOT NULL,
    correo_contacto     VARCHAR(150) NULL,
    telefono_contacto   VARCHAR(30)  NULL,
    estado_cuenta       VARCHAR(20)  NOT NULL DEFAULT 'activa'
);

CREATE TABLE accesibilidad_visitante (
    cedula_pasaporte  VARCHAR(30)  NOT NULL,
    req_accesibilidad VARCHAR(100) NOT NULL,
    PRIMARY KEY (cedula_pasaporte, req_accesibilidad)
);

CREATE TABLE guia_turistico (
    nro_rtn               VARCHAR(30)   NOT NULL,
    cod_licencia          VARCHAR(30)   NOT NULL,
    contrasena            VARCHAR(255)  NOT NULL,
    nombres               VARCHAR(100)  NOT NULL,
    apellidos             VARCHAR(100)  NOT NULL,
    acreditacion_oficial  VARCHAR(150)  NOT NULL,
    anos_trayectoria      INTEGER       NOT NULL,
    tarifa_horaria        NUMERIC(12,2) NOT NULL,
    nombre_estado_zona    VARCHAR(100)  NOT NULL,
    nombre_municipio_zona VARCHAR(100)  NOT NULL,
    correo_contacto       VARCHAR(150)  NULL,
    telefono_contacto     VARCHAR(30)   NULL,
    telefono_emergencia   VARCHAR(30)   NULL,
    estado_cuenta         VARCHAR(20)   NOT NULL DEFAULT 'activa',
    PRIMARY KEY (nro_rtn, cod_licencia)
);

CREATE TABLE especialidad_guia (
    nro_rtn        VARCHAR(30)  NOT NULL,
    cod_licencia   VARCHAR(30)  NOT NULL,
    especialidades VARCHAR(100) NOT NULL,
    PRIMARY KEY (nro_rtn, cod_licencia, especialidades)
);

CREATE TABLE idioma_guia (
    nro_rtn           VARCHAR(30) NOT NULL,
    cod_licencia      VARCHAR(30) NOT NULL,
    idiomas_dominados VARCHAR(50) NOT NULL,
    PRIMARY KEY (nro_rtn, cod_licencia, idiomas_dominados)
);

CREATE TABLE acompana_ruta (
    nro_rtn                 VARCHAR(30)  NOT NULL,
    cod_licencia            VARCHAR(30)  NOT NULL,
    nombre_estado_origen    VARCHAR(100) NOT NULL,
    nombre_municipio_origen VARCHAR(100) NOT NULL,
    nombre_ruta             VARCHAR(150) NOT NULL,
    PRIMARY KEY (nro_rtn, cod_licencia, nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
);

CREATE TABLE comercio_aliado (
    rif                 VARCHAR(20)  PRIMARY KEY,
    contrasena          VARCHAR(255) NOT NULL,
    razon_social        VARCHAR(180) NOT NULL,
    categoria_comercial VARCHAR(60)  NOT NULL,
    aforo_max           INTEGER      NOT NULL,
    permiso_sanitario   VARCHAR(60)  NOT NULL,
    cuenta_bancaria     VARCHAR(30)  NOT NULL,
    horario_comercial   VARCHAR(120) NOT NULL,
    correo_contacto     VARCHAR(150) NULL,
    telefono_contacto   VARCHAR(30)  NULL,
    telefono_emergencia VARCHAR(30)  NULL,
    estado_cuenta       VARCHAR(20)  NOT NULL DEFAULT 'activa'
);

CREATE TABLE ente_publico (
    rif_gubernamental    VARCHAR(20)  PRIMARY KEY,
    contrasena           VARCHAR(255) NOT NULL,
    denominacion_oficial VARCHAR(180) NOT NULL,
    nivel_competencia    VARCHAR(20)  NOT NULL,
    funcionario_enlace   VARCHAR(120) NOT NULL,
    decreto_adscripcion  VARCHAR(120) NOT NULL,
    correo_contacto      VARCHAR(150) NULL,
    telefono_contacto    VARCHAR(30)  NULL,
    telefono_emergencia  VARCHAR(30)  NULL,
    estado_cuenta        VARCHAR(20)  NOT NULL DEFAULT 'activa'
);

CREATE TABLE administrador (
    codigo_usuario     VARCHAR(40)  PRIMARY KEY,
    contrasena         VARCHAR(255) NOT NULL,
    nombre_completo    VARCHAR(120) NOT NULL,
    rol_administrativo VARCHAR(30)  NOT NULL,
    correo_contacto    VARCHAR(150) NULL,
    telefono_contacto  VARCHAR(30)  NULL,
    estado_cuenta      VARCHAR(20)  NOT NULL DEFAULT 'activa'
);

-- Tablas de Operación Turística (estructura base unificada para el equipo)
CREATE TABLE experiencia_promocional (
    titulo_experiencia      VARCHAR(150)  NOT NULL,
    fecha_activacion        DATE          NOT NULL,
    descripcion_detallada   TEXT          NOT NULL,
    precio_total            NUMERIC(12,2) NOT NULL,
    cupo_max_grupo          INTEGER       NOT NULL,
    porcentaje_descuento    NUMERIC(5,2)  NOT NULL DEFAULT 0,
    fecha_vencimiento       DATE          NOT NULL,
    codigo_promocional      VARCHAR(40)   NULL,
    rif_comercio            VARCHAR(20)   NOT NULL,
    nro_rtn_guia            VARCHAR(30)   NOT NULL,
    cod_licencia_guia       VARCHAR(30)   NOT NULL,
    nombre_estado_origen    VARCHAR(100)  NOT NULL,
    nombre_municipio_origen VARCHAR(100)  NOT NULL,
    nombre_ruta             VARCHAR(150)  NOT NULL,
    PRIMARY KEY (titulo_experiencia, fecha_activacion)
);

CREATE TABLE experiencia_incluye_hito (
    titulo_experiencia VARCHAR(150) NOT NULL,
    fecha_activacion   DATE         NOT NULL,
    nombre_estado      VARCHAR(100) NOT NULL,
    nombre_municipio   VARCHAR(100) NOT NULL,
    nombre_parroquia   VARCHAR(100) NOT NULL,
    nombre_hito        VARCHAR(150) NOT NULL,
    PRIMARY KEY (titulo_experiencia, fecha_activacion, nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
);

CREATE TABLE visita_hito (
    cedula_pasaporte  VARCHAR(30)  NOT NULL,
    nombre_estado     VARCHAR(100) NOT NULL,
    nombre_municipio  VARCHAR(100) NOT NULL,
    nombre_parroquia  VARCHAR(100) NOT NULL,
    nombre_hito       VARCHAR(150) NOT NULL,
    fecha_hora_visita TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (cedula_pasaporte, nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
);

CREATE TABLE recorrido_realizado (
    cedula_pasaporte        VARCHAR(30)  NOT NULL,
    fecha_hora_inicio       TIMESTAMP    NOT NULL,
    fecha_hora_fin          TIMESTAMP    NULL,
    completado              BOOLEAN      NOT NULL DEFAULT FALSE,
    nombre_estado_origen    VARCHAR(100) NOT NULL,
    nombre_municipio_origen VARCHAR(100) NOT NULL,
    nombre_ruta             VARCHAR(150) NOT NULL,
    PRIMARY KEY (cedula_pasaporte, fecha_hora_inicio)
);

CREATE TABLE evaluacion_experiencia (
    codigo_resena         VARCHAR(50)  PRIMARY KEY,
    calif_estrellas       INTEGER      NOT NULL,
    indice_seguridad      INTEGER      NOT NULL,
    fecha_emision         TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    opinion_detallada     TEXT         NOT NULL,
    cedula_pasaporte      VARCHAR(30)  NOT NULL,
    fecha_hora_inicio_rec TIMESTAMP    NULL,
    nombre_estado_hito    VARCHAR(100) NULL,
    nombre_municipio_hito VARCHAR(100) NULL,
    nombre_parroquia_hito VARCHAR(100) NULL,
    nombre_hito           VARCHAR(150) NULL
);

CREATE TABLE credencial_acceso (
    codigo_verificacion    VARCHAR(50)   PRIMARY KEY,
    fecha_hora_programada  TIMESTAMP     NOT NULL,
    monto_abonado          NUMERIC(12,2) NOT NULL,
    cantidad_beneficiarios INTEGER       NOT NULL,
    estado_pase            VARCHAR(20)   NOT NULL,
    cedula_pasaporte       VARCHAR(30)   NOT NULL,
    titulo_experiencia     VARCHAR(150)  NULL,
    fecha_activacion       DATE          NULL
);

CREATE TABLE reporte_incidencia (
    nro_reporte              SERIAL       PRIMARY KEY,
    fecha_hora_deteccion     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_est_resolucion     TIMESTAMP    NOT NULL,
    prorroga_justificada     TEXT         NULL,
    narrativa_evento         TEXT         NOT NULL,
    estado_reporte           VARCHAR(20)  NOT NULL,
    nivel_severidad          VARCHAR(20)  NOT NULL,
    cedula_pasaporte_reporta VARCHAR(30)  NULL,
    nro_rtn_reporta          VARCHAR(30)  NULL,
    cod_licencia_reporta     VARCHAR(30)  NULL,
    rif_gub_reporta          VARCHAR(20)  NULL,
    rif_gub_validador        VARCHAR(20)  NULL,
    codigo_via_afectada      VARCHAR(50)  NULL,
    nombre_estado_hito       VARCHAR(100) NULL,
    nombre_municipio_hito    VARCHAR(100) NULL,
    nombre_parroquia_hito    VARCHAR(100) NULL,
    nombre_hito_afectado     VARCHAR(150) NULL
);

-- ----------------------------------------------------------------------------
-- Fuente: database/01_schema/ch_20_ra.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE TABLE public.recurso_3d_ra (
    codigo_recurso_3d varchar(80) CONSTRAINT ch_pk_recurso_3d_ra PRIMARY KEY,
    nombre varchar(150) NOT NULL,
    tipo_medio text NOT NULL DEFAULT 'model/obj',
    url text NOT NULL CONSTRAINT ch_uq_recurso_3d_ra_url UNIQUE,
    CONSTRAINT ch_chk_ra_recurso_codigo CHECK (codigo_recurso_3d ~ '^[A-Za-z0-9][A-Za-z0-9_-]*$'),
    CONSTRAINT ch_chk_ra_recurso_nombre CHECK (btrim(nombre) <> ''),
    CONSTRAINT ch_chk_ra_recurso_archivo CHECK (
        tipo_medio = 'model/obj' AND url ~ '^/ra/[a-z0-9][a-z0-9-]*[.]obj$'
    )
);

ALTER TABLE public.punto_anclaje_ra
    ADD COLUMN actualizado_en timestamptz NOT NULL DEFAULT statement_timestamp();

-- ----------------------------------------------------------------------------
-- Fuente: database/01_schema/ch_catalogo_recursos_ra.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Cargar el catálogo antes de instalar su FK, también sobre una base existente.
INSERT INTO public.recurso_3d_ra (codigo_recurso_3d, nombre, url) VALUES
    ('AR-CASA-NATAL-PATIO-01', 'Patio de la Casa Natal', '/ra/casa-natal.obj'),
    ('AR-BOLIVAR-EC-1874', 'Estatua ecuestre de Bolívar', '/ra/estatua-ecuestre.obj'),
    ('AR-CASTILLO-CUMANA-3D', 'Castillo de la Eminencia', '/ra/castillo-cumana.obj')
ON CONFLICT (codigo_recurso_3d) DO NOTHING;

-- ----------------------------------------------------------------------------
-- Fuente: database/01_schema/ch_30_promocionesincidencias.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Delegación explícita del comercio al guía. Solo se administra con el rol instalador.
CREATE TABLE public.autorizacion_guia_promocion (
    rif_comercio varchar(20) CONSTRAINT ch_fk_autorizacion_promocion_comercio REFERENCES public.comercio_aliado(rif) ON UPDATE CASCADE ON DELETE CASCADE,
    nro_rtn varchar(30),
    cod_licencia varchar(30),
    CONSTRAINT ch_pk_autorizacion_guia_promocion PRIMARY KEY (rif_comercio, nro_rtn, cod_licencia),
    CONSTRAINT ch_fk_autorizacion_promocion_guia FOREIGN KEY (nro_rtn, cod_licencia)
        REFERENCES public.guia_turistico(nro_rtn, cod_licencia) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Una fila bloquea escrituras cruzadas incluso con snapshots de REPEATABLE READ.
CREATE TABLE public.control_integridad_promocion (
    id boolean CONSTRAINT ch_pk_control_integridad_promocion PRIMARY KEY
        CONSTRAINT ch_chk_control_integridad_promocion_id CHECK (id),
    turno boolean NOT NULL
);
INSERT INTO public.control_integridad_promocion VALUES (true, false);

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ch_09_claves_textuales.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- White_Space de Unicode. No modifica los espacios interiores ni la capitalización.
CREATE OR REPLACE FUNCTION public.ch_fn_recortar_clave(p_valor text)
RETURNS text LANGUAGE sql IMMUTABLE STRICT SET search_path = pg_catalog AS $$
    SELECT btrim(p_valor,
        U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000')
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_clave_visible(p_valor text)
RETURNS boolean LANGUAGE sql IMMUTABLE STRICT SET search_path = pg_catalog AS $$
    SELECT p_valor <> '' AND p_valor COLLATE "C" !~ U&'[\0001-\001F\007F-\009F]'
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_clave_de_ruta_http(p_valor text)
RETURNS boolean LANGUAGE sql IMMUTABLE STRICT SET search_path = pg_catalog AS $$
    SELECT public.ch_fn_clave_visible(p_valor)
        AND p_valor NOT IN ('.','..')
        AND strpos(p_valor, '/') = 0 AND strpos(p_valor, chr(92)) = 0
$$;

-- Funciones puras, usadas también durante la verificación de CHECK en DML directo.
GRANT EXECUTE ON FUNCTION public.ch_fn_recortar_clave(text), public.ch_fn_clave_visible(text),
    public.ch_fn_clave_de_ruta_http(text) TO PUBLIC;

-- ----------------------------------------------------------------------------
-- Fuente: database/02_constraints/01_fk_estructurales_base.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/02_constraints/01_fk_estructurales_base.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Integridad referencial del Modelo Relacional (RM-01 a RM-19, RM-21).
-- ============================================================================

-- Subsistema 2.1: Jerarquía Político-Territorial, Hitos y RA (RM-01 a RM-04)
ALTER TABLE municipio
    ADD CONSTRAINT ga_fk_municipio_estado
    FOREIGN KEY (nombre_estado)
    REFERENCES estado (nombre_estado)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE parroquia
    ADD CONSTRAINT ga_fk_parroquia_municipio
    FOREIGN KEY (nombre_estado, nombre_municipio)
    REFERENCES municipio (nombre_estado, nombre_municipio)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE hito
    ADD CONSTRAINT ga_fk_hito_parroquia
    FOREIGN KEY (nombre_estado, nombre_municipio, nombre_parroquia)
    REFERENCES parroquia (nombre_estado, nombre_municipio, nombre_parroquia)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE categoria_hito
    ADD CONSTRAINT ga_fk_categoria_hito
    FOREIGN KEY (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE horario_hito
    ADD CONSTRAINT ga_fk_horario_hito
    FOREIGN KEY (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE cronograma_evento_hito
    ADD CONSTRAINT ga_fk_cronograma_evento_hito
    FOREIGN KEY (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE punto_anclaje_ra
    ADD CONSTRAINT ga_fk_punto_anclaje_hito
    FOREIGN KEY (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    ON DELETE CASCADE ON UPDATE CASCADE;

-- Subsistema 2.2: Vías, Transporte y Rutas Turísticas (RM-05 a RM-11)
ALTER TABLE modo_recorrido_via
    ADD CONSTRAINT fk_modo_recorrido_via
    FOREIGN KEY (codigo_via)
    REFERENCES via (codigo_via)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE parada_transporte
    ADD CONSTRAINT fk_parada_transporte_via
    FOREIGN KEY (codigo_via)
    REFERENCES via (codigo_via)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE parada_cercana_hito
    ADD CONSTRAINT fk_parada_cercana_terminal
    FOREIGN KEY (codigo_terminal)
    REFERENCES parada_transporte (codigo_terminal)
    ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT fk_parada_cercana_hito
    FOREIGN KEY (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE ruta_turistica
    ADD CONSTRAINT fk_ruta_turistica_municipio_origen
    FOREIGN KEY (nombre_estado_origen, nombre_municipio_origen)
    REFERENCES municipio (nombre_estado, nombre_municipio)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE ruta_fija
    ADD CONSTRAINT fk_ruta_fija_superclase
    FOREIGN KEY (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
    REFERENCES ruta_turistica (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE ruta_dinamica
    ADD CONSTRAINT fk_ruta_dinamica_superclase
    FOREIGN KEY (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
    REFERENCES ruta_turistica (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
    ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT fk_ruta_dinamica_creador
    FOREIGN KEY (cedula_pasaporte_creador)
    REFERENCES visitante (cedula_pasaporte)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE paso_itinerario
    ADD CONSTRAINT fk_paso_itinerario_ruta
    FOREIGN KEY (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
    REFERENCES ruta_turistica (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
    ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT fk_paso_itinerario_via
    FOREIGN KEY (codigo_via)
    REFERENCES via (codigo_via)
    ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_paso_itinerario_parada
    FOREIGN KEY (codigo_terminal)
    REFERENCES parada_transporte (codigo_terminal)
    ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_paso_itinerario_hito
    FOREIGN KEY (nombre_estado_hito, nombre_municipio_hito, nombre_parroquia_hito, nombre_hito)
    REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

-- Subsistema 2.3: Usuarios y Operación Turística (RM-12 a RM-19, RM-21)
ALTER TABLE accesibilidad_visitante
    ADD CONSTRAINT ga_fk_accesibilidad_visitante
    FOREIGN KEY (cedula_pasaporte)
    REFERENCES visitante (cedula_pasaporte)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE guia_turistico
    ADD CONSTRAINT ga_fk_guia_zona_municipio
    FOREIGN KEY (nombre_estado_zona, nombre_municipio_zona)
    REFERENCES municipio (nombre_estado, nombre_municipio)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE especialidad_guia
    ADD CONSTRAINT ga_fk_especialidad_guia
    FOREIGN KEY (nro_rtn, cod_licencia)
    REFERENCES guia_turistico (nro_rtn, cod_licencia)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE idioma_guia
    ADD CONSTRAINT ga_fk_idioma_guia
    FOREIGN KEY (nro_rtn, cod_licencia)
    REFERENCES guia_turistico (nro_rtn, cod_licencia)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE acompana_ruta
    ADD CONSTRAINT ga_fk_acompana_ruta_guia
    FOREIGN KEY (nro_rtn, cod_licencia)
    REFERENCES guia_turistico (nro_rtn, cod_licencia)
    ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT ga_fk_acompana_ruta_ruta
    FOREIGN KEY (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
    REFERENCES ruta_turistica (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE experiencia_promocional
    ADD CONSTRAINT fk_exp_comercio
    FOREIGN KEY (rif_comercio)
    REFERENCES comercio_aliado (rif)
    ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_exp_guia
    FOREIGN KEY (nro_rtn_guia, cod_licencia_guia)
    REFERENCES guia_turistico (nro_rtn, cod_licencia)
    ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_exp_ruta
    FOREIGN KEY (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
    REFERENCES ruta_turistica (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
    ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_exp_guia_acompana_ruta_rm21
    FOREIGN KEY (nro_rtn_guia, cod_licencia_guia, nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
    REFERENCES acompana_ruta (nro_rtn, cod_licencia, nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE experiencia_incluye_hito
    ADD CONSTRAINT fk_exp_incluye_experiencia
    FOREIGN KEY (titulo_experiencia, fecha_activacion)
    REFERENCES experiencia_promocional (titulo_experiencia, fecha_activacion)
    ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT fk_exp_incluye_hito
    FOREIGN KEY (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE visita_hito
    ADD CONSTRAINT fk_visita_hito_visitante
    FOREIGN KEY (cedula_pasaporte)
    REFERENCES visitante (cedula_pasaporte)
    ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT fk_visita_hito_hito
    FOREIGN KEY (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE recorrido_realizado
    ADD CONSTRAINT fk_recorrido_visitante
    FOREIGN KEY (cedula_pasaporte)
    REFERENCES visitante (cedula_pasaporte)
    ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT fk_recorrido_ruta
    FOREIGN KEY (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
    REFERENCES ruta_turistica (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE evaluacion_experiencia
    ADD CONSTRAINT fk_eval_visitante
    FOREIGN KEY (cedula_pasaporte)
    REFERENCES visitante (cedula_pasaporte)
    ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT fk_eval_recorrido
    FOREIGN KEY (cedula_pasaporte, fecha_hora_inicio_rec)
    REFERENCES recorrido_realizado (cedula_pasaporte, fecha_hora_inicio)
    ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_eval_hito
    FOREIGN KEY (nombre_estado_hito, nombre_municipio_hito, nombre_parroquia_hito, nombre_hito)
    REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE credencial_acceso
    ADD CONSTRAINT fk_credencial_visitante
    FOREIGN KEY (cedula_pasaporte)
    REFERENCES visitante (cedula_pasaporte)
    ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_credencial_experiencia
    FOREIGN KEY (titulo_experiencia, fecha_activacion)
    REFERENCES experiencia_promocional (titulo_experiencia, fecha_activacion)
    MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE reporte_incidencia
    ADD CONSTRAINT fk_incidencia_visitante
    FOREIGN KEY (cedula_pasaporte_reporta)
    REFERENCES visitante (cedula_pasaporte)
    ON DELETE SET NULL ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_guia
    FOREIGN KEY (nro_rtn_reporta, cod_licencia_reporta)
    REFERENCES guia_turistico (nro_rtn, cod_licencia)
    MATCH FULL ON DELETE SET NULL ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_ente_reporta
    FOREIGN KEY (rif_gub_reporta)
    REFERENCES ente_publico (rif_gubernamental)
    ON DELETE SET NULL ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_ente_validador
    FOREIGN KEY (rif_gub_validador)
    REFERENCES ente_publico (rif_gubernamental)
    ON DELETE SET NULL ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_via
    FOREIGN KEY (codigo_via_afectada)
    REFERENCES via (codigo_via)
    ON DELETE SET NULL ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_hito
    FOREIGN KEY (nombre_estado_hito, nombre_municipio_hito, nombre_parroquia_hito, nombre_hito_afectado)
    REFERENCES hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
    MATCH FULL ON DELETE SET NULL ON UPDATE CASCADE;

-- ----------------------------------------------------------------------------
-- Fuente: database/02_constraints/ga_02_chk_dominio_usuarios_perfiles.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/02_constraints/ga_02_chk_dominio_usuarios_perfiles.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Restricciones de dominio y unicidad para actores y perfiles
--           (HU-01 a HU-08, RE-14, RE-15, RE-16).
-- ============================================================================

-- Visitante (HU-01, HU-02, HU-07, HU-08)
ALTER TABLE visitante
    ADD CONSTRAINT ga_chk_visitante_campos_no_vacios
        CHECK (
            BTRIM(cedula_pasaporte) <> '' AND
            BTRIM(contrasena) <> '' AND
            BTRIM(nombres) <> '' AND
            BTRIM(apellidos) <> '' AND
            BTRIM(pais_origen) <> '' AND
            BTRIM(idioma_nativo) <> '' AND
            BTRIM(telefono_emergencia) <> ''
        ),
    ADD CONSTRAINT ga_chk_visitante_grupo_sanguineo
        CHECK (grupo_sanguineo IN ('O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-')),
    ADD CONSTRAINT ga_chk_visitante_estado_cuenta
        CHECK (estado_cuenta IN ('activa', 'suspendida', 'bloqueada')),
    ADD CONSTRAINT ga_chk_visitante_formato_correo
        CHECK (correo_contacto IS NULL OR correo_contacto ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    ADD CONSTRAINT ga_uq_visitante_correo_contacto
        UNIQUE (correo_contacto);

ALTER TABLE accesibilidad_visitante
    ADD CONSTRAINT ga_chk_accesibilidad_no_vacia
        CHECK (BTRIM(req_accesibilidad) <> '');

-- Guía Turístico (HU-03, HU-04, HU-07, HU-08, RE-14)
ALTER TABLE guia_turistico
    ADD CONSTRAINT ga_chk_guia_campos_no_vacios
        CHECK (
            BTRIM(nro_rtn) <> '' AND
            BTRIM(cod_licencia) <> '' AND
            BTRIM(contrasena) <> '' AND
            BTRIM(nombres) <> '' AND
            BTRIM(apellidos) <> '' AND
            BTRIM(acreditacion_oficial) <> ''
        ),
    ADD CONSTRAINT ga_chk_guia_trayectoria_tarifa
        CHECK (anos_trayectoria >= 0 AND tarifa_horaria >= 0),
    ADD CONSTRAINT ga_chk_guia_estado_cuenta
        CHECK (estado_cuenta IN ('activa', 'suspendida', 'bloqueada')),
    ADD CONSTRAINT ga_chk_guia_formato_correo
        CHECK (correo_contacto IS NULL OR correo_contacto ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    ADD CONSTRAINT ga_uq_guia_correo_contacto
        UNIQUE (correo_contacto);

ALTER TABLE especialidad_guia
    ADD CONSTRAINT ga_chk_especialidad_guia_no_vacia
        CHECK (BTRIM(especialidades) <> '');

ALTER TABLE idioma_guia
    ADD CONSTRAINT ga_chk_idioma_guia_no_vacio
        CHECK (BTRIM(idiomas_dominados) <> '');

-- Comercio Aliado (HU-05, HU-07, HU-08, RE-15)
ALTER TABLE comercio_aliado
    ADD CONSTRAINT ga_chk_comercio_campos_no_vacios
        CHECK (
            BTRIM(rif) <> '' AND
            BTRIM(contrasena) <> '' AND
            BTRIM(razon_social) <> '' AND
            BTRIM(categoria_comercial) <> '' AND
            BTRIM(permiso_sanitario) <> '' AND
            BTRIM(cuenta_bancaria) <> '' AND
            BTRIM(horario_comercial) <> ''
        ),
    ADD CONSTRAINT ga_chk_comercio_formato_rif
        CHECK (rif ~ '^[JVEGP]-[0-9]{8}-[0-9]$'),
    ADD CONSTRAINT ga_chk_comercio_aforo_positivo
        CHECK (aforo_max > 0),
    ADD CONSTRAINT ga_chk_comercio_estado_cuenta
        CHECK (estado_cuenta IN ('activa', 'suspendida', 'bloqueada')),
    ADD CONSTRAINT ga_chk_comercio_formato_correo
        CHECK (correo_contacto IS NULL OR correo_contacto ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    ADD CONSTRAINT ga_uq_comercio_razon_social
        UNIQUE (razon_social),
    ADD CONSTRAINT ga_uq_comercio_correo_contacto
        UNIQUE (correo_contacto);

-- Ente Público (HU-06, HU-07, HU-08, RE-16)
ALTER TABLE ente_publico
    ADD CONSTRAINT ga_chk_ente_campos_no_vacios
        CHECK (
            BTRIM(rif_gubernamental) <> '' AND
            BTRIM(contrasena) <> '' AND
            BTRIM(denominacion_oficial) <> '' AND
            BTRIM(funcionario_enlace) <> '' AND
            BTRIM(decreto_adscripcion) <> ''
        ),
    ADD CONSTRAINT ga_chk_ente_formato_rif
        CHECK (rif_gubernamental ~ '^G-[0-9]{8}-[0-9]$'),
    ADD CONSTRAINT ga_chk_ente_nivel_competencia
        CHECK (nivel_competencia IN ('nacional', 'estadal', 'municipal')),
    ADD CONSTRAINT ga_chk_ente_estado_cuenta
        CHECK (estado_cuenta IN ('activa', 'suspendida', 'bloqueada')),
    ADD CONSTRAINT ga_chk_ente_formato_correo
        CHECK (correo_contacto IS NULL OR correo_contacto ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    ADD CONSTRAINT ga_uq_ente_denominacion_oficial
        UNIQUE (denominacion_oficial),
    ADD CONSTRAINT ga_uq_ente_correo_contacto
        UNIQUE (correo_contacto);

-- Administrador de Plataforma (Patrimonial / Sistema)
ALTER TABLE administrador
    ADD CONSTRAINT ga_chk_administrador_campos_no_vacios
        CHECK (
            BTRIM(codigo_usuario) <> '' AND
            BTRIM(contrasena) <> '' AND
            BTRIM(nombre_completo) <> ''
        ),
    ADD CONSTRAINT ga_chk_administrador_rol
        CHECK (rol_administrativo IN ('ADMIN_PATRIMONIAL', 'ADMIN_SISTEMA')),
    ADD CONSTRAINT ga_chk_administrador_estado_cuenta
        CHECK (estado_cuenta IN ('activa', 'suspendida', 'bloqueada')),
    ADD CONSTRAINT ga_chk_administrador_formato_correo
        CHECK (correo_contacto IS NULL OR correo_contacto ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    ADD CONSTRAINT ga_uq_administrador_correo_contacto
        UNIQUE (correo_contacto);

-- ----------------------------------------------------------------------------
-- Fuente: database/02_constraints/ga_03_chk_dominio_hitos_territorial.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/02_constraints/ga_03_chk_dominio_hitos_territorial.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Restricciones de dominio, unicidad local y 3D para jerarquía
--           territorial e hitos (HU-09 a HU-14, RE-01, RE-02, RE-03).
-- ============================================================================

-- Jerarquía Político-Territorial (HU-09)
ALTER TABLE estado
    ADD CONSTRAINT ga_chk_estado_nombre_no_vacio
        CHECK (BTRIM(nombre_estado) <> '');

ALTER TABLE municipio
    ADD CONSTRAINT ga_chk_municipio_nombre_no_vacio
        CHECK (BTRIM(nombre_municipio) <> '');

ALTER TABLE parroquia
    ADD CONSTRAINT ga_chk_parroquia_nombre_no_vacio
        CHECK (BTRIM(nombre_parroquia) <> '');

-- Hitos Turísticos y Culturales (HU-10 a HU-14, RE-01, RE-03)
ALTER TABLE hito
    ADD CONSTRAINT ga_chk_hito_campos_no_vacios
        CHECK (BTRIM(nombre_hito) <> '' AND BTRIM(historia) <> ''),
    ADD CONSTRAINT ga_chk_hito_estado_operativo
        CHECK (estado_operativo IN (
            'disponible',
            'en restauracion',
            'clausurado temporalmente',
            'cerrado permanentemente'
        )),
    ADD CONSTRAINT ga_chk_hito_coordenadas_geodesicas
        CHECK (
            latitud BETWEEN -90 AND 90 AND
            longitud BETWEEN -180 AND 180 AND
            altitud_msnm BETWEEN -500 AND 9000
        ),
    -- HU-13: Permite compartir latitud/longitud siempre que difiera la altitud/elevación
    ADD CONSTRAINT ga_uq_hito_coordenada_3d
        UNIQUE (latitud, longitud, altitud_msnm);

-- HU-12: Garantiza unicidad del nombre normalizado dentro del mismo Municipio y Parroquia
CREATE UNIQUE INDEX ga_uq_hito_nombre_normalizado_parroquia
    ON hito (
        LOWER(BTRIM(nombre_estado)),
        LOWER(BTRIM(nombre_municipio)),
        LOWER(BTRIM(nombre_parroquia)),
        LOWER(BTRIM(nombre_hito))
    );

-- Categorías, Horarios y Cronogramas del Hito (HU-10, HU-14, RE-02)
ALTER TABLE categoria_hito
    ADD CONSTRAINT ga_chk_categoria_hito_catalogo
        CHECK (categoria_hito IN (
            'historico',
            'religioso',
            'natural',
            'gastronomico',
            'recreativo',
            'descanso'
        ));

ALTER TABLE horario_hito
    ADD CONSTRAINT ga_chk_horario_hito_no_vacio
        CHECK (BTRIM(horario_visita) <> '');

ALTER TABLE cronograma_evento_hito
    ADD CONSTRAINT ga_chk_cronograma_evento_no_vacio
        CHECK (BTRIM(cronograma_eventos) <> '');

-- ----------------------------------------------------------------------------
-- Fuente: database/02_constraints/04_chk_dominio_resto_esquema.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/02_constraints/04_chk_dominio_resto_esquema.sql
-- Autor:    Gabriel López (C.I. 30.821.466) - Restricciones declarativas base
--           RE-04 a RE-25 y RM-19 a RM-25 para el resto del esquema.
-- ============================================================================

-- RE-04: Punto de anclaje de Realidad Aumentada
ALTER TABLE punto_anclaje_ra
    ADD CONSTRAINT chk_ra_coordenadas_y_parametros
        CHECK (
            latitud_ra BETWEEN -90 AND 90 AND
            longitud_ra BETWEEN -180 AND 180 AND
            radio_activacion_m > 0 AND
            escala_visual > 0 AND
            azimut >= 0 AND azimut <= 360
        );

-- RE-05: Vías físicas
ALTER TABLE via
    ADD CONSTRAINT chk_via_tipo_y_estado
        CHECK (
            tipo_via IN ('calle', 'avenida', 'bulevar', 'camineria', 'sendero', 'puente') AND
            estado_via IN ('habilitada', 'cierre total por mantenimiento')
        );

-- RE-06: Modos de recorrido por vía
ALTER TABLE modo_recorrido_via
    ADD CONSTRAINT chk_modo_recorrido_catalogo
        CHECK (modos_recorrido IN ('a pie', 'bicicleta', 'transporte publico', 'vehiculo adaptado'));

-- RE-07: Paradas de transporte
ALTER TABLE parada_transporte
    ADD CONSTRAINT chk_parada_dominio_operativo
        CHECK (
            modalidad_transp IN ('metro', 'ferrocarril', 'autobus superficial', 'teleferico', 'transporte acuatico') AND
            estado_disponib IN ('activa', 'en mantenimiento', 'fuera de servicio') AND
            latitud_parada BETWEEN -90 AND 90 AND
            longitud_parada BETWEEN -180 AND 180 AND
            tarifa_basica_bs >= 0 AND
            frecuencia_paso_min > 0 AND
            capacidad_max_espera > 0 AND
            hora_cierre > hora_apertura
        );

-- RE-09: Proximidad parada-hito
ALTER TABLE parada_cercana_hito
    ADD CONSTRAINT chk_parada_cercana_distancia_pos
        CHECK (distancia_metros > 0);

-- RE-10: Rutas turísticas
ALTER TABLE ruta_turistica
    ADD CONSTRAINT chk_ruta_duracion_y_dificultad
        CHECK (
            duracion_estimada > 0 AND
            nivel_dificultad IN ('bajo', 'medio', 'alto')
        );

-- RE-12, RE-13 (parte positiva), RM-20: Pasos de itinerario
ALTER TABLE paso_itinerario
    ADD CONSTRAINT chk_paso_itinerario_reglas
        CHECK (
            nro_orden_secuencia >= 1 AND
            tiempo_estancia_min >= 0 AND
            (codigo_terminal IS NOT NULL OR nombre_hito IS NOT NULL)
        );

-- RE-17: Experiencias promocionales
ALTER TABLE experiencia_promocional
    ADD CONSTRAINT chk_exp_reglas_comerciales
        CHECK (
            fecha_vencimiento > fecha_activacion AND
            cupo_max_grupo >= 1 AND
            precio_total >= 0 AND
            porcentaje_descuento >= 0 AND porcentaje_descuento <= 100
        ),
    ADD CONSTRAINT uq_exp_codigo_promocional
        UNIQUE (codigo_promocional);

-- RE-20, RE-21, RE-22, RM-19, RM-22, RM-23: Reportes de incidencia
ALTER TABLE reporte_incidencia
    ADD CONSTRAINT chk_incidencia_dominio
        CHECK (
            estado_reporte IN ('preliminar', 'activo', 'resuelto') AND
            nivel_severidad IN ('bajo', 'medio', 'critico') AND
            fecha_est_resolucion >= fecha_hora_deteccion
        ),
    ADD CONSTRAINT chk_incidencia_afecta_al_menos_uno_rm22
        CHECK (codigo_via_afectada IS NOT NULL OR nombre_hito_afectado IS NOT NULL),
    ADD CONSTRAINT chk_incidencia_emisor_exclusivo_rm19_re20
        CHECK (
            (cedula_pasaporte_reporta IS NOT NULL AND nro_rtn_reporta IS NULL AND cod_licencia_reporta IS NULL AND rif_gub_reporta IS NULL) OR
            (cedula_pasaporte_reporta IS NULL AND nro_rtn_reporta IS NOT NULL AND cod_licencia_reporta IS NOT NULL AND rif_gub_reporta IS NULL) OR
            (cedula_pasaporte_reporta IS NULL AND nro_rtn_reporta IS NULL AND cod_licencia_reporta IS NULL AND rif_gub_reporta IS NOT NULL)
        ),
    ADD CONSTRAINT chk_incidencia_validacion_re22_rm23
        CHECK (
            (
                (cedula_pasaporte_reporta IS NOT NULL OR nro_rtn_reporta IS NOT NULL) AND
                estado_reporte IN ('activo', 'resuelto')
            ) IS NOT TRUE OR rif_gub_validador IS NOT NULL
        ),
    ADD CONSTRAINT chk_incidencia_ente_nace_activo_re22
        CHECK (
            rif_gub_reporta IS NULL OR estado_reporte IN ('activo', 'resuelto')
        );

-- RE-23: Recorridos realizados
ALTER TABLE recorrido_realizado
    ADD CONSTRAINT chk_recorrido_fecha_fin
        CHECK (completado = FALSE OR (fecha_hora_fin IS NOT NULL AND fecha_hora_fin >= fecha_hora_inicio));

-- RE-24, RM-24 (parte estructural): Evaluaciones de experiencia
ALTER TABLE evaluacion_experiencia
    ADD CONSTRAINT chk_evaluacion_rangos_y_objetivo
        CHECK (
            calif_estrellas BETWEEN 1 AND 5 AND
            indice_seguridad BETWEEN 1 AND 5 AND
            (fecha_hora_inicio_rec IS NOT NULL OR nombre_hito IS NOT NULL)
        );

-- RE-25: Credenciales de acceso
ALTER TABLE credencial_acceso
    ADD CONSTRAINT chk_credencial_dominio
        CHECK (
            estado_pase IN ('emitido', 'canjeado', 'cancelado', 'vencido') AND
            monto_abonado >= 0 AND
            cantidad_beneficiarios >= 1
        );

-- ----------------------------------------------------------------------------
-- Fuente: database/02_constraints/ch_09_claves_textuales.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- La validación es deliberadamente inmediata: una migración con claves legadas
-- incompatibles se revierte completa para permitir conciliarlas sin fusionar filas.
ALTER TABLE public.ruta_turistica DROP CONSTRAINT IF EXISTS ch_chk_ruta_nombre_canonico;
ALTER TABLE public.ruta_turistica ADD CONSTRAINT ch_chk_ruta_nombre_canonico CHECK (
    nombre_ruta = public.ch_fn_recortar_clave(nombre_ruta)
    AND public.ch_fn_clave_de_ruta_http(nombre_ruta)
);
ALTER TABLE public.experiencia_promocional DROP CONSTRAINT IF EXISTS ch_chk_exp_titulo_canonico;
ALTER TABLE public.experiencia_promocional ADD CONSTRAINT ch_chk_exp_titulo_canonico CHECK (
    titulo_experiencia = public.ch_fn_recortar_clave(titulo_experiencia)
    AND public.ch_fn_clave_de_ruta_http(titulo_experiencia)
);
ALTER TABLE public.experiencia_promocional DROP CONSTRAINT IF EXISTS ch_chk_exp_codigo_visible;
ALTER TABLE public.experiencia_promocional ADD CONSTRAINT ch_chk_exp_codigo_visible CHECK (
    codigo_promocional = public.ch_fn_recortar_clave(codigo_promocional)
    AND public.ch_fn_clave_visible(codigo_promocional)
);
ALTER TABLE public.via DROP CONSTRAINT IF EXISTS ch_chk_via_codigo_api;
ALTER TABLE public.via ADD CONSTRAINT ch_chk_via_codigo_api CHECK (
    codigo_via COLLATE "C" ~ '^[A-Za-z0-9_.-]{1,50}$' AND codigo_via NOT IN ('.','..')
);
ALTER TABLE public.parada_transporte DROP CONSTRAINT IF EXISTS ch_chk_parada_codigo_api;
ALTER TABLE public.parada_transporte ADD CONSTRAINT ch_chk_parada_codigo_api CHECK (
    codigo_terminal COLLATE "C" ~ '^[A-Za-z0-9][A-Za-z0-9_.-]{0,49}$'
);

-- ----------------------------------------------------------------------------
-- Fuente: database/02_constraints/ch_10_rutas.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
ALTER TABLE public.via
    ADD CONSTRAINT ch_chk_via_datos_tramo CHECK (
        codigo_via ~ '[^[:space:]]' AND nombre_via ~ '[^[:space:]]'
        AND condicion_terreno ~ '[^[:space:]]'
        AND desnivel_pendiente_3d BETWEEN -9999.99 AND 9999.99
    );

-- ----------------------------------------------------------------------------
-- Fuente: database/02_constraints/ch_11_itinerarios.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
ALTER TABLE public.ruta_turistica ADD CONSTRAINT ch_chk_ruta_datos_itinerario CHECK (
    nombre_ruta ~ '[^[:space:]]' AND categoria_tematica ~ '[^[:space:]]'
    AND duracion_estimada <= 999999.99
);
ALTER TABLE public.ruta_fija ADD CONSTRAINT ch_chk_ruta_resena_curaduria CHECK (
    resena_experto ~ '[^[:space:]]' AND isfinite(fecha_curaduria)
);
ALTER TABLE public.ruta_dinamica ADD CONSTRAINT ch_chk_ruta_preferencia_catalogo CHECK (
    pref_transporte IN ('a pie', 'bicicleta', 'transporte publico', 'vehiculo adaptado')
);
ALTER TABLE public.paso_itinerario ADD CONSTRAINT ch_chk_paso_estancia_finita CHECK (
    tiempo_estancia_min <= 9999.99
);
CREATE INDEX ch_ix_ruta_dinamica_creador ON public.ruta_dinamica (cedula_pasaporte_creador);
CREATE INDEX ch_ix_recorrido_ruta_inicio ON public.recorrido_realizado
    (nombre_estado_origen, nombre_municipio_origen, nombre_ruta, fecha_hora_inicio, cedula_pasaporte);

-- ----------------------------------------------------------------------------
-- Fuente: database/02_constraints/ch_12_transporte.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
ALTER TABLE public.parada_transporte ADD CONSTRAINT ch_chk_parada_datos_finitos CHECK (
    codigo_terminal ~ '[^[:space:]]' AND nombre_descriptivo ~ '[^[:space:]]'
    AND nivel_accesibilidad ~ '[^[:space:]]' AND tarifa_basica_bs <= 9999999999.99
    AND frecuencia_paso_min <= 9999.99 AND altitud_parada BETWEEN -999999.99 AND 999999.99
);

ALTER TABLE public.parada_cercana_hito ADD CONSTRAINT ch_chk_parada_cercania_finita
    CHECK (distancia_metros <= 999999.99);

CREATE INDEX ch_ix_parada_via ON public.parada_transporte (codigo_via);
CREATE INDEX ch_ix_parada_cercana_hito_clave ON public.parada_cercana_hito
    (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito);

-- ----------------------------------------------------------------------------
-- Fuente: database/02_constraints/ch_20_ra.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
ALTER TABLE public.punto_anclaje_ra
    ADD CONSTRAINT ch_fk_ra_recurso FOREIGN KEY (codigo_recurso_3d)
        REFERENCES public.recurso_3d_ra (codigo_recurso_3d),
    ADD CONSTRAINT ch_chk_ra_parametros_finitos CHECK (
        altitud_suelo < 'Infinity'::numeric AND altitud_suelo > '-Infinity'::numeric
        AND inclinacion < 'Infinity'::numeric AND inclinacion > '-Infinity'::numeric
        AND rotacion < 'Infinity'::numeric AND rotacion > '-Infinity'::numeric
        AND radio_activacion_m < 'Infinity'::numeric
        AND escala_visual < 'Infinity'::numeric
    );

CREATE INDEX ch_ix_ra_anclaje_recurso ON public.punto_anclaje_ra (codigo_recurso_3d);

-- ----------------------------------------------------------------------------
-- Fuente: database/02_constraints/ch_30_promocionesincidencias.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
UPDATE public.experiencia_promocional
SET codigo_promocional = upper(btrim(codigo_promocional))
WHERE codigo_promocional IS DISTINCT FROM upper(btrim(codigo_promocional));

ALTER TABLE public.experiencia_promocional
    ADD CONSTRAINT ch_chk_exp_valores_finitos CHECK (
        isfinite(fecha_activacion) AND isfinite(fecha_vencimiento)
        AND precio_total < 'Infinity'::numeric AND porcentaje_descuento < 'Infinity'::numeric
    ),
    ADD CONSTRAINT ch_chk_exp_texto CHECK (btrim(titulo_experiencia) <> '' AND btrim(descripcion_detallada) <> ''),
    ADD CONSTRAINT ch_chk_exp_codigo_normalizado CHECK (
        codigo_promocional <> '' AND codigo_promocional = upper(btrim(codigo_promocional))
    );

CREATE INDEX ch_ix_exp_ruta ON public.experiencia_promocional (nombre_estado_origen, nombre_municipio_origen, nombre_ruta);
CREATE INDEX ch_ix_exp_hito ON public.experiencia_incluye_hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito);
CREATE INDEX ch_ix_paso_ruta_hito_promocion ON public.paso_itinerario (
    nombre_estado_origen, nombre_municipio_origen, nombre_ruta,
    nombre_estado_hito, nombre_municipio_hito, nombre_parroquia_hito, nombre_hito
);
CREATE INDEX ch_ix_exp_comercio ON public.experiencia_promocional (rif_comercio);
CREATE INDEX ch_ix_exp_guia ON public.experiencia_promocional (nro_rtn_guia, cod_licencia_guia);
CREATE INDEX ch_ix_autorizacion_promocion_guia ON public.autorizacion_guia_promocion (nro_rtn, cod_licencia);

-- ----------------------------------------------------------------------------
-- Fuente: database/02_constraints/ch_32_incidencias.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
ALTER TABLE public.reporte_incidencia
    ADD CONSTRAINT ch_chk_incidencia_narrativa CHECK (narrativa_evento ~ '[^[:space:]]'),
    ADD CONSTRAINT ch_chk_incidencia_fechas_finitas CHECK (
        isfinite(fecha_hora_deteccion) AND isfinite(fecha_est_resolucion)
    ),
    ADD CONSTRAINT ch_chk_incidencia_preliminar_sin_validador CHECK (
        estado_reporte <> 'preliminar' OR rif_gub_validador IS NULL
    ),
    DROP CONSTRAINT fk_incidencia_visitante,
    DROP CONSTRAINT fk_incidencia_guia,
    DROP CONSTRAINT fk_incidencia_ente_reporta,
    DROP CONSTRAINT fk_incidencia_ente_validador,
    DROP CONSTRAINT fk_incidencia_via,
    DROP CONSTRAINT fk_incidencia_hito,
    ADD CONSTRAINT fk_incidencia_visitante FOREIGN KEY (cedula_pasaporte_reporta)
        REFERENCES public.visitante (cedula_pasaporte) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_guia FOREIGN KEY (nro_rtn_reporta, cod_licencia_reporta)
        REFERENCES public.guia_turistico (nro_rtn, cod_licencia) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_ente_reporta FOREIGN KEY (rif_gub_reporta)
        REFERENCES public.ente_publico (rif_gubernamental) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_ente_validador FOREIGN KEY (rif_gub_validador)
        REFERENCES public.ente_publico (rif_gubernamental) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_via FOREIGN KEY (codigo_via_afectada)
        REFERENCES public.via (codigo_via) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_hito FOREIGN KEY (nombre_estado_hito, nombre_municipio_hito,
        nombre_parroquia_hito, nombre_hito_afectado)
        REFERENCES public.hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
        MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

CREATE INDEX ch_ix_incidencia_visitante ON public.reporte_incidencia (cedula_pasaporte_reporta, fecha_hora_deteccion, nro_reporte)
    WHERE cedula_pasaporte_reporta IS NOT NULL;
CREATE INDEX ch_ix_incidencia_guia ON public.reporte_incidencia (nro_rtn_reporta, cod_licencia_reporta, fecha_hora_deteccion, nro_reporte)
    WHERE nro_rtn_reporta IS NOT NULL;
CREATE INDEX ch_ix_incidencia_ente_reporta ON public.reporte_incidencia (rif_gub_reporta) WHERE rif_gub_reporta IS NOT NULL;
CREATE INDEX ch_ix_incidencia_ente_validador ON public.reporte_incidencia (rif_gub_validador) WHERE rif_gub_validador IS NOT NULL;
CREATE INDEX ch_ix_incidencia_via ON public.reporte_incidencia (codigo_via_afectada) WHERE codigo_via_afectada IS NOT NULL;
CREATE INDEX ch_ix_incidencia_hito ON public.reporte_incidencia
    (nombre_estado_hito, nombre_municipio_hito, nombre_parroquia_hito, nombre_hito_afectado)
    WHERE nombre_estado_hito IS NOT NULL;

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ga_01_fn_hash_y_autenticacion.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/03_functions/ga_01_fn_hash_y_autenticacion.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Hashing SHA-256 nativo y autenticación unificada multi-actor
--           (Visitante, Guía, Comercio Aliado, Ente Público) con control de
--           estado de cuenta (HU-01, HU-03, HU-05, HU-06, HU-07).
-- ============================================================================

CREATE OR REPLACE FUNCTION ga_fn_hash_contrasena(p_texto TEXT)
RETURNS VARCHAR(64)
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $$
BEGIN
    IF BTRIM(p_texto) = '' THEN
        RAISE EXCEPTION 'La contraseña no puede ser vacía.';
    END IF;

    RETURN encode(sha256(convert_to(p_texto, 'UTF8')), 'hex');
END;
$$;

CREATE OR REPLACE FUNCTION ga_fn_autenticar_usuario(
    p_identificador VARCHAR,
    p_contrasena    TEXT,
    p_cod_licencia  VARCHAR DEFAULT NULL
)
RETURNS TABLE (
    tipo_actor     VARCHAR,
    identificador  VARCHAR,
    nombre_mostrar VARCHAR,
    estado_cuenta  VARCHAR,
    autenticado    BOOLEAN,
    mensaje        TEXT
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_id          VARCHAR := UPPER(BTRIM(p_identificador));
    v_lic         VARCHAR := NULLIF(UPPER(BTRIM(p_cod_licencia)), '');
    v_hash_input  VARCHAR(64);
    v_hash_stored VARCHAR(255);
    v_nombre      VARCHAR;
    v_estado      VARCHAR;
    v_rol_admin   VARCHAR;
BEGIN
    IF v_id IS NULL OR v_id = '' OR p_contrasena IS NULL OR BTRIM(p_contrasena) = '' THEN
        RETURN QUERY SELECT NULL::VARCHAR, p_identificador, NULL::VARCHAR, NULL::VARCHAR, FALSE,
            'Debe proporcionar identificador y contraseña.'::TEXT;
        RETURN;
    END IF;

    v_hash_input := ga_fn_hash_contrasena(p_contrasena);

    -- 1. Caso Guía Turístico (requiere RTN + código de licencia)
    IF v_lic IS NOT NULL THEN
        SELECT g.contrasena, (g.nombres || ' ' || g.apellidos)::VARCHAR, g.estado_cuenta
          INTO v_hash_stored, v_nombre, v_estado
          FROM guia_turistico g
         WHERE UPPER(BTRIM(g.nro_rtn)) = v_id
           AND UPPER(BTRIM(g.cod_licencia)) = v_lic;

        IF NOT FOUND THEN
            RETURN QUERY SELECT 'GUIA_TURISTICO'::VARCHAR, (v_id || ' / ' || v_lic)::VARCHAR,
                NULL::VARCHAR, NULL::VARCHAR, FALSE, 'Credenciales de guía turístico no encontradas.'::TEXT;
            RETURN;
        END IF;

        IF v_hash_stored <> v_hash_input THEN
            RETURN QUERY SELECT 'GUIA_TURISTICO'::VARCHAR, (v_id || ' / ' || v_lic)::VARCHAR,
                v_nombre, v_estado, FALSE, 'Contraseña incorrecta.'::TEXT;
            RETURN;
        END IF;

        IF v_estado <> 'activa' THEN
            RETURN QUERY SELECT 'GUIA_TURISTICO'::VARCHAR, (v_id || ' / ' || v_lic)::VARCHAR,
                v_nombre, v_estado, FALSE, ('Acceso denegado: cuenta en estado ' || v_estado || '.')::TEXT;
            RETURN;
        END IF;

        RETURN QUERY SELECT 'GUIA_TURISTICO'::VARCHAR, (v_id || ' / ' || v_lic)::VARCHAR,
            v_nombre, v_estado, TRUE, 'Autenticación exitosa.'::TEXT;
        RETURN;
    END IF;

    -- 2. Caso Visitante (cédula o pasaporte)
    SELECT v.contrasena, (v.nombres || ' ' || v.apellidos)::VARCHAR, v.estado_cuenta
      INTO v_hash_stored, v_nombre, v_estado
      FROM visitante v
     WHERE UPPER(BTRIM(v.cedula_pasaporte)) = v_id;

    IF FOUND THEN
        IF v_hash_stored <> v_hash_input THEN
            RETURN QUERY SELECT 'VISITANTE'::VARCHAR, v_id, v_nombre, v_estado, FALSE,
                'Contraseña incorrecta.'::TEXT;
            RETURN;
        END IF;
        IF v_estado <> 'activa' THEN
            RETURN QUERY SELECT 'VISITANTE'::VARCHAR, v_id, v_nombre, v_estado, FALSE,
                ('Acceso denegado: cuenta en estado ' || v_estado || '.')::TEXT;
            RETURN;
        END IF;
        RETURN QUERY SELECT 'VISITANTE'::VARCHAR, v_id, v_nombre, v_estado, TRUE,
            'Autenticación exitosa.'::TEXT;
        RETURN;
    END IF;

    -- 3. Caso Comercio Aliado (RIF jurídico)
    SELECT c.contrasena, c.razon_social, c.estado_cuenta
      INTO v_hash_stored, v_nombre, v_estado
      FROM comercio_aliado c
     WHERE UPPER(BTRIM(c.rif)) = v_id;

    IF FOUND THEN
        IF v_hash_stored <> v_hash_input THEN
            RETURN QUERY SELECT 'COMERCIO_ALIADO'::VARCHAR, v_id, v_nombre, v_estado, FALSE,
                'Contraseña incorrecta.'::TEXT;
            RETURN;
        END IF;
        IF v_estado <> 'activa' THEN
            RETURN QUERY SELECT 'COMERCIO_ALIADO'::VARCHAR, v_id, v_nombre, v_estado, FALSE,
                ('Acceso denegado: cuenta en estado ' || v_estado || '.')::TEXT;
            RETURN;
        END IF;
        RETURN QUERY SELECT 'COMERCIO_ALIADO'::VARCHAR, v_id, v_nombre, v_estado, TRUE,
            'Autenticación exitosa.'::TEXT;
        RETURN;
    END IF;

    -- 4. Caso Ente Público (RIF gubernamental)
    SELECT e.contrasena, e.denominacion_oficial, e.estado_cuenta
      INTO v_hash_stored, v_nombre, v_estado
      FROM ente_publico e
     WHERE UPPER(BTRIM(e.rif_gubernamental)) = v_id;

    IF FOUND THEN
        IF v_hash_stored <> v_hash_input THEN
            RETURN QUERY SELECT 'ENTE_PUBLICO'::VARCHAR, v_id, v_nombre, v_estado, FALSE,
                'Contraseña incorrecta.'::TEXT;
            RETURN;
        END IF;
        IF v_estado <> 'activa' THEN
            RETURN QUERY SELECT 'ENTE_PUBLICO'::VARCHAR, v_id, v_nombre, v_estado, FALSE,
                ('Acceso denegado: cuenta en estado ' || v_estado || '.')::TEXT;
            RETURN;
        END IF;
        RETURN QUERY SELECT 'ENTE_PUBLICO'::VARCHAR, v_id, v_nombre, v_estado, TRUE,
            'Autenticación exitosa.'::TEXT;
        RETURN;
    END IF;

    -- 5. Caso Administrador de Plataforma (ADMIN_PATRIMONIAL o ADMIN_SISTEMA)
    SELECT a.rol_administrativo, a.contrasena, a.nombre_completo, a.estado_cuenta
      INTO v_rol_admin, v_hash_stored, v_nombre, v_estado
      FROM administrador a
     WHERE UPPER(BTRIM(a.codigo_usuario)) = v_id;

    IF FOUND THEN
        IF v_hash_stored <> v_hash_input THEN
            RETURN QUERY SELECT v_rol_admin, v_id, v_nombre, v_estado, FALSE,
                'Contraseña incorrecta.'::TEXT;
            RETURN;
        END IF;
        IF v_estado <> 'activa' THEN
            RETURN QUERY SELECT v_rol_admin, v_id, v_nombre, v_estado, FALSE,
                ('Acceso denegado: cuenta en estado ' || v_estado || '.')::TEXT;
            RETURN;
        END IF;
        RETURN QUERY SELECT v_rol_admin, v_id, v_nombre, v_estado, TRUE,
            'Autenticación exitosa.'::TEXT;
        RETURN;
    END IF;

    RETURN QUERY SELECT NULL::VARCHAR, v_id, NULL::VARCHAR, NULL::VARCHAR, FALSE,
        'Usuario no registrado en la plataforma.'::TEXT;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ga_02_fn_consultar_perfil_usuario.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/03_functions/ga_02_fn_consultar_perfil_usuario.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Consulta de perfil de visitante con accesibilidad (HU-01, HU-02,
--           HU-08) y búsqueda/filtrado de guías turísticos por idiomas,
--           zona geográfica asignada y especialidades (HU-03, HU-04).
-- ============================================================================

CREATE OR REPLACE FUNCTION ga_fn_obtener_perfil_visitante(
    p_cedula_pasaporte VARCHAR
)
RETURNS TABLE (
    cedula_pasaporte    VARCHAR,
    nombres             VARCHAR,
    apellidos           VARCHAR,
    pais_origen         VARCHAR,
    idioma_nativo       VARCHAR,
    telefono_emergencia VARCHAR,
    grupo_sanguineo     VARCHAR,
    correo_contacto     VARCHAR,
    telefono_contacto   VARCHAR,
    estado_cuenta       VARCHAR,
    requerimientos_acc  TEXT[]
)
LANGUAGE sql
STABLE
AS $$
    SELECT
        v.cedula_pasaporte,
        v.nombres,
        v.apellidos,
        v.pais_origen,
        v.idioma_nativo,
        v.telefono_emergencia,
        v.grupo_sanguineo,
        v.correo_contacto,
        v.telefono_contacto,
        v.estado_cuenta,
        COALESCE(
            ARRAY_AGG(av.req_accesibilidad ORDER BY av.req_accesibilidad)
            FILTER (WHERE av.req_accesibilidad IS NOT NULL),
            ARRAY[]::TEXT[]
        ) AS requerimientos_acc
    FROM visitante v
    LEFT JOIN accesibilidad_visitante av
           ON av.cedula_pasaporte = v.cedula_pasaporte
    WHERE UPPER(BTRIM(v.cedula_pasaporte)) = UPPER(BTRIM(p_cedula_pasaporte))
    GROUP BY
        v.cedula_pasaporte,
        v.nombres,
        v.apellidos,
        v.pais_origen,
        v.idioma_nativo,
        v.telefono_emergencia,
        v.grupo_sanguineo,
        v.correo_contacto,
        v.telefono_contacto,
        v.estado_cuenta;
$$;

CREATE OR REPLACE FUNCTION ga_fn_buscar_guias_disponibles(
    p_idioma         VARCHAR DEFAULT NULL,
    p_estado_zona    VARCHAR DEFAULT NULL,
    p_municipio_zona VARCHAR DEFAULT NULL,
    p_especialidad   VARCHAR DEFAULT NULL
)
RETURNS TABLE (
    nro_rtn               VARCHAR,
    cod_licencia          VARCHAR,
    nombres               VARCHAR,
    apellidos             VARCHAR,
    acreditacion_oficial  VARCHAR,
    anos_trayectoria      INTEGER,
    tarifa_horaria        NUMERIC,
    nombre_estado_zona    VARCHAR,
    nombre_municipio_zona VARCHAR,
    correo_contacto       VARCHAR,
    telefono_contacto     VARCHAR,
    idiomas_dominados     TEXT[],
    especialidades        TEXT[],
    cantidad_rutas        BIGINT
)
LANGUAGE sql
STABLE
AS $$
    SELECT
        g.nro_rtn,
        g.cod_licencia,
        g.nombres,
        g.apellidos,
        g.acreditacion_oficial,
        g.anos_trayectoria,
        g.tarifa_horaria,
        g.nombre_estado_zona,
        g.nombre_municipio_zona,
        g.correo_contacto,
        g.telefono_contacto,
        COALESCE(
            (SELECT ARRAY_AGG(DISTINCT ig.idiomas_dominados ORDER BY ig.idiomas_dominados)
               FROM idioma_guia ig
              WHERE ig.nro_rtn = g.nro_rtn AND ig.cod_licencia = g.cod_licencia),
            ARRAY[]::TEXT[]
        ) AS idiomas_dominados,
        COALESCE(
            (SELECT ARRAY_AGG(DISTINCT eg.especialidades ORDER BY eg.especialidades)
               FROM especialidad_guia eg
              WHERE eg.nro_rtn = g.nro_rtn AND eg.cod_licencia = g.cod_licencia),
            ARRAY[]::TEXT[]
        ) AS especialidades,
        (SELECT COUNT(*)
           FROM acompana_ruta ar
          WHERE ar.nro_rtn = g.nro_rtn AND ar.cod_licencia = g.cod_licencia) AS cantidad_rutas
    FROM guia_turistico g
    WHERE g.estado_cuenta = 'activa'
      AND (
          p_estado_zona IS NULL
          OR LOWER(BTRIM(g.nombre_estado_zona)) = LOWER(BTRIM(p_estado_zona))
      )
      AND (
          p_municipio_zona IS NULL
          OR LOWER(BTRIM(g.nombre_municipio_zona)) = LOWER(BTRIM(p_municipio_zona))
      )
      AND (
          p_idioma IS NULL
          OR EXISTS (
              SELECT 1
                FROM idioma_guia ig
               WHERE ig.nro_rtn = g.nro_rtn
                 AND ig.cod_licencia = g.cod_licencia
                 AND LOWER(BTRIM(ig.idiomas_dominados)) = LOWER(BTRIM(p_idioma))
          )
      )
      AND (
          p_especialidad IS NULL
          OR EXISTS (
              SELECT 1
                FROM especialidad_guia eg
               WHERE eg.nro_rtn = g.nro_rtn
                 AND eg.cod_licencia = g.cod_licencia
                 AND LOWER(eg.especialidades) LIKE ('%' || LOWER(BTRIM(p_especialidad)) || '%')
          )
      )
    ORDER BY g.anos_trayectoria DESC, g.tarifa_horaria ASC, g.apellidos ASC;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ga_03_fn_jerarquia_territorial.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/03_functions/ga_03_fn_jerarquia_territorial.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Consulta estructurada de la jerarquía político-territorial
--           Estado -> Municipio -> Parroquia y conteo de hitos (HU-09).
-- ============================================================================

CREATE OR REPLACE FUNCTION ga_fn_listar_jerarquia_territorial(
    p_nombre_estado    VARCHAR DEFAULT NULL,
    p_nombre_municipio VARCHAR DEFAULT NULL
)
RETURNS TABLE (
    nombre_estado     VARCHAR,
    nombre_municipio  VARCHAR,
    nombre_parroquia  VARCHAR,
    total_hitos       BIGINT,
    hitos_disponibles BIGINT
)
LANGUAGE sql
STABLE
AS $$
    SELECT
        e.nombre_estado,
        m.nombre_municipio,
        p.nombre_parroquia,
        COUNT(h.nombre_hito) AS total_hitos,
        COUNT(h.nombre_hito) FILTER (WHERE h.estado_operativo = 'disponible') AS hitos_disponibles
    FROM estado e
    JOIN municipio m
      ON m.nombre_estado = e.nombre_estado
    JOIN parroquia p
      ON p.nombre_estado = m.nombre_estado
     AND p.nombre_municipio = m.nombre_municipio
    LEFT JOIN hito h
      ON h.nombre_estado = p.nombre_estado
     AND h.nombre_municipio = p.nombre_municipio
     AND h.nombre_parroquia = p.nombre_parroquia
    WHERE (
        p_nombre_estado IS NULL
        OR LOWER(BTRIM(e.nombre_estado)) = LOWER(BTRIM(p_nombre_estado))
    )
      AND (
        p_nombre_municipio IS NULL
        OR LOWER(BTRIM(m.nombre_municipio)) = LOWER(BTRIM(p_nombre_municipio))
    )
    GROUP BY e.nombre_estado, m.nombre_municipio, p.nombre_parroquia
    ORDER BY e.nombre_estado, m.nombre_municipio, p.nombre_parroquia;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ga_04_fn_distancia_3d_hitos.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/03_functions/ga_04_fn_distancia_3d_hitos.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Cálculo matemático tridimensional (Haversine + desnivel vertical)
--           usando exclusivamente tipos numéricos primitivos sin extensiones
--           espaciales (HU-11, HU-13).
-- ============================================================================

CREATE OR REPLACE FUNCTION ga_fn_calcular_distancia_3d_m(
    p_lat1 NUMERIC,
    p_lon1 NUMERIC,
    p_alt1 NUMERIC,
    p_lat2 NUMERIC,
    p_lon2 NUMERIC,
    p_alt2 NUMERIC
)
RETURNS NUMERIC(12,2)
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $$
DECLARE
    v_radio_tierra_m CONSTANT DOUBLE PRECISION := 6371000.0;
    v_lat1_rad       DOUBLE PRECISION;
    v_lat2_rad       DOUBLE PRECISION;
    v_dlat           DOUBLE PRECISION;
    v_dlon           DOUBLE PRECISION;
    v_a              DOUBLE PRECISION;
    v_d_horiz        DOUBLE PRECISION;
    v_dz             DOUBLE PRECISION;
BEGIN
    v_lat1_rad := radians(p_lat1::DOUBLE PRECISION);
    v_lat2_rad := radians(p_lat2::DOUBLE PRECISION);
    v_dlat     := radians((p_lat2 - p_lat1)::DOUBLE PRECISION);
    v_dlon     := radians((p_lon2 - p_lon1)::DOUBLE PRECISION);

    v_a := power(sin(v_dlat / 2.0), 2)
           + cos(v_lat1_rad) * cos(v_lat2_rad) * power(sin(v_dlon / 2.0), 2);
    v_a := LEAST(1.0::DOUBLE PRECISION, GREATEST(0.0::DOUBLE PRECISION, v_a));

    v_d_horiz := 2.0 * v_radio_tierra_m * asin(sqrt(v_a));
    v_dz      := (p_alt2 - p_alt1)::DOUBLE PRECISION;

    RETURN ROUND(sqrt(power(v_d_horiz, 2) + power(v_dz, 2))::NUMERIC, 2);
END;
$$;

CREATE OR REPLACE FUNCTION ga_fn_buscar_hitos_cercanos_3d(
    p_latitud      NUMERIC,
    p_longitud     NUMERIC,
    p_altitud_msnm NUMERIC,
    p_radio_max_m  NUMERIC DEFAULT 1000.0
)
RETURNS TABLE (
    nombre_estado    VARCHAR,
    nombre_municipio VARCHAR,
    nombre_parroquia VARCHAR,
    nombre_hito      VARCHAR,
    latitud          NUMERIC,
    longitud         NUMERIC,
    altitud_msnm     NUMERIC,
    estado_operativo VARCHAR,
    diferencia_alt_m NUMERIC,
    distancia_3d_m   NUMERIC
)
LANGUAGE sql
STABLE
AS $$
    SELECT
        h.nombre_estado,
        h.nombre_municipio,
        h.nombre_parroquia,
        h.nombre_hito,
        h.latitud,
        h.longitud,
        h.altitud_msnm,
        h.estado_operativo,
        ABS(h.altitud_msnm - p_altitud_msnm) AS diferencia_alt_m,
        ga_fn_calcular_distancia_3d_m(
            p_latitud, p_longitud, p_altitud_msnm,
            h.latitud, h.longitud, h.altitud_msnm
        ) AS distancia_3d_m
    FROM hito h
    WHERE ga_fn_calcular_distancia_3d_m(
        p_latitud, p_longitud, p_altitud_msnm,
        h.latitud, h.longitud, h.altitud_msnm
    ) <= p_radio_max_m
    ORDER BY distancia_3d_m ASC, h.nombre_hito ASC;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ga_05_fn_ficha_integral_hito.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/03_functions/ga_05_fn_ficha_integral_hito.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Consulta de la ficha integral del hito (historia, categorías,
--           horarios, cronograma de eventos, RA y rutas) y catálogo filtrado
--           de hitos (HU-10, HU-14).
-- ============================================================================

CREATE OR REPLACE FUNCTION ga_fn_consultar_ficha_integral_hito(
    p_estado      VARCHAR,
    p_municipio   VARCHAR,
    p_parroquia   VARCHAR,
    p_nombre_hito VARCHAR
)
RETURNS TABLE (
    nombre_estado         VARCHAR,
    nombre_municipio      VARCHAR,
    nombre_parroquia      VARCHAR,
    nombre_hito           VARCHAR,
    latitud               NUMERIC,
    longitud              NUMERIC,
    altitud_msnm          NUMERIC,
    estado_operativo      VARCHAR,
    libre_acceso          BOOLEAN,
    historia              TEXT,
    categorias            TEXT[],
    horarios_visita       TEXT[],
    cronograma_eventos    TEXT[],
    cantidad_anclajes_ra  BIGINT,
    rutas_asociadas       TEXT[]
)
LANGUAGE sql
STABLE
AS $$
    SELECT
        h.nombre_estado,
        h.nombre_municipio,
        h.nombre_parroquia,
        h.nombre_hito,
        h.latitud,
        h.longitud,
        h.altitud_msnm,
        h.estado_operativo,
        h.libre_acceso,
        h.historia,
        COALESCE(
            (SELECT ARRAY_AGG(ch.categoria_hito ORDER BY ch.categoria_hito)
               FROM categoria_hito ch
              WHERE ch.nombre_estado = h.nombre_estado
                AND ch.nombre_municipio = h.nombre_municipio
                AND ch.nombre_parroquia = h.nombre_parroquia
                AND ch.nombre_hito = h.nombre_hito),
            ARRAY[]::TEXT[]
        ) AS categorias,
        COALESCE(
            (SELECT ARRAY_AGG(hh.horario_visita ORDER BY hh.horario_visita)
               FROM horario_hito hh
              WHERE hh.nombre_estado = h.nombre_estado
                AND hh.nombre_municipio = h.nombre_municipio
                AND hh.nombre_parroquia = h.nombre_parroquia
                AND hh.nombre_hito = h.nombre_hito),
            ARRAY[]::TEXT[]
        ) AS horarios_visita,
        COALESCE(
            (SELECT ARRAY_AGG(ce.cronograma_eventos ORDER BY ce.cronograma_eventos)
               FROM cronograma_evento_hito ce
              WHERE ce.nombre_estado = h.nombre_estado
                AND ce.nombre_municipio = h.nombre_municipio
                AND ce.nombre_parroquia = h.nombre_parroquia
                AND ce.nombre_hito = h.nombre_hito),
            ARRAY[]::TEXT[]
        ) AS cronograma_eventos,
        (SELECT COUNT(*)
           FROM punto_anclaje_ra ra
          WHERE ra.nombre_estado = h.nombre_estado
            AND ra.nombre_municipio = h.nombre_municipio
            AND ra.nombre_parroquia = h.nombre_parroquia
            AND ra.nombre_hito = h.nombre_hito) AS cantidad_anclajes_ra,
        COALESCE(
            (SELECT ARRAY_AGG(DISTINCT (pi.nombre_ruta || ' (' || pi.nombre_municipio_origen || ', ' || pi.nombre_estado_origen || ')')
                              ORDER BY (pi.nombre_ruta || ' (' || pi.nombre_municipio_origen || ', ' || pi.nombre_estado_origen || ')'))
               FROM paso_itinerario pi
              WHERE pi.nombre_estado_hito = h.nombre_estado
                AND pi.nombre_municipio_hito = h.nombre_municipio
                AND pi.nombre_parroquia_hito = h.nombre_parroquia
                AND pi.nombre_hito = h.nombre_hito),
            ARRAY[]::TEXT[]
        ) AS rutas_asociadas
    FROM hito h
    WHERE LOWER(BTRIM(h.nombre_estado)) = LOWER(BTRIM(p_estado))
      AND LOWER(BTRIM(h.nombre_municipio)) = LOWER(BTRIM(p_municipio))
      AND LOWER(BTRIM(h.nombre_parroquia)) = LOWER(BTRIM(p_parroquia))
      AND LOWER(BTRIM(h.nombre_hito)) = LOWER(BTRIM(p_nombre_hito));
$$;

CREATE OR REPLACE FUNCTION ga_fn_catalogo_hitos(
    p_estado           VARCHAR DEFAULT NULL,
    p_municipio        VARCHAR DEFAULT NULL,
    p_parroquia        VARCHAR DEFAULT NULL,
    p_categoria        VARCHAR DEFAULT NULL,
    p_estado_operativo VARCHAR DEFAULT NULL
)
RETURNS TABLE (
    nombre_estado    VARCHAR,
    nombre_municipio VARCHAR,
    nombre_parroquia VARCHAR,
    nombre_hito      VARCHAR,
    latitud          NUMERIC,
    longitud         NUMERIC,
    altitud_msnm     NUMERIC,
    estado_operativo VARCHAR,
    libre_acceso     BOOLEAN,
    categorias       TEXT[]
)
LANGUAGE sql
STABLE
AS $$
    SELECT
        h.nombre_estado,
        h.nombre_municipio,
        h.nombre_parroquia,
        h.nombre_hito,
        h.latitud,
        h.longitud,
        h.altitud_msnm,
        h.estado_operativo,
        h.libre_acceso,
        COALESCE(
            ARRAY_AGG(DISTINCT ch.categoria_hito ORDER BY ch.categoria_hito)
            FILTER (WHERE ch.categoria_hito IS NOT NULL),
            ARRAY[]::TEXT[]
        ) AS categorias
    FROM hito h
    LEFT JOIN categoria_hito ch
      ON ch.nombre_estado = h.nombre_estado
     AND ch.nombre_municipio = h.nombre_municipio
     AND ch.nombre_parroquia = h.nombre_parroquia
     AND ch.nombre_hito = h.nombre_hito
    WHERE (p_estado IS NULL OR LOWER(BTRIM(h.nombre_estado)) = LOWER(BTRIM(p_estado)))
      AND (p_municipio IS NULL OR LOWER(BTRIM(h.nombre_municipio)) = LOWER(BTRIM(p_municipio)))
      AND (p_parroquia IS NULL OR LOWER(BTRIM(h.nombre_parroquia)) = LOWER(BTRIM(p_parroquia)))
      AND (p_estado_operativo IS NULL OR h.estado_operativo = p_estado_operativo)
      AND (
          p_categoria IS NULL
          OR EXISTS (
              SELECT 1
                FROM categoria_hito ch2
               WHERE ch2.nombre_estado = h.nombre_estado
                 AND ch2.nombre_municipio = h.nombre_municipio
                 AND ch2.nombre_parroquia = h.nombre_parroquia
                 AND ch2.nombre_hito = h.nombre_hito
                 AND ch2.categoria_hito = p_categoria
          )
      )
    GROUP BY
        h.nombre_estado,
        h.nombre_municipio,
        h.nombre_parroquia,
        h.nombre_hito,
        h.latitud,
        h.longitud,
        h.altitud_msnm,
        h.estado_operativo,
        h.libre_acceso
    ORDER BY h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre_hito;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ch_06_fn_sesion_web.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Adaptadores de autenticación del login técnico web.
CREATE OR REPLACE FUNCTION public.ch_fn_iniciar_sesion_web(
    p_id varchar, p_contrasena text, p_licencia varchar
) RETURNS TABLE (tipo_actor varchar, nombre_mostrar varchar)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $$
    SELECT a.tipo_actor, a.nombre_mostrar
    FROM public.ga_fn_autenticar_usuario(p_id, p_contrasena, p_licencia) a
    WHERE a.autenticado
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_sesion_web_activa(p_tipo varchar, p_id varchar, p_licencia varchar)
RETURNS boolean
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $$
BEGIN
    CASE p_tipo
        WHEN 'VISITANTE' THEN
            PERFORM FROM public.visitante WHERE cedula_pasaporte = p_id AND estado_cuenta = 'activa';
        WHEN 'GUIA_TURISTICO' THEN
            PERFORM FROM public.guia_turistico WHERE nro_rtn = p_id AND cod_licencia = p_licencia
                AND estado_cuenta = 'activa';
        WHEN 'COMERCIO_ALIADO' THEN
            PERFORM FROM public.comercio_aliado WHERE rif = p_id AND estado_cuenta = 'activa';
        WHEN 'ENTE_PUBLICO' THEN
            PERFORM FROM public.ente_publico WHERE rif_gubernamental = p_id AND estado_cuenta = 'activa';
        ELSE RETURN false;
    END CASE;
    RETURN FOUND;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ch_10_rutas.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- RE-08: una parada se ofrece si está activa y su vía adyacente habilitada.
CREATE OR REPLACE FUNCTION public.ch_fn_parada_disponible_transbordo(p_codigo text)
RETURNS boolean LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT count(*) > 0 FROM public.parada_transporte p
        JOIN public.via v ON v.codigo_via = p.codigo_via
        WHERE p.codigo_terminal = p_codigo AND p.estado_disponib = 'activa' AND v.estado_via = 'habilitada';
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_detalle_via(p_codigo text)
RETURNS TABLE (
    "codigoVia" varchar, "nombreVia" varchar, "tipoVia" varchar,
    "condicionTerreno" varchar, "desnivelPendiente3d" numeric, "estadoVia" varchar, modos text[]
)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog
AS $$
    SELECT v.codigo_via, v.nombre_via, v.tipo_via, v.condicion_terreno,
           v.desnivel_pendiente_3d, v.estado_via,
           coalesce(array_agg(m.modos_recorrido::text ORDER BY m.modos_recorrido)
               FILTER (WHERE m.codigo_via IS NOT NULL), ARRAY[]::text[])
    FROM public.via v LEFT JOIN public.modo_recorrido_via m USING (codigo_via)
    WHERE p_codigo IS NULL OR v.codigo_via = p_codigo
    GROUP BY v.codigo_via;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_listar_vias(
    p_page integer, p_size integer, p_q text, p_columna text, p_sentido text,
    p_tipo text, p_estado text, p_modo text
)
RETURNS TABLE (resultado jsonb)
LANGUAGE plpgsql STABLE
SET search_path = pg_catalog
AS $$
DECLARE
    consulta text := $filtro$
        FROM public.ch_fn_detalle_via(NULL) v
        WHERE ($1 IS NULL OR strpos(lower(concat_ws(' ', "codigoVia", "nombreVia",
            "tipoVia", "condicionTerreno", "estadoVia", modos::text)), lower($1)) > 0)
            AND ($4 IS NULL OR "tipoVia" = $4) AND ($5 IS NULL OR "estadoVia" = $5)
            AND ($6 IS NULL OR $6 = ANY(modos))
    $filtro$;
    total bigint;
    fila jsonb;
    items jsonb := '[]';
BEGIN
    IF p_page IS NULL OR p_page < 0 OR p_size IS NULL OR p_size NOT BETWEEN 1 AND 100
        OR p_columna IS NULL OR p_columna NOT IN ('codigoVia','nombreVia','tipoVia',
            'condicionTerreno','desnivelPendiente3d','estadoVia','modos')
        OR p_sentido IS NULL OR p_sentido NOT IN ('asc','desc') THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Paginación u orden inválido';
    END IF;
    EXECUTE 'SELECT count(*) ' || consulta
        INTO total USING p_q, p_size, p_page, p_tipo, p_estado, p_modo;
    FOR fila IN EXECUTE format(
        $pagina$SELECT to_jsonb(v) $pagina$ || consulta ||
        ' ORDER BY %I %s, "codigoVia" LIMIT $2 OFFSET ($3::bigint * $2)',
        p_columna, p_sentido) USING p_q, p_size, p_page, p_tipo, p_estado, p_modo
    LOOP
        items := items || jsonb_build_array(fila);
    END LOOP;
    RETURN QUERY SELECT jsonb_build_object('page', p_page, 'size', p_size,
        'totalElements', total, 'items', items);
END;
$$;

-- La vía del paso de destino se declara en el itinerario. El esquema no puede
-- certificar que sus extremos correspondan a los dos puntos seleccionados.
CREATE OR REPLACE FUNCTION public.ch_fn_estimar_trayecto_3d(p_pasos jsonb, p_modo text)
RETURNS TABLE (resultado jsonb)
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    velocidad_m_min numeric;
    paso record;
    punto record;
    anterior_lat numeric;
    anterior_lon numeric;
    anterior_alt numeric;
    anterior_problema text;
    horizontal numeric;
    diferencia numeric;
    distancia numeric;
    minutos numeric;
    marcha numeric := 0;
    estancia numeric := 0;
    esperado integer := 1;
    segmentos jsonb := '[]';
BEGIN
    velocidad_m_min := CASE p_modo WHEN 'a pie' THEN 75 WHEN 'bicicleta' THEN 250
        WHEN 'transporte publico' THEN 400 WHEN 'vehiculo adaptado' THEN 300 END;
    IF velocidad_m_min IS NULL OR jsonb_typeof(p_pasos) IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Modo o lista de pasos inválidos';
    END IF;
    IF jsonb_array_length(p_pasos) NOT BETWEEN 2 AND 100 THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Se requieren de 2 a 100 pasos';
    END IF;

    FOR paso IN SELECT * FROM jsonb_to_recordset(p_pasos) AS entrada(
        orden integer, "codigoVia" text, "codigoTerminal" text, hito jsonb, "tiempoEstanciaMin" numeric
    ) ORDER BY orden LOOP
        IF paso.orden IS DISTINCT FROM esperado OR paso."codigoVia" IS NULL
            OR paso."tiempoEstanciaMin" IS NULL OR paso."tiempoEstanciaMin" NOT BETWEEN 0 AND 9999.99
            OR (paso.hito IS NULL AND paso."codigoTerminal" IS NULL)
            OR (paso.hito IS NOT NULL AND (jsonb_typeof(paso.hito) <> 'object'
                OR nullif(btrim(paso.hito->>'estado'), '') IS NULL
                OR nullif(btrim(paso.hito->>'municipio'), '') IS NULL
                OR nullif(btrim(paso.hito->>'parroquia'), '') IS NULL
                OR nullif(btrim(paso.hito->>'nombreHito'), '') IS NULL)) THEN
            RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Paso inválido o secuencia incompleta';
        END IF;

        SELECT coalesce(h.latitud, t.latitud_parada) AS lat,
               coalesce(h.longitud, t.longitud_parada) AS lon,
               coalesce(h.altitud_msnm, t.altitud_parada) AS alt,
               CASE
                   WHEN v.codigo_via IS NULL THEN 'VIA_INEXISTENTE'
                   WHEN v.estado_via <> 'habilitada' THEN 'VIA_CERRADA'
                   WHEN m.codigo_via IS NULL THEN 'MODO_INCOMPATIBLE'
                   WHEN paso.hito IS NOT NULL AND h.nombre_hito IS NULL THEN 'HITO_INEXISTENTE'
                   WHEN paso."codigoTerminal" IS NOT NULL AND t.codigo_terminal IS NULL THEN 'PARADA_INEXISTENTE'
                   WHEN h.estado_operativo <> 'disponible' THEN 'HITO_INDISPONIBLE'
                   WHEN t.codigo_terminal IS NOT NULL AND NOT public.ch_fn_parada_disponible_transbordo(t.codigo_terminal)
                       THEN 'PARADA_INDISPONIBLE'
               END AS problema
        INTO punto
        FROM (VALUES (1)) AS origen
        LEFT JOIN public.via v ON v.codigo_via = paso."codigoVia"
        LEFT JOIN public.modo_recorrido_via m ON m.codigo_via = v.codigo_via AND m.modos_recorrido = p_modo
        LEFT JOIN public.hito h ON (h.nombre_estado,h.nombre_municipio,h.nombre_parroquia,h.nombre_hito)
            = (paso.hito->>'estado',paso.hito->>'municipio',paso.hito->>'parroquia',paso.hito->>'nombreHito')
        LEFT JOIN public.parada_transporte t ON t.codigo_terminal = paso."codigoTerminal";

        estancia := estancia + paso."tiempoEstanciaMin";
        IF esperado > 1 THEN
            horizontal := public.ga_fn_calcular_distancia_3d_m(anterior_lat, anterior_lon, 0, punto.lat, punto.lon, 0);
            diferencia := punto.alt - anterior_alt;
            distancia := public.ga_fn_calcular_distancia_3d_m(anterior_lat, anterior_lon, anterior_alt,
                punto.lat, punto.lon, punto.alt);
            minutos := CASE WHEN anterior_problema IS NULL AND punto.problema IS NULL
                THEN round(distancia / velocidad_m_min, 2) END;
            marcha := marcha + minutos;
            segmentos := segmentos || jsonb_build_array(jsonb_build_object(
                'desdeOrden', esperado - 1, 'hastaOrden', esperado, 'codigoVia', paso."codigoVia",
                'distanciaHorizontalM', horizontal, 'diferenciaAltitudM', diferencia,
                'distancia3dM', distancia, 'minutosMarcha', minutos,
                'conexionVerificada', false, 'estadoOrigen', anterior_problema,
                'estadoDestino', punto.problema));
        END IF;
        anterior_lat := punto.lat;
        anterior_lon := punto.lon;
        anterior_alt := punto.alt;
        anterior_problema := punto.problema;
        esperado := esperado + 1;
    END LOOP;

    RETURN QUERY SELECT jsonb_build_object('segmentos', segmentos, 'minutosMarcha', marcha,
        'minutosEstancia', estancia, 'minutosTotal', marcha + estancia);
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_listar_puntos_estimacion(p_page integer, p_size integer, p_q text, p_desc boolean)
RETURNS TABLE (resultado jsonb)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog
AS $$
    WITH puntos AS (
        SELECT h.nombre_hito AS nombre, concat_ws(' / ', h.nombre_estado, h.nombre_municipio,
            h.nombre_parroquia, h.nombre_hito) AS clave,
            jsonb_build_object('estado', h.nombre_estado, 'municipio', h.nombre_municipio,
                'parroquia', h.nombre_parroquia, 'nombreHito', h.nombre_hito) AS hito,
            NULL::varchar AS "codigoTerminal"
        FROM public.hito h
        UNION ALL
        SELECT t.nombre_descriptivo, t.codigo_terminal, NULL, t.codigo_terminal
        FROM public.parada_transporte t
        WHERE public.ch_fn_parada_disponible_transbordo(t.codigo_terminal)
    ), filtrados AS (
        SELECT *, row_number() OVER (ORDER BY
            CASE WHEN p_desc THEN nombre END DESC, CASE WHEN NOT p_desc THEN nombre END,
            "codigoTerminal" NULLS FIRST, clave, hito) AS posicion
        FROM puntos
        WHERE p_q IS NULL OR strpos(lower(nombre || ' ' || clave), lower(p_q)) > 0
    )
    SELECT jsonb_build_object('items', coalesce(
        jsonb_agg(to_jsonb(f) - 'posicion' ORDER BY posicion) FILTER (
            WHERE posicion > p_page::bigint * p_size AND posicion <= (p_page::bigint + 1) * p_size),
        '[]'::jsonb), 'page', p_page, 'size', p_size, 'totalElements', count(*))
    FROM filtrados f
    HAVING p_page >= 0 AND p_size BETWEEN 1 AND 100 AND p_desc IS NOT NULL;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ch_11_itinerarios.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Disponibilidad operativa actual. El esquema carece de topología vial.
CREATE OR REPLACE FUNCTION public.ch_fn_estado_paso_ruta(p public.paso_itinerario, p_modo text)
RETURNS text LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT CASE
        WHEN v.estado_via <> 'habilitada' THEN 'VIA_CERRADA'
        WHEN p_modo IS NOT NULL AND m.codigo_via IS NULL THEN 'MODO_INCOMPATIBLE'
        WHEN p.codigo_terminal IS NOT NULL AND NOT public.ch_fn_parada_disponible_transbordo(p.codigo_terminal) THEN 'PARADA_INDISPONIBLE'
        WHEN h.estado_operativo <> 'disponible' THEN 'HITO_INDISPONIBLE'
    END
    FROM public.via v
    LEFT JOIN public.modo_recorrido_via m ON m.codigo_via = v.codigo_via AND m.modos_recorrido = p_modo
    LEFT JOIN public.hito h ON (h.nombre_estado,h.nombre_municipio,h.nombre_parroquia,h.nombre_hito)
        = (p.nombre_estado_hito,p.nombre_municipio_hito,p.nombre_parroquia_hito,p.nombre_hito)
    WHERE v.codigo_via = p.codigo_via;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_validar_paso_ruta(p public.paso_itinerario, p_modo text)
RETURNS void LANGUAGE plpgsql SET search_path = pg_catalog AS $$
DECLARE
    v_estado text;
    v_adyacente varchar;
    v_adyacente_bloqueada varchar;
BEGIN
    -- Primero las vías en orden, después la parada. Detectar un traslado
    -- concurrente para no validar sobre una vía adyacente sin bloqueo.
    SELECT codigo_via INTO v_adyacente FROM public.parada_transporte WHERE codigo_terminal = p.codigo_terminal;
    PERFORM FROM public.via v WHERE v.codigo_via IN (p.codigo_via, v_adyacente)
        ORDER BY v.codigo_via FOR SHARE;
    SELECT codigo_via INTO v_adyacente_bloqueada
        FROM public.parada_transporte WHERE codigo_terminal = p.codigo_terminal FOR SHARE;
    IF v_adyacente IS DISTINCT FROM v_adyacente_bloqueada THEN
        RAISE EXCEPTION USING ERRCODE = '40001', MESSAGE = 'Cambió la vía adyacente de la parada';
    END IF;
    PERFORM FROM public.modo_recorrido_via WHERE codigo_via = p.codigo_via
        AND modos_recorrido = p_modo FOR SHARE;
    PERFORM FROM public.hito h WHERE (h.nombre_estado,h.nombre_municipio,h.nombre_parroquia,h.nombre_hito)
        = (p.nombre_estado_hito,p.nombre_municipio_hito,p.nombre_parroquia_hito,p.nombre_hito) FOR SHARE;
    v_estado := public.ch_fn_estado_paso_ruta(p,p_modo);
    -- RE-11 obliga a que los objetivos operativos de una dinámica estén disponibles.
    IF v_estado IS NOT NULL AND (p_modo IS NOT NULL OR v_estado IN ('VIA_CERRADA', 'PARADA_INDISPONIBLE')) THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = v_estado,
            CONSTRAINT = 'ch_chk_paso_ruta_operativo';
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_validar_estructura_ruta(p_estado text,p_municipio text,p_nombre text)
RETURNS void LANGUAGE plpgsql SET search_path = pg_catalog AS $$
DECLARE
    v_fija boolean;
    v_count bigint;
    v_max integer;
BEGIN
    PERFORM FROM public.ruta_turistica
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    IF NOT FOUND THEN RETURN; END IF;
    PERFORM FROM public.ruta_fija
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    v_fija := FOUND;
    PERFORM FROM public.ruta_dinamica
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    IF v_fija = FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '23514', CONSTRAINT = 'ch_chk_ruta_especializacion',
            MESSAGE = 'La ruta requiere exactamente un subtipo';
    END IF;
    SELECT count(*),max(nro_orden_secuencia) INTO v_count,v_max FROM public.paso_itinerario
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    IF v_count = 0 OR v_count <> v_max THEN
        RAISE EXCEPTION USING ERRCODE = '23514', CONSTRAINT = 'ch_chk_ruta_secuencia',
            MESSAGE = 'La ruta requiere pasos consecutivos desde 1';
    END IF;
END;
$$;

-- Llamada privada. Las dinámicas siempre requieren la identidad de su titular.
CREATE OR REPLACE FUNCTION public.ch_fn_ruta_autorizar(p_estado text,p_municipio text,p_nombre text,
    p_tipo text,p_actor text,p_bloquear boolean)
RETURNS boolean LANGUAGE plpgsql SET search_path = pg_catalog AS $$
DECLARE v_creador text;
BEGIN
    IF p_bloquear THEN
        PERFORM FROM public.ruta_turistica WHERE
            (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
        FOR NO KEY UPDATE;
        IF NOT FOUND THEN RETURN false; END IF;
    END IF;
    IF p_tipo = 'fijas' THEN
        PERFORM FROM public.ruta_fija WHERE
            (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
        RETURN FOUND;
    END IF;
    SELECT cedula_pasaporte_creador INTO v_creador FROM public.ruta_dinamica WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    IF NOT FOUND THEN RETURN false; END IF;
    IF p_actor IS DISTINCT FROM v_creador THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Ruta dinámica de otro visitante';
    END IF;
    RETURN true;
END;
$$;

-- Coordina la validación promocional con el escritor del itinerario.
-- El UPDATE crea una versión visible también para detectar snapshots antiguos.
CREATE OR REPLACE FUNCTION public.ch_fn_bloquear_ruta_promocional(p_estado text,p_municipio text,p_nombre text)
RETURNS void
LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    -- La escritura promocional puede poseer ya sus filas. No esperar en ese orden.
    PERFORM FROM public.ruta_turistica
    WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
    FOR NO KEY UPDATE NOWAIT;
    UPDATE public.ruta_turistica SET duracion_estimada = duracion_estimada
    WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_ruta_operativa(p_estado text,p_municipio text,p_nombre text)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    SELECT count(*) > 0
       AND coalesce(bool_and(public.ch_fn_estado_paso_ruta(p,d.pref_transporte) IS NULL),false)
    FROM public.paso_itinerario p
    LEFT JOIN public.ruta_dinamica d USING (nombre_estado_origen,nombre_municipio_origen,nombre_ruta)
    WHERE (p.nombre_estado_origen,p.nombre_municipio_origen,p.nombre_ruta) = (p_estado,p_municipio,p_nombre);
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_resumen_rutas(p_tipo text, p_actor text)
RETURNS TABLE ("estadoOrigen" varchar,"municipioOrigen" varchar,"nombreRuta" varchar,
    "duracionEstimada" numeric,"mejorHoraInicio" time,"nivelDificultad" varchar,
    "categoriaTematica" varchar, disponible boolean)
LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT r.nombre_estado_origen,r.nombre_municipio_origen,r.nombre_ruta,r.duracion_estimada,
        r.mejor_hora_inicio,r.nivel_dificultad,r.categoria_tematica,
        public.ch_fn_ruta_operativa(r.nombre_estado_origen,r.nombre_municipio_origen,r.nombre_ruta)
    FROM public.ruta_turistica r
    LEFT JOIN public.ruta_fija f USING (nombre_estado_origen,nombre_municipio_origen,nombre_ruta)
    LEFT JOIN public.ruta_dinamica d USING (nombre_estado_origen,nombre_municipio_origen,nombre_ruta)
    WHERE (p_tipo = 'fijas' AND f.nombre_ruta IS NOT NULL)
       OR (p_tipo = 'dinamicas' AND d.cedula_pasaporte_creador = p_actor);
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_listar_rutas(p_tipo text,p_actor text,p_page integer,p_size integer,
    p_q text,p_campo text,p_sentido text,p_estado text,p_municipio text,p_categoria text)
RETURNS TABLE (resultado jsonb)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    consulta text := $filtro$
        FROM public.ch_fn_resumen_rutas($1,$2) r
        WHERE ($3 IS NULL OR strpos(lower(concat_ws(' ', "estadoOrigen","municipioOrigen",
            "nombreRuta","categoriaTematica","nivelDificultad")), lower($3)) > 0)
            AND ($6 IS NULL OR "estadoOrigen" = $6) AND ($7 IS NULL OR "municipioOrigen" = $7)
            AND ($8 IS NULL OR "categoriaTematica" = $8)
    $filtro$;
    total bigint;
    fila jsonb;
    items jsonb := '[]';
BEGIN
    IF p_page IS NULL OR p_page < 0 OR p_size IS NULL OR p_size NOT BETWEEN 1 AND 100
        OR p_campo IS NULL OR p_campo NOT IN ('estadoOrigen','municipioOrigen','nombreRuta','duracionEstimada',
            'mejorHoraInicio','nivelDificultad','categoriaTematica','disponible')
        OR p_sentido IS NULL OR p_sentido NOT IN ('asc','desc') THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Paginación u orden inválido';
    END IF;
    EXECUTE 'SELECT count(*) ' || consulta
        INTO total USING p_tipo,p_actor,p_q,p_page,p_size,p_estado,p_municipio,p_categoria;
    FOR fila IN EXECUTE format(
        $pagina$SELECT to_jsonb(r) $pagina$ || consulta ||
        ' ORDER BY %I %s, "estadoOrigen","municipioOrigen","nombreRuta" LIMIT $5 OFFSET ($4::bigint * $5)',
        p_campo, p_sentido) USING p_tipo,p_actor,p_q,p_page,p_size,p_estado,p_municipio,p_categoria
    LOOP
        items := items || jsonb_build_array(fila);
    END LOOP;
    RETURN QUERY SELECT jsonb_build_object('page', p_page, 'size', p_size,
        'totalElements', total, 'items', items);
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_detalle_ruta(p_tipo text,p_actor text,p_estado text,p_municipio text,p_nombre text)
RETURNS TABLE (resultado jsonb)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    IF NOT public.ch_fn_ruta_autorizar(p_estado,p_municipio,p_nombre,p_tipo,p_actor,false) THEN
        RETURN;
    END IF;
    RETURN QUERY SELECT to_jsonb(r) || jsonb_build_object(
        'fechaCuraduria',f.fecha_curaduria,'resenaExperto',f.resena_experto,
        'preferenciaTransporte',d.pref_transporte,
        'fechaGeneracion',to_char((d.fecha_generacion AT TIME ZONE 'America/Caracas')
            AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US') || 'Z',
        'pasos', jsonb_agg(jsonb_build_object(
            'orden',p.nro_orden_secuencia,'codigoVia',p.codigo_via,'codigoTerminal',p.codigo_terminal,
            'tiempoEstanciaMin',p.tiempo_estancia_min,'estado',public.ch_fn_estado_paso_ruta(p,d.pref_transporte),
            'hito',CASE WHEN p.nombre_hito IS NOT NULL THEN jsonb_build_object(
                'estado',p.nombre_estado_hito,'municipio',p.nombre_municipio_hito,
                'parroquia',p.nombre_parroquia_hito,'nombreHito',p.nombre_hito) END
        ) ORDER BY p.nro_orden_secuencia) FILTER (WHERE p.nro_orden_secuencia IS NOT NULL)
    )
    FROM public.ch_fn_resumen_rutas(p_tipo,p_actor) r
    LEFT JOIN public.ruta_fija f ON (f.nombre_estado_origen,f.nombre_municipio_origen,f.nombre_ruta) =
        (r."estadoOrigen",r."municipioOrigen",r."nombreRuta")
    LEFT JOIN public.ruta_dinamica d ON (d.nombre_estado_origen,d.nombre_municipio_origen,d.nombre_ruta) =
        (r."estadoOrigen",r."municipioOrigen",r."nombreRuta")
    LEFT JOIN public.paso_itinerario p ON (p.nombre_estado_origen,p.nombre_municipio_origen,p.nombre_ruta) =
        (r."estadoOrigen",r."municipioOrigen",r."nombreRuta")
    WHERE (r."estadoOrigen",r."municipioOrigen",r."nombreRuta") = (p_estado,p_municipio,p_nombre)
    GROUP BY to_jsonb(r), f.fecha_curaduria, f.resena_experto, d.pref_transporte, d.fecha_generacion;
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_historial_ruta(p_estado text,p_municipio text,p_nombre text,p_actor text,
    p_page integer,p_size integer,p_q text,p_campo text,p_sentido text)
RETURNS TABLE (resultado jsonb)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    consulta text := $filtro$
        FROM public.recorrido_realizado
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = ($1,$2,$3)
            AND ($6 IS NULL OR strpos(concat_ws(' ',fecha_hora_inicio,fecha_hora_fin,
                CASE WHEN completado THEN 'completado' ELSE 'pendiente' END),lower($6)) > 0)
    $filtro$;
    total bigint;
    fila jsonb;
    items jsonb := '[]';
    completados bigint;
BEGIN
    IF p_page IS NULL OR p_page < 0 OR p_size IS NULL OR p_size NOT BETWEEN 1 AND 100
        OR p_campo IS NULL OR p_campo NOT IN ('fechaInicio','fechaFin','completado')
        OR p_sentido IS NULL OR p_sentido NOT IN ('asc','desc') THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Paginación u orden inválido';
    END IF;
    IF NOT public.ch_fn_ruta_autorizar(p_estado,p_municipio,p_nombre,'fijas',NULL,false)
        AND NOT public.ch_fn_ruta_autorizar(p_estado,p_municipio,p_nombre,'dinamicas',p_actor,false) THEN
        RETURN;
    END IF;
    EXECUTE 'SELECT count(*), count(*) FILTER (WHERE completado) ' || consulta
        INTO total, completados USING p_estado,p_municipio,p_nombre,p_page,p_size,p_q;
    FOR fila IN EXECUTE format(
        $pagina$SELECT jsonb_build_object(
            'fechaInicio',to_char((fecha_hora_inicio AT TIME ZONE 'America/Caracas') AT TIME ZONE 'UTC',
                'YYYY-MM-DD"T"HH24:MI:SS.US') || 'Z',
            'fechaFin',to_char((fecha_hora_fin AT TIME ZONE 'America/Caracas') AT TIME ZONE 'UTC',
                'YYYY-MM-DD"T"HH24:MI:SS.US') || 'Z',
            'completado',completado) $pagina$ || consulta ||
        ' ORDER BY %I %s, fecha_hora_inicio,cedula_pasaporte LIMIT $5 OFFSET ($4::bigint * $5)',
        CASE p_campo WHEN 'fechaInicio' THEN 'fecha_hora_inicio' WHEN 'fechaFin' THEN 'fecha_hora_fin' ELSE 'completado' END, p_sentido) USING p_estado,p_municipio,p_nombre,p_page,p_size,p_q
    LOOP
        items := items || jsonb_build_array(fila);
    END LOOP;
    RETURN QUERY SELECT jsonb_build_object('page', p_page, 'size', p_size,
        'totalElements', total, 'items', items, 'totalCompletados', completados);
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_listar_origenes_ruta(p_page integer,p_size integer,p_q text,p_desc boolean)
RETURNS TABLE (resultado jsonb)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    total bigint;
    fila record;
    items jsonb := '[]';
BEGIN
    IF (p_page >= 0 AND p_size BETWEEN 1 AND 100 AND p_desc IS NOT NULL) IS NOT TRUE THEN RETURN; END IF;
    SELECT count(*) INTO total FROM public.municipio
    WHERE p_q IS NULL OR strpos(lower(concat_ws(' ', nombre_municipio, nombre_estado)), lower(p_q)) > 0;
    FOR fila IN
        SELECT nombre_estado AS "estadoOrigen", nombre_municipio AS "municipioOrigen"
        FROM public.municipio
        WHERE p_q IS NULL OR strpos(lower(concat_ws(' ', nombre_municipio, nombre_estado)), lower(p_q)) > 0
        ORDER BY CASE WHEN p_desc THEN nombre_municipio END DESC,
            CASE WHEN NOT p_desc THEN nombre_municipio END, nombre_estado, nombre_municipio
        LIMIT p_size OFFSET (p_page::bigint * p_size)
    LOOP
        items := items || jsonb_build_array(to_jsonb(fila));
    END LOOP;
    RETURN QUERY SELECT jsonb_build_object('page', p_page, 'size', p_size,
        'totalElements', total, 'items', items);
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ch_12_transporte.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_resumen_paradas(p_codigo text)
RETURNS TABLE ("codigoTerminal" varchar, "nombreDescriptivo" varchar, "modalidadTransporte" varchar,
    "tarifaBasicaBs" numeric, "nivelAccesibilidad" varchar, "latitud" numeric, "longitud" numeric,
    "altitudMsnm" numeric, "horaApertura" time, "horaCierre" time, "estadoDisponibilidad" varchar,
    "frecuenciaPasoMin" numeric, "capacidadMaxEspera" integer, "tieneTecho" boolean,
    "iluminacionNocturna" boolean, "tieneTaquilla" boolean, "vigilanciaPermanente" boolean,
    "estacionamientoTransferencia" boolean, "codigoVia" varchar, "disponibleTransbordo" boolean)
LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT p.codigo_terminal, p.nombre_descriptivo, p.modalidad_transp, p.tarifa_basica_bs,
        p.nivel_accesibilidad, p.latitud_parada, p.longitud_parada, p.altitud_parada, p.hora_apertura,
        p.hora_cierre, p.estado_disponib, p.frecuencia_paso_min, p.capacidad_max_espera,
        p.tiene_techo, p.iluminacion_nocturna, p.tiene_taquilla, p.vigilancia_permanente,
        p.estacionamiento_transferencia, p.codigo_via, public.ch_fn_parada_disponible_transbordo(p.codigo_terminal)
    FROM public.parada_transporte p
    WHERE p_codigo IS NULL OR p.codigo_terminal = p_codigo;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_detalle_parada(p_codigo text)
RETURNS TABLE (resultado jsonb)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    SELECT to_jsonb(p) || jsonb_build_object('tarifaBasicaBs', p."tarifaBasicaBs"::text,
        'cercanias', coalesce(jsonb_agg(jsonb_build_object(
            'hito', jsonb_build_object('estado', c.nombre_estado, 'municipio', c.nombre_municipio,
                'parroquia', c.nombre_parroquia, 'nombreHito', c.nombre_hito),
            'distanciaMetros', c.distancia_metros
        ) ORDER BY c.nombre_estado, c.nombre_municipio, c.nombre_parroquia, c.nombre_hito)
        FILTER (WHERE c.codigo_terminal IS NOT NULL), '[]'::jsonb))
    FROM public.ch_fn_resumen_paradas(p_codigo) p
    LEFT JOIN public.parada_cercana_hito c ON c.codigo_terminal = p."codigoTerminal"
    GROUP BY to_jsonb(p), p."tarifaBasicaBs";
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_listar_paradas(p_page integer, p_size integer, p_q text,
    p_columna text, p_sentido text, p_modalidad text, p_accesibilidad text,
    p_equipamiento text, p_disponible boolean)
RETURNS TABLE (resultado jsonb)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    consulta text := $filtro$
        FROM public.ch_fn_resumen_paradas(NULL) p
        WHERE ($1 IS NULL OR strpos(lower(concat_ws(' ', "codigoTerminal","nombreDescriptivo",
            "modalidadTransporte","nivelAccesibilidad","codigoVia","estadoDisponibilidad")), lower($1)) > 0)
            AND ($4 IS NULL OR "modalidadTransporte" = $4)
            AND ($5 IS NULL OR strpos(lower("nivelAccesibilidad"), lower($5)) > 0)
            AND ($6 IS NULL OR (to_jsonb(p)->>$6)::boolean)
            AND ($7 IS NULL OR "disponibleTransbordo" = $7)
    $filtro$;
    total bigint;
    fila jsonb;
    items jsonb := '[]';
BEGIN
    IF p_page IS NULL OR p_page < 0 OR p_size IS NULL OR p_size NOT BETWEEN 1 AND 100
        OR p_columna IS NULL OR p_columna NOT IN ('codigoTerminal','nombreDescriptivo','modalidadTransporte',
            'tarifaBasicaBs','nivelAccesibilidad','latitud','longitud','altitudMsnm','horaApertura','horaCierre',
            'estadoDisponibilidad','frecuenciaPasoMin','capacidadMaxEspera','tieneTecho','iluminacionNocturna',
            'tieneTaquilla','vigilanciaPermanente','estacionamientoTransferencia','codigoVia','disponibleTransbordo')
        OR p_sentido IS NULL OR p_sentido NOT IN ('asc','desc')
        OR (p_equipamiento IS NOT NULL AND p_equipamiento NOT IN ('tieneTecho','iluminacionNocturna',
            'tieneTaquilla','vigilanciaPermanente','estacionamientoTransferencia')) THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Paginación, orden o equipamiento inválido';
    END IF;
    EXECUTE 'SELECT count(*) ' || consulta
        INTO total USING p_q,p_size,p_page,p_modalidad,p_accesibilidad,p_equipamiento,p_disponible;
    FOR fila IN EXECUTE format(
        $pagina$SELECT to_jsonb(p) || jsonb_build_object('tarifaBasicaBs', p."tarifaBasicaBs"::text) $pagina$ || consulta ||
        ' ORDER BY %I %s, "codigoTerminal" LIMIT $2 OFFSET ($3::bigint * $2)',
        p_columna, p_sentido) USING p_q,p_size,p_page,p_modalidad,p_accesibilidad,p_equipamiento,p_disponible
    LOOP
        items := items || jsonb_build_array(fila);
    END LOOP;
    RETURN QUERY SELECT jsonb_build_object('page', p_page, 'size', p_size,
        'totalElements', total, 'items', items);
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ch_20_ra.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE VIEW public.ch_v_ra_anclajes AS
SELECT a.nombre_estado AS estado, a.nombre_municipio AS municipio,
       a.nombre_parroquia AS parroquia, a.nombre_hito AS "nombreHito",
       a.codigo_recurso_3d AS "codigoRecurso3d",
       a.latitud_ra AS latitud, a.longitud_ra AS longitud, a.altitud_suelo AS "altitudSueloM",
       a.azimut, a.inclinacion, a.rotacion, a.radio_activacion_m AS "radioActivacionM",
       a.escala_visual AS "escalaVisual", a.actualizado_en AS "actualizadoEn",
       r.nombre AS "nombreRecurso", r.tipo_medio AS "tipoMedio", r.url
FROM public.punto_anclaje_ra a
JOIN public.recurso_3d_ra r USING (codigo_recurso_3d);

CREATE OR REPLACE VIEW public.ch_v_ra_hitos AS
SELECT nombre_estado AS estado, nombre_municipio AS municipio, nombre_parroquia AS parroquia,
       nombre_hito AS "nombreHito"
FROM public.hito;

CREATE OR REPLACE VIEW public.ch_v_ra_recursos AS
SELECT codigo_recurso_3d AS "codigoRecurso3d", nombre AS "nombreRecurso", tipo_medio AS "tipoMedio", url
FROM public.recurso_3d_ra;

CREATE OR REPLACE FUNCTION public.ch_fn_ra_listar(
    p_lista text, p_page integer, p_size integer, p_q text, p_campo text, p_sentido text,
    p_estado text, p_municipio text, p_parroquia text, p_hito text
) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_clave text;
    v_campos text[];
    v_busqueda text;
    v_filtro text := '';
    v_consulta text;
    v_total bigint;
    v_fila jsonb;
    v_items jsonb := '[]';
BEGIN
    CASE p_lista
        WHEN 'anclajes' THEN
            v_clave := 'estado, municipio, parroquia, "nombreHito", "codigoRecurso3d"';
            v_campos := ARRAY['estado','municipio','parroquia','nombreHito','codigoRecurso3d',
                'nombreRecurso','latitud','longitud','altitudSueloM','azimut','inclinacion',
                'rotacion','radioActivacionM','escalaVisual','actualizadoEn'];
            v_busqueda := v_clave || ', "nombreRecurso"';
            v_filtro := 'AND ($4 IS NULL OR (estado, municipio, parroquia, "nombreHito") = ($4,$5,$6,$7))';
        WHEN 'hitos' THEN
            v_clave := 'estado, municipio, parroquia, "nombreHito"';
            v_campos := ARRAY['estado','municipio','parroquia','nombreHito'];
            v_busqueda := v_clave;
        WHEN 'recursos' THEN
            v_clave := '"codigoRecurso3d"';
            v_campos := ARRAY['codigoRecurso3d','nombreRecurso','tipoMedio','url'];
            v_busqueda := v_clave || ', "nombreRecurso"';
        ELSE RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Listado desconocido';
    END CASE;
    IF p_page IS NULL OR p_page < 0 OR p_size IS NULL OR p_size NOT BETWEEN 1 AND 100
        OR p_campo IS NULL OR NOT (p_campo = ANY(v_campos))
        OR p_sentido IS NULL OR p_sentido NOT IN ('asc', 'desc')
        OR num_nonnulls(p_estado, p_municipio, p_parroquia, p_hito) NOT IN (0, 4) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Parámetros de listado inválidos';
    END IF;

    v_consulta := format(
        $filtro$ FROM public.%I a WHERE strpos(lower(concat_ws(' ', %s)), lower(coalesce($1, ''))) > 0 %s$filtro$,
        'ch_v_ra_' || p_lista, v_busqueda, v_filtro);
    EXECUTE 'SELECT count(*)' || v_consulta
        INTO v_total USING p_q, p_size, p_page::bigint * p_size, p_estado, p_municipio, p_parroquia, p_hito;
    FOR v_fila IN EXECUTE format('SELECT to_jsonb(a)%s ORDER BY %I %s, %s LIMIT $2 OFFSET $3',
        v_consulta, p_campo, p_sentido, v_clave)
        USING p_q, p_size, p_page::bigint * p_size, p_estado, p_municipio, p_parroquia, p_hito
    LOOP
        v_items := v_items || jsonb_build_array(v_fila);
    END LOOP;
    RETURN jsonb_build_object('items', v_items, 'totalElements', v_total, 'page', p_page, 'size', p_size);
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_ra_detalle(text, text, text, text, text)
RETURNS SETOF public.ch_v_ra_anclajes
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
    SELECT * FROM public.ch_v_ra_anclajes
    WHERE (estado, municipio, parroquia, "nombreHito", "codigoRecurso3d") = ($1,$2,$3,$4,$5);
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ch_21_ra_cercanos.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_buscar_anclajes_cercanos_3d(
    p_latitud numeric, p_longitud numeric, p_altitud_msnm numeric, p_radio_max_m numeric
)
RETURNS TABLE (
    estado varchar, municipio varchar, parroquia varchar, nombre_hito varchar,
    codigo_recurso_3d varchar, nombre_recurso varchar, tipo_medio text, url text,
    latitud numeric, longitud numeric, altitud_suelo_m numeric, altitud_msnm numeric,
    azimut numeric, inclinacion numeric, rotacion numeric, escala_visual numeric,
    radio_activacion_m numeric, distancia_3d_m numeric
)
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    m record;
BEGIN
    -- La envolvente vertical cubre el rango representable del hito más la altura relativa.
    IF (p_latitud BETWEEN -90 AND 90 AND p_longitud BETWEEN -180 AND 180
        AND p_altitud_msnm BETWEEN -1010000 AND 1010000
        AND p_radio_max_m > 0 AND p_radio_max_m < 'Infinity'::numeric) IS NOT TRUE THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Posición o radio de consulta inválidos';
    END IF;

    FOR m IN
        SELECT a.*, h.altitud_msnm + a."altitudSueloM" AS altura_absoluta,
               public.ga_fn_calcular_distancia_3d_m(
                   p_latitud, p_longitud, p_altitud_msnm,
                   a.latitud, a.longitud, h.altitud_msnm + a."altitudSueloM"
               ) AS distancia
        FROM public.ch_v_ra_anclajes a
        JOIN public.hito h
          ON (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre_hito)
           = (a.estado, a.municipio, a.parroquia, a."nombreHito")
        -- La separación vertical es una cota inferior de la distancia 3D.
        WHERE round(abs(p_altitud_msnm - (h.altitud_msnm + a."altitudSueloM")), 2)
             <= least(p_radio_max_m, a."radioActivacionM")
        ORDER BY distancia, a.estado, a.municipio, a.parroquia, a."nombreHito", a."codigoRecurso3d"
    LOOP
        IF m.distancia <= least(p_radio_max_m, m."radioActivacionM") THEN
            RETURN QUERY SELECT m.estado, m.municipio, m.parroquia, m."nombreHito", m."codigoRecurso3d",
           m."nombreRecurso", m."tipoMedio", m.url,
           m.latitud, m.longitud, m."altitudSueloM", m.altura_absoluta,
           m.azimut, m.inclinacion, m.rotacion, m."escalaVisual", m."radioActivacionM", m.distancia;
        END IF;
    END LOOP;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ch_30_promocionesincidencias.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_bloquear_promociones() RETURNS void
LANGUAGE sql VOLATILE SET search_path = pg_catalog AS $$
    UPDATE public.control_integridad_promocion SET turno = NOT turno WHERE id;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_validar_experiencia(
    p_titulo text, p_fecha date, p_disponibilidad boolean
) RETURNS void
LANGUAGE plpgsql SET search_path = pg_catalog AS $$
DECLARE
    exp public.experiencia_promocional%ROWTYPE;
BEGIN
    SELECT * INTO exp FROM public.experiencia_promocional
    WHERE (titulo_experiencia, fecha_activacion) = (p_titulo, p_fecha);
    IF NOT FOUND THEN RETURN; END IF;

    PERFORM FROM public.experiencia_incluye_hito i
        WHERE (i.titulo_experiencia, i.fecha_activacion) = (p_titulo, p_fecha);
    IF NOT FOUND THEN
        RAISE check_violation USING CONSTRAINT = 'ch_chk_exp_minimo_hitos', MESSAGE = 'Incluye al menos un hito.';
    END IF;

    PERFORM FROM public.experiencia_incluye_hito i
    LEFT JOIN public.paso_itinerario p
        ON (p.nombre_estado_origen, p.nombre_municipio_origen, p.nombre_ruta) =
           (exp.nombre_estado_origen, exp.nombre_municipio_origen, exp.nombre_ruta)
        AND (p.nombre_estado_hito, p.nombre_municipio_hito, p.nombre_parroquia_hito, p.nombre_hito) =
            (i.nombre_estado, i.nombre_municipio, i.nombre_parroquia, i.nombre_hito)
    WHERE (i.titulo_experiencia, i.fecha_activacion) = (p_titulo, p_fecha)
        AND p.nro_orden_secuencia IS NULL;
    IF FOUND THEN
        RAISE check_violation USING CONSTRAINT = 'ch_chk_exp_hito_itinerario', MESSAGE = 'Los hitos deben pertenecer al itinerario.';
    END IF;

    IF p_disponibilidad THEN
        -- Comparte el bloqueo de los hitos con el guardado del itinerario.
        -- Un cambio concurrente del hito nunca espera por el cerrojo promocional.
        PERFORM FROM public.experiencia_incluye_hito i
        JOIN public.hito h USING (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
        WHERE (i.titulo_experiencia, i.fecha_activacion) = (p_titulo, p_fecha)
        ORDER BY h.nombre_estado,h.nombre_municipio,h.nombre_parroquia,h.nombre_hito
        FOR SHARE OF h NOWAIT;
    END IF;

    IF p_disponibilidad THEN
        PERFORM FROM public.experiencia_incluye_hito i
        JOIN public.hito h USING (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
        WHERE (i.titulo_experiencia, i.fecha_activacion) = (p_titulo, p_fecha)
        AND h.estado_operativo <> 'disponible';
        IF FOUND THEN
            RAISE check_violation USING CONSTRAINT = 'ch_chk_exp_hito_disponible', MESSAGE = 'Los hitos deben estar disponibles al guardar.';
        END IF;
    END IF;
END $$;

CREATE OR REPLACE FUNCTION public.ch_fn_puede_gestionar_experiencia(
    p_tipo text, p_id text, p_licencia text, p_rif text, p_rtn text, p_cod text
) RETURNS boolean
LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT public.ch_fn_sesion_web_activa(p_tipo::varchar, p_id::varchar, p_licencia::varchar)
        AND COALESCE(CASE p_tipo
            WHEN 'COMERCIO_ALIADO' THEN p_id = p_rif
            WHEN 'GUIA_TURISTICO' THEN (p_id, p_licencia) = (p_rtn, p_cod) AND a.rif_comercio IS NOT NULL
            ELSE false END, false)
    FROM (VALUES (1)) origen
    LEFT JOIN public.autorizacion_guia_promocion a
        ON (a.rif_comercio, a.nro_rtn, a.cod_licencia) = (p_rif, p_rtn, p_cod);
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_ofertable_experiencia(p_titulo text, p_fecha date, p_fin date)
RETURNS boolean LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT (statement_timestamp() AT TIME ZONE 'America/Caracas')::date BETWEEN p_fecha AND p_fin
        AND count(*) > 0
    FROM public.experiencia_promocional e
        WHERE (e.titulo_experiencia,e.fecha_activacion) = (p_titulo,p_fecha)
          AND public.ch_fn_ruta_operativa(e.nombre_estado_origen,e.nombre_municipio_origen,e.nombre_ruta);
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_json_experiencia(e public.experiencia_promocional, p_gestionable boolean)
RETURNS jsonb LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT jsonb_build_object(
        'clave', jsonb_build_object('titulo', e.titulo_experiencia, 'fechaActivacion', e.fecha_activacion),
        'fechaVencimiento', e.fecha_vencimiento, 'descripcion', e.descripcion_detallada,
        'precioBase', e.precio_total::text, 'porcentaje', e.porcentaje_descuento::text,
        'cupo', e.cupo_max_grupo, 'codigo', CASE WHEN p_gestionable THEN e.codigo_promocional END,
        'rifComercio', e.rif_comercio,
        'guia', jsonb_build_object('nroRtn', e.nro_rtn_guia, 'codLicencia', e.cod_licencia_guia),
        'ruta', jsonb_build_object('estadoOrigen', e.nombre_estado_origen,
            'municipioOrigen', e.nombre_municipio_origen, 'nombreRuta', e.nombre_ruta),
        'ofertable', public.ch_fn_ofertable_experiencia(e.titulo_experiencia, e.fecha_activacion, e.fecha_vencimiento),
        'gestionable', p_gestionable
    );
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_detalle_experiencia(p_tipo text, p_id text, p_licencia text, p_titulo text, p_fecha date)
RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    SELECT public.ch_fn_json_experiencia(e, acceso.gestionable) || jsonb_build_object('hitos',
        coalesce(jsonb_agg(jsonb_build_object('estado', i.nombre_estado, 'municipio', i.nombre_municipio,
            'parroquia', i.nombre_parroquia, 'nombreHito', i.nombre_hito)
            ORDER BY i.nombre_estado, i.nombre_municipio, i.nombre_parroquia, i.nombre_hito)
            FILTER (WHERE i.nombre_hito IS NOT NULL), '[]'::jsonb))
    FROM public.experiencia_promocional e
    CROSS JOIN LATERAL public.ch_fn_puede_gestionar_experiencia(
        p_tipo, p_id, p_licencia, e.rif_comercio, e.nro_rtn_guia, e.cod_licencia_guia) acceso(gestionable)
    LEFT JOIN public.experiencia_incluye_hito i USING (titulo_experiencia, fecha_activacion)
    WHERE (e.titulo_experiencia, e.fecha_activacion) = (p_titulo, p_fecha)
    AND (acceso.gestionable OR public.ch_fn_ofertable_experiencia(e.titulo_experiencia, e.fecha_activacion, e.fecha_vencimiento))
    GROUP BY e.titulo_experiencia, e.fecha_activacion, acceso.gestionable;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_listar_experiencias(
    p_tipo text, p_id text, p_licencia text, p_page integer, p_size integer, p_q text,
    p_sort text, p_desc boolean, p_mias boolean
) RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    columna text := CASE p_sort
        WHEN 'titulo' THEN 'titulo_experiencia'
        WHEN 'fechaActivacion' THEN 'fecha_activacion'
        WHEN 'fechaVencimiento' THEN 'fecha_vencimiento'
        WHEN 'precioBase' THEN 'precio_total'
        WHEN 'porcentaje' THEN 'porcentaje_descuento'
        WHEN 'cupo' THEN 'cupo_max_grupo'
        WHEN 'ruta' THEN 'nombre_ruta'
    END;
    consulta text := $filtro$
        FROM public.experiencia_promocional e
        CROSS JOIN LATERAL public.ch_fn_puede_gestionar_experiencia(
            $1, $2, $3, e.rif_comercio, e.nro_rtn_guia, e.cod_licencia_guia) acceso(gestionable)
        WHERE (acceso.gestionable OR (NOT $7 AND public.ch_fn_ofertable_experiencia(
            e.titulo_experiencia, e.fecha_activacion, e.fecha_vencimiento)))
        AND strpos(lower(concat_ws(' ', e.titulo_experiencia, e.descripcion_detallada, e.nombre_ruta)),
            lower(coalesce($6, ''))) > 0
    $filtro$;
    total bigint;
    fila jsonb;
    items jsonb := '[]';
BEGIN
    IF columna IS NULL OR p_page IS NULL OR p_page < 0 OR p_size IS NULL OR p_size NOT BETWEEN 1 AND 100 THEN
        RAISE invalid_parameter_value USING MESSAGE = 'Paginación u orden inválidos.';
    END IF;
    EXECUTE 'SELECT count(*) ' || consulta INTO total
        USING p_tipo, p_id, p_licencia, p_page, p_size, p_q, p_mias;
    FOR fila IN EXECUTE format('SELECT public.ch_fn_json_experiencia(e, acceso.gestionable) ' ||
        consulta || ' ORDER BY %I %s, titulo_experiencia, fecha_activacion LIMIT $5 OFFSET ($4::bigint * $5)',
        columna, CASE WHEN p_desc THEN 'DESC' ELSE 'ASC' END)
        USING p_tipo, p_id, p_licencia, p_page, p_size, p_q, p_mias
    LOOP
        items := items || jsonb_build_array(fila);
    END LOOP;
    RETURN jsonb_build_object('page', p_page, 'size', p_size, 'totalElements', total, 'items', items);
END $$;

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ch_31_cotizacion_promocional.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_normalizar_codigo_promocional(p_codigo text)
RETURNS text LANGUAGE sql IMMUTABLE STRICT SET search_path = pg_catalog AS $$
    SELECT upper(public.ch_fn_recortar_clave(p_codigo));
$$;

-- La cotización es una lectura de la disponibilidad actual.
-- La futura reserva debe revalidar también los cambios de operación del itinerario.
CREATE OR REPLACE FUNCTION public.ch_fn_cotizar_experiencia(
    p_titulo text, p_activacion date, p_beneficiarios integer,
    p_programada date, p_codigo text DEFAULT NULL
) RETURNS TABLE (
    titulo_experiencia text, fecha_activacion date, fecha_programada date, beneficiarios integer,
    precio_base numeric, porcentaje_aplicado numeric, descuento numeric, total numeric
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    exp public.experiencia_promocional%ROWTYPE;
    hoy date := (statement_timestamp() AT TIME ZONE 'America/Caracas')::date;
    codigo text := public.ch_fn_normalizar_codigo_promocional(p_codigo);
    porcentaje numeric := 0.00;
    importe numeric;
BEGIN
    SELECT e.* INTO exp FROM public.experiencia_promocional e
    WHERE (e.titulo_experiencia, e.fecha_activacion) = (p_titulo, p_activacion);

    IF NOT FOUND THEN
        RAISE SQLSTATE 'RV025' USING MESSAGE = 'La experiencia no existe.';
    END IF;
    IF hoy NOT BETWEEN exp.fecha_activacion AND exp.fecha_vencimiento
        OR p_programada IS NULL OR NOT isfinite(p_programada)
        OR p_programada NOT BETWEEN hoy AND exp.fecha_vencimiento THEN
        RAISE SQLSTATE 'RV027' USING MESSAGE = 'La fecha programada o la operación quedan fuera de vigencia.';
    END IF;
    IF NOT public.ch_fn_ofertable_experiencia(p_titulo, p_activacion, exp.fecha_vencimiento) THEN
        RAISE SQLSTATE 'RV028' USING MESSAGE = 'La experiencia no está disponible.';
    END IF;
    IF p_beneficiarios IS NULL OR p_beneficiarios NOT BETWEEN 1 AND exp.cupo_max_grupo THEN
        RAISE SQLSTATE 'RV029' USING MESSAGE = 'La cantidad de beneficiarios queda fuera del cupo.';
    END IF;
    IF p_codigo IS NOT NULL AND (NOT public.ch_fn_clave_visible(codigo) OR codigo IS DISTINCT FROM exp.codigo_promocional) THEN
        RAISE SQLSTATE 'RV030' USING MESSAGE = 'El código no corresponde a la experiencia.';
    END IF;

    IF exp.codigo_promocional IS NULL OR codigo IS NOT NULL THEN
        porcentaje := exp.porcentaje_descuento;
    END IF;
    importe := round(exp.precio_total * (1 - porcentaje / 100), 2);
    RETURN QUERY SELECT p_titulo, p_activacion, p_programada, p_beneficiarios,
        exp.precio_total, porcentaje, exp.precio_total - importe, importe;
END $$;

-- Catálogo auxiliar de rutas fijas, guía adscrito e hitos utilizables.
CREATE OR REPLACE FUNCTION public.ch_fn_opciones_experiencia(
    p_tipo text, p_id text, p_licencia text,
    p_estado text, p_municipio text, p_ruta text,
    p_q text, p_page integer, p_size integer, p_desc boolean
) RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    desplazamiento bigint := coalesce(p_page::bigint * p_size, 0);
    respuesta jsonb;
BEGIN
    IF p_size < 0 THEN RAISE SQLSTATE '2201W' USING MESSAGE = 'LIMIT no puede ser negativo'; END IF;
    IF desplazamiento < 0 THEN RAISE SQLSTATE '2201X' USING MESSAGE = 'OFFSET no puede ser negativo'; END IF;

    WITH opciones AS (
        SELECT concat_ws(' · ', a.nombre_ruta, a.nombre_municipio_origen, a.nombre_estado_origen,
            a.nro_rtn, a.cod_licencia) AS etiqueta,
            jsonb_build_object('ruta', jsonb_build_object('estadoOrigen', a.nombre_estado_origen,
                'municipioOrigen', a.nombre_municipio_origen, 'nombreRuta', a.nombre_ruta),
                'guia', jsonb_build_object('nroRtn', a.nro_rtn, 'codLicencia', a.cod_licencia)) AS claves
        FROM public.acompana_ruta a
        JOIN public.ruta_fija f USING (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
        WHERE p_ruta IS NULL
        AND public.ch_fn_ruta_operativa(a.nombre_estado_origen,a.nombre_municipio_origen,a.nombre_ruta)
        AND (p_tipo = 'COMERCIO_ALIADO'
            OR (p_tipo = 'GUIA_TURISTICO' AND (a.nro_rtn, a.cod_licencia) = (p_id, p_licencia)))
        UNION ALL
        SELECT DISTINCT concat_ws(' · ', h.nombre_hito, h.nombre_parroquia, h.nombre_municipio, h.nombre_estado),
            jsonb_build_object('hito', jsonb_build_object('estado', h.nombre_estado,
                'municipio', h.nombre_municipio, 'parroquia', h.nombre_parroquia, 'nombreHito', h.nombre_hito))
        FROM public.paso_itinerario p
        JOIN public.ruta_fija f USING (nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
        JOIN public.hito h ON (h.nombre_estado, h.nombre_municipio, h.nombre_parroquia, h.nombre_hito) =
            (p.nombre_estado_hito, p.nombre_municipio_hito, p.nombre_parroquia_hito, p.nombre_hito)
        LEFT JOIN public.acompana_ruta a
          ON (a.nombre_estado_origen, a.nombre_municipio_origen, a.nombre_ruta) =
             (p.nombre_estado_origen, p.nombre_municipio_origen, p.nombre_ruta)
          AND (a.nro_rtn, a.cod_licencia) = (p_id, p_licencia)
        WHERE (p.nombre_estado_origen, p.nombre_municipio_origen, p.nombre_ruta) = (p_estado, p_municipio, p_ruta)
        AND public.ch_fn_ruta_operativa(p_estado,p_municipio,p_ruta)
        AND (p_tipo = 'COMERCIO_ALIADO' OR (p_tipo = 'GUIA_TURISTICO' AND a.nro_rtn IS NOT NULL))
    ), filtradas AS (
        SELECT o.*, row_number() OVER (ORDER BY CASE WHEN p_desc THEN etiqueta END DESC,
            etiqueta, claves) AS posicion
        FROM opciones o WHERE strpos(lower(o.etiqueta), lower(coalesce(p_q, ''))) > 0
        AND public.ch_fn_sesion_web_activa(p_tipo::varchar, p_id::varchar, p_licencia::varchar)
    )
    SELECT jsonb_build_object('page', p_page, 'size', p_size, 'totalElements', count(*),
        'items', coalesce(jsonb_agg(jsonb_build_object('etiqueta', etiqueta) || claves ORDER BY posicion)
            FILTER (WHERE posicion > desplazamiento
                AND (p_size IS NULL OR posicion <= desplazamiento + p_size)), '[]'::jsonb))
    INTO respuesta FROM filtradas;
    RETURN respuesta;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/03_functions/ch_32_incidencias.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_actor_incidencia_activo(p_tipo text, p_id text, p_licencia text)
RETURNS boolean LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT COALESCE(p_tipo IN ('VISITANTE', 'GUIA_TURISTICO')
        AND public.ch_fn_sesion_web_activa(p_tipo::varchar, p_id::varchar, p_licencia::varchar), false);
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_json_incidencia(r public.reporte_incidencia)
RETURNS jsonb LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
    SELECT jsonb_build_object(
        'nroReporte', r.nro_reporte, 'descripcion', r.narrativa_evento,
        'deteccion', to_char((r.fecha_hora_deteccion AT TIME ZONE 'America/Caracas') AT TIME ZONE 'UTC',
            'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
        'resolucionEstimada', to_char((r.fecha_est_resolucion AT TIME ZONE 'America/Caracas') AT TIME ZONE 'UTC',
            'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
        'severidad', r.nivel_severidad, 'estado', r.estado_reporte, 'codigoVia', r.codigo_via_afectada,
        'hito', CASE WHEN r.nombre_hito_afectado IS NOT NULL THEN jsonb_build_object(
            'estado', r.nombre_estado_hito, 'municipio', r.nombre_municipio_hito,
            'parroquia', r.nombre_parroquia_hito, 'nombreHito', r.nombre_hito_afectado) END
    );
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_detalle_incidencia_propia(p_tipo text, p_id text, p_licencia text, p_folio integer)
RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    SELECT public.ch_fn_json_incidencia(r) FROM public.reporte_incidencia r
    WHERE r.nro_reporte = p_folio AND public.ch_fn_actor_incidencia_activo(p_tipo, p_id, p_licencia)
    AND ((p_tipo = 'VISITANTE' AND r.cedula_pasaporte_reporta = p_id)
        OR (p_tipo = 'GUIA_TURISTICO' AND (r.nro_rtn_reporta, r.cod_licencia_reporta) = (p_id, p_licencia)));
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_listar_incidencias_propias(
    p_tipo text, p_id text, p_licencia text, p_page integer, p_size integer, p_q text, p_sort text, p_desc boolean
) RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    columna text := CASE p_sort WHEN 'nroReporte' THEN 'nro_reporte'
        WHEN 'deteccion' THEN 'fecha_hora_deteccion' WHEN 'resolucionEstimada' THEN 'fecha_est_resolucion'
        WHEN 'descripcion' THEN 'narrativa_evento' WHEN 'severidad' THEN 'orden_severidad'
        WHEN 'estado' THEN 'estado_reporte' WHEN 'ubicacion' THEN 'ubicacion' END;
    ubicacion text := $exp$concat_ws(' · ', r.codigo_via_afectada, r.nombre_hito_afectado,
        r.nombre_parroquia_hito, r.nombre_municipio_hito, r.nombre_estado_hito)$exp$;
    consulta text;
    total bigint;
    fila jsonb;
    items jsonb := '[]';
BEGIN
    IF columna IS NULL OR p_page IS NULL OR p_page < 0 OR p_size IS NULL OR p_size NOT BETWEEN 1 AND 100 THEN
        RAISE invalid_parameter_value USING MESSAGE = 'Paginación u orden inválidos.';
    END IF;
    consulta := format($filtro$
        FROM public.reporte_incidencia r
        WHERE public.ch_fn_actor_incidencia_activo($1, $2, $3)
            AND (($1 = 'VISITANTE' AND r.cedula_pasaporte_reporta = $2)
                OR ($1 = 'GUIA_TURISTICO' AND (r.nro_rtn_reporta, r.cod_licencia_reporta) = ($2, $3)))
            AND strpos(lower(concat_ws(' ', nro_reporte, narrativa_evento, nivel_severidad, estado_reporte,
                CASE WHEN estado_reporte = 'preliminar' THEN 'Por verificar' END, %s)),
                lower(coalesce($6, ''))) > 0
    $filtro$, ubicacion);
    columna := CASE columna
        WHEN 'ubicacion' THEN ubicacion
        WHEN 'orden_severidad' THEN 'CASE nivel_severidad WHEN ''bajo'' THEN 1 WHEN ''medio'' THEN 2 ELSE 3 END'
        ELSE quote_ident(columna) END;
    EXECUTE 'SELECT count(*) ' || consulta INTO total USING p_tipo, p_id, p_licencia, p_page, p_size, p_q;
    FOR fila IN EXECUTE format('SELECT public.ch_fn_json_incidencia(r) ' || consulta ||
        ' ORDER BY %s %s, nro_reporte LIMIT $5 OFFSET ($4::bigint * $5)',
        columna, CASE WHEN p_desc THEN 'DESC' ELSE 'ASC' END)
        USING p_tipo, p_id, p_licencia, p_page, p_size, p_q
    LOOP
        items := items || jsonb_build_array(fila);
    END LOOP;
    RETURN jsonb_build_object('page', p_page, 'size', p_size, 'totalElements', total, 'items', items);
END $$;

CREATE OR REPLACE FUNCTION public.ch_fn_ubicaciones_incidencia(
    p_tipo text, p_id text, p_licencia text, p_ubicacion text, p_page integer, p_size integer, p_q text, p_desc boolean
) RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog AS $$
    WITH ubicaciones AS (
        SELECT concat_ws(' · ', v.nombre_via, v.codigo_via) AS etiqueta,
            jsonb_build_object('codigoVia', v.codigo_via) AS clave
        FROM public.via v WHERE p_ubicacion = 'via'
        UNION ALL
        SELECT concat_ws(' · ', h.nombre_hito, h.nombre_parroquia, h.nombre_municipio, h.nombre_estado),
            jsonb_build_object('hito', jsonb_build_object('estado', h.nombre_estado, 'municipio', h.nombre_municipio,
                'parroquia', h.nombre_parroquia, 'nombreHito', h.nombre_hito))
        FROM public.hito h WHERE p_ubicacion = 'hito'
    ), filtradas AS (
        SELECT u.*, row_number() OVER (ORDER BY CASE WHEN p_desc THEN etiqueta END DESC, etiqueta, clave) AS posicion
        FROM ubicaciones u WHERE public.ch_fn_actor_incidencia_activo(p_tipo, p_id, p_licencia)
            AND strpos(lower(etiqueta), lower(coalesce(p_q, ''))) > 0
    )
    SELECT jsonb_build_object('page', p_page, 'size', p_size, 'totalElements', count(*),
        'items', coalesce(jsonb_agg(jsonb_build_object('etiqueta', etiqueta) || clave ORDER BY posicion)
            FILTER (WHERE posicion > greatest(p_page, 0)::bigint * least(greatest(p_size, 1), 100)
                AND posicion <= (greatest(p_page, 0)::bigint + 1) * least(greatest(p_size, 1), 100)), '[]'::jsonb))
    FROM filtradas;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/04_triggers/ga_01_trg_normalizar_y_hash_usuarios.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/04_triggers/ga_01_trg_normalizar_y_hash_usuarios.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Normalización de identificadores/correos, hashing automático SHA-256
--           de contraseñas y protección contra edición de cuentas bloqueadas
--           (HU-01, HU-03, HU-05, HU-06, HU-07, HU-08).
-- ============================================================================

CREATE OR REPLACE FUNCTION ga_trg_fn_preparar_registro_usuario()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
    -- Normalización de correo electrónico en las 4 subclases
    NEW.correo_contacto := NULLIF(LOWER(BTRIM(NEW.correo_contacto)), '');
    NEW.telefono_contacto := NULLIF(BTRIM(NEW.telefono_contacto), '');

    -- Normalización de claves naturales según la tabla origen
    IF TG_TABLE_NAME = 'visitante' THEN
        NEW.cedula_pasaporte := UPPER(BTRIM(NEW.cedula_pasaporte));
        NEW.nombres := BTRIM(NEW.nombres);
        NEW.apellidos := BTRIM(NEW.apellidos);
        NEW.pais_origen := BTRIM(NEW.pais_origen);
        NEW.idioma_nativo := BTRIM(NEW.idioma_nativo);
        NEW.telefono_emergencia := BTRIM(NEW.telefono_emergencia);
        NEW.grupo_sanguineo := UPPER(BTRIM(NEW.grupo_sanguineo));
    ELSIF TG_TABLE_NAME = 'guia_turistico' THEN
        NEW.nro_rtn := UPPER(BTRIM(NEW.nro_rtn));
        NEW.cod_licencia := UPPER(BTRIM(NEW.cod_licencia));
        NEW.nombres := BTRIM(NEW.nombres);
        NEW.apellidos := BTRIM(NEW.apellidos);
        NEW.acreditacion_oficial := BTRIM(NEW.acreditacion_oficial);
        NEW.nombre_estado_zona := BTRIM(NEW.nombre_estado_zona);
        NEW.nombre_municipio_zona := BTRIM(NEW.nombre_municipio_zona);
        NEW.telefono_emergencia := NULLIF(BTRIM(NEW.telefono_emergencia), '');
    ELSIF TG_TABLE_NAME = 'comercio_aliado' THEN
        NEW.rif := UPPER(BTRIM(NEW.rif));
        NEW.razon_social := BTRIM(NEW.razon_social);
        NEW.categoria_comercial := BTRIM(NEW.categoria_comercial);
        NEW.permiso_sanitario := BTRIM(NEW.permiso_sanitario);
        NEW.cuenta_bancaria := BTRIM(NEW.cuenta_bancaria);
        NEW.horario_comercial := BTRIM(NEW.horario_comercial);
        NEW.telefono_emergencia := NULLIF(BTRIM(NEW.telefono_emergencia), '');
    ELSIF TG_TABLE_NAME = 'ente_publico' THEN
        NEW.rif_gubernamental := UPPER(BTRIM(NEW.rif_gubernamental));
        NEW.denominacion_oficial := BTRIM(NEW.denominacion_oficial);
        NEW.nivel_competencia := LOWER(BTRIM(NEW.nivel_competencia));
        NEW.funcionario_enlace := BTRIM(NEW.funcionario_enlace);
        NEW.decreto_adscripcion := BTRIM(NEW.decreto_adscripcion);
        NEW.telefono_emergencia := NULLIF(BTRIM(NEW.telefono_emergencia), '');
    ELSIF TG_TABLE_NAME = 'administrador' THEN
        NEW.codigo_usuario := UPPER(BTRIM(NEW.codigo_usuario));
        NEW.nombre_completo := BTRIM(NEW.nombre_completo);
        NEW.rol_administrativo := UPPER(BTRIM(NEW.rol_administrativo));
    END IF;

    -- HU-07 / HU-08: Una cuenta bloqueada no puede modificar su perfil salvo cambio explícito de estado_cuenta
    IF TG_OP = 'UPDATE' THEN
        IF OLD.estado_cuenta = 'bloqueada' AND NEW.estado_cuenta = OLD.estado_cuenta THEN
            RAISE EXCEPTION 'No se puede actualizar el perfil de una cuenta en estado bloqueada (HU-07/HU-08).';
        END IF;
    END IF;

    -- Hashing automático SHA-256 (evita doble hash en UPDATE si ya tiene formato hexadecimal de 64 chars)
    IF TG_OP = 'INSERT' OR NEW.contrasena IS DISTINCT FROM OLD.contrasena THEN
        IF NEW.contrasena !~ '^[0-9a-f]{64}$' THEN
            IF char_length(BTRIM(NEW.contrasena)) < 8 THEN
                RAISE EXCEPTION 'La contraseña debe tener al menos 8 caracteres.';
            END IF;
            NEW.contrasena := ga_fn_hash_contrasena(NEW.contrasena);
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS ga_trg_visitante_preparar ON visitante;
CREATE TRIGGER ga_trg_visitante_preparar
    BEFORE INSERT OR UPDATE ON visitante
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_preparar_registro_usuario();

DROP TRIGGER IF EXISTS ga_trg_guia_preparar ON guia_turistico;
CREATE TRIGGER ga_trg_guia_preparar
    BEFORE INSERT OR UPDATE ON guia_turistico
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_preparar_registro_usuario();

DROP TRIGGER IF EXISTS ga_trg_comercio_preparar ON comercio_aliado;
CREATE TRIGGER ga_trg_comercio_preparar
    BEFORE INSERT OR UPDATE ON comercio_aliado
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_preparar_registro_usuario();

DROP TRIGGER IF EXISTS ga_trg_ente_preparar ON ente_publico;
CREATE TRIGGER ga_trg_ente_preparar
    BEFORE INSERT OR UPDATE ON ente_publico
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_preparar_registro_usuario();

DROP TRIGGER IF EXISTS ga_trg_administrador_preparar ON administrador;
CREATE TRIGGER ga_trg_administrador_preparar
    BEFORE INSERT OR UPDATE ON administrador
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_preparar_registro_usuario();

-- ----------------------------------------------------------------------------
-- Fuente: database/04_triggers/ga_02_trg_disyuncion_usuarios_rm12.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/04_triggers/ga_02_trg_disyuncion_usuarios_rm12.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Disyunción de claves naturales entre las subclases de USUARIO
--           (RM-12: Visitante, Guía Turístico, Comercio Aliado, Ente Público
--           y Administrador de Plataforma).
-- ============================================================================

CREATE OR REPLACE FUNCTION ga_trg_fn_validar_disyuncion_usuarios()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_id_principal VARCHAR;
BEGIN
    IF TG_TABLE_NAME = 'visitante' THEN
        v_id_principal := UPPER(BTRIM(NEW.cedula_pasaporte));
        IF EXISTS (SELECT 1 FROM comercio_aliado WHERE UPPER(BTRIM(rif)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM ente_publico WHERE UPPER(BTRIM(rif_gubernamental)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM guia_turistico WHERE UPPER(BTRIM(nro_rtn)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM administrador WHERE UPPER(BTRIM(codigo_usuario)) = v_id_principal) THEN
            RAISE EXCEPTION 'RM-12 violada: el identificador % ya pertenece a otro perfil de usuario incompatible.', v_id_principal;
        END IF;

    ELSIF TG_TABLE_NAME = 'guia_turistico' THEN
        v_id_principal := UPPER(BTRIM(NEW.nro_rtn));
        IF EXISTS (SELECT 1 FROM visitante WHERE UPPER(BTRIM(cedula_pasaporte)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM comercio_aliado WHERE UPPER(BTRIM(rif)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM ente_publico WHERE UPPER(BTRIM(rif_gubernamental)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM administrador WHERE UPPER(BTRIM(codigo_usuario)) = v_id_principal) THEN
            RAISE EXCEPTION 'RM-12 violada: el RTN % colisiona con un perfil de usuario incompatible.', v_id_principal;
        END IF;

    ELSIF TG_TABLE_NAME = 'comercio_aliado' THEN
        v_id_principal := UPPER(BTRIM(NEW.rif));
        IF EXISTS (SELECT 1 FROM visitante WHERE UPPER(BTRIM(cedula_pasaporte)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM ente_publico WHERE UPPER(BTRIM(rif_gubernamental)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM guia_turistico WHERE UPPER(BTRIM(nro_rtn)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM administrador WHERE UPPER(BTRIM(codigo_usuario)) = v_id_principal) THEN
            RAISE EXCEPTION 'RM-12 violada: el RIF % ya pertenece a otro perfil de usuario incompatible.', v_id_principal;
        END IF;

    ELSIF TG_TABLE_NAME = 'ente_publico' THEN
        v_id_principal := UPPER(BTRIM(NEW.rif_gubernamental));
        IF EXISTS (SELECT 1 FROM visitante WHERE UPPER(BTRIM(cedula_pasaporte)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM comercio_aliado WHERE UPPER(BTRIM(rif)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM guia_turistico WHERE UPPER(BTRIM(nro_rtn)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM administrador WHERE UPPER(BTRIM(codigo_usuario)) = v_id_principal) THEN
            RAISE EXCEPTION 'RM-12 violada: el RIF gubernamental % ya pertenece a otro perfil de usuario incompatible.', v_id_principal;
        END IF;

    ELSIF TG_TABLE_NAME = 'administrador' THEN
        v_id_principal := UPPER(BTRIM(NEW.codigo_usuario));
        IF EXISTS (SELECT 1 FROM visitante WHERE UPPER(BTRIM(cedula_pasaporte)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM comercio_aliado WHERE UPPER(BTRIM(rif)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM guia_turistico WHERE UPPER(BTRIM(nro_rtn)) = v_id_principal)
           OR EXISTS (SELECT 1 FROM ente_publico WHERE UPPER(BTRIM(rif_gubernamental)) = v_id_principal) THEN
            RAISE EXCEPTION 'RM-12 violada: el usuario administrador % colisiona con un perfil de actor existente.', v_id_principal;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS ga_trg_rm12_disyuncion_visitante ON visitante;
CREATE TRIGGER ga_trg_rm12_disyuncion_visitante
    BEFORE INSERT OR UPDATE ON visitante
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_validar_disyuncion_usuarios();

DROP TRIGGER IF EXISTS ga_trg_rm12_disyuncion_guia ON guia_turistico;
CREATE TRIGGER ga_trg_rm12_disyuncion_guia
    BEFORE INSERT OR UPDATE ON guia_turistico
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_validar_disyuncion_usuarios();

DROP TRIGGER IF EXISTS ga_trg_rm12_disyuncion_comercio ON comercio_aliado;
CREATE TRIGGER ga_trg_rm12_disyuncion_comercio
    BEFORE INSERT OR UPDATE ON comercio_aliado
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_validar_disyuncion_usuarios();

DROP TRIGGER IF EXISTS ga_trg_rm12_disyuncion_ente ON ente_publico;
CREATE TRIGGER ga_trg_rm12_disyuncion_ente
    BEFORE INSERT OR UPDATE ON ente_publico
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_validar_disyuncion_usuarios();

DROP TRIGGER IF EXISTS ga_trg_rm12_disyuncion_administrador ON administrador;
CREATE TRIGGER ga_trg_rm12_disyuncion_administrador
    BEFORE INSERT OR UPDATE ON administrador
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_validar_disyuncion_usuarios();

-- ----------------------------------------------------------------------------
-- Fuente: database/04_triggers/ga_03_trg_completitud_territorial_rm01_rm02.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/04_triggers/ga_03_trg_completitud_territorial_rm01_rm02.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Triggers diferibles (DEFERRABLE INITIALLY DEFERRED) para garantizar
--           participación total de ESTADO en MUNICIPIO (RM-01) y de MUNICIPIO
--           en PARROQUIA (RM-02) al cierre de cada transacción (HU-09).
-- ============================================================================

CREATE OR REPLACE FUNCTION ga_trg_fn_validar_rm01_estado_municipio()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_estado VARCHAR(100);
BEGIN
    IF TG_TABLE_NAME = 'estado' THEN
        v_estado := NEW.nombre_estado;
    ELSE
        v_estado := OLD.nombre_estado;
    END IF;

    IF EXISTS (SELECT 1 FROM estado e WHERE e.nombre_estado = v_estado)
       AND NOT EXISTS (SELECT 1 FROM municipio m WHERE m.nombre_estado = v_estado) THEN
        RAISE EXCEPTION 'RM-01 violada: el estado "%" debe poseer al menos un municipio registrado.', v_estado;
    END IF;

    RETURN NULL;
END;
$$;

CREATE OR REPLACE FUNCTION ga_trg_fn_validar_rm02_municipio_parroquia()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_estado    VARCHAR(100);
    v_municipio VARCHAR(100);
BEGIN
    IF TG_TABLE_NAME = 'municipio' THEN
        v_estado    := NEW.nombre_estado;
        v_municipio := NEW.nombre_municipio;
    ELSE
        v_estado    := OLD.nombre_estado;
        v_municipio := OLD.nombre_municipio;
    END IF;

    IF EXISTS (
        SELECT 1 FROM municipio m
         WHERE m.nombre_estado = v_estado
           AND m.nombre_municipio = v_municipio
    ) AND NOT EXISTS (
        SELECT 1 FROM parroquia p
         WHERE p.nombre_estado = v_estado
           AND p.nombre_municipio = v_municipio
    ) THEN
        RAISE EXCEPTION 'RM-02 violada: el municipio "%, %" debe poseer al menos una parroquia registrada.', v_municipio, v_estado;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS ga_trg_rm01_estado_posee_municipio ON estado;
CREATE CONSTRAINT TRIGGER ga_trg_rm01_estado_posee_municipio
    AFTER INSERT OR UPDATE ON estado
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_validar_rm01_estado_municipio();

DROP TRIGGER IF EXISTS ga_trg_rm01_municipio_minimo ON municipio;
CREATE CONSTRAINT TRIGGER ga_trg_rm01_municipio_minimo
    AFTER DELETE OR UPDATE OF nombre_estado ON municipio
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_validar_rm01_estado_municipio();

DROP TRIGGER IF EXISTS ga_trg_rm02_municipio_posee_parroquia ON municipio;
CREATE CONSTRAINT TRIGGER ga_trg_rm02_municipio_posee_parroquia
    AFTER INSERT OR UPDATE ON municipio
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_validar_rm02_municipio_parroquia();

DROP TRIGGER IF EXISTS ga_trg_rm02_parroquia_minima ON parroquia;
CREATE CONSTRAINT TRIGGER ga_trg_rm02_parroquia_minima
    AFTER DELETE OR UPDATE OF nombre_estado, nombre_municipio ON parroquia
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_validar_rm02_municipio_parroquia();

-- ----------------------------------------------------------------------------
-- Fuente: database/04_triggers/ga_04_trg_guia_acompana_ruta_rm13.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/04_triggers/ga_04_trg_guia_acompana_ruta_rm13.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Trigger diferible (DEFERRABLE INITIALLY DEFERRED) que garantiza que
--           todo guía turístico cuente con al menos una ruta asignada en
--           ACOMPANA_RUTA (RM-13, HU-03, HU-04).
-- ============================================================================

CREATE OR REPLACE FUNCTION ga_trg_fn_validar_rm13_guia_ruta()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_rtn VARCHAR(30);
    v_lic VARCHAR(30);
BEGIN
    IF TG_TABLE_NAME = 'guia_turistico' THEN
        v_rtn := NEW.nro_rtn;
        v_lic := NEW.cod_licencia;
    ELSE
        v_rtn := OLD.nro_rtn;
        v_lic := OLD.cod_licencia;
    END IF;

    IF EXISTS (
        SELECT 1 FROM guia_turistico g
         WHERE g.nro_rtn = v_rtn AND g.cod_licencia = v_lic
    ) AND NOT EXISTS (
        SELECT 1 FROM acompana_ruta ar
         WHERE ar.nro_rtn = v_rtn AND ar.cod_licencia = v_lic
    ) THEN
        RAISE EXCEPTION 'RM-13 violada: el guía (RTN %, Licencia %) debe tener al menos una ruta asignada en ACOMPANA_RUTA.', v_rtn, v_lic;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS ga_trg_rm13_guia_tiene_ruta ON guia_turistico;
CREATE CONSTRAINT TRIGGER ga_trg_rm13_guia_tiene_ruta
    AFTER INSERT OR UPDATE ON guia_turistico
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_validar_rm13_guia_ruta();

DROP TRIGGER IF EXISTS ga_trg_rm13_acompana_ruta_minimo ON acompana_ruta;
CREATE CONSTRAINT TRIGGER ga_trg_rm13_acompana_ruta_minimo
    AFTER DELETE OR UPDATE OF nro_rtn, cod_licencia ON acompana_ruta
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_validar_rm13_guia_ruta();

-- ----------------------------------------------------------------------------
-- Fuente: database/04_triggers/ga_05_trg_coherencia_hito_acceso_estado.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/04_triggers/ga_05_trg_coherencia_hito_acceso_estado.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Validación de limpieza textual, unicidad local (HU-12), bloqueo
--           de reapertura tras cierre permanente (HU-10), obligatoriedad de
--           al menos una categoría (HU-10) y coherencia de horarios cuando
--           libre_acceso = FALSE y estado_operativo = 'disponible' (HU-14).
-- ============================================================================

CREATE OR REPLACE FUNCTION ga_trg_fn_coherencia_hito_before()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.nombre_estado    := BTRIM(NEW.nombre_estado);
    NEW.nombre_municipio := BTRIM(NEW.nombre_municipio);
    NEW.nombre_parroquia := BTRIM(NEW.nombre_parroquia);
    NEW.nombre_hito      := BTRIM(NEW.nombre_hito);
    NEW.historia         := BTRIM(NEW.historia);

    IF TG_OP = 'UPDATE' THEN
        IF OLD.estado_operativo = 'cerrado permanentemente'
           AND NEW.estado_operativo <> 'cerrado permanentemente' THEN
            RAISE EXCEPTION 'Un hito en estado "cerrado permanentemente" no puede reabrirse (hito: "%").', OLD.nombre_hito;
        END IF;
    END IF;

    IF TG_OP = 'INSERT' OR (
        LOWER(NEW.nombre_estado)    <> LOWER(OLD.nombre_estado) OR
        LOWER(NEW.nombre_municipio) <> LOWER(OLD.nombre_municipio) OR
        LOWER(NEW.nombre_parroquia) <> LOWER(OLD.nombre_parroquia) OR
        LOWER(NEW.nombre_hito)      <> LOWER(OLD.nombre_hito)
    ) THEN
        IF EXISTS (
            SELECT 1 FROM hito h
             WHERE LOWER(BTRIM(h.nombre_estado))    = LOWER(NEW.nombre_estado)
               AND LOWER(BTRIM(h.nombre_municipio)) = LOWER(NEW.nombre_municipio)
               AND LOWER(BTRIM(h.nombre_parroquia)) = LOWER(NEW.nombre_parroquia)
               AND LOWER(BTRIM(h.nombre_hito))      = LOWER(NEW.nombre_hito)
        ) THEN
            RAISE EXCEPTION 'HU-12 violada: ya existe un hito llamado "%" en la parroquia %, municipio %, %.',
                NEW.nombre_hito, NEW.nombre_parroquia, NEW.nombre_municipio, NEW.nombre_estado;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION ga_trg_fn_validar_hito_horario_y_categoria()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_est VARCHAR(100);
    v_mun VARCHAR(100);
    v_par VARCHAR(100);
    v_hit VARCHAR(150);
    v_libre BOOLEAN;
    v_estado_op VARCHAR(30);
BEGIN
    IF TG_TABLE_NAME = 'hito' THEN
        v_est := NEW.nombre_estado;
        v_mun := NEW.nombre_municipio;
        v_par := NEW.nombre_parroquia;
        v_hit := NEW.nombre_hito;
    ELSE
        v_est := OLD.nombre_estado;
        v_mun := OLD.nombre_municipio;
        v_par := OLD.nombre_parroquia;
        v_hit := OLD.nombre_hito;
    END IF;

    SELECT h.libre_acceso, h.estado_operativo
      INTO v_libre, v_estado_op
      FROM hito h
     WHERE h.nombre_estado = v_est
       AND h.nombre_municipio = v_mun
       AND h.nombre_parroquia = v_par
       AND h.nombre_hito = v_hit;

    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM categoria_hito ch
         WHERE ch.nombre_estado = v_est
           AND ch.nombre_municipio = v_mun
           AND ch.nombre_parroquia = v_par
           AND ch.nombre_hito = v_hit
    ) THEN
        RAISE EXCEPTION 'HU-10 violada: el hito "%" debe tener al menos una categoría asignada en CATEGORIA_HITO.', v_hit;
    END IF;

    IF v_libre = FALSE AND v_estado_op = 'disponible' AND NOT EXISTS (
        SELECT 1 FROM horario_hito hh
         WHERE hh.nombre_estado = v_est
           AND hh.nombre_municipio = v_mun
           AND hh.nombre_parroquia = v_par
           AND hh.nombre_hito = v_hit
    ) THEN
        RAISE EXCEPTION 'HU-14 violada: el hito "%" no es de libre acceso y está disponible, por lo que requiere al menos un horario en HORARIO_HITO.', v_hit;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS ga_trg_hito_coherencia_before ON hito;
CREATE TRIGGER ga_trg_hito_coherencia_before
    BEFORE INSERT OR UPDATE ON hito
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_coherencia_hito_before();

DROP TRIGGER IF EXISTS ga_trg_hito_horario_y_categoria ON hito;
CREATE CONSTRAINT TRIGGER ga_trg_hito_horario_y_categoria
    AFTER INSERT OR UPDATE ON hito
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_validar_hito_horario_y_categoria();

DROP TRIGGER IF EXISTS ga_trg_categoria_hito_minima ON categoria_hito;
CREATE CONSTRAINT TRIGGER ga_trg_categoria_hito_minima
    AFTER DELETE OR UPDATE ON categoria_hito
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_validar_hito_horario_y_categoria();

DROP TRIGGER IF EXISTS ga_trg_horario_hito_coherencia ON horario_hito;
CREATE CONSTRAINT TRIGGER ga_trg_horario_hito_coherencia
    AFTER DELETE OR UPDATE ON horario_hito
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
    EXECUTE FUNCTION ga_trg_fn_validar_hito_horario_y_categoria();

-- ----------------------------------------------------------------------------
-- Fuente: database/04_triggers/ch_09_claves_textuales.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_trg_recortar_nombre()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog AS $$
BEGIN
    IF TG_TABLE_NAME = 'ruta_turistica' THEN
        NEW.nombre_ruta := public.ch_fn_recortar_clave(NEW.nombre_ruta);
    ELSE
        NEW.titulo_experiencia := public.ch_fn_recortar_clave(NEW.titulo_experiencia);
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER ch_trg_recortar_nombre_ruta
BEFORE INSERT OR UPDATE OF nombre_ruta ON public.ruta_turistica
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_trg_recortar_nombre();
CREATE OR REPLACE TRIGGER ch_trg_recortar_titulo_experiencia
BEFORE INSERT OR UPDATE OF titulo_experiencia ON public.experiencia_promocional
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_trg_recortar_nombre();

-- ----------------------------------------------------------------------------
-- Fuente: database/04_triggers/ch_10_rutas.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE FUNCTION public.ch_fn_normalizar_via()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog
AS $$
BEGIN
    NEW.nombre_via := btrim(NEW.nombre_via);
    NEW.condicion_terreno := btrim(NEW.condicion_terreno);
    RETURN NEW;
END;
$$;

CREATE TRIGGER ch_trg_normalizar_via
BEFORE INSERT OR UPDATE ON public.via
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_normalizar_via();

-- ----------------------------------------------------------------------------
-- Fuente: database/04_triggers/ch_11_itinerarios.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Escribir una nueva versión del padre antes de cambiar cualquiera de sus hijos.
-- En READ COMMITTED los cambios se serializan; en REPEATABLE READ, un escritor
-- con una versión anterior recibe 40001. El orden de claves cubre traslados.
CREATE FUNCTION public.ch_fn_serializar_hijo_ruta()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog AS $$
DECLARE k record;
BEGIN
    FOR k IN
        SELECT DISTINCT *
        FROM (VALUES
            (OLD.nombre_estado_origen,OLD.nombre_municipio_origen,OLD.nombre_ruta),
            (NEW.nombre_estado_origen,NEW.nombre_municipio_origen,NEW.nombre_ruta)
        ) AS claves(estado,municipio,nombre)
        WHERE estado IS NOT NULL
        ORDER BY estado,municipio,nombre
    LOOP
        UPDATE public.ruta_turistica SET duracion_estimada = duracion_estimada
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (k.estado,k.municipio,k.nombre);
    END LOOP;
    IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
    RETURN NEW;
END;
$$;

CREATE FUNCTION public.ch_fn_controlar_agregado_ruta()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE v_paso public.paso_itinerario;
        v_modo text;
BEGIN
    IF TG_OP <> 'INSERT' THEN
        PERFORM public.ch_fn_validar_estructura_ruta(OLD.nombre_estado_origen,OLD.nombre_municipio_origen,OLD.nombre_ruta);
    END IF;
    IF TG_OP = 'DELETE' THEN RETURN NULL; END IF;

    PERFORM public.ch_fn_validar_estructura_ruta(NEW.nombre_estado_origen,NEW.nombre_municipio_origen,NEW.nombre_ruta);
    IF TG_TABLE_NAME = 'paso_itinerario' THEN
        SELECT p.* INTO v_paso FROM public.paso_itinerario p WHERE
            (p.nombre_estado_origen,p.nombre_municipio_origen,p.nombre_ruta,p.nro_orden_secuencia) =
            (NEW.nombre_estado_origen,NEW.nombre_municipio_origen,NEW.nombre_ruta,NEW.nro_orden_secuencia);
        IF FOUND THEN
            SELECT pref_transporte INTO v_modo FROM public.ruta_dinamica WHERE
                (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) =
                (v_paso.nombre_estado_origen,v_paso.nombre_municipio_origen,v_paso.nombre_ruta);
            PERFORM public.ch_fn_validar_paso_ruta(v_paso,v_modo);
        END IF;
    ELSIF TG_TABLE_NAME = 'ruta_dinamica' THEN
        SELECT pref_transporte INTO v_modo FROM public.ruta_dinamica WHERE
            (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) =
            (NEW.nombre_estado_origen,NEW.nombre_municipio_origen,NEW.nombre_ruta);
        IF FOUND THEN
            FOR v_paso IN SELECT p.* FROM public.paso_itinerario p WHERE
                (p.nombre_estado_origen,p.nombre_municipio_origen,p.nombre_ruta) =
                (NEW.nombre_estado_origen,NEW.nombre_municipio_origen,NEW.nombre_ruta)
                ORDER BY p.nro_orden_secuencia
            LOOP
                PERFORM public.ch_fn_validar_paso_ruta(v_paso,v_modo);
            END LOOP;
        END IF;
    END IF;
    RETURN NULL;
END;
$$;

CREATE TRIGGER ch_trg_serializar_paso_ruta BEFORE INSERT OR UPDATE OR DELETE ON public.paso_itinerario
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_serializar_hijo_ruta();
CREATE TRIGGER ch_trg_serializar_subtipo_fijo BEFORE INSERT OR UPDATE OR DELETE ON public.ruta_fija
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_serializar_hijo_ruta();
CREATE TRIGGER ch_trg_serializar_subtipo_dinamico BEFORE INSERT OR UPDATE OR DELETE ON public.ruta_dinamica
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_serializar_hijo_ruta();

CREATE CONSTRAINT TRIGGER ch_trg_control_ruta AFTER INSERT OR UPDATE OF
    nombre_estado_origen,nombre_municipio_origen,nombre_ruta OR DELETE ON public.ruta_turistica
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.ch_fn_controlar_agregado_ruta();
CREATE CONSTRAINT TRIGGER ch_trg_control_ruta_fija AFTER INSERT OR UPDATE OR DELETE ON public.ruta_fija
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.ch_fn_controlar_agregado_ruta();
CREATE CONSTRAINT TRIGGER ch_trg_control_ruta_dinamica AFTER INSERT OR UPDATE OR DELETE ON public.ruta_dinamica
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.ch_fn_controlar_agregado_ruta();
CREATE CONSTRAINT TRIGGER ch_trg_control_paso_itinerario AFTER INSERT OR UPDATE OR DELETE ON public.paso_itinerario
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.ch_fn_controlar_agregado_ruta();

-- ----------------------------------------------------------------------------
-- Fuente: database/04_triggers/ch_12_transporte.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_controlar_parada_activa()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE v_estado text;
BEGIN
    IF NEW.estado_disponib <> 'activa' THEN RETURN NEW; END IF;
    -- El DML directo de UPDATE ya puede tener la parada bloqueada. NOWAIT
    -- evita invertir el orden mientras otra transacción cierra su vía.
    SELECT estado_via INTO v_estado FROM public.via
    WHERE codigo_via = NEW.codigo_via FOR NO KEY UPDATE NOWAIT;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '23503', CONSTRAINT = 'fk_parada_transporte_via',
            MESSAGE = 'VIA_INEXISTENTE';
    END IF;
    IF v_estado <> 'habilitada' THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', CONSTRAINT = 'ch_chk_parada_via_habilitada',
            MESSAGE = 'VIA_CERRADA';
    END IF;
    -- Una nueva versión de la vía también protege a un cierre que opere con
    -- una instantánea REPEATABLE READ anterior al alta o reactivación.
    UPDATE public.via SET estado_via = estado_via WHERE codigo_via = NEW.codigo_via;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_desactivar_paradas_por_cierre()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    UPDATE public.parada_transporte SET estado_disponib = 'fuera de servicio'
    WHERE codigo_via = OLD.codigo_via AND estado_disponib = 'activa';
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER ch_trg_controlar_parada_activa
BEFORE INSERT OR UPDATE ON public.parada_transporte
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_controlar_parada_activa();

CREATE OR REPLACE TRIGGER ch_trg_desactivar_paradas_por_cierre
BEFORE UPDATE OF estado_via ON public.via FOR EACH ROW
WHEN (OLD.estado_via IS DISTINCT FROM NEW.estado_via AND NEW.estado_via = 'cierre total por mantenimiento')
EXECUTE FUNCTION public.ch_fn_desactivar_paradas_por_cierre();

-- ----------------------------------------------------------------------------
-- Fuente: database/04_triggers/ch_20_ra.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE FUNCTION public.ch_fn_ra_registrar_cambio()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
    -- Conserva la fecha en escrituras sin cambios y protege la fecha en DML directo.
    IF TG_OP = 'UPDATE' THEN
        IF (to_jsonb(OLD) - 'actualizado_en') = (to_jsonb(NEW) - 'actualizado_en') THEN
            NEW.actualizado_en := OLD.actualizado_en;
            RETURN NEW;
        END IF;
    END IF;
    NEW.actualizado_en := statement_timestamp();
    RETURN NEW;
END;
$$;

CREATE TRIGGER ch_trg_ra_registrar_cambio
    BEFORE INSERT OR UPDATE ON public.punto_anclaje_ra
    FOR EACH ROW EXECUTE FUNCTION public.ch_fn_ra_registrar_cambio();

-- ----------------------------------------------------------------------------
-- Fuente: database/04_triggers/ch_30_promocionesincidencias.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_trg_bloquear_promociones() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    ruta record;
BEGIN
    IF TG_LEVEL = 'STATEMENT' THEN
        PERFORM public.ch_fn_bloquear_promociones();
        RETURN NULL;
    END IF;

    -- Antes de las FK: un cambio de clave de la ruta puede estar en cascada
    -- y esperar el control promocional. El bloqueo por ruta no debe esperar.
    FOR ruta IN
        SELECT DISTINCT * FROM (VALUES
            (OLD.nombre_estado_origen,OLD.nombre_municipio_origen,OLD.nombre_ruta),
            (NEW.nombre_estado_origen,NEW.nombre_municipio_origen,NEW.nombre_ruta)
        ) AS claves(estado,municipio,nombre)
        WHERE estado IS NOT NULL
        ORDER BY 1,2,3
    LOOP
        PERFORM public.ch_fn_bloquear_ruta_promocional(ruta.estado,ruta.municipio,ruta.nombre);
    END LOOP;
    RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION public.ch_fn_trg_normalizar_promocion() RETURNS trigger
LANGUAGE plpgsql SET search_path = pg_catalog AS $$
BEGIN
    NEW.codigo_promocional := upper(btrim(NEW.codigo_promocional));
    RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION public.ch_fn_trg_validar_promocion() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    exp record;
    ruta record;
    titulo_anterior text;
    fecha_anterior date;
    titulo_nuevo text;
    fecha_nueva date;
BEGIN
    IF TG_TABLE_NAME = 'paso_itinerario' THEN
        -- La pérdida de pertenencia solo puede afectar la ruta del paso anterior.
        FOR exp IN SELECT e.titulo_experiencia, e.fecha_activacion FROM public.experiencia_promocional e
            WHERE (e.nombre_estado_origen, e.nombre_municipio_origen, e.nombre_ruta) =
                  (OLD.nombre_estado_origen, OLD.nombre_municipio_origen, OLD.nombre_ruta)
        LOOP
            PERFORM public.ch_fn_validar_experiencia(exp.titulo_experiencia, exp.fecha_activacion, false);
        END LOOP;
        RETURN NULL;
    END IF;

    IF TG_OP <> 'INSERT' THEN
        titulo_anterior := OLD.titulo_experiencia;
        fecha_anterior := OLD.fecha_activacion;
    END IF;
    IF TG_OP <> 'DELETE' THEN
        titulo_nuevo := NEW.titulo_experiencia;
        fecha_nueva := NEW.fecha_activacion;
    END IF;

    -- El paso ya toma la fila de su ruta. Solo la escritura promocional
    -- necesita coordinar su validación con esa misma fila.
    IF TG_TABLE_NAME = 'experiencia_incluye_hito' THEN
        FOR ruta IN
            SELECT DISTINCT e.nombre_estado_origen,e.nombre_municipio_origen,e.nombre_ruta
            FROM public.experiencia_promocional e
            WHERE (e.titulo_experiencia,e.fecha_activacion) IN
                ((titulo_anterior,fecha_anterior),(titulo_nuevo,fecha_nueva))
            ORDER BY 1,2,3
        LOOP
            PERFORM public.ch_fn_bloquear_ruta_promocional(
                ruta.nombre_estado_origen,ruta.nombre_municipio_origen,ruta.nombre_ruta);
        END LOOP;
    END IF;

    IF TG_OP <> 'INSERT' THEN
        PERFORM public.ch_fn_validar_experiencia(titulo_anterior, fecha_anterior, false);
    END IF;
    IF TG_OP <> 'DELETE' THEN
        PERFORM public.ch_fn_validar_experiencia(titulo_nuevo, fecha_nueva, true);
    END IF;
    RETURN NULL;
END $$;

CREATE TRIGGER ch_trg_exp_normalizar BEFORE INSERT OR UPDATE OF codigo_promocional
ON public.experiencia_promocional FOR EACH ROW EXECUTE FUNCTION public.ch_fn_trg_normalizar_promocion();

CREATE TRIGGER ch_trg_exp_bloquear BEFORE INSERT OR UPDATE OR DELETE ON public.experiencia_promocional
FOR EACH STATEMENT EXECUTE FUNCTION public.ch_fn_trg_bloquear_promociones();
CREATE TRIGGER ch_trg_exp_guardar_ruta BEFORE INSERT OR UPDATE ON public.experiencia_promocional
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_trg_bloquear_promociones();
CREATE TRIGGER ch_trg_exp_hito_bloquear BEFORE INSERT OR UPDATE OR DELETE ON public.experiencia_incluye_hito
FOR EACH STATEMENT EXECUTE FUNCTION public.ch_fn_trg_bloquear_promociones();
CREATE TRIGGER ch_trg_exp_delegacion_bloquear BEFORE INSERT OR UPDATE OR DELETE ON public.autorizacion_guia_promocion
FOR EACH STATEMENT EXECUTE FUNCTION public.ch_fn_trg_bloquear_promociones();

CREATE CONSTRAINT TRIGGER ch_trg_exp_integridad
AFTER INSERT OR UPDATE OR DELETE ON public.experiencia_promocional DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_trg_validar_promocion();

CREATE CONSTRAINT TRIGGER ch_trg_exp_hito_integridad
AFTER INSERT OR UPDATE OR DELETE ON public.experiencia_incluye_hito DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_trg_validar_promocion();

CREATE CONSTRAINT TRIGGER ch_trg_exp_paso_integridad
AFTER UPDATE OR DELETE ON public.paso_itinerario DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.ch_fn_trg_validar_promocion();

-- Verificar pertenencia y participación de filas preexistentes. Los cierres previos se conservan.
DO $$
DECLARE exp record;
BEGIN
    FOR exp IN SELECT titulo_experiencia, fecha_activacion FROM public.experiencia_promocional LOOP
        PERFORM public.ch_fn_validar_experiencia(exp.titulo_experiencia, exp.fecha_activacion, false);
    END LOOP;
END $$;

-- ----------------------------------------------------------------------------
-- Fuente: database/04_triggers/ch_31_cotizacion_promocional.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE FUNCTION public.ch_fn_trg_normalizar_promocion() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    NEW.codigo_promocional := public.ch_fn_normalizar_codigo_promocional(NEW.codigo_promocional);
    RETURN NEW;
END $$;

-- ----------------------------------------------------------------------------
-- Fuente: database/04_triggers/06_trg_incidencias_hu29.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/04_triggers/06_trg_incidencias_hu29.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Reglas de emisión, estado inicial preliminar y validación por ente
--           público en reporte_incidencia (HU-28, HU-29, RE-20, RE-22, RM-23).
-- ============================================================================

CREATE OR REPLACE FUNCTION trg_fn_gestionar_emision_incidencia()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = pg_catalog, public
AS $$
DECLARE
    v_es_comercio BOOLEAN;
    v_es_ente     BOOLEAN;
BEGIN
    IF NEW.codigo_via_afectada IS NOT NULL THEN
        NEW.codigo_via_afectada := BTRIM(NEW.codigo_via_afectada);
        IF NEW.codigo_via_afectada = '' THEN
            NEW.codigo_via_afectada := NULL;
        END IF;
    END IF;

    IF NEW.nombre_hito_afectado IS NOT NULL THEN
        NEW.nombre_hito_afectado := BTRIM(NEW.nombre_hito_afectado);
        IF NEW.nombre_hito_afectado = '' THEN
            NEW.nombre_hito_afectado := NULL;
        END IF;
    END IF;

    IF NEW.rif_gub_validador IS NOT NULL THEN
        NEW.rif_gub_validador := BTRIM(NEW.rif_gub_validador);
        IF NEW.rif_gub_validador = '' THEN
            NEW.rif_gub_validador := NULL;
        END IF;
    END IF;

    IF NEW.cedula_pasaporte_reporta IS NOT NULL THEN
        SELECT EXISTS (
            SELECT 1 FROM public.comercio_aliado WHERE rif = BTRIM(NEW.cedula_pasaporte_reporta)
        ) INTO v_es_comercio;
        IF v_es_comercio THEN
            RAISE EXCEPTION 'RE-20 violada: un comercio aliado no puede emitir reportes de incidencia.';
        END IF;
    END IF;

    v_es_ente := (NEW.rif_gub_reporta IS NOT NULL);

    IF TG_OP = 'INSERT' THEN
        IF v_es_ente THEN
            NEW.estado_reporte := 'activo';
        ELSE
            IF NEW.rif_gub_validador IS NULL THEN
                NEW.estado_reporte := 'preliminar';
            ELSIF NEW.estado_reporte NOT IN ('preliminar', 'activo', 'resuelto') THEN
                RAISE EXCEPTION 'Estado de incidencia no válido: %', NEW.estado_reporte;
            END IF;
        END IF;
    END IF;

    IF (NEW.cedula_pasaporte_reporta IS NOT NULL OR NEW.nro_rtn_reporta IS NOT NULL)
       AND NEW.estado_reporte IN ('activo', 'resuelto')
       AND NEW.rif_gub_validador IS NULL THEN
        RAISE EXCEPTION 'RE-22 / RM-23 violada: un reporte de usuario regular en estado % requiere rif_gub_validador.', NEW.estado_reporte;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_incidencias_hu29_emision ON reporte_incidencia;
CREATE TRIGGER trg_incidencias_hu29_emision
    BEFORE INSERT OR UPDATE ON reporte_incidencia
    FOR EACH ROW
    EXECUTE FUNCTION trg_fn_gestionar_emision_incidencia();

-- ----------------------------------------------------------------------------
-- Fuente: database/04_triggers/07_trg_credenciales_hu33_rm25.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/04_triggers/07_trg_credenciales_hu33_rm25.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Generación automática de código alfanumérico único de verificación
--           (HU-33) y validación de cupo máximo de grupo (RE-25, RM-25).
-- ============================================================================

CREATE OR REPLACE FUNCTION trg_fn_preparar_y_validar_credencial()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = pg_catalog, public
AS $$
DECLARE
    v_cupo_max INTEGER;
    v_codigo   VARCHAR(50);
    v_existe   BOOLEAN;
BEGIN
    IF NEW.codigo_verificacion IS NULL OR BTRIM(NEW.codigo_verificacion) = '' THEN
        LOOP
            v_codigo := 'RV-' || UPPER(SUBSTRING(MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT) FROM 1 FOR 10));
            SELECT EXISTS (
                SELECT 1 FROM credencial_acceso WHERE codigo_verificacion = v_codigo
            ) INTO v_existe;
            EXIT WHEN NOT v_existe;
        END LOOP;
        NEW.codigo_verificacion := v_codigo;
    ELSE
        NEW.codigo_verificacion := UPPER(BTRIM(NEW.codigo_verificacion));
    END IF;

    IF NEW.estado_pase IS NULL OR BTRIM(NEW.estado_pase) = '' THEN
        NEW.estado_pase := 'emitido';
    ELSE
        NEW.estado_pase := LOWER(BTRIM(NEW.estado_pase));
    END IF;

    IF NEW.titulo_experiencia IS NOT NULL AND NEW.fecha_activacion IS NOT NULL THEN
        SELECT cupo_max_grupo
        INTO v_cupo_max
        FROM experiencia_promocional
        WHERE titulo_experiencia = NEW.titulo_experiencia
          AND fecha_activacion = NEW.fecha_activacion;

        IF FOUND AND NEW.cantidad_beneficiarios > v_cupo_max THEN
            RAISE EXCEPTION 'RE-25 / RM-25 violada: cantidad_beneficiarios (%) excede cupo_max_grupo (%) de la experiencia.',
                NEW.cantidad_beneficiarios, v_cupo_max;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_credencial_acceso_hu33_rm25 ON credencial_acceso;
CREATE TRIGGER trg_credencial_acceso_hu33_rm25
    BEFORE INSERT OR UPDATE ON credencial_acceso
    FOR EACH ROW
    EXECUTE FUNCTION trg_fn_preparar_y_validar_credencial();

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/ga_01_sp_registrar_visitante.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/ga_01_sp_registrar_visitante.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Registro transaccional de visitante y sus requerimientos de
--           accesibilidad física o sensorial (HU-01, HU-02).
-- ============================================================================

CREATE OR REPLACE PROCEDURE ga_sp_registrar_visitante(
    p_cedula_pasaporte    VARCHAR,
    p_contrasena          TEXT,
    p_nombres             VARCHAR,
    p_apellidos           VARCHAR,
    p_pais_origen         VARCHAR,
    p_idioma_nativo       VARCHAR,
    p_telefono_emergencia VARCHAR,
    p_grupo_sanguineo     VARCHAR,
    p_correo_contacto     VARCHAR DEFAULT NULL,
    p_telefono_contacto   VARCHAR DEFAULT NULL,
    p_accesibilidades     TEXT[]  DEFAULT ARRAY[]::TEXT[]
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_id  VARCHAR := UPPER(BTRIM(p_cedula_pasaporte));
    v_req TEXT;
BEGIN
    INSERT INTO visitante (
        cedula_pasaporte,
        contrasena,
        nombres,
        apellidos,
        pais_origen,
        idioma_nativo,
        telefono_emergencia,
        grupo_sanguineo,
        correo_contacto,
        telefono_contacto,
        estado_cuenta
    ) VALUES (
        v_id,
        p_contrasena,
        p_nombres,
        p_apellidos,
        p_pais_origen,
        p_idioma_nativo,
        p_telefono_emergencia,
        p_grupo_sanguineo,
        p_correo_contacto,
        p_telefono_contacto,
        'activa'
    );

    IF p_accesibilidades IS NOT NULL AND array_length(p_accesibilidades, 1) IS NOT NULL THEN
        FOREACH v_req IN ARRAY p_accesibilidades LOOP
            IF NULLIF(BTRIM(v_req), '') IS NOT NULL THEN
                INSERT INTO accesibilidad_visitante (cedula_pasaporte, req_accesibilidad)
                VALUES (v_id, BTRIM(v_req))
                ON CONFLICT DO NOTHING;
            END IF;
        END LOOP;
    END IF;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/ga_02_sp_registrar_guia_turistico.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/ga_02_sp_registrar_guia_turistico.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Registro de guía/baqueano comunitario con especialidades, idiomas
--           y ruta inicial (HU-03, RM-13) y parametrización de idiomas y
--           zona geográfica asignada (HU-04).
-- ============================================================================

CREATE OR REPLACE PROCEDURE ga_sp_registrar_guia_turistico(
    p_nro_rtn               VARCHAR,
    p_cod_licencia          VARCHAR,
    p_contrasena            TEXT,
    p_nombres               VARCHAR,
    p_apellidos             VARCHAR,
    p_acreditacion_oficial  VARCHAR,
    p_anos_trayectoria      INTEGER,
    p_tarifa_horaria        NUMERIC,
    p_nombre_estado_zona    VARCHAR,
    p_nombre_municipio_zona VARCHAR,
    p_especialidades        TEXT[],
    p_idiomas               TEXT[],
    p_estado_ruta_inicial   VARCHAR,
    p_municipio_ruta_inicial VARCHAR,
    p_nombre_ruta_inicial   VARCHAR,
    p_correo_contacto       VARCHAR DEFAULT NULL,
    p_telefono_contacto     VARCHAR DEFAULT NULL,
    p_telefono_emergencia   VARCHAR DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_rtn  VARCHAR := UPPER(BTRIM(p_nro_rtn));
    v_lic  VARCHAR := UPPER(BTRIM(p_cod_licencia));
    v_item TEXT;
BEGIN
    INSERT INTO guia_turistico (
        nro_rtn,
        cod_licencia,
        contrasena,
        nombres,
        apellidos,
        acreditacion_oficial,
        anos_trayectoria,
        tarifa_horaria,
        nombre_estado_zona,
        nombre_municipio_zona,
        correo_contacto,
        telefono_contacto,
        telefono_emergencia,
        estado_cuenta
    ) VALUES (
        v_rtn,
        v_lic,
        p_contrasena,
        p_nombres,
        p_apellidos,
        p_acreditacion_oficial,
        p_anos_trayectoria,
        p_tarifa_horaria,
        p_nombre_estado_zona,
        p_nombre_municipio_zona,
        p_correo_contacto,
        p_telefono_contacto,
        p_telefono_emergencia,
        'activa'
    );

    -- Adscripción obligatoria de ruta inicial para satisfacer RM-13 dentro de la transacción
    INSERT INTO acompana_ruta (
        nro_rtn,
        cod_licencia,
        nombre_estado_origen,
        nombre_municipio_origen,
        nombre_ruta
    ) VALUES (
        v_rtn,
        v_lic,
        BTRIM(p_estado_ruta_inicial),
        BTRIM(p_municipio_ruta_inicial),
        BTRIM(p_nombre_ruta_inicial)
    );

    IF p_especialidades IS NOT NULL AND array_length(p_especialidades, 1) IS NOT NULL THEN
        FOREACH v_item IN ARRAY p_especialidades LOOP
            IF NULLIF(BTRIM(v_item), '') IS NOT NULL THEN
                INSERT INTO especialidad_guia (nro_rtn, cod_licencia, especialidades)
                VALUES (v_rtn, v_lic, BTRIM(v_item))
                ON CONFLICT DO NOTHING;
            END IF;
        END LOOP;
    END IF;

    IF p_idiomas IS NOT NULL AND array_length(p_idiomas, 1) IS NOT NULL THEN
        FOREACH v_item IN ARRAY p_idiomas LOOP
            IF NULLIF(BTRIM(v_item), '') IS NOT NULL THEN
                INSERT INTO idioma_guia (nro_rtn, cod_licencia, idiomas_dominados)
                VALUES (v_rtn, v_lic, BTRIM(v_item))
                ON CONFLICT DO NOTHING;
            END IF;
        END LOOP;
    END IF;
END;
$$;

CREATE OR REPLACE PROCEDURE ga_sp_parametrizar_idiomas_zona_guia(
    p_nro_rtn               VARCHAR,
    p_cod_licencia          VARCHAR,
    p_nombre_estado_zona    VARCHAR,
    p_nombre_municipio_zona VARCHAR,
    p_idiomas               TEXT[],
    p_especialidades        TEXT[] DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_rtn  VARCHAR := UPPER(BTRIM(p_nro_rtn));
    v_lic  VARCHAR := UPPER(BTRIM(p_cod_licencia));
    v_item TEXT;
BEGIN
    UPDATE guia_turistico
       SET nombre_estado_zona    = BTRIM(p_nombre_estado_zona),
           nombre_municipio_zona = BTRIM(p_nombre_municipio_zona)
     WHERE nro_rtn = v_rtn
       AND cod_licencia = v_lic;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Guía turístico (RTN %, Licencia %) no encontrado.', v_rtn, v_lic;
    END IF;

    IF p_idiomas IS NOT NULL THEN
        DELETE FROM idioma_guia
         WHERE nro_rtn = v_rtn AND cod_licencia = v_lic;

        IF array_length(p_idiomas, 1) IS NOT NULL THEN
            FOREACH v_item IN ARRAY p_idiomas LOOP
                IF NULLIF(BTRIM(v_item), '') IS NOT NULL THEN
                    INSERT INTO idioma_guia (nro_rtn, cod_licencia, idiomas_dominados)
                    VALUES (v_rtn, v_lic, BTRIM(v_item))
                    ON CONFLICT DO NOTHING;
                END IF;
            END LOOP;
        END IF;
    END IF;

    IF p_especialidades IS NOT NULL THEN
        DELETE FROM especialidad_guia
         WHERE nro_rtn = v_rtn AND cod_licencia = v_lic;

        IF array_length(p_especialidades, 1) IS NOT NULL THEN
            FOREACH v_item IN ARRAY p_especialidades LOOP
                IF NULLIF(BTRIM(v_item), '') IS NOT NULL THEN
                    INSERT INTO especialidad_guia (nro_rtn, cod_licencia, especialidades)
                    VALUES (v_rtn, v_lic, BTRIM(v_item))
                    ON CONFLICT DO NOTHING;
                END IF;
            END LOOP;
        END IF;
    END IF;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/ga_03_sp_registrar_comercio_aliado.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/ga_03_sp_registrar_comercio_aliado.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Registro de comercio aliado con RIF jurídico y razón social única
--           (HU-05, RE-15).
-- ============================================================================

CREATE OR REPLACE PROCEDURE ga_sp_registrar_comercio_aliado(
    p_rif                 VARCHAR,
    p_contrasena          TEXT,
    p_razon_social        VARCHAR,
    p_categoria_comercial VARCHAR,
    p_aforo_max           INTEGER,
    p_permiso_sanitario   VARCHAR,
    p_cuenta_bancaria     VARCHAR,
    p_horario_comercial   VARCHAR,
    p_correo_contacto     VARCHAR DEFAULT NULL,
    p_telefono_contacto   VARCHAR DEFAULT NULL,
    p_telefono_emergencia VARCHAR DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO comercio_aliado (
        rif,
        contrasena,
        razon_social,
        categoria_comercial,
        aforo_max,
        permiso_sanitario,
        cuenta_bancaria,
        horario_comercial,
        correo_contacto,
        telefono_contacto,
        telefono_emergencia,
        estado_cuenta
    ) VALUES (
        UPPER(BTRIM(p_rif)),
        p_contrasena,
        p_razon_social,
        p_categoria_comercial,
        p_aforo_max,
        p_permiso_sanitario,
        p_cuenta_bancaria,
        p_horario_comercial,
        p_correo_contacto,
        p_telefono_contacto,
        p_telefono_emergencia,
        'activa'
    );
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/ga_04_sp_registrar_ente_publico.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/ga_04_sp_registrar_ente_publico.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Registro de ente público o fundación patrimonial con RIF
--           gubernamental y denominación oficial única (HU-06, RE-16).
-- ============================================================================

CREATE OR REPLACE PROCEDURE ga_sp_registrar_ente_publico(
    p_rif_gubernamental    VARCHAR,
    p_contrasena           TEXT,
    p_denominacion_oficial VARCHAR,
    p_nivel_competencia    VARCHAR,
    p_funcionario_enlace   VARCHAR,
    p_decreto_adscripcion  VARCHAR,
    p_correo_contacto      VARCHAR DEFAULT NULL,
    p_telefono_contacto    VARCHAR DEFAULT NULL,
    p_telefono_emergencia  VARCHAR DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO ente_publico (
        rif_gubernamental,
        contrasena,
        denominacion_oficial,
        nivel_competencia,
        funcionario_enlace,
        decreto_adscripcion,
        correo_contacto,
        telefono_contacto,
        telefono_emergencia,
        estado_cuenta
    ) VALUES (
        UPPER(BTRIM(p_rif_gubernamental)),
        p_contrasena,
        p_denominacion_oficial,
        p_nivel_competencia,
        p_funcionario_enlace,
        p_decreto_adscripcion,
        p_correo_contacto,
        p_telefono_contacto,
        p_telefono_emergencia,
        'activa'
    );
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/ga_05_sp_gestionar_estado_cuenta.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/ga_05_sp_gestionar_estado_cuenta.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Activación, suspensión o bloqueo de cuentas de usuario por el
--           administrador del sistema (HU-07).
-- ============================================================================

CREATE OR REPLACE PROCEDURE ga_sp_cambiar_estado_cuenta_usuario(
    p_tipo_actor    VARCHAR,
    p_identificador VARCHAR,
    p_nuevo_estado  VARCHAR,
    p_cod_licencia  VARCHAR DEFAULT NULL,
    p_motivo        TEXT    DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_tipo     VARCHAR := UPPER(BTRIM(p_tipo_actor));
    v_id       VARCHAR := UPPER(BTRIM(p_identificador));
    v_lic      VARCHAR := NULLIF(UPPER(BTRIM(p_cod_licencia)), '');
    v_estado   VARCHAR := LOWER(BTRIM(p_nuevo_estado));
    v_role     TEXT    := LOWER(BTRIM(p_identificador));
BEGIN
    IF v_estado NOT IN ('activa', 'suspendida', 'bloqueada') THEN
        RAISE EXCEPTION 'Estado de cuenta inválido: "%". Valores permitidos: activa, suspendida, bloqueada.', p_nuevo_estado;
    END IF;

    IF v_tipo = 'VISITANTE' THEN
        UPDATE visitante
           SET estado_cuenta = v_estado
         WHERE cedula_pasaporte = v_id;
    ELSIF v_tipo = 'GUIA_TURISTICO' THEN
        IF v_lic IS NULL THEN
            RAISE EXCEPTION 'Para GUIA_TURISTICO debe suministrar p_cod_licencia.';
        END IF;
        UPDATE guia_turistico
           SET estado_cuenta = v_estado
         WHERE nro_rtn = v_id AND cod_licencia = v_lic;
    ELSIF v_tipo = 'COMERCIO_ALIADO' THEN
        UPDATE comercio_aliado
           SET estado_cuenta = v_estado
         WHERE rif = v_id;
    ELSIF v_tipo = 'ENTE_PUBLICO' THEN
        UPDATE ente_publico
           SET estado_cuenta = v_estado
         WHERE rif_gubernamental = v_id;
    ELSE
        RAISE EXCEPTION 'Tipo de actor inválido: "%". Use VISITANTE, GUIA_TURISTICO, COMERCIO_ALIADO o ENTE_PUBLICO.', p_tipo_actor;
    END IF;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No se encontró la cuenta % con identificador %.', v_tipo, v_id;
    END IF;

    -- Sincroniza privilegio LOGIN/NOLOGIN si existiera un rol de PostgreSQL homónimo
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = v_role) THEN
        EXECUTE format(
            'ALTER ROLE %I %s',
            v_role,
            CASE WHEN v_estado = 'activa' THEN 'LOGIN' ELSE 'NOLOGIN' END
        );
    END IF;

    RAISE NOTICE 'Cuenta % (%) actualizada a estado "%". Motivo: %',
        v_tipo, v_id, v_estado, COALESCE(NULLIF(BTRIM(p_motivo), ''), 'No especificado');
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/ga_06_sp_actualizar_perfil_usuario.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/ga_06_sp_actualizar_perfil_usuario.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Actualización de contacto, contraseña, teléfono de emergencia y
--           accesibilidad de los actores del sistema (HU-02, HU-08).
-- ============================================================================

CREATE OR REPLACE PROCEDURE ga_sp_actualizar_perfil_visitante(
    p_cedula_pasaporte    VARCHAR,
    p_correo_contacto     VARCHAR DEFAULT NULL,
    p_telefono_contacto   VARCHAR DEFAULT NULL,
    p_telefono_emergencia VARCHAR DEFAULT NULL,
    p_idioma_nativo       VARCHAR DEFAULT NULL,
    p_grupo_sanguineo     VARCHAR DEFAULT NULL,
    p_nueva_contrasena    TEXT    DEFAULT NULL,
    p_accesibilidades     TEXT[]  DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_id  VARCHAR := UPPER(BTRIM(p_cedula_pasaporte));
    v_req TEXT;
BEGIN
    UPDATE visitante
       SET correo_contacto     = COALESCE(NULLIF(LOWER(BTRIM(p_correo_contacto)), ''), correo_contacto),
           telefono_contacto   = COALESCE(NULLIF(BTRIM(p_telefono_contacto), ''), telefono_contacto),
           telefono_emergencia = COALESCE(NULLIF(BTRIM(p_telefono_emergencia), ''), telefono_emergencia),
           idioma_nativo       = COALESCE(NULLIF(BTRIM(p_idioma_nativo), ''), idioma_nativo),
           grupo_sanguineo     = COALESCE(NULLIF(UPPER(BTRIM(p_grupo_sanguineo)), ''), grupo_sanguineo),
           contrasena          = COALESCE(NULLIF(p_nueva_contrasena, ''), contrasena)
     WHERE cedula_pasaporte = v_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Visitante % no encontrado.', v_id;
    END IF;

    IF p_accesibilidades IS NOT NULL THEN
        DELETE FROM accesibilidad_visitante WHERE cedula_pasaporte = v_id;
        IF array_length(p_accesibilidades, 1) IS NOT NULL THEN
            FOREACH v_req IN ARRAY p_accesibilidades LOOP
                IF NULLIF(BTRIM(v_req), '') IS NOT NULL THEN
                    INSERT INTO accesibilidad_visitante (cedula_pasaporte, req_accesibilidad)
                    VALUES (v_id, BTRIM(v_req))
                    ON CONFLICT DO NOTHING;
                END IF;
            END LOOP;
        END IF;
    END IF;
END;
$$;

CREATE OR REPLACE PROCEDURE ga_sp_actualizar_contacto_actor(
    p_tipo_actor          VARCHAR,
    p_identificador       VARCHAR,
    p_cod_licencia        VARCHAR DEFAULT NULL,
    p_correo_contacto     VARCHAR DEFAULT NULL,
    p_telefono_contacto   VARCHAR DEFAULT NULL,
    p_telefono_emergencia VARCHAR DEFAULT NULL,
    p_nueva_contrasena    TEXT    DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_tipo VARCHAR := UPPER(BTRIM(p_tipo_actor));
    v_id   VARCHAR := UPPER(BTRIM(p_identificador));
    v_lic  VARCHAR := NULLIF(UPPER(BTRIM(p_cod_licencia)), '');
BEGIN
    IF v_tipo = 'VISITANTE' THEN
        UPDATE visitante
           SET correo_contacto     = COALESCE(NULLIF(LOWER(BTRIM(p_correo_contacto)), ''), correo_contacto),
               telefono_contacto   = COALESCE(NULLIF(BTRIM(p_telefono_contacto), ''), telefono_contacto),
               telefono_emergencia = COALESCE(NULLIF(BTRIM(p_telefono_emergencia), ''), telefono_emergencia),
               contrasena          = COALESCE(NULLIF(p_nueva_contrasena, ''), contrasena)
         WHERE cedula_pasaporte = v_id;
    ELSIF v_tipo = 'GUIA_TURISTICO' THEN
        IF v_lic IS NULL THEN
            RAISE EXCEPTION 'Para GUIA_TURISTICO debe suministrar p_cod_licencia.';
        END IF;
        UPDATE guia_turistico
           SET correo_contacto     = COALESCE(NULLIF(LOWER(BTRIM(p_correo_contacto)), ''), correo_contacto),
               telefono_contacto   = COALESCE(NULLIF(BTRIM(p_telefono_contacto), ''), telefono_contacto),
               telefono_emergencia = COALESCE(NULLIF(BTRIM(p_telefono_emergencia), ''), telefono_emergencia),
               contrasena          = COALESCE(NULLIF(p_nueva_contrasena, ''), contrasena)
         WHERE nro_rtn = v_id AND cod_licencia = v_lic;
    ELSIF v_tipo = 'COMERCIO_ALIADO' THEN
        UPDATE comercio_aliado
           SET correo_contacto     = COALESCE(NULLIF(LOWER(BTRIM(p_correo_contacto)), ''), correo_contacto),
               telefono_contacto   = COALESCE(NULLIF(BTRIM(p_telefono_contacto), ''), telefono_contacto),
               telefono_emergencia = COALESCE(NULLIF(BTRIM(p_telefono_emergencia), ''), telefono_emergencia),
               contrasena          = COALESCE(NULLIF(p_nueva_contrasena, ''), contrasena)
         WHERE rif = v_id;
    ELSIF v_tipo = 'ENTE_PUBLICO' THEN
        UPDATE ente_publico
           SET correo_contacto     = COALESCE(NULLIF(LOWER(BTRIM(p_correo_contacto)), ''), correo_contacto),
               telefono_contacto   = COALESCE(NULLIF(BTRIM(p_telefono_contacto), ''), telefono_contacto),
               telefono_emergencia = COALESCE(NULLIF(BTRIM(p_telefono_emergencia), ''), telefono_emergencia),
               contrasena          = COALESCE(NULLIF(p_nueva_contrasena, ''), contrasena)
         WHERE rif_gubernamental = v_id;
    ELSE
        RAISE EXCEPTION 'Tipo de actor inválido: "%".', p_tipo_actor;
    END IF;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No se encontró el actor % con identificador %.', v_tipo, v_id;
    END IF;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/ga_07_sp_registrar_territorio.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/ga_07_sp_registrar_territorio.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Registro atómico e idempotente de la jerarquía político-territorial
--           Estado -> Municipio -> Parroquia cumpliendo RM-01 y RM-02 (HU-09).
-- ============================================================================

CREATE OR REPLACE PROCEDURE ga_sp_registrar_jerarquia_territorial(
    p_nombre_estado    VARCHAR,
    p_nombre_municipio VARCHAR,
    p_nombre_parroquia VARCHAR
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_est VARCHAR(100) := BTRIM(p_nombre_estado);
    v_mun VARCHAR(100) := BTRIM(p_nombre_municipio);
    v_par VARCHAR(100) := BTRIM(p_nombre_parroquia);
BEGIN
    INSERT INTO estado (nombre_estado)
    VALUES (v_est)
    ON CONFLICT DO NOTHING;

    INSERT INTO municipio (nombre_estado, nombre_municipio)
    VALUES (v_est, v_mun)
    ON CONFLICT DO NOTHING;

    INSERT INTO parroquia (nombre_estado, nombre_municipio, nombre_parroquia)
    VALUES (v_est, v_mun, v_par)
    ON CONFLICT DO NOTHING;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/ga_08_sp_registrar_y_actualizar_hito.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/ga_08_sp_registrar_y_actualizar_hito.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Registro integral de hitos en coordenadas 3D con categorías,
--           horarios y cronograma de eventos (HU-10 a HU-14), más
--           actualización de estado operativo y agenda cultural.
-- ============================================================================

CREATE OR REPLACE PROCEDURE ga_sp_registrar_hito_completo(
    p_nombre_estado      VARCHAR,
    p_nombre_municipio   VARCHAR,
    p_nombre_parroquia   VARCHAR,
    p_nombre_hito        VARCHAR,
    p_latitud            NUMERIC,
    p_longitud           NUMERIC,
    p_altitud_msnm       NUMERIC,
    p_estado_operativo   VARCHAR,
    p_libre_acceso       BOOLEAN,
    p_historia           TEXT,
    p_categorias         TEXT[],
    p_horarios           TEXT[] DEFAULT ARRAY[]::TEXT[],
    p_cronograma_eventos TEXT[] DEFAULT ARRAY[]::TEXT[]
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_est  VARCHAR(100) := BTRIM(p_nombre_estado);
    v_mun  VARCHAR(100) := BTRIM(p_nombre_municipio);
    v_par  VARCHAR(100) := BTRIM(p_nombre_parroquia);
    v_hit  VARCHAR(150) := BTRIM(p_nombre_hito);
    v_item TEXT;
BEGIN
    INSERT INTO hito (
        nombre_estado,
        nombre_municipio,
        nombre_parroquia,
        nombre_hito,
        latitud,
        longitud,
        altitud_msnm,
        estado_operativo,
        libre_acceso,
        historia
    ) VALUES (
        v_est,
        v_mun,
        v_par,
        v_hit,
        p_latitud,
        p_longitud,
        p_altitud_msnm,
        LOWER(BTRIM(p_estado_operativo)),
        p_libre_acceso,
        p_historia
    );

    IF p_categorias IS NOT NULL AND array_length(p_categorias, 1) IS NOT NULL THEN
        FOREACH v_item IN ARRAY p_categorias LOOP
            IF NULLIF(BTRIM(v_item), '') IS NOT NULL THEN
                INSERT INTO categoria_hito (
                    nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, categoria_hito
                ) VALUES (v_est, v_mun, v_par, v_hit, LOWER(BTRIM(v_item)))
                ON CONFLICT DO NOTHING;
            END IF;
        END LOOP;
    END IF;

    IF p_horarios IS NOT NULL AND array_length(p_horarios, 1) IS NOT NULL THEN
        FOREACH v_item IN ARRAY p_horarios LOOP
            IF NULLIF(BTRIM(v_item), '') IS NOT NULL THEN
                INSERT INTO horario_hito (
                    nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, horario_visita
                ) VALUES (v_est, v_mun, v_par, v_hit, BTRIM(v_item))
                ON CONFLICT DO NOTHING;
            END IF;
        END LOOP;
    END IF;

    IF p_cronograma_eventos IS NOT NULL AND array_length(p_cronograma_eventos, 1) IS NOT NULL THEN
        FOREACH v_item IN ARRAY p_cronograma_eventos LOOP
            IF NULLIF(BTRIM(v_item), '') IS NOT NULL THEN
                INSERT INTO cronograma_evento_hito (
                    nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, cronograma_eventos
                ) VALUES (v_est, v_mun, v_par, v_hit, BTRIM(v_item))
                ON CONFLICT DO NOTHING;
            END IF;
        END LOOP;
    END IF;
END;
$$;

CREATE OR REPLACE PROCEDURE ga_sp_actualizar_estado_operativo_hito(
    p_nombre_estado    VARCHAR,
    p_nombre_municipio VARCHAR,
    p_nombre_parroquia VARCHAR,
    p_nombre_hito      VARCHAR,
    p_nuevo_estado     VARCHAR,
    p_nuevo_evento     TEXT   DEFAULT NULL,
    p_nuevos_horarios  TEXT[] DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_est  VARCHAR(100) := BTRIM(p_nombre_estado);
    v_mun  VARCHAR(100) := BTRIM(p_nombre_municipio);
    v_par  VARCHAR(100) := BTRIM(p_nombre_parroquia);
    v_hit  VARCHAR(150) := BTRIM(p_nombre_hito);
    v_item TEXT;
BEGIN
    UPDATE hito
       SET estado_operativo = LOWER(BTRIM(p_nuevo_estado))
     WHERE nombre_estado = v_est
       AND nombre_municipio = v_mun
       AND nombre_parroquia = v_par
       AND nombre_hito = v_hit;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hito "%" en %, %, % no encontrado.', v_hit, v_par, v_mun, v_est;
    END IF;

    IF NULLIF(BTRIM(p_nuevo_evento), '') IS NOT NULL THEN
        INSERT INTO cronograma_evento_hito (
            nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, cronograma_eventos
        ) VALUES (v_est, v_mun, v_par, v_hit, BTRIM(p_nuevo_evento))
        ON CONFLICT DO NOTHING;
    END IF;

    IF p_nuevos_horarios IS NOT NULL THEN
        DELETE FROM horario_hito
         WHERE nombre_estado = v_est
           AND nombre_municipio = v_mun
           AND nombre_parroquia = v_par
           AND nombre_hito = v_hit;

        IF array_length(p_nuevos_horarios, 1) IS NOT NULL THEN
            FOREACH v_item IN ARRAY p_nuevos_horarios LOOP
                IF NULLIF(BTRIM(v_item), '') IS NOT NULL THEN
                    INSERT INTO horario_hito (
                        nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, horario_visita
                    ) VALUES (v_est, v_mun, v_par, v_hit, BTRIM(v_item))
                    ON CONFLICT DO NOTHING;
                END IF;
            END LOOP;
        END IF;
    END IF;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/ch_10_rutas.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE PROCEDURE public.ch_sp_guardar_via(
    IN p_codigo text, IN p_nombre text, IN p_tipo text, IN p_terreno text,
    IN p_desnivel numeric, IN p_estado text, IN p_modos jsonb, IN p_crear boolean,
    OUT codigo_via_guardado text
)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
BEGIN
    IF p_crear IS NULL OR p_desnivel IS NULL OR p_desnivel NOT BETWEEN -9999.99 AND 9999.99
        OR jsonb_typeof(p_modos) IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Datos de vía inválidos';
    END IF;
    PERFORM FROM jsonb_array_elements(p_modos) AS m(valor) WHERE jsonb_typeof(valor) <> 'string';
    IF jsonb_array_length(p_modos) > 4 OR FOUND THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Lista de modos inválida';
    END IF;

    IF p_crear THEN
        INSERT INTO public.via VALUES (p_codigo, p_nombre, p_tipo, p_terreno, p_desnivel, p_estado);
    ELSE
        UPDATE public.via SET nombre_via = p_nombre, tipo_via = p_tipo,
            condicion_terreno = p_terreno, desnivel_pendiente_3d = p_desnivel, estado_via = p_estado
        WHERE codigo_via = p_codigo;
        IF NOT FOUND THEN
            RETURN;
        END IF;
        DELETE FROM public.modo_recorrido_via WHERE codigo_via = p_codigo;
    END IF;

    INSERT INTO public.modo_recorrido_via (codigo_via, modos_recorrido)
    SELECT p_codigo, modo FROM jsonb_array_elements_text(p_modos) AS m(modo) ORDER BY modo;
    codigo_via_guardado := p_codigo;
END;
$$;

CREATE OR REPLACE PROCEDURE public.ch_sp_eliminar_via(IN p_codigo text, OUT eliminada boolean)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    restriccion text;
BEGIN
    DELETE FROM public.via WHERE codigo_via = p_codigo;
    eliminada := FOUND;
EXCEPTION WHEN restrict_violation OR check_violation THEN
    GET STACKED DIAGNOSTICS restriccion = CONSTRAINT_NAME;
    -- PostgreSQL 19 distingue RESTRICT (23001) de otras violaciones de FK.
    -- El contrato web representa ambos como un conflicto de referencia.
    IF SQLSTATE = '23001' OR restriccion = 'chk_incidencia_afecta_al_menos_uno_rm22' THEN
        RAISE EXCEPTION USING ERRCODE = '23503', CONSTRAINT = restriccion,
            MESSAGE = 'La vía tiene referencias que impiden eliminarla';
    END IF;
    RAISE;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/ch_11_itinerarios.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE PROCEDURE public.ch_sp_reemplazar_pasos_ruta(p_estado text,p_municipio text,p_nombre text,p_pasos jsonb)
LANGUAGE plpgsql SET search_path = pg_catalog AS $$
DECLARE v_total integer;
BEGIN
    IF jsonb_typeof(p_pasos) IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'El itinerario debe ser una lista';
    END IF;
    v_total := jsonb_array_length(p_pasos);
    IF v_total NOT BETWEEN 1 AND 100 THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'El itinerario requiere de 1 a 100 pasos';
    END IF;

    PERFORM FROM jsonb_array_elements(p_pasos) AS e(paso)
        WHERE jsonb_typeof(paso) <> 'object'
            OR (paso->'hito' IS NOT NULL AND paso->'hito' <> 'null'::jsonb AND (
                jsonb_typeof(paso->'hito') <> 'object'
                OR nullif(btrim(paso #>> '{hito,estado}'), '') IS NULL
                OR nullif(btrim(paso #>> '{hito,municipio}'), '') IS NULL
                OR nullif(btrim(paso #>> '{hito,parroquia}'), '') IS NULL
                OR nullif(btrim(paso #>> '{hito,nombreHito}'), '') IS NULL));
    IF FOUND THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Objetivo de paso inválido';
    END IF;

    -- Una escritura SQL directa puede tener un paso bloqueado antes del padre.
    -- La sustitución ya posee el padre y debe resolver ese conflicto sin esperar.
    PERFORM FROM public.paso_itinerario WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
    ORDER BY nro_orden_secuencia FOR UPDATE NOWAIT;
    DELETE FROM public.paso_itinerario WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    INSERT INTO public.paso_itinerario (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,
        nro_orden_secuencia,tiempo_estancia_min,codigo_via,codigo_terminal,
        nombre_estado_hito,nombre_municipio_hito,nombre_parroquia_hito,nombre_hito)
    SELECT p_estado,p_municipio,p_nombre,p.orden,p."tiempoEstanciaMin",p."codigoVia",p."codigoTerminal",
           p.hito->>'estado',p.hito->>'municipio',p.hito->>'parroquia',p.hito->>'nombreHito'
    FROM jsonb_to_recordset(p_pasos) p(orden integer,"tiempoEstanciaMin" numeric,
        "codigoVia" text,"codigoTerminal" text,hito jsonb)
    ORDER BY p.orden;
EXCEPTION WHEN data_exception THEN
    RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Datos de pasos inválidos';
END;
$$;

CREATE OR REPLACE PROCEDURE public.ch_sp_guardar_cabecera_ruta(p_estado text,p_municipio text,p_nombre text,
    p_duracion numeric,p_hora time,p_dificultad text,p_categoria text,p_crear boolean)
LANGUAGE plpgsql SET search_path = pg_catalog AS $$
BEGIN
    IF p_duracion IS NULL OR p_duracion NOT BETWEEN 0.01 AND 999999.99 OR p_crear IS NULL THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Duración o tipo de escritura inválido';
    END IF;
    IF p_crear THEN
        INSERT INTO public.ruta_turistica (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,
            duracion_estimada,mejor_hora_inicio,nivel_dificultad,categoria_tematica)
        VALUES (p_estado,p_municipio,p_nombre,p_duracion,p_hora,p_dificultad,p_categoria);
    ELSE
        UPDATE public.ruta_turistica SET duracion_estimada = p_duracion, mejor_hora_inicio = p_hora,
            nivel_dificultad = p_dificultad,categoria_tematica = p_categoria
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    END IF;
END;
$$;

CREATE OR REPLACE PROCEDURE public.ch_sp_guardar_ruta_fija(
    IN p_estado text,IN p_municipio text,IN p_nombre text,IN p_duracion numeric,IN p_hora time,
    IN p_dificultad text,IN p_categoria text,IN p_fecha date,IN p_resena text,
    IN p_pasos jsonb,IN p_crear boolean,OUT guardada boolean
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    p_nombre := public.ch_fn_recortar_clave(p_nombre);
    guardada := false;
    IF NOT p_crear AND NOT public.ch_fn_ruta_autorizar(p_estado,p_municipio,p_nombre,'fijas',NULL,true) THEN
        RETURN;
    END IF;
    CALL public.ch_sp_guardar_cabecera_ruta(p_estado,p_municipio,p_nombre,p_duracion,p_hora,p_dificultad,p_categoria,p_crear);
    IF p_crear THEN
        INSERT INTO public.ruta_fija (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,fecha_curaduria,resena_experto)
        VALUES (p_estado,p_municipio,p_nombre,p_fecha,p_resena);
    ELSE
        PERFORM FROM public.ruta_fija WHERE
            (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
        FOR UPDATE NOWAIT;
        UPDATE public.ruta_fija SET fecha_curaduria = p_fecha,resena_experto = p_resena
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    END IF;
    CALL public.ch_sp_reemplazar_pasos_ruta(p_estado,p_municipio,p_nombre,p_pasos);
    guardada := true;
END;
$$;

CREATE OR REPLACE PROCEDURE public.ch_sp_guardar_ruta_dinamica(
    IN p_estado text,IN p_municipio text,IN p_nombre text,IN p_duracion numeric,IN p_hora time,
    IN p_dificultad text,IN p_categoria text,IN p_modo text,IN p_actor text,
    IN p_pasos jsonb,IN p_crear boolean,OUT guardada boolean
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    p_nombre := public.ch_fn_recortar_clave(p_nombre);
    guardada := false;
    IF NOT p_crear AND NOT public.ch_fn_ruta_autorizar(p_estado,p_municipio,p_nombre,'dinamicas',p_actor,true) THEN
        RETURN;
    END IF;
    CALL public.ch_sp_guardar_cabecera_ruta(p_estado,p_municipio,p_nombre,p_duracion,p_hora,p_dificultad,p_categoria,p_crear);
    IF p_crear THEN
        INSERT INTO public.ruta_dinamica (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,
            pref_transporte,fecha_generacion,cedula_pasaporte_creador)
        VALUES (p_estado,p_municipio,p_nombre,p_modo,CURRENT_TIMESTAMP AT TIME ZONE 'America/Caracas',p_actor);
    ELSE
        PERFORM FROM public.ruta_dinamica WHERE
            (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
        FOR UPDATE NOWAIT;
        UPDATE public.ruta_dinamica SET pref_transporte = p_modo
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    END IF;
    CALL public.ch_sp_reemplazar_pasos_ruta(p_estado,p_municipio,p_nombre,p_pasos);
    guardada := true;
END;
$$;

CREATE OR REPLACE PROCEDURE public.ch_sp_eliminar_ruta(IN p_estado text,IN p_municipio text,IN p_nombre text,
    IN p_tipo text,IN p_actor text,OUT eliminada boolean)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE v_constraint text;
BEGIN
    p_nombre := public.ch_fn_recortar_clave(p_nombre);
    eliminada := false;
    IF p_tipo IS NULL OR p_tipo NOT IN ('fijas','dinamicas') THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Tipo de ruta inválido';
    END IF;
    -- FOR UPDATE también excluye nuevas referencias FK mientras se verifica la baja.
    PERFORM FROM public.ruta_turistica WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
    FOR UPDATE;
    IF NOT FOUND OR NOT public.ch_fn_ruta_autorizar(p_estado,p_municipio,p_nombre,p_tipo,p_actor,false) THEN
        RETURN;
    END IF;

    PERFORM FROM public.acompana_ruta
        WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    IF FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '23503', CONSTRAINT = 'fk_acompana_ruta_ruta',
            MESSAGE = 'La ruta tiene guías asignados';
    END IF;
    PERFORM FROM public.paso_itinerario WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
    ORDER BY nro_orden_secuencia FOR UPDATE NOWAIT;
    PERFORM FROM public.ruta_fija WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
    FOR UPDATE NOWAIT;
    PERFORM FROM public.ruta_dinamica WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre)
    FOR UPDATE NOWAIT;
    DELETE FROM public.ruta_turistica WHERE
        (nombre_estado_origen,nombre_municipio_origen,nombre_ruta) = (p_estado,p_municipio,p_nombre);
    eliminada := FOUND;
EXCEPTION WHEN restrict_violation THEN
    GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
    RAISE EXCEPTION USING ERRCODE = '23503', CONSTRAINT = v_constraint,
        MESSAGE = 'La ruta tiene referencias que impiden eliminarla';
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/ch_12_transporte.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE PROCEDURE public.ch_sp_guardar_parada(IN p public.parada_transporte, IN p_cercanias jsonb,
    IN p_crear boolean, OUT guardada text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    IF p_crear IS NULL OR jsonb_typeof(p_cercanias) IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Datos de parada o cercanías inválidos';
    END IF;
    PERFORM FROM jsonb_array_elements(p_cercanias) AS e(valor)
        WHERE jsonb_typeof(valor) <> 'object' OR jsonb_typeof(valor->'hito') IS DISTINCT FROM 'object';
    IF jsonb_array_length(p_cercanias) > 100 OR FOUND THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Cercanías inválidas';
    END IF;

    -- Orden para escrituras por API: vía de destino y luego parada. Tomar
    -- directamente NO KEY UPDATE evita escalar dos bloqueos SHARE concurrentes.
    IF p.estado_disponib = 'activa' THEN
        PERFORM FROM public.via WHERE codigo_via = p.codigo_via FOR NO KEY UPDATE;
    END IF;
    IF p_crear THEN
        INSERT INTO public.parada_transporte SELECT (p).*;
    ELSE
        UPDATE public.parada_transporte SET
            nombre_descriptivo = p.nombre_descriptivo, modalidad_transp = p.modalidad_transp,
            tarifa_basica_bs = p.tarifa_basica_bs, nivel_accesibilidad = p.nivel_accesibilidad,
            latitud_parada = p.latitud_parada, longitud_parada = p.longitud_parada, altitud_parada = p.altitud_parada,
            hora_apertura = p.hora_apertura, hora_cierre = p.hora_cierre, estado_disponib = p.estado_disponib,
            frecuencia_paso_min = p.frecuencia_paso_min, capacidad_max_espera = p.capacidad_max_espera,
            tiene_techo = p.tiene_techo, iluminacion_nocturna = p.iluminacion_nocturna,
            tiene_taquilla = p.tiene_taquilla, vigilancia_permanente = p.vigilancia_permanente,
            estacionamiento_transferencia = p.estacionamiento_transferencia, codigo_via = p.codigo_via
        WHERE codigo_terminal = p.codigo_terminal;
        IF NOT FOUND THEN RETURN; END IF;
        DELETE FROM public.parada_cercana_hito WHERE codigo_terminal = p.codigo_terminal;
    END IF;
    INSERT INTO public.parada_cercana_hito (codigo_terminal,nombre_estado,nombre_municipio,nombre_parroquia,nombre_hito,distancia_metros)
    SELECT p.codigo_terminal, c.hito->>'estado', c.hito->>'municipio', c.hito->>'parroquia',
        c.hito->>'nombreHito', c."distanciaMetros"
    FROM jsonb_to_recordset(p_cercanias) c(hito jsonb, "distanciaMetros" numeric)
    ORDER BY c.hito->>'estado',c.hito->>'municipio',c.hito->>'parroquia',c.hito->>'nombreHito';
    guardada := p.codigo_terminal;
EXCEPTION WHEN data_exception THEN
    RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Datos de parada o cercanías inválidos';
END;
$$;

CREATE OR REPLACE PROCEDURE public.ch_sp_eliminar_parada(IN p_codigo text, OUT eliminada boolean)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE v_constraint text;
BEGIN
    DELETE FROM public.parada_transporte WHERE codigo_terminal = p_codigo;
    eliminada := FOUND;
EXCEPTION WHEN restrict_violation THEN
    GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
    RAISE EXCEPTION USING ERRCODE = '23503', CONSTRAINT = v_constraint,
        MESSAGE = 'La parada tiene itinerarios asociados';
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/ch_20_ra.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE PROCEDURE public.ch_sp_guardar_anclaje_ra(
    p_estado text, p_municipio text, p_parroquia text, p_hito text, p_codigo text,
    p_latitud numeric, p_longitud numeric, p_altitud numeric, p_azimut numeric,
    p_inclinacion numeric, p_rotacion numeric, p_radio numeric, p_escala numeric,
    p_crear boolean, p_codigo_nuevo text
)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
    -- Verifica los límites antes de que NUMERIC(p,s) redondee la entrada.
    IF NOT (p_latitud BETWEEN -90 AND 90 AND p_longitud BETWEEN -180 AND 180
            AND p_azimut BETWEEN 0 AND 360) THEN
        RAISE EXCEPTION USING ERRCODE = 'RV001', MESSAGE = 'Coordenadas u orientación fuera de rango';
    END IF;
    IF p_crear THEN
        INSERT INTO public.punto_anclaje_ra (
            nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, codigo_recurso_3d,
            latitud_ra, longitud_ra, altitud_suelo, azimut, inclinacion, rotacion,
            radio_activacion_m, escala_visual
        ) VALUES (
            p_estado, p_municipio, p_parroquia, p_hito, p_codigo,
            p_latitud, p_longitud, p_altitud, p_azimut, p_inclinacion, p_rotacion, p_radio, p_escala
        );
    ELSE
        UPDATE public.punto_anclaje_ra
        SET latitud_ra = p_latitud, longitud_ra = p_longitud, altitud_suelo = p_altitud,
            azimut = p_azimut, inclinacion = p_inclinacion, rotacion = p_rotacion,
            radio_activacion_m = p_radio, escala_visual = p_escala,
            codigo_recurso_3d = coalesce(p_codigo_nuevo, p_codigo)
        WHERE (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, codigo_recurso_3d)
            = (p_estado, p_municipio, p_parroquia, p_hito, p_codigo);
        IF NOT FOUND THEN
            RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'Anclaje inexistente';
        END IF;
    END IF;
END;
$$;

CREATE PROCEDURE public.ch_sp_eliminar_anclaje_ra(text, text, text, text, text)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
    DELETE FROM public.punto_anclaje_ra
    WHERE (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, codigo_recurso_3d)
        = ($1,$2,$3,$4,$5);
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'Anclaje inexistente';
    END IF;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/ch_30_promocionesincidencias.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE OR REPLACE PROCEDURE public.ch_sp_guardar_experiencia(
    p_tipo text, p_id text, p_licencia text, p_crear boolean,
    p_titulo text, p_fecha date, p_fin date, p_descripcion text, p_precio numeric,
    p_porcentaje numeric, p_cupo integer, p_codigo text, p_rif text,
    p_rtn text, p_cod text, p_estado text, p_municipio text, p_ruta text, p_hitos jsonb
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE anterior public.experiencia_promocional%ROWTYPE;
BEGIN
    p_titulo := public.ch_fn_recortar_clave(p_titulo);
    PERFORM public.ch_fn_bloquear_promociones();
    IF NOT p_crear THEN
        SELECT * INTO anterior FROM public.experiencia_promocional
        WHERE (titulo_experiencia, fecha_activacion) = (p_titulo, p_fecha) FOR UPDATE;
        IF NOT FOUND THEN
            RAISE SQLSTATE 'RV025' USING MESSAGE = 'La experiencia no existe.';
        END IF;
        IF anterior.rif_comercio IS DISTINCT FROM p_rif OR NOT public.ch_fn_puede_gestionar_experiencia(
            p_tipo, p_id, p_licencia, anterior.rif_comercio, anterior.nro_rtn_guia, anterior.cod_licencia_guia
        ) THEN
            RAISE SQLSTATE 'RV026' USING MESSAGE = 'El actor no puede editar la experiencia.';
        END IF;
    END IF;

    IF NOT public.ch_fn_puede_gestionar_experiencia(p_tipo, p_id, p_licencia, p_rif, p_rtn, p_cod) THEN
        RAISE SQLSTATE 'RV026' USING MESSAGE = 'El actor no tiene autorización del comercio.';
    END IF;
    IF jsonb_typeof(p_hitos) IS DISTINCT FROM 'array' THEN
        RAISE SQLSTATE 'RV001' USING MESSAGE = 'Envía una lista de hitos.';
    END IF;
    PERFORM FROM jsonb_array_elements(p_hitos) x WHERE jsonb_typeof(x) <> 'object';
    IF FOUND THEN
        RAISE SQLSTATE 'RV001' USING MESSAGE = 'Cada hito debe tener su clave territorial.';
    END IF;
    IF p_porcentaje NOT BETWEEN 0 AND 100 OR p_precio < 0 OR p_precio >= 10000000000
        OR p_precio <> round(p_precio, 2) OR p_porcentaje <> round(p_porcentaje, 2) THEN
        RAISE check_violation USING CONSTRAINT = 'chk_exp_reglas_comerciales',
            MESSAGE = 'Precio o porcentaje fuera de rango o con más de dos decimales.';
    END IF;

    IF p_crear THEN
        INSERT INTO public.experiencia_promocional (
            titulo_experiencia, fecha_activacion, fecha_vencimiento, descripcion_detallada, precio_total,
            porcentaje_descuento, cupo_max_grupo, codigo_promocional, rif_comercio, nro_rtn_guia,
            cod_licencia_guia, nombre_estado_origen, nombre_municipio_origen, nombre_ruta
        ) VALUES (p_titulo, p_fecha, p_fin, p_descripcion, p_precio, p_porcentaje, p_cupo, p_codigo,
            p_rif, p_rtn, p_cod, p_estado, p_municipio, p_ruta);
    ELSE
        UPDATE public.experiencia_promocional SET
            fecha_vencimiento = p_fin, descripcion_detallada = p_descripcion, precio_total = p_precio,
            porcentaje_descuento = p_porcentaje, cupo_max_grupo = p_cupo, codigo_promocional = p_codigo,
            nro_rtn_guia = p_rtn, cod_licencia_guia = p_cod, nombre_estado_origen = p_estado,
            nombre_municipio_origen = p_municipio, nombre_ruta = p_ruta
        WHERE (titulo_experiencia, fecha_activacion) = (p_titulo, p_fecha);
        DELETE FROM public.experiencia_incluye_hito
        WHERE (titulo_experiencia, fecha_activacion) = (p_titulo, p_fecha);
    END IF;

    INSERT INTO public.experiencia_incluye_hito (
        titulo_experiencia, fecha_activacion, nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito
    )
    SELECT p_titulo, p_fecha, h.estado, h.municipio, h.parroquia, h."nombreHito"
    FROM jsonb_to_recordset(p_hitos) AS h(estado text, municipio text, parroquia text, "nombreHito" text);
END $$;

CREATE OR REPLACE PROCEDURE public.ch_sp_eliminar_experiencia(
    p_tipo text, p_id text, p_licencia text, p_titulo text, p_fecha date
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE exp public.experiencia_promocional%ROWTYPE;
BEGIN
    p_titulo := public.ch_fn_recortar_clave(p_titulo);
    PERFORM public.ch_fn_bloquear_promociones();
    SELECT * INTO exp FROM public.experiencia_promocional
    WHERE (titulo_experiencia, fecha_activacion) = (p_titulo, p_fecha) FOR UPDATE;
    IF NOT FOUND THEN
        RAISE SQLSTATE 'RV025' USING MESSAGE = 'La experiencia no existe.';
    END IF;
    IF NOT public.ch_fn_puede_gestionar_experiencia(p_tipo, p_id, p_licencia, exp.rif_comercio,
        exp.nro_rtn_guia, exp.cod_licencia_guia) THEN
        RAISE SQLSTATE 'RV026' USING MESSAGE = 'El actor no puede eliminar la experiencia.';
    END IF;
    DELETE FROM public.experiencia_promocional WHERE (titulo_experiencia, fecha_activacion) = (p_titulo, p_fecha);
END $$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/ch_32_incidencias.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE PROCEDURE public.ch_sp_registrar_incidencia(
    IN p_tipo text, IN p_id text, IN p_licencia text,
    IN p_deteccion timestamptz, IN p_resolucion timestamptz, IN p_descripcion text, IN p_severidad text,
    IN p_via text, IN p_estado_hito text, IN p_municipio_hito text, IN p_parroquia_hito text, IN p_nombre_hito text,
    OUT p_folio integer
) LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
    IF NOT public.ch_fn_actor_incidencia_activo(p_tipo, p_id, p_licencia) THEN
        RAISE SQLSTATE 'RV032' USING MESSAGE = 'Se requiere un visitante o un guía con cuenta activa.';
    END IF;
    IF p_resolucion < p_deteccion THEN
        RAISE check_violation USING CONSTRAINT = 'chk_incidencia_dominio',
            MESSAGE = 'La resolución estimada debe ser igual o posterior a la detección.';
    END IF;
    INSERT INTO public.reporte_incidencia (
        fecha_hora_deteccion, fecha_est_resolucion, narrativa_evento, nivel_severidad, estado_reporte,
        cedula_pasaporte_reporta, nro_rtn_reporta, cod_licencia_reporta,
        codigo_via_afectada, nombre_estado_hito, nombre_municipio_hito, nombre_parroquia_hito, nombre_hito_afectado
    ) VALUES (
        p_deteccion AT TIME ZONE 'America/Caracas', p_resolucion AT TIME ZONE 'America/Caracas',
        btrim(p_descripcion), p_severidad, 'preliminar',
        CASE WHEN p_tipo = 'VISITANTE' THEN p_id END,
        CASE WHEN p_tipo = 'GUIA_TURISTICO' THEN p_id END,
        CASE WHEN p_tipo = 'GUIA_TURISTICO' THEN p_licencia END,
        p_via, p_estado_hito, p_municipio_hito, p_parroquia_hito, p_nombre_hito
    ) RETURNING nro_reporte INTO p_folio;
END $$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/09_sp_gestionar_incidencias_hu30_hu31.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/09_sp_gestionar_incidencias_hu30_hu31.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Verificación, ratificación de severidad, prórrogas y cierre formal
--           de reportes de incidencia por ente público (HU-30, HU-31).
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_verificar_incidencia_ente(
    p_nro_reporte        INTEGER,
    p_rif_ente_validador VARCHAR,
    p_nivel_severidad    VARCHAR,
    p_aprobar_activa     BOOLEAN DEFAULT TRUE,
    p_nueva_fecha_est    TIMESTAMP DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_rif_val VARCHAR(20) := BTRIM(p_rif_ente_validador);
    v_sev     VARCHAR(20) := LOWER(BTRIM(p_nivel_severidad));
    v_actual  reporte_incidencia%ROWTYPE;
BEGIN
    SELECT * INTO v_actual
    FROM reporte_incidencia
    WHERE nro_reporte = p_nro_reporte;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No existe el reporte de incidencia Nro. %', p_nro_reporte;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM ente_publico WHERE rif_gubernamental = v_rif_val
    ) THEN
        RAISE EXCEPTION 'El RIF % no corresponde a un ente público registrado.', v_rif_val;
    END IF;

    IF v_sev NOT IN ('bajo', 'medio', 'critico') THEN
        RAISE EXCEPTION 'Nivel de severidad inválido: %. Use bajo, medio o critico.', p_nivel_severidad;
    END IF;

    IF p_nueva_fecha_est IS NOT NULL AND p_nueva_fecha_est < v_actual.fecha_hora_deteccion THEN
        RAISE EXCEPTION 'La fecha estimada de resolución no puede ser anterior a la fecha de detección.';
    END IF;

    UPDATE reporte_incidencia
    SET rif_gub_validador    = v_rif_val,
        nivel_severidad      = v_sev,
        estado_reporte       = CASE WHEN COALESCE(p_aprobar_activa, TRUE) THEN 'activo' ELSE 'preliminar' END,
        fecha_est_resolucion = COALESCE(p_nueva_fecha_est, fecha_est_resolucion)
    WHERE nro_reporte = p_nro_reporte;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_prorrogar_o_cerrar_incidencia(
    p_nro_reporte          INTEGER,
    p_rif_ente_validador   VARCHAR,
    p_accion               VARCHAR,
    p_nueva_fecha_est      TIMESTAMP DEFAULT NULL,
    p_prorroga_justificada TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_rif_val VARCHAR(20) := BTRIM(p_rif_ente_validador);
    v_accion  VARCHAR(20) := LOWER(BTRIM(p_accion));
    v_actual  reporte_incidencia%ROWTYPE;
BEGIN
    SELECT * INTO v_actual
    FROM reporte_incidencia
    WHERE nro_reporte = p_nro_reporte;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No existe el reporte de incidencia Nro. %', p_nro_reporte;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM ente_publico WHERE rif_gubernamental = v_rif_val
    ) THEN
        RAISE EXCEPTION 'El RIF % no corresponde a un ente público registrado.', v_rif_val;
    END IF;

    IF v_accion = 'prorrogar' THEN
        IF p_nueva_fecha_est IS NULL OR p_nueva_fecha_est < v_actual.fecha_est_resolucion THEN
            RAISE EXCEPTION 'Para prorrogar debe indicar una nueva fecha estimada mayor o igual a la actual.';
        END IF;
        IF p_prorroga_justificada IS NULL OR BTRIM(p_prorroga_justificada) = '' THEN
            RAISE EXCEPTION 'Debe registrar la justificación de la prórroga.';
        END IF;

        UPDATE reporte_incidencia
        SET rif_gub_validador    = v_rif_val,
            fecha_est_resolucion = p_nueva_fecha_est,
            prorroga_justificada = BTRIM(p_prorroga_justificada)
        WHERE nro_reporte = p_nro_reporte;

    ELSIF v_accion = 'cerrar' THEN
        UPDATE reporte_incidencia
        SET rif_gub_validador    = v_rif_val,
            estado_reporte       = 'resuelto',
            fecha_est_resolucion = COALESCE(p_nueva_fecha_est, GREATEST(fecha_est_resolucion, CURRENT_TIMESTAMP))
        WHERE nro_reporte = p_nro_reporte;

    ELSE
        RAISE EXCEPTION 'Acción no válida: %. Use ''prorrogar'' o ''cerrar''.', p_accion;
    END IF;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/10_sp_credenciales_hu32_hu34.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/10_sp_credenciales_hu32_hu34.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Emisión de credenciales digitales con aplicación de promociones
--           (HU-32, HU-33) y validación/canje de uso único (HU-34).
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_adquirir_credencial_acceso(
    p_cedula_pasaporte        VARCHAR,
    p_fecha_hora_programada   TIMESTAMP,
    p_cantidad_beneficiarios  INTEGER,
    p_monto_base_unitario     NUMERIC,
    p_titulo_experiencia      VARCHAR DEFAULT NULL,
    p_fecha_activacion        DATE DEFAULT NULL,
    p_codigo_promocional      VARCHAR DEFAULT NULL,
    INOUT p_codigo_verificacion VARCHAR(50) DEFAULT NULL,
    INOUT p_monto_abonado       NUMERIC(12,2) DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ced           VARCHAR(30) := BTRIM(p_cedula_pasaporte);
    v_exp           experiencia_promocional%ROWTYPE;
    v_descuento     NUMERIC(5,2) := 0;
    v_subtotal      NUMERIC(12,2);
    v_cod_ingresado VARCHAR(40);
BEGIN
    IF NOT EXISTS (SELECT 1 FROM visitante WHERE cedula_pasaporte = v_ced) THEN
        RAISE EXCEPTION 'El visitante con documento % no existe.', v_ced;
    END IF;

    IF p_cantidad_beneficiarios IS NULL OR p_cantidad_beneficiarios < 1 THEN
        RAISE EXCEPTION 'La cantidad de beneficiarios debe ser mayor o igual a 1.';
    END IF;

    IF p_titulo_experiencia IS NOT NULL AND p_fecha_activacion IS NOT NULL THEN
        SELECT *
        INTO v_exp
        FROM experiencia_promocional
        WHERE titulo_experiencia = BTRIM(p_titulo_experiencia)
          AND fecha_activacion = p_fecha_activacion;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'No existe la experiencia promocional indicada.';
        END IF;

        IF p_cantidad_beneficiarios > v_exp.cupo_max_grupo THEN
            RAISE EXCEPTION 'El cupo máximo de grupo (%) es menor que los beneficiarios solicitados (%).',
                v_exp.cupo_max_grupo, p_cantidad_beneficiarios;
        END IF;

        v_subtotal := ROUND((COALESCE(p_monto_base_unitario, v_exp.precio_total) * p_cantidad_beneficiarios)::NUMERIC, 2);

        IF p_codigo_promocional IS NOT NULL AND BTRIM(p_codigo_promocional) <> '' THEN
            v_cod_ingresado := UPPER(BTRIM(p_codigo_promocional));
            IF v_exp.codigo_promocional IS NULL OR UPPER(BTRIM(v_exp.codigo_promocional)) <> v_cod_ingresado THEN
                RAISE EXCEPTION 'El código promocional % no aplica a esta experiencia.', p_codigo_promocional;
            END IF;
            IF CURRENT_DATE < v_exp.fecha_activacion OR CURRENT_DATE > v_exp.fecha_vencimiento THEN
                RAISE EXCEPTION 'El código promocional % está fuera de vigencia.', p_codigo_promocional;
            END IF;
            v_descuento := COALESCE(v_exp.porcentaje_descuento, 0);
        END IF;
    ELSE
        IF p_monto_base_unitario IS NULL OR p_monto_base_unitario < 0 THEN
            RAISE EXCEPTION 'Debe indicar un monto base válido mayor o igual a 0.';
        END IF;
        v_subtotal := ROUND((p_monto_base_unitario * p_cantidad_beneficiarios)::NUMERIC, 2);
    END IF;

    p_monto_abonado := ROUND((v_subtotal * (1 - (v_descuento / 100.0)))::NUMERIC, 2);

    IF p_codigo_verificacion IS NULL OR BTRIM(p_codigo_verificacion) = '' THEN
        p_codigo_verificacion := 'RV-' || UPPER(SUBSTRING(MD5(RANDOM()::TEXT || CLOCK_TIMESTAMP()::TEXT) FROM 1 FOR 10));
    ELSE
        p_codigo_verificacion := UPPER(BTRIM(p_codigo_verificacion));
    END IF;

    INSERT INTO credencial_acceso (
        codigo_verificacion,
        fecha_hora_programada,
        monto_abonado,
        cantidad_beneficiarios,
        estado_pase,
        cedula_pasaporte,
        titulo_experiencia,
        fecha_activacion
    ) VALUES (
        p_codigo_verificacion,
        p_fecha_hora_programada,
        p_monto_abonado,
        p_cantidad_beneficiarios,
        'emitido',
        v_ced,
        CASE WHEN p_titulo_experiencia IS NOT NULL THEN BTRIM(p_titulo_experiencia) ELSE NULL END,
        p_fecha_activacion
    );
END;
$$;

CREATE OR REPLACE PROCEDURE sp_validar_y_canjear_credencial(
    p_codigo_verificacion VARCHAR,
    p_fecha_validacion    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_cod  VARCHAR(50) := UPPER(BTRIM(p_codigo_verificacion));
    v_cred credencial_acceso%ROWTYPE;
BEGIN
    SELECT *
    INTO v_cred
    FROM credencial_acceso
    WHERE codigo_verificacion = v_cod;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Credencial % no encontrada.', v_cod;
    END IF;

    IF v_cred.estado_pase = 'canjeado' THEN
        RAISE EXCEPTION 'HU-34: la credencial % ya fue canjeada anteriormente (uso único).', v_cod;
    END IF;

    IF v_cred.estado_pase = 'cancelado' THEN
        RAISE EXCEPTION 'La credencial % se encuentra cancelada.', v_cod;
    END IF;

    IF v_cred.estado_pase = 'vencido' OR p_fecha_validacion::DATE > v_cred.fecha_hora_programada::DATE THEN
        UPDATE credencial_acceso
        SET estado_pase = 'vencido'
        WHERE codigo_verificacion = v_cod;
        RAISE EXCEPTION 'La credencial % está vencida para la fecha programada (%).', v_cod, v_cred.fecha_hora_programada;
    END IF;

    UPDATE credencial_acceso
    SET estado_pase = 'canjeado'
    WHERE codigo_verificacion = v_cod;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/11_sp_evaluaciones_hu35_hu36.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/11_sp_evaluaciones_hu35_hu36.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Registro y consulta de evaluaciones verificadas sobre experiencias
--           promocionales / rutas (HU-35, HU-36).
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_registrar_evaluacion_verificada(
    p_cedula_pasaporte   VARCHAR,
    p_titulo_experiencia VARCHAR,
    p_fecha_activacion   DATE,
    p_puntuacion         INTEGER,
    p_comentario         TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ced         VARCHAR(30)  := BTRIM(p_cedula_pasaporte);
    v_titulo      VARCHAR(200) := BTRIM(p_titulo_experiencia);
    v_comentario  TEXT         := NULLIF(BTRIM(p_comentario), '');
    v_tiene_pase  BOOLEAN;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM visitante WHERE cedula_pasaporte = v_ced) THEN
        RAISE EXCEPTION 'El visitante con documento % no existe.', v_ced;
    END IF;

    IF p_puntuacion IS NULL OR p_puntuacion < 1 OR p_puntuacion > 5 THEN
        RAISE EXCEPTION 'La puntuación debe estar entre 1 y 5 (recibido: %).', p_puntuacion;
    END IF;

    SELECT EXISTS (
        SELECT 1
        FROM credencial_acceso
        WHERE cedula_pasaporte = v_ced
          AND titulo_experiencia = v_titulo
          AND fecha_activacion = p_fecha_activacion
          AND estado_pase IN ('emitido', 'canjeado')
    ) INTO v_tiene_pase;

    IF NOT v_tiene_pase THEN
        RAISE EXCEPTION 'HU-35: el visitante % no posee una credencial válida o canjeada para esta experiencia.', v_ced;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM evaluacion
        WHERE cedula_pasaporte = v_ced
          AND titulo_experiencia = v_titulo
          AND fecha_activacion = p_fecha_activacion
    ) THEN
        UPDATE evaluacion
        SET puntuacion = p_puntuacion,
            comentario = COALESCE(v_comentario, comentario),
            fecha_evaluacion = CURRENT_TIMESTAMP
        WHERE cedula_pasaporte = v_ced
          AND titulo_experiencia = v_titulo
          AND fecha_activacion = p_fecha_activacion;
    ELSE
        INSERT INTO evaluacion (
            cedula_pasaporte,
            titulo_experiencia,
            fecha_activacion,
            puntuacion,
            comentario,
            fecha_evaluacion
        ) VALUES (
            v_ced,
            v_titulo,
            p_fecha_activacion,
            p_puntuacion,
            v_comentario,
            CURRENT_TIMESTAMP
        );
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION fn_promedio_evaluacion_experiencia(
    p_titulo_experiencia VARCHAR,
    p_fecha_activacion   DATE DEFAULT NULL
)
RETURNS NUMERIC(4,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_titulo   VARCHAR(200) := BTRIM(p_titulo_experiencia);
    v_promedio NUMERIC(4,2);
BEGIN
    SELECT ROUND(AVG(e.puntuacion)::NUMERIC, 2)
    INTO v_promedio
    FROM evaluacion e
    WHERE e.titulo_experiencia = v_titulo
      AND (p_fecha_activacion IS NULL OR e.fecha_activacion = p_fecha_activacion);

    RETURN COALESCE(v_promedio, 0.00);
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/12_sp_moderacion_auditoria_hu37_hu39.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/12_sp_moderacion_auditoria_hu37_hu39.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Moderación de evaluaciones/reportes y consulta operativa de
--           seguimiento y auditoría de incidencias y credenciales (HU-37–HU-39).
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_moderar_evaluacion(
    p_cedula_pasaporte   VARCHAR,
    p_titulo_experiencia VARCHAR,
    p_fecha_activacion   DATE,
    p_accion             VARCHAR, -- 'ocultar' o 'restaurar' o 'eliminar'
    p_motivo             TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ced    VARCHAR(30)  := BTRIM(p_cedula_pasaporte);
    v_titulo VARCHAR(200) := BTRIM(p_titulo_experiencia);
    v_accion VARCHAR(20)  := LOWER(BTRIM(p_accion));
    v_motivo TEXT         := NULLIF(BTRIM(p_motivo), '');
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM evaluacion
        WHERE cedula_pasaporte = v_ced
          AND titulo_experiencia = v_titulo
          AND fecha_activacion = p_fecha_activacion
    ) THEN
        RAISE EXCEPTION 'No existe la evaluación indicada para moderar.';
    END IF;

    IF v_accion = 'eliminar' THEN
        DELETE FROM evaluacion
        WHERE cedula_pasaporte = v_ced
          AND titulo_experiencia = v_titulo
          AND fecha_activacion = p_fecha_activacion;
    ELSIF v_accion IN ('ocultar', 'restaurar') THEN
        UPDATE evaluacion
        SET comentario = CASE
                WHEN v_accion = 'ocultar' THEN
                    COALESCE('[OCULTO POR MODERACIÓN' || COALESCE(': ' || v_motivo, '') || '] ', '') || COALESCE(comentario, '')
                ELSE
                    REGEXP_REPLACE(COALESCE(comentario, ''), '^\[OCULTO POR MODERACIÓN[^\]]*\]\s*', '')
            END
        WHERE cedula_pasaporte = v_ced
          AND titulo_experiencia = v_titulo
          AND fecha_activacion = p_fecha_activacion;
    ELSE
        RAISE EXCEPTION 'Acción de moderación inválida: %. Use ocultar, restaurar o eliminar.', p_accion;
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION fn_resumen_incidencias_por_estado()
RETURNS TABLE (
    estado_reporte VARCHAR,
    total_reportes BIGINT,
    reportes_con_validador BIGINT,
    reportes_prorrogados BIGINT
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        COALESCE(r.estado_reporte, 'sin_estado')::VARCHAR AS estado_reporte,
        COUNT(*)::BIGINT AS total_reportes,
        COUNT(*) FILTER (WHERE r.rif_gub_validador IS NOT NULL)::BIGINT AS reportes_con_validador,
        COUNT(*) FILTER (WHERE r.prorroga_justificada IS NOT NULL AND BTRIM(r.prorroga_justificada) <> '')::BIGINT AS reportes_prorrogados
    FROM reporte_incidencia r
    GROUP BY r.estado_reporte
    ORDER BY r.estado_reporte;
END;
$$;

CREATE OR REPLACE FUNCTION fn_resumen_credenciales_por_estado()
RETURNS TABLE (
    estado_pase VARCHAR,
    total_credenciales BIGINT,
    total_beneficiarios BIGINT,
    monto_total_recaudado NUMERIC(12,2)
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        COALESCE(c.estado_pase, 'sin_estado')::VARCHAR AS estado_pase,
        COUNT(*)::BIGINT AS total_credenciales,
        COALESCE(SUM(c.cantidad_beneficiarios), 0)::BIGINT AS total_beneficiarios,
        COALESCE(SUM(c.monto_abonado), 0)::NUMERIC(12,2) AS monto_total_recaudado
    FROM credencial_acceso c
    GROUP BY c.estado_pase
    ORDER BY c.estado_pase;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/05_procedures/13_sp_reportes_gestion_hu40_hu42.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/05_procedures/13_sp_reportes_gestion_hu40_hu42.sql
-- Autor:    Caroline Corniells (C.I. 31.229.670)
-- Alcance:  Consultas de seguimiento de incidencias críticas/activas,
--           métricas de experiencias/credenciales y expiración de pases
--           vencidos (HU-40, HU-41, HU-42).
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_incidencias_activas_criticas(
    p_solo_criticas BOOLEAN DEFAULT FALSE
)
RETURNS TABLE (
    nro_reporte          INTEGER,
    estado_reporte       VARCHAR,
    nivel_severidad      VARCHAR,
    codigo_via_afectada  VARCHAR,
    nombre_hito_afectado VARCHAR,
    fecha_hora_deteccion TIMESTAMP,
    fecha_est_resolucion TIMESTAMP,
    rif_gub_validador    VARCHAR,
    tiene_prorroga       BOOLEAN
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        r.nro_reporte,
        r.estado_reporte,
        r.nivel_severidad,
        r.codigo_via_afectada,
        r.nombre_hito_afectado,
        r.fecha_hora_deteccion,
        r.fecha_est_resolucion,
        r.rif_gub_validador,
        (r.prorroga_justificada IS NOT NULL AND BTRIM(r.prorroga_justificada) <> '') AS tiene_prorroga
    FROM reporte_incidencia r
    WHERE r.estado_reporte IN ('preliminar', 'activo')
      AND (NOT COALESCE(p_solo_criticas, FALSE) OR LOWER(COALESCE(r.nivel_severidad, '')) = 'critico')
    ORDER BY
        CASE LOWER(COALESCE(r.nivel_severidad, ''))
            WHEN 'critico' THEN 1
            WHEN 'medio'   THEN 2
            WHEN 'bajo'    THEN 3
            ELSE 4
        END,
        r.fecha_hora_deteccion ASC;
END;
$$;

CREATE OR REPLACE FUNCTION fn_metricas_experiencias_credenciales()
RETURNS TABLE (
    titulo_experiencia    VARCHAR,
    fecha_activacion      DATE,
    cupo_max_grupo        INTEGER,
    pases_emitidos        BIGINT,
    pases_canjeados       BIGINT,
    beneficiarios_totales BIGINT,
    ingresos_totales      NUMERIC(12,2),
    promedio_evaluacion   NUMERIC(4,2)
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        ep.titulo_experiencia,
        ep.fecha_activacion,
        ep.cupo_max_grupo,
        COUNT(ca.codigo_verificacion) FILTER (WHERE ca.estado_pase = 'emitido')::BIGINT AS pases_emitidos,
        COUNT(ca.codigo_verificacion) FILTER (WHERE ca.estado_pase = 'canjeado')::BIGINT AS pases_canjeados,
        COALESCE(SUM(ca.cantidad_beneficiarios), 0)::BIGINT AS beneficiarios_totales,
        COALESCE(SUM(ca.monto_abonado), 0)::NUMERIC(12,2) AS ingresos_totales,
        COALESCE((
            SELECT ROUND(AVG(ev.puntuacion)::NUMERIC, 2)
            FROM evaluacion ev
            WHERE ev.titulo_experiencia = ep.titulo_experiencia
              AND ev.fecha_activacion = ep.fecha_activacion
        ), 0.00)::NUMERIC(4,2) AS promedio_evaluacion
    FROM experiencia_promocional ep
    LEFT JOIN credencial_acceso ca
           ON ca.titulo_experiencia = ep.titulo_experiencia
          AND ca.fecha_activacion = ep.fecha_activacion
    GROUP BY
        ep.titulo_experiencia,
        ep.fecha_activacion,
        ep.cupo_max_grupo
    ORDER BY
        ep.fecha_activacion DESC,
        ep.titulo_experiencia ASC;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_marcar_credenciales_vencidas(
    p_fecha_referencia TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INOUT p_total_vencidas INTEGER DEFAULT 0
)
LANGUAGE plpgsql
AS $$
BEGIN
    WITH actualizadas AS (
        UPDATE credencial_acceso
        SET estado_pase = 'vencido'
        WHERE estado_pase = 'emitido'
          AND fecha_hora_programada < p_fecha_referencia
        RETURNING 1
    )
    SELECT COUNT(*)::INTEGER INTO p_total_vencidas FROM actualizadas;
END;
$$;

-- ----------------------------------------------------------------------------
-- Fuente: database/06_security/01_roles_y_privilegios.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/06_security/01_roles_y_privilegios.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Seguridad lógica en PostgreSQL: revocación por defecto a PUBLIC y
--           separación estricta de privilegios por rol funcional sobre tablas,
--           columnas, secuencias, funciones y procedimientos almacenados.
-- ============================================================================

-- 1. Creación idempotente de roles funcionales del dominio (incluye rol_anonimo)
DO $$
DECLARE
    v_rol TEXT;
    v_roles TEXT[] := ARRAY[
        'rol_anonimo',
        'rol_admin_sistema',
        'rol_admin_patrimonial',
        'rol_visitante',
        'rol_guia_turistico',
        'rol_comercio_aliado',
        'rol_ente_publico'
    ];
BEGIN
    FOREACH v_rol IN ARRAY v_roles LOOP
        IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = v_rol) THEN
            EXECUTE format('CREATE ROLE %I NOLOGIN', v_rol);
        END IF;
    END LOOP;
END;
$$;

-- 2. Revocación estricta de privilegios por defecto a PUBLIC (Principio de Mínimo Privilegio)
REVOKE ALL ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL PROCEDURES IN SCHEMA public FROM PUBLIC;

-- Limpieza previa de privilegios de roles para instalación idempotente
DO $$
DECLARE
    v_rol TEXT;
    v_roles TEXT[] := ARRAY[
        'rol_anonimo',
        'rol_admin_sistema',
        'rol_admin_patrimonial',
        'rol_visitante',
        'rol_guia_turistico',
        'rol_comercio_aliado',
        'rol_ente_publico'
    ];
BEGIN
    FOREACH v_rol IN ARRAY v_roles LOOP
        EXECUTE format('REVOKE ALL ON ALL TABLES IN SCHEMA public FROM %I', v_rol);
        EXECUTE format('REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM %I', v_rol);
        EXECUTE format('REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM %I', v_rol);
        EXECUTE format('REVOKE ALL ON ALL PROCEDURES IN SCHEMA public FROM %I', v_rol);
        EXECUTE format('REVOKE ALL ON SCHEMA public FROM %I', v_rol);
    END LOOP;
END;
$$;

-- 3. Acceso al esquema para los 7 roles del sistema
GRANT USAGE ON SCHEMA public TO
    rol_anonimo,
    rol_admin_sistema,
    rol_admin_patrimonial,
    rol_visitante,
    rol_guia_turistico,
    rol_comercio_aliado,
    rol_ente_publico;

GRANT USAGE, SELECT ON SEQUENCE reporte_incidencia_nro_reporte_seq TO
    rol_admin_sistema,
    rol_visitante,
    rol_guia_turistico,
    rol_ente_publico;

-- 4. ROL_ANONIMO: Exclusivamente inicio de sesión y auto-registro de visitantes (HU-01)
GRANT EXECUTE ON FUNCTION
    ga_fn_autenticar_usuario(VARCHAR, TEXT, VARCHAR)
TO rol_anonimo;

GRANT EXECUTE ON PROCEDURE
    ga_sp_registrar_visitante(VARCHAR, TEXT, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT[])
TO rol_anonimo;

-- 5. ROL_VISITANTE: HU-01, HU-02, HU-08 + consulta HU-04 y HU-09..HU-14
GRANT SELECT ON
    estado, municipio, parroquia, hito, categoria_hito, horario_hito, cronograma_evento_hito,
    punto_anclaje_ra, via, modo_recorrido_via, parada_transporte, parada_cercana_hito,
    ruta_turistica, ruta_fija, paso_itinerario, especialidad_guia, idioma_guia, acompana_ruta,
    comercio_aliado, experiencia_promocional, experiencia_incluye_hito,
    evaluacion_experiencia, reporte_incidencia
TO rol_visitante;

-- Protege contrasena y telefono_emergencia de guías frente a visitantes
GRANT SELECT (
    nro_rtn, cod_licencia, nombres, apellidos, acreditacion_oficial,
    anos_trayectoria, tarifa_horaria, nombre_estado_zona, nombre_municipio_zona,
    correo_contacto, telefono_contacto, estado_cuenta
) ON guia_turistico TO rol_visitante;

GRANT SELECT, UPDATE ON visitante TO rol_visitante;
GRANT SELECT, INSERT, UPDATE, DELETE ON accesibilidad_visitante TO rol_visitante;
GRANT SELECT, INSERT, UPDATE, DELETE ON ruta_dinamica, paso_itinerario TO rol_visitante;
GRANT SELECT, INSERT ON visita_hito, recorrido_realizado, evaluacion_experiencia, credencial_acceso, reporte_incidencia TO rol_visitante;
GRANT UPDATE (fecha_hora_fin, completado) ON recorrido_realizado TO rol_visitante;

GRANT EXECUTE ON FUNCTION
    ga_fn_obtener_perfil_visitante(VARCHAR),
    ga_fn_buscar_guias_disponibles(VARCHAR, VARCHAR, VARCHAR, VARCHAR),
    ga_fn_listar_jerarquia_territorial(VARCHAR, VARCHAR),
    ga_fn_calcular_distancia_3d_m(NUMERIC, NUMERIC, NUMERIC, NUMERIC, NUMERIC, NUMERIC),
    ga_fn_buscar_hitos_cercanos_3d(NUMERIC, NUMERIC, NUMERIC, NUMERIC),
    ga_fn_consultar_ficha_integral_hito(VARCHAR, VARCHAR, VARCHAR, VARCHAR),
    ga_fn_catalogo_hitos(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR)
TO rol_visitante;

GRANT EXECUTE ON PROCEDURE
    ga_sp_actualizar_perfil_visitante(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT, TEXT[]),
    ga_sp_actualizar_contacto_actor(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT)
TO rol_visitante;

-- 6. ROL_GUIA_TURISTICO: HU-03, HU-04, HU-08 + consulta HU-09..HU-14
GRANT SELECT ON
    estado, municipio, parroquia, hito, categoria_hito, horario_hito, cronograma_evento_hito,
    punto_anclaje_ra, via, modo_recorrido_via, parada_transporte, parada_cercana_hito,
    ruta_turistica, ruta_fija, paso_itinerario, experiencia_promocional, experiencia_incluye_hito,
    credencial_acceso, reporte_incidencia
TO rol_guia_turistico;

GRANT SELECT, UPDATE ON guia_turistico TO rol_guia_turistico;
GRANT SELECT, INSERT, UPDATE, DELETE ON especialidad_guia, idioma_guia, acompana_ruta TO rol_guia_turistico;
GRANT INSERT ON reporte_incidencia TO rol_guia_turistico;
GRANT UPDATE (estado_pase) ON credencial_acceso TO rol_guia_turistico;

GRANT EXECUTE ON FUNCTION
    ga_fn_buscar_guias_disponibles(VARCHAR, VARCHAR, VARCHAR, VARCHAR),
    ga_fn_listar_jerarquia_territorial(VARCHAR, VARCHAR),
    ga_fn_calcular_distancia_3d_m(NUMERIC, NUMERIC, NUMERIC, NUMERIC, NUMERIC, NUMERIC),
    ga_fn_buscar_hitos_cercanos_3d(NUMERIC, NUMERIC, NUMERIC, NUMERIC),
    ga_fn_consultar_ficha_integral_hito(VARCHAR, VARCHAR, VARCHAR, VARCHAR),
    ga_fn_catalogo_hitos(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR)
TO rol_guia_turistico;

GRANT EXECUTE ON PROCEDURE
    ga_sp_parametrizar_idiomas_zona_guia(VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT[], TEXT[]),
    ga_sp_actualizar_contacto_actor(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT)
TO rol_guia_turistico;

-- 7. ROL_COMERCIO_ALIADO: HU-05, HU-08 + consulta HU-09..HU-14
GRANT SELECT ON
    estado, municipio, parroquia, hito, categoria_hito, horario_hito, cronograma_evento_hito,
    punto_anclaje_ra, via, modo_recorrido_via, parada_transporte, parada_cercana_hito,
    ruta_turistica, ruta_fija, paso_itinerario
TO rol_comercio_aliado;

GRANT SELECT, UPDATE ON comercio_aliado TO rol_comercio_aliado;
GRANT SELECT, INSERT, UPDATE ON experiencia_promocional, experiencia_incluye_hito TO rol_comercio_aliado;
GRANT SELECT, UPDATE (estado_pase) ON credencial_acceso TO rol_comercio_aliado;

GRANT EXECUTE ON FUNCTION
    ga_fn_listar_jerarquia_territorial(VARCHAR, VARCHAR),
    ga_fn_calcular_distancia_3d_m(NUMERIC, NUMERIC, NUMERIC, NUMERIC, NUMERIC, NUMERIC),
    ga_fn_buscar_hitos_cercanos_3d(NUMERIC, NUMERIC, NUMERIC, NUMERIC),
    ga_fn_consultar_ficha_integral_hito(VARCHAR, VARCHAR, VARCHAR, VARCHAR),
    ga_fn_catalogo_hitos(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR)
TO rol_comercio_aliado;

GRANT EXECUTE ON PROCEDURE
    ga_sp_actualizar_contacto_actor(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT)
TO rol_comercio_aliado;

-- 8. ROL_ENTE_PUBLICO: HU-06, HU-08 + gestión de territorio e hitos HU-09..HU-14 (sin AR ni borrado)
GRANT SELECT, INSERT ON estado, municipio, parroquia TO rol_ente_publico;
GRANT SELECT, INSERT, UPDATE ON hito, categoria_hito, cronograma_evento_hito TO rol_ente_publico;
GRANT SELECT, INSERT, UPDATE, DELETE ON horario_hito TO rol_ente_publico;
GRANT SELECT ON
    punto_anclaje_ra, via, modo_recorrido_via, parada_transporte, parada_cercana_hito,
    ruta_turistica, ruta_fija, paso_itinerario
TO rol_ente_publico;
GRANT SELECT, UPDATE ON ente_publico TO rol_ente_publico;
GRANT SELECT, INSERT, UPDATE ON reporte_incidencia TO rol_ente_publico;

GRANT EXECUTE ON FUNCTION
    ga_fn_listar_jerarquia_territorial(VARCHAR, VARCHAR),
    ga_fn_calcular_distancia_3d_m(NUMERIC, NUMERIC, NUMERIC, NUMERIC, NUMERIC, NUMERIC),
    ga_fn_buscar_hitos_cercanos_3d(NUMERIC, NUMERIC, NUMERIC, NUMERIC),
    ga_fn_consultar_ficha_integral_hito(VARCHAR, VARCHAR, VARCHAR, VARCHAR),
    ga_fn_catalogo_hitos(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR)
TO rol_ente_publico;

GRANT EXECUTE ON PROCEDURE
    ga_sp_actualizar_contacto_actor(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT),
    ga_sp_registrar_jerarquia_territorial(VARCHAR, VARCHAR, VARCHAR),
    ga_sp_registrar_hito_completo(VARCHAR, VARCHAR, VARCHAR, VARCHAR, NUMERIC, NUMERIC, NUMERIC, VARCHAR, BOOLEAN, TEXT, TEXT[], TEXT[], TEXT[]),
    ga_sp_actualizar_estado_operativo_hito(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT, TEXT[])
TO rol_ente_publico;

-- 9. ROL_ADMIN_PATRIMONIAL: Control total de territorio, hitos 3D y AR (HU-09..HU-14)
GRANT SELECT, INSERT, UPDATE, DELETE ON
    estado, municipio, parroquia, hito, categoria_hito, horario_hito,
    cronograma_evento_hito, punto_anclaje_ra
TO rol_admin_patrimonial;

GRANT SELECT ON
    ruta_turistica, ruta_fija, paso_itinerario, via, modo_recorrido_via,
    parada_transporte, parada_cercana_hito
TO rol_admin_patrimonial;

GRANT EXECUTE ON FUNCTION
    ga_fn_listar_jerarquia_territorial(VARCHAR, VARCHAR),
    ga_fn_calcular_distancia_3d_m(NUMERIC, NUMERIC, NUMERIC, NUMERIC, NUMERIC, NUMERIC),
    ga_fn_buscar_hitos_cercanos_3d(NUMERIC, NUMERIC, NUMERIC, NUMERIC),
    ga_fn_consultar_ficha_integral_hito(VARCHAR, VARCHAR, VARCHAR, VARCHAR),
    ga_fn_catalogo_hitos(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR)
TO rol_admin_patrimonial;

GRANT EXECUTE ON PROCEDURE
    ga_sp_registrar_jerarquia_territorial(VARCHAR, VARCHAR, VARCHAR),
    ga_sp_registrar_hito_completo(VARCHAR, VARCHAR, VARCHAR, VARCHAR, NUMERIC, NUMERIC, NUMERIC, VARCHAR, BOOLEAN, TEXT, TEXT[], TEXT[], TEXT[]),
    ga_sp_actualizar_estado_operativo_hito(VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, TEXT, TEXT[])
TO rol_admin_patrimonial;

-- 10. ROL_ADMIN_SISTEMA: HU-07 (exclusivo) + supervisión total de HU-01..HU-14
GRANT SELECT ON ALL TABLES IN SCHEMA public TO rol_admin_sistema;
GRANT INSERT, UPDATE, DELETE ON
    visitante, accesibilidad_visitante,
    guia_turistico, especialidad_guia, idioma_guia, acompana_ruta,
    comercio_aliado, ente_publico,
    estado, municipio, parroquia,
    hito, categoria_hito, horario_hito, cronograma_evento_hito, punto_anclaje_ra
TO rol_admin_sistema;

GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO rol_admin_sistema;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA public TO rol_admin_sistema;

-- 11. Concesión de membresía al usuario técnico de la aplicación (para SET LOCAL ROLE)
GRANT rol_anonimo, rol_admin_sistema, rol_admin_patrimonial, rol_visitante, rol_guia_turistico, rol_comercio_aliado, rol_ente_publico TO db_user;
GRANT ALL PRIVILEGES ON SCHEMA public TO db_user;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO db_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO db_user;
GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public TO db_user;
GRANT ALL PRIVILEGES ON ALL PROCEDURES IN SCHEMA public TO db_user;

-- ----------------------------------------------------------------------------
-- Fuente: database/06_security/ch_02_sesion_web.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
DO $$
BEGIN
    PERFORM FROM pg_roles WHERE rolname = 'rvz_auth_owner';
    IF NOT FOUND THEN
        CREATE ROLE rvz_auth_owner NOLOGIN;
    END IF;
    PERFORM FROM pg_roles WHERE rolname = 'rvz_app';
    IF NOT FOUND THEN
        CREATE ROLE rvz_app LOGIN;
    END IF;
END
$$;

REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE EXECUTE ON ALL ROUTINES IN SCHEMA public FROM PUBLIC;
ALTER DEFAULT PRIVILEGES REVOKE EXECUTE ON ROUTINES FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO rvz_auth_owner, rvz_app;

GRANT SELECT (cedula_pasaporte, contrasena, nombres, apellidos, estado_cuenta)
    ON visitante TO rvz_auth_owner;
GRANT SELECT (nro_rtn, cod_licencia, contrasena, nombres, apellidos, estado_cuenta)
    ON guia_turistico TO rvz_auth_owner;
GRANT SELECT (rif, contrasena, razon_social, estado_cuenta)
    ON comercio_aliado TO rvz_auth_owner;
GRANT SELECT (rif_gubernamental, contrasena, denominacion_oficial, estado_cuenta)
    ON ente_publico TO rvz_auth_owner;
GRANT EXECUTE ON FUNCTION ga_fn_autenticar_usuario(varchar, text, varchar),
    ga_fn_hash_contrasena(text) TO rvz_auth_owner;

ALTER FUNCTION ch_fn_iniciar_sesion_web(varchar, text, varchar) OWNER TO rvz_auth_owner;
ALTER FUNCTION ch_fn_sesion_web_activa(varchar, varchar, varchar) OWNER TO rvz_auth_owner;
GRANT EXECUTE ON FUNCTION ch_fn_iniciar_sesion_web(varchar, text, varchar),
    ch_fn_sesion_web_activa(varchar, varchar, varchar) TO rvz_app;


-- ----------------------------------------------------------------------------
-- Fuente: database/06_security/ch_10_rutas.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
DO $$
BEGIN
    PERFORM FROM pg_roles WHERE rolname = 'rvz_rutas_owner';
    IF NOT FOUND THEN
        CREATE ROLE rvz_rutas_owner NOLOGIN;
    END IF;
END
$$;

GRANT USAGE, CREATE ON SCHEMA public TO rvz_rutas_owner;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.via, public.modo_recorrido_via TO rvz_rutas_owner;
GRANT SELECT (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, latitud, longitud,
    altitud_msnm, estado_operativo) ON public.hito TO rvz_rutas_owner;
GRANT SELECT (codigo_terminal, nombre_descriptivo, codigo_via, latitud_parada, longitud_parada, altitud_parada,
    estado_disponib) ON public.parada_transporte TO rvz_rutas_owner;
GRANT EXECUTE ON FUNCTION public.ga_fn_calcular_distancia_3d_m(numeric,numeric,numeric,numeric,numeric,numeric)
    TO rvz_rutas_owner;

ALTER FUNCTION public.ch_fn_detalle_via(text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_estimar_trayecto_3d(jsonb,text) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.ch_sp_guardar_via(text,text,text,text,numeric,text,jsonb,boolean) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.ch_sp_eliminar_via(text) OWNER TO rvz_rutas_owner;

REVOKE EXECUTE ON FUNCTION public.ch_fn_normalizar_via(), public.ch_fn_detalle_via(text),
    public.ch_fn_listar_vias(integer,integer,text,text,text,text,text,text),
    public.ch_fn_estimar_trayecto_3d(jsonb,text) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE public.ch_sp_guardar_via(text,text,text,text,numeric,text,jsonb,boolean),
    public.ch_sp_eliminar_via(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ch_fn_detalle_via(text),
    public.ch_fn_listar_vias(integer,integer,text,text,text,text,text,text),
    public.ch_fn_estimar_trayecto_3d(jsonb,text) TO rvz_app;
GRANT EXECUTE ON PROCEDURE public.ch_sp_guardar_via(text,text,text,text,numeric,text,jsonb,boolean),
    public.ch_sp_eliminar_via(text) TO rvz_app;

ALTER FUNCTION public.ch_fn_listar_puntos_estimacion(integer,integer,text,boolean) OWNER TO rvz_rutas_owner;
REVOKE EXECUTE ON FUNCTION public.ch_fn_listar_puntos_estimacion(integer,integer,text,boolean) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ch_fn_listar_puntos_estimacion(integer,integer,text,boolean) TO rvz_app;

REVOKE CREATE ON SCHEMA public FROM rvz_rutas_owner;

REVOKE EXECUTE ON FUNCTION public.ch_fn_parada_disponible_transbordo(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ch_fn_parada_disponible_transbordo(text) TO rvz_rutas_owner;

-- ----------------------------------------------------------------------------
-- Fuente: database/06_security/ch_11_itinerarios.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
GRANT CREATE ON SCHEMA public TO rvz_rutas_owner;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.ruta_turistica, public.ruta_fija,
    public.ruta_dinamica,public.paso_itinerario TO rvz_rutas_owner;
GRANT SELECT ON public.municipio TO rvz_rutas_owner;
GRANT SELECT (nombre_estado_origen,nombre_municipio_origen,nombre_ruta)
    ON public.acompana_ruta TO rvz_rutas_owner;
GRANT SELECT (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,cedula_pasaporte,
    fecha_hora_inicio,fecha_hora_fin,completado) ON public.recorrido_realizado TO rvz_rutas_owner;
-- FOR SHARE requiere UPDATE sobre alguna columna de la relación.
GRANT UPDATE (estado_operativo) ON public.hito TO rvz_rutas_owner;
GRANT UPDATE (estado_disponib) ON public.parada_transporte TO rvz_rutas_owner;

ALTER FUNCTION public.ch_fn_controlar_agregado_ruta() OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_listar_rutas(text,text,integer,integer,text,text,text,text,text,text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_detalle_ruta(text,text,text,text,text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_historial_ruta(text,text,text,text,integer,integer,text,text,text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_listar_origenes_ruta(integer,integer,text,boolean) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.ch_sp_guardar_ruta_fija(text,text,text,numeric,time,text,text,date,text,jsonb,boolean) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.ch_sp_guardar_ruta_dinamica(text,text,text,numeric,time,text,text,text,text,jsonb,boolean) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.ch_sp_eliminar_ruta(text,text,text,text,text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_bloquear_ruta_promocional(text,text,text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_ruta_operativa(text,text,text) OWNER TO rvz_rutas_owner;
REVOKE EXECUTE ON FUNCTION public.ch_fn_bloquear_ruta_promocional(text,text,text),
    public.ch_fn_ruta_operativa(text,text,text) FROM PUBLIC;
REVOKE CREATE ON SCHEMA public FROM rvz_rutas_owner;

REVOKE EXECUTE ON FUNCTION public.ch_fn_estado_paso_ruta(public.paso_itinerario,text),
    public.ch_fn_validar_paso_ruta(public.paso_itinerario,text),public.ch_fn_validar_estructura_ruta(text,text,text),
    public.ch_fn_ruta_autorizar(text,text,text,text,text,boolean),public.ch_fn_resumen_rutas(text,text),
    public.ch_fn_serializar_hijo_ruta(),public.ch_fn_controlar_agregado_ruta(),
    public.ch_fn_listar_rutas(text,text,integer,integer,text,text,text,text,text,text),
    public.ch_fn_detalle_ruta(text,text,text,text,text),public.ch_fn_historial_ruta(text,text,text,text,integer,integer,text,text,text),
    public.ch_fn_listar_origenes_ruta(integer,integer,text,boolean) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE public.ch_sp_reemplazar_pasos_ruta(text,text,text,jsonb),
    public.ch_sp_guardar_cabecera_ruta(text,text,text,numeric,time,text,text,boolean),
    public.ch_sp_guardar_ruta_fija(text,text,text,numeric,time,text,text,date,text,jsonb,boolean),
    public.ch_sp_guardar_ruta_dinamica(text,text,text,numeric,time,text,text,text,text,jsonb,boolean),
    public.ch_sp_eliminar_ruta(text,text,text,text,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ch_fn_estado_paso_ruta(public.paso_itinerario,text),
    public.ch_fn_validar_paso_ruta(public.paso_itinerario,text),public.ch_fn_validar_estructura_ruta(text,text,text),
    public.ch_fn_ruta_autorizar(text,text,text,text,text,boolean),public.ch_fn_resumen_rutas(text,text),
    public.ch_fn_serializar_hijo_ruta() TO rvz_rutas_owner;
GRANT EXECUTE ON PROCEDURE public.ch_sp_reemplazar_pasos_ruta(text,text,text,jsonb),
    public.ch_sp_guardar_cabecera_ruta(text,text,text,numeric,time,text,text,boolean) TO rvz_rutas_owner;
GRANT EXECUTE ON FUNCTION public.ch_fn_listar_rutas(text,text,integer,integer,text,text,text,text,text,text),
    public.ch_fn_detalle_ruta(text,text,text,text,text),public.ch_fn_historial_ruta(text,text,text,text,integer,integer,text,text,text),
    public.ch_fn_listar_origenes_ruta(integer,integer,text,boolean) TO rvz_app;
GRANT EXECUTE ON PROCEDURE public.ch_sp_guardar_ruta_fija(text,text,text,numeric,time,text,text,date,text,jsonb,boolean),
    public.ch_sp_guardar_ruta_dinamica(text,text,text,numeric,time,text,text,text,text,jsonb,boolean),
    public.ch_sp_eliminar_ruta(text,text,text,text,text) TO rvz_app;

-- ----------------------------------------------------------------------------
-- Fuente: database/06_security/ch_12_transporte.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
GRANT CREATE ON SCHEMA public TO rvz_rutas_owner;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.parada_transporte, public.parada_cercana_hito TO rvz_rutas_owner;

ALTER FUNCTION public.ch_fn_parada_disponible_transbordo(text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_parada_disponible_transbordo(text) SECURITY DEFINER;
ALTER FUNCTION public.ch_fn_controlar_parada_activa() OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_desactivar_paradas_por_cierre() OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_detalle_parada(text) OWNER TO rvz_rutas_owner;
ALTER FUNCTION public.ch_fn_listar_paradas(integer,integer,text,text,text,text,text,text,boolean) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.ch_sp_guardar_parada(public.parada_transporte,jsonb,boolean) OWNER TO rvz_rutas_owner;
ALTER PROCEDURE public.ch_sp_eliminar_parada(text) OWNER TO rvz_rutas_owner;
REVOKE CREATE ON SCHEMA public FROM rvz_rutas_owner;

REVOKE EXECUTE ON FUNCTION public.ch_fn_resumen_paradas(text),public.ch_fn_detalle_parada(text),
    public.ch_fn_listar_paradas(integer,integer,text,text,text,text,text,text,boolean),
    public.ch_fn_controlar_parada_activa(),public.ch_fn_desactivar_paradas_por_cierre(),
    public.ch_fn_parada_disponible_transbordo(text) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE public.ch_sp_guardar_parada(public.parada_transporte,jsonb,boolean),
    public.ch_sp_eliminar_parada(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ch_fn_resumen_paradas(text) TO rvz_rutas_owner;
GRANT EXECUTE ON FUNCTION public.ch_fn_detalle_parada(text),
    public.ch_fn_listar_paradas(integer,integer,text,text,text,text,text,text,boolean) TO rvz_app;
GRANT EXECUTE ON PROCEDURE public.ch_sp_guardar_parada(public.parada_transporte,jsonb,boolean),
    public.ch_sp_eliminar_parada(text) TO rvz_app;

-- ----------------------------------------------------------------------------
-- Fuente: database/06_security/ch_20_ra.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
DO $$
BEGIN
    PERFORM FROM pg_roles WHERE rolname = 'rvz_ra_owner';
    IF NOT FOUND THEN
        CREATE ROLE rvz_ra_owner NOLOGIN;
    END IF;
END;
$$;

GRANT USAGE ON SCHEMA public TO rvz_ra_owner;
GRANT SELECT ON public.ch_v_ra_anclajes, public.ch_v_ra_hitos, public.ch_v_ra_recursos TO rvz_ra_owner;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.punto_anclaje_ra TO rvz_ra_owner;

ALTER FUNCTION public.ch_fn_ra_listar(text,integer,integer,text,text,text,text,text,text,text)
    OWNER TO rvz_ra_owner;
ALTER FUNCTION public.ch_fn_ra_detalle(text,text,text,text,text) OWNER TO rvz_ra_owner;
ALTER PROCEDURE public.ch_sp_guardar_anclaje_ra(text,text,text,text,text,numeric,numeric,numeric,numeric,numeric,numeric,numeric,numeric,boolean,text)
    OWNER TO rvz_ra_owner;
ALTER PROCEDURE public.ch_sp_eliminar_anclaje_ra(text,text,text,text,text) OWNER TO rvz_ra_owner;

REVOKE ALL ON public.punto_anclaje_ra, public.recurso_3d_ra,
    public.ch_v_ra_anclajes, public.ch_v_ra_hitos, public.ch_v_ra_recursos FROM PUBLIC, rvz_app;
REVOKE EXECUTE ON FUNCTION public.ch_fn_ra_registrar_cambio() FROM PUBLIC, rvz_app;
REVOKE EXECUTE ON FUNCTION public.ch_fn_ra_listar(text,integer,integer,text,text,text,text,text,text,text),
    public.ch_fn_ra_detalle(text,text,text,text,text) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE
    public.ch_sp_guardar_anclaje_ra(text,text,text,text,text,numeric,numeric,numeric,numeric,numeric,numeric,numeric,numeric,boolean,text),
    public.ch_sp_eliminar_anclaje_ra(text,text,text,text,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ch_fn_ra_listar(text,integer,integer,text,text,text,text,text,text,text),
    public.ch_fn_ra_detalle(text,text,text,text,text) TO rvz_app;
GRANT EXECUTE ON PROCEDURE
    public.ch_sp_guardar_anclaje_ra(text,text,text,text,text,numeric,numeric,numeric,numeric,numeric,numeric,numeric,numeric,boolean,text),
    public.ch_sp_eliminar_anclaje_ra(text,text,text,text,text) TO rvz_app;

-- ----------------------------------------------------------------------------
-- Fuente: database/06_security/ch_21_ra_cercanos.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
GRANT SELECT (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, altitud_msnm)
    ON public.hito TO rvz_ra_owner;
GRANT EXECUTE ON FUNCTION public.ga_fn_calcular_distancia_3d_m(numeric,numeric,numeric,numeric,numeric,numeric)
    TO rvz_ra_owner;
ALTER FUNCTION public.ch_fn_buscar_anclajes_cercanos_3d(numeric,numeric,numeric,numeric) OWNER TO rvz_ra_owner;
REVOKE EXECUTE ON FUNCTION public.ch_fn_buscar_anclajes_cercanos_3d(numeric,numeric,numeric,numeric) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ch_fn_buscar_anclajes_cercanos_3d(numeric,numeric,numeric,numeric) TO rvz_app;

-- ----------------------------------------------------------------------------
-- Fuente: database/06_security/ch_30_promocionesincidencias.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
DO $$
BEGIN
    PERFORM FROM pg_roles WHERE rolname = 'rvz_promociones_owner';
    IF NOT FOUND THEN
        CREATE ROLE rvz_promociones_owner NOLOGIN;
    END IF;
END $$;

GRANT USAGE ON SCHEMA public TO rvz_promociones_owner;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.experiencia_promocional,
    public.experiencia_incluye_hito TO rvz_promociones_owner;
GRANT SELECT ON public.paso_itinerario, public.autorizacion_guia_promocion TO rvz_promociones_owner;
GRANT SELECT (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, estado_operativo)
    ON public.hito TO rvz_promociones_owner;
GRANT UPDATE (estado_operativo) ON public.hito TO rvz_promociones_owner;
GRANT EXECUTE ON FUNCTION public.ch_fn_bloquear_ruta_promocional(text,text,text),
    public.ch_fn_ruta_operativa(text,text,text) TO rvz_promociones_owner;
GRANT SELECT, UPDATE (turno) ON public.control_integridad_promocion TO rvz_promociones_owner;
GRANT EXECUTE ON FUNCTION public.ch_fn_sesion_web_activa(varchar, varchar, varchar) TO rvz_promociones_owner;

REVOKE ALL ON public.autorizacion_guia_promocion, public.control_integridad_promocion FROM PUBLIC, rvz_app;
REVOKE ALL ON public.experiencia_promocional, public.experiencia_incluye_hito FROM rvz_app;

ALTER FUNCTION public.ch_fn_bloquear_promociones() OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_validar_experiencia(text,date,boolean) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_trg_bloquear_promociones() OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_trg_validar_promocion() OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_trg_normalizar_promocion() OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_puede_gestionar_experiencia(text,text,text,text,text,text) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_ofertable_experiencia(text,date,date) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_json_experiencia(public.experiencia_promocional,boolean) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_detalle_experiencia(text,text,text,text,date) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_listar_experiencias(text,text,text,integer,integer,text,text,boolean,boolean)
    OWNER TO rvz_promociones_owner;
ALTER PROCEDURE public.ch_sp_guardar_experiencia(text,text,text,boolean,text,date,date,text,numeric,
    numeric,integer,text,text,text,text,text,text,text,jsonb) OWNER TO rvz_promociones_owner;
ALTER PROCEDURE public.ch_sp_eliminar_experiencia(text,text,text,text,date) OWNER TO rvz_promociones_owner;

REVOKE EXECUTE ON FUNCTION public.ch_fn_bloquear_promociones(), public.ch_fn_validar_experiencia(text,date,boolean),
    public.ch_fn_trg_bloquear_promociones(), public.ch_fn_trg_validar_promocion(), public.ch_fn_trg_normalizar_promocion(),
    public.ch_fn_puede_gestionar_experiencia(text,text,text,text,text,text),
    public.ch_fn_ofertable_experiencia(text,date,date), public.ch_fn_json_experiencia(public.experiencia_promocional,boolean),
    public.ch_fn_detalle_experiencia(text,text,text,text,date),
    public.ch_fn_listar_experiencias(text,text,text,integer,integer,text,text,boolean,boolean) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE public.ch_sp_guardar_experiencia(text,text,text,boolean,text,date,date,text,numeric,
    numeric,integer,text,text,text,text,text,text,text,jsonb), public.ch_sp_eliminar_experiencia(text,text,text,text,date)
    FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.ch_fn_detalle_experiencia(text,text,text,text,date),
    public.ch_fn_listar_experiencias(text,text,text,integer,integer,text,text,boolean,boolean) TO rvz_app;
GRANT EXECUTE ON PROCEDURE public.ch_sp_guardar_experiencia(text,text,text,boolean,text,date,date,text,numeric,
    numeric,integer,text,text,text,text,text,text,text,jsonb), public.ch_sp_eliminar_experiencia(text,text,text,text,date)
    TO rvz_app;

-- ----------------------------------------------------------------------------
-- Fuente: database/06_security/ch_31_cotizacion_promocional.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
GRANT SELECT ON public.acompana_ruta, public.ruta_fija TO rvz_promociones_owner;

-- Permite otorgar solo EXECUTE al futuro rol técnico de reserva.
ALTER FUNCTION public.ch_fn_bloquear_promociones() SECURITY DEFINER;
REVOKE EXECUTE ON FUNCTION public.ch_fn_bloquear_promociones() FROM PUBLIC, rvz_app;

ALTER FUNCTION public.ch_fn_normalizar_codigo_promocional(text) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_cotizar_experiencia(text,date,integer,date,text) OWNER TO rvz_promociones_owner;
ALTER FUNCTION public.ch_fn_opciones_experiencia(text,text,text,text,text,text,text,integer,integer,boolean)
    OWNER TO rvz_promociones_owner;

REVOKE EXECUTE ON FUNCTION public.ch_fn_normalizar_codigo_promocional(text),
    public.ch_fn_cotizar_experiencia(text,date,integer,date,text),
    public.ch_fn_opciones_experiencia(text,text,text,text,text,text,text,integer,integer,boolean) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ch_fn_cotizar_experiencia(text,date,integer,date,text),
    public.ch_fn_opciones_experiencia(text,text,text,text,text,text,text,integer,integer,boolean) TO rvz_app;

-- ----------------------------------------------------------------------------
-- Fuente: database/06_security/ch_32_incidencias.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
DO $$
BEGIN
    PERFORM FROM pg_roles WHERE rolname = 'rvz_incidencias_owner';
    IF NOT FOUND THEN
        CREATE ROLE rvz_incidencias_owner NOLOGIN;
    END IF;
END $$;

GRANT USAGE ON SCHEMA public TO rvz_incidencias_owner;
GRANT SELECT, INSERT ON public.reporte_incidencia TO rvz_incidencias_owner;
GRANT USAGE ON SEQUENCE public.reporte_incidencia_nro_reporte_seq TO rvz_incidencias_owner;
GRANT SELECT (codigo_via, nombre_via) ON public.via TO rvz_incidencias_owner;
GRANT SELECT (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito) ON public.hito TO rvz_incidencias_owner;
GRANT EXECUTE ON FUNCTION public.ch_fn_sesion_web_activa(varchar,varchar,varchar) TO rvz_incidencias_owner;

REVOKE ALL ON public.reporte_incidencia FROM PUBLIC, rvz_app, rol_visitante, rol_guia_turistico;
REVOKE ALL ON SEQUENCE public.reporte_incidencia_nro_reporte_seq FROM PUBLIC, rvz_app, rol_visitante, rol_guia_turistico;

ALTER FUNCTION public.ch_fn_actor_incidencia_activo(text,text,text) OWNER TO rvz_incidencias_owner;
ALTER FUNCTION public.ch_fn_json_incidencia(public.reporte_incidencia) OWNER TO rvz_incidencias_owner;
ALTER FUNCTION public.ch_fn_detalle_incidencia_propia(text,text,text,integer) OWNER TO rvz_incidencias_owner;
ALTER FUNCTION public.ch_fn_listar_incidencias_propias(text,text,text,integer,integer,text,text,boolean)
    OWNER TO rvz_incidencias_owner;
ALTER FUNCTION public.ch_fn_ubicaciones_incidencia(text,text,text,text,integer,integer,text,boolean)
    OWNER TO rvz_incidencias_owner;
ALTER PROCEDURE public.ch_sp_registrar_incidencia(text,text,text,timestamptz,timestamptz,text,text,text,text,text,text,text)
    OWNER TO rvz_incidencias_owner;

REVOKE EXECUTE ON FUNCTION public.ch_fn_actor_incidencia_activo(text,text,text),
    public.ch_fn_json_incidencia(public.reporte_incidencia), public.ch_fn_detalle_incidencia_propia(text,text,text,integer),
    public.ch_fn_listar_incidencias_propias(text,text,text,integer,integer,text,text,boolean),
    public.ch_fn_ubicaciones_incidencia(text,text,text,text,integer,integer,text,boolean) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE public.ch_sp_registrar_incidencia(text,text,text,timestamptz,timestamptz,text,text,text,text,text,text,text)
    FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.ch_fn_detalle_incidencia_propia(text,text,text,integer),
    public.ch_fn_listar_incidencias_propias(text,text,text,integer,integer,text,text,boolean),
    public.ch_fn_ubicaciones_incidencia(text,text,text,text,integer,integer,text,boolean) TO rvz_app;
GRANT EXECUTE ON PROCEDURE public.ch_sp_registrar_incidencia(text,text,text,timestamptz,timestamptz,text,text,text,text,text,text,text)
    TO rvz_app;

-- ----------------------------------------------------------------------------
-- Fuente: database/06_security/ch_33_minimo_privilegio_hu15_hu28.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- HU-15 a HU-28. Las cuentas web actúan por las entradas del módulo.
-- Las cuentas técnicas son propias del clúster y una elevación previa requiere revisión del instalador.
DO $$
DECLARE
    rol_incompatible name;
    objeto_propio integer;
BEGIN
    SELECT r.rolname INTO rol_incompatible
    FROM pg_catalog.pg_roles r
    LEFT JOIN pg_catalog.pg_auth_members m ON m.member = r.oid
    WHERE rolname IN ('rvz_app','rvz_auth_owner','rvz_rutas_owner','rvz_ra_owner',
        'rvz_promociones_owner','rvz_incidencias_owner')
    AND (rolcanlogin IS DISTINCT FROM (rolname = 'rvz_app')
        OR rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls
        OR m.member IS NOT NULL)
    ORDER BY rolname
    LIMIT 1;
    IF FOUND THEN
        RAISE EXCEPTION 'El rol técnico % tiene atributos o membresías incompatibles', rol_incompatible;
    END IF;
    SELECT 1 INTO objeto_propio FROM pg_catalog.pg_class c JOIN pg_catalog.pg_roles r ON r.oid = c.relowner
        WHERE r.rolname = 'rvz_app' AND c.relnamespace = 'public'::regnamespace
        UNION ALL
        SELECT 1 FROM pg_catalog.pg_proc p JOIN pg_catalog.pg_roles r ON r.oid = p.proowner
        WHERE r.rolname = 'rvz_app' AND p.pronamespace = 'public'::regnamespace
        UNION ALL
        SELECT 1 FROM pg_catalog.pg_namespace n JOIN pg_catalog.pg_roles r ON r.oid = n.nspowner
        WHERE r.rolname = 'rvz_app' AND n.nspname = 'public'
        UNION ALL
        SELECT 1 FROM pg_catalog.pg_database d JOIN pg_catalog.pg_roles r ON r.oid = d.datdba
        WHERE r.rolname = 'rvz_app' AND d.datname = current_database();
    IF FOUND THEN
        RAISE EXCEPTION 'rvz_app no puede ser propietario de la base ni de los objetos de public';
    END IF;
END;
$$;

REVOKE CREATE ON SCHEMA public FROM rvz_app;

-- Conservar las lecturas patrimoniales de hitos/anclajes, usadas también por HU-14.
REVOKE INSERT, UPDATE, DELETE ON public.ruta_dinamica, public.paso_itinerario FROM rol_visitante;
REVOKE INSERT, UPDATE, DELETE ON public.punto_anclaje_ra FROM rol_admin_patrimonial;

-- La ficha promocional por rutina decide qué ofertas y códigos muestra al actor.
REVOKE SELECT, INSERT, UPDATE, DELETE ON public.experiencia_promocional,
    public.experiencia_incluye_hito FROM rol_visitante, rol_guia_turistico, rol_comercio_aliado;

REVOKE ALL ON public.ruta_turistica, public.ruta_fija, public.ruta_dinamica,
    public.paso_itinerario, public.via, public.modo_recorrido_via,
    public.parada_transporte, public.parada_cercana_hito
    FROM PUBLIC, rvz_app;
REVOKE EXECUTE ON FUNCTION public.ch_fn_parada_disponible_transbordo(text) FROM rvz_app;

-- Las rutinas sustituyen estas filas dependientes mediante DELETE e INSERT.
REVOKE UPDATE ON public.parada_cercana_hito, public.modo_recorrido_via FROM rvz_rutas_owner;
GRANT UPDATE (modos_recorrido) ON public.modo_recorrido_via TO rvz_rutas_owner; -- FOR SHARE
REVOKE UPDATE ON public.experiencia_incluye_hito FROM rvz_promociones_owner;
REVOKE UPDATE ON public.punto_anclaje_ra FROM rvz_ra_owner;
GRANT UPDATE (codigo_recurso_3d,latitud_ra,longitud_ra,altitud_suelo,
    azimut,inclinacion,rotacion,radio_activacion_m,escala_visual)
ON public.punto_anclaje_ra TO rvz_ra_owner;

-- ----------------------------------------------------------------------------
-- Fuente: database/06_security/02_integracion_privilegios_equipo.sql
-- ----------------------------------------------------------------------------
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
    public.sp_registrar_evaluacion_verificada(varchar, varchar, date, integer, text)
TO rol_visitante, rol_admin_sistema;

GRANT EXECUTE ON PROCEDURE
    public.sp_validar_y_canjear_credencial(varchar, timestamp)
TO rol_guia_turistico, rol_comercio_aliado, rol_ente_publico, rol_admin_sistema;

GRANT EXECUTE ON PROCEDURE
    public.sp_moderar_evaluacion(varchar, varchar, date, varchar, text),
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

-- 5. Garantizar acceso completo al usuario técnico de la aplicación (db_user)
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO db_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO db_user;
GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public TO db_user;
GRANT ALL PRIVILEGES ON ALL PROCEDURES IN SCHEMA public TO db_user;

-- ----------------------------------------------------------------------------
-- Fuente: database/07_seeds/01_datos_prueba_venezuela.sql
-- ----------------------------------------------------------------------------
-- ============================================================================
-- Proyecto: RutasVenezuela (Plataforma de Rutas Turísticas y Culturales)
-- Archivo:  database/07_seeds/01_datos_prueba_venezuela.sql
-- Autor:    Gabriel López (C.I. 30.821.466)
-- Alcance:  Carga realista y coherente de datos de prueba en el contexto
--           turístico y urbano venezolano cubriendo las 31 tablas del esquema.
-- ============================================================================

-- 1. Jerarquía Político-Territorial (incluye homónimos en distintos estados - HU-09)
CALL ga_sp_registrar_jerarquia_territorial('Distrito Capital', 'Libertador', 'Catedral');
CALL ga_sp_registrar_jerarquia_territorial('Distrito Capital', 'Libertador', 'Altagracia');
CALL ga_sp_registrar_jerarquia_territorial('Distrito Capital', 'Libertador', 'San José');
CALL ga_sp_registrar_jerarquia_territorial('Miranda', 'Chacao', 'Chacao');
CALL ga_sp_registrar_jerarquia_territorial('Miranda', 'Sucre', 'Petare');
CALL ga_sp_registrar_jerarquia_territorial('Mérida', 'Libertador', 'El Sagrario');
CALL ga_sp_registrar_jerarquia_territorial('Falcón', 'Miranda', 'Santa Ana');
CALL ga_sp_registrar_jerarquia_territorial('Sucre', 'Sucre', 'Santa Inés');
CALL ga_sp_registrar_jerarquia_territorial('La Guaira', 'Vargas', 'Macuto');

-- 2. Hitos Turísticos y Culturales en 3D (HU-10 a HU-14)
CALL ga_sp_registrar_hito_completo(
    'Distrito Capital', 'Libertador', 'Catedral',
    'Casa Natal del Libertador',
    10.506080, -66.912690, 908.00,
    'disponible', FALSE,
    'Residencia colonial del siglo XVIII donde nació Simón Bolívar el 24 de julio de 1783. Conserva piezas originales de la época independentista y murales de Tito Salas.',
    ARRAY['historico', 'recreativo'],
    ARRAY['Martes a Domingo 09:00-16:30'],
    ARRAY['Recorrido guiado teatralizado: Sábados 11:00', 'Tertulia Bolivariana: Jueves 15:00']
);

CALL ga_sp_registrar_hito_completo(
    'Distrito Capital', 'Libertador', 'Catedral',
    'Plaza Bolívar de Caracas',
    10.506180, -66.914630, 910.00,
    'disponible', TRUE,
    'Plaza mayor fundacional de Santiago de León de Caracas (1567), centro neurálgico histórico rodeado por la Catedral de Caracas, el Palacio Municipal y la Casa Amarilla.',
    ARRAY['historico', 'recreativo', 'descanso'],
    ARRAY['Acceso libre 24 horas'],
    ARRAY['Retreta dominical de la Banda Marcial: Domingos 10:00']
);

-- Prueba explícita de HU-13: Misma latitud y longitud que Plaza Bolívar de Caracas, distinta elevación/altitud
CALL ga_sp_registrar_hito_completo(
    'Distrito Capital', 'Libertador', 'Catedral',
    'Estatua Ecuestre del Libertador',
    10.506180, -66.914630, 914.50,
    'disponible', TRUE,
    'Monumento en bronce inaugurado en 1874 sobre pedestal escalonado en el centro exacto de la Plaza Bolívar de Caracas, obra del escultor Adamo Tadolini.',
    ARRAY['historico'],
    ARRAY['Acceso libre 24 horas'],
    ARRAY['Ofrenda floral conmemorativa: 24 de julio 08:30']
);

CALL ga_sp_registrar_hito_completo(
    'Distrito Capital', 'Libertador', 'Altagracia',
    'Panteón Nacional',
    10.511750, -66.911450, 935.00,
    'disponible', FALSE,
    'Santuario cívico nacional ubicado en el antiguo solar de la Iglesia de la Santísima Trinidad, donde reposan los restos de Simón Bolívar y próceres de la República.',
    ARRAY['historico', 'religioso'],
    ARRAY['Martes a Domingo 09:00-16:00'],
    ARRAY['Cambio de guardia de honor: Sábados 12:00']
);

CALL ga_sp_registrar_hito_completo(
    'Distrito Capital', 'Libertador', 'San José',
    'Museo de Arte Colonial Quinta de Anauco',
    10.508200, -66.899400, 920.00,
    'en restauracion', FALSE,
    'Hacienda cafetalera del siglo XVIII en San Bernardino que exhibe mobiliario, platería y arte sacro del período colonial venezolano.',
    ARRAY['historico', 'recreativo'],
    ARRAY['Miércoles a Domingo 09:30-16:00 (sujeto a obra)'],
    ARRAY['Jornada de conservación preventiva de techos coloniales']
);

CALL ga_sp_registrar_hito_completo(
    'Miranda', 'Chacao', 'Chacao',
    'Estación Warairarepano Pico Ávila',
    10.543200, -66.885500, 2105.00,
    'disponible', FALSE,
    'Estación superior del teleférico de Caracas en la cima del Parque Nacional Warairarepano, punto de partida para senderismo ecológico y gastronomía de montaña.',
    ARRAY['natural', 'recreativo', 'gastronomico'],
    ARRAY['Miércoles a Domingo 09:00-19:00'],
    ARRAY['Feria artesanal y chocolate caliente: Viernes a Domingo']
);

-- Segundo ejemplo HU-13: Misma coordenada horizontal en la cima del Ávila con distinta altitud
CALL ga_sp_registrar_hito_completo(
    'Miranda', 'Chacao', 'Chacao',
    'Mirador Circular Hotel Humboldt',
    10.543200, -66.885500, 2140.00,
    'disponible', FALSE,
    'Emblemática torre cilíndrica modernista diseñada por Tomás José Sanabria en 1956, con vista panorámica de 360 grados sobre Caracas y el mar Caribe.',
    ARRAY['historico', 'recreativo'],
    ARRAY['Jueves a Domingo 10:00-18:00'],
    ARRAY['Visita arquitectónica comentada: Sábados 15:00']
);

CALL ga_sp_registrar_hito_completo(
    'Falcón', 'Miranda', 'Santa Ana',
    'Catedral Basílica de Santa Ana de Coro',
    11.409167, -69.676389, 21.00,
    'disponible', FALSE,
    'Templo católico más antiguo de Venezuela en pie (iniciado en 1583), núcleo del Patrimonio Cultural de la Humanidad declarado por la UNESCO en Coro.',
    ARRAY['religioso', 'historico'],
    ARRAY['Lunes a Domingo 08:00-12:00 y 15:00-18:30'],
    ARRAY['Misa patrimonial y concierto coral: Domingos 10:00']
);

CALL ga_sp_registrar_hito_completo(
    'Mérida', 'Libertador', 'El Sagrario',
    'Basílica Menor Inmaculada Concepción de Mérida',
    8.597778, -71.144167, 1630.00,
    'disponible', TRUE,
    'Catedral neobarroca inspirada en la Catedral de Toledo, ubicada frente a la Plaza Bolívar de Mérida en plena cordillera andina.',
    ARRAY['religioso', 'historico'],
    ARRAY['Lunes a Domingo 07:30-19:00'],
    ARRAY['Recorrido de vitrales y cripta: Sábados 16:00']
);

CALL ga_sp_registrar_hito_completo(
    'Sucre', 'Sucre', 'Santa Inés',
    'Castillo San Antonio de la Eminencia',
    10.464444, -64.171111, 68.00,
    'disponible', FALSE,
    'Fortificación militar colonial de planta estrellada construida en piedra coralina entre 1659 y 1686 para defender la ciudad de Cumaná y el Golfo de Cariaco.',
    ARRAY['historico', 'recreativo'],
    ARRAY['Martes a Domingo 09:00-17:00'],
    ARRAY['Atardecer histórico sobre el Golfo de Cariaco: Viernes 17:00']
);

CALL ga_sp_registrar_hito_completo(
    'Miranda', 'Sucre', 'Petare',
    'Centro Histórico y Museo Bárbaro Rivas',
    10.476944, -66.803889, 855.00,
    'disponible', FALSE,
    'Conjunto colonial de calles empedradas en lo alto de Petare, sede del Museo de Arte Popular Bárbaro Rivas y la Iglesia Dulce Nombre de Jesús.',
    ARRAY['historico', 'recreativo'],
    ARRAY['Martes a Sábado 09:30-16:00'],
    ARRAY['Taller de pintura ingenua comunitaria: Sábados 10:30']
);

-- 3. Puntos de Anclaje de Realidad Aumentada
INSERT INTO punto_anclaje_ra (
    nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, codigo_recurso_3d,
    latitud_ra, longitud_ra, altitud_suelo, azimut, inclinacion, rotacion, radio_activacion_m, escala_visual
) VALUES
('Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 'AR-CASA-NATAL-PATIO-01',
 10.506082, -66.912688, 1.80, 125.50, 5.00, 0.00, 25.00, 1.000),
('Distrito Capital', 'Libertador', 'Catedral', 'Estatua Ecuestre del Libertador', 'AR-BOLIVAR-EC-1874',
 10.506180, -66.914630, 4.50, 180.00, 12.00, 0.00, 35.00, 1.150),
('Sucre', 'Sucre', 'Santa Inés', 'Castillo San Antonio de la Eminencia', 'AR-CASTILLO-CUMANA-3D',
 10.464446, -64.171108, 2.20, 270.00, 0.00, 15.00, 50.00, 1.250);

-- 4. Red de Vías y Modos de Recorrido
INSERT INTO via (codigo_via, nombre_via, tipo_via, condicion_terreno, desnivel_pendiente_3d, estado_via) VALUES
('VIA-CCS-01', 'Bulevar Panteón - San Jacinto', 'bulevar', 'Adoquín plano en buen estado', 1.50, 'habilitada'),
('VIA-CCS-02', 'Esquina La Torre a Principal', 'calle', 'Pavimento urbano llano', 0.80, 'habilitada'),
('VIA-CCS-03', 'Avenida Urdaneta Tramo Catedral', 'avenida', 'Asfalto con rampas accesibles', 1.20, 'habilitada'),
('VIA-MIR-01', 'Sendero Turístico Galipán - Humboldt', 'sendero', 'Empedrado de montaña con escalinatas', 18.50, 'habilitada'),
('VIA-MIR-02', 'Calle Lino de Clemente Petare', 'calle', 'Empedrado colonial inclinado', 7.40, 'habilitada'),
('VIA-FAL-01', 'Paseo Talavera Casco Colonial', 'bulevar', 'Ladrillo peatonal nivelado', 0.40, 'habilitada'),
('VIA-MER-01', 'Avenida 3 Independencia Mérida', 'avenida', 'Asfalto urbano con pendiente suave', 4.20, 'habilitada'),
('VIA-SUC-01', 'Subida Cerro Pan de Azúcar', 'camineria', 'Escalinata de piedra consolidada', 14.00, 'habilitada'),
('VIA-CCS-04', 'Callejón Sur Anauco (Obras)', 'calle', 'En reparación por drenaje', 2.00, 'cierre total por mantenimiento');

INSERT INTO modo_recorrido_via (codigo_via, modos_recorrido) VALUES
('VIA-CCS-01', 'a pie'),
('VIA-CCS-01', 'vehiculo adaptado'),
('VIA-CCS-02', 'a pie'),
('VIA-CCS-02', 'bicicleta'),
('VIA-CCS-03', 'a pie'),
('VIA-CCS-03', 'transporte publico'),
('VIA-CCS-03', 'vehiculo adaptado'),
('VIA-MIR-01', 'a pie'),
('VIA-MIR-02', 'a pie'),
('VIA-FAL-01', 'a pie'),
('VIA-FAL-01', 'vehiculo adaptado'),
('VIA-MER-01', 'a pie'),
('VIA-MER-01', 'transporte publico'),
('VIA-SUC-01', 'a pie'),
('VIA-CCS-04', 'a pie');

-- 5. Paradas de Transporte y Cercanía a Hitos
INSERT INTO parada_transporte (
    codigo_terminal, nombre_descriptivo, modalidad_transp, tarifa_basica_bs, nivel_accesibilidad,
    latitud_parada, longitud_parada, altitud_parada, hora_apertura, hora_cierre, estado_disponib,
    frecuencia_paso_min, capacidad_max_espera, tiene_techo, iluminacion_nocturna, tiene_taquilla,
    vigilancia_permanente, estacionamiento_transferencia, codigo_via
) VALUES
('TERM-CCS-CAP', 'Estación Metro Capitolio', 'metro', 10.00, 'Ascensor y rampas podotáctiles',
 10.505500, -66.916200, 902.00, '05:30', '23:00', 'activa', 4.00, 350, TRUE, TRUE, TRUE, TRUE, FALSE, 'VIA-CCS-03'),
('TERM-MIR-AVILA', 'Terminal Teleférico Warairarepano', 'teleferico', 450.00, 'Cabinas adaptadas para silla de ruedas',
 10.517800, -66.889100, 995.00, '09:00', '20:00', 'activa', 6.00, 220, TRUE, TRUE, TRUE, TRUE, TRUE, 'VIA-MIR-01'),
('TERM-MER-CEN', 'Parada Trolmérida Plaza Bolívar', 'autobus superficial', 15.00, 'Plataforma a nivel para silla de ruedas',
 8.597100, -71.144900, 1625.00, '06:00', '21:00', 'activa', 10.00, 90, TRUE, TRUE, TRUE, FALSE, FALSE, 'VIA-MER-01'),
('TERM-FAL-CORO', 'Parada Casco Histórico Coro', 'autobus superficial', 20.00, 'Acceso peatonal básico con rampa',
 11.408500, -69.675800, 20.00, '06:00', '20:00', 'activa', 15.00, 60, TRUE, TRUE, FALSE, TRUE, FALSE, 'VIA-FAL-01');

INSERT INTO parada_cercana_hito (
    codigo_terminal, nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, distancia_metros
) VALUES
('TERM-CCS-CAP', 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas', 185.00),
('TERM-CCS-CAP', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', 390.00),
('TERM-MIR-AVILA', 'Miranda', 'Chacao', 'Chacao', 'Estación Warairarepano Pico Ávila', 2950.00),
('TERM-MER-CEN', 'Mérida', 'Libertador', 'El Sagrario', 'Basílica Menor Inmaculada Concepción de Mérida', 110.00),
('TERM-FAL-CORO', 'Falcón', 'Miranda', 'Santa Ana', 'Catedral Basílica de Santa Ana de Coro', 95.00);

-- 6. Visitantes (HU-01, HU-02)
CALL ga_sp_registrar_visitante(
    'V-28451902', 'ClaveVisitante2026!', 'Valeria Sofía', 'Mendoza Ríos',
    'Venezuela', 'Español', '+58-412-5550192', 'O+',
    'valeria.mendoza@correo.ve', '+58-414-5550101',
    ARRAY['Silla de ruedas', 'Rampas de acceso continuo']
);

CALL ga_sp_registrar_visitante(
    'V-30821466', 'GabrielClave2026!', 'Gabriel', 'López',
    'Venezuela', 'Español', '+58-424-5550200', 'A+',
    'gabriel.lopez@ucab.edu.ve', '+58-424-5550201',
    ARRAY[]::TEXT[]
);

CALL ga_sp_registrar_visitante(
    'P-FR994821', 'JeanLucParis2026!', 'Jean-Luc', 'Moreau',
    'Francia', 'Francés', '+33-612-889900', 'B+',
    'jeanluc.moreau@voyage.fr', '+58-412-5550998',
    ARRAY['Audio guía descriptiva', 'Asistencia visual']
);

-- 7. Rutas Turísticas (Fijas, Dinámica y Pasos de Itinerario)
INSERT INTO ruta_turistica (
    nombre_estado_origen, nombre_municipio_origen, nombre_ruta,
    duracion_estimada, mejor_hora_inicio, nivel_dificultad, categoria_tematica
) VALUES
('Distrito Capital', 'Libertador', 'Ruta Histórica Libertadora', 180.00, '09:00', 'bajo', 'Patrimonio Histórico'),
('Mérida', 'Libertador', 'Ruta Histórica Libertadora', 150.00, '08:30', 'medio', 'Patrimonio Andino'),
('Miranda', 'Chacao', 'Ruta del Cacao y Neblina Ávila', 240.00, '09:30', 'medio', 'Ecoturismo y Cacao'),
('Sucre', 'Sucre', 'Ruta del Cacao y Fortaleza Oriental', 210.00, '14:30', 'medio', 'Historia y Gastronomía'),
('Distrito Capital', 'Libertador', 'Mi Paseo por Catedral', 120.00, '10:00', 'bajo', 'Accesible');

INSERT INTO ruta_fija (nombre_estado_origen, nombre_municipio_origen, nombre_ruta, fecha_curaduria, resena_experto) VALUES
('Distrito Capital', 'Libertador', 'Ruta Histórica Libertadora', '2026-10-15',
 'Circuito peatonal curado por cronistas de Caracas que enlaza la Plaza Bolívar, la Casa Natal y el Panteón Nacional con acceso por Metro Capitolio.'),
('Mérida', 'Libertador', 'Ruta Histórica Libertadora', '2026-10-18',
 'Recorrido patrimonial por el casco fundacional merideño destacando la Basílica Menor y la arquitectura republicana.'),
('Miranda', 'Chacao', 'Ruta del Cacao y Neblina Ávila', '2026-10-20',
 'Ascenso en teleférico hasta el Pico Ávila con degustación de cacao de Barlovento y visita al Hotel Humboldt.'),
('Sucre', 'Sucre', 'Ruta del Cacao y Fortaleza Oriental', '2026-10-22',
 'Itinerario cultural cumanés desde las faldas del Castillo San Antonio hasta talleres chocolateros artesanales.');

INSERT INTO ruta_dinamica (
    nombre_estado_origen, nombre_municipio_origen, nombre_ruta,
    pref_transporte, fecha_generacion, cedula_pasaporte_creador
) VALUES
('Distrito Capital', 'Libertador', 'Mi Paseo por Catedral', 'vehiculo adaptado', '2026-11-10 09:45:00', 'V-28451902');

INSERT INTO paso_itinerario (
    nombre_estado_origen, nombre_municipio_origen, nombre_ruta, nro_orden_secuencia,
    tiempo_estancia_min, codigo_via, codigo_terminal,
    nombre_estado_hito, nombre_municipio_hito, nombre_parroquia_hito, nombre_hito
) VALUES
('Distrito Capital', 'Libertador', 'Ruta Histórica Libertadora', 1, 15.00, 'VIA-CCS-03', 'TERM-CCS-CAP', NULL, NULL, NULL, NULL),
('Distrito Capital', 'Libertador', 'Ruta Histórica Libertadora', 2, 45.00, 'VIA-CCS-02', NULL, 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas'),
('Distrito Capital', 'Libertador', 'Ruta Histórica Libertadora', 3, 60.00, 'VIA-CCS-01', NULL, 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador'),
('Distrito Capital', 'Libertador', 'Ruta Histórica Libertadora', 4, 60.00, 'VIA-CCS-01', NULL, 'Distrito Capital', 'Libertador', 'Altagracia', 'Panteón Nacional'),
('Mérida', 'Libertador', 'Ruta Histórica Libertadora', 1, 90.00, 'VIA-MER-01', 'TERM-MER-CEN', 'Mérida', 'Libertador', 'El Sagrario', 'Basílica Menor Inmaculada Concepción de Mérida'),
('Miranda', 'Chacao', 'Ruta del Cacao y Neblina Ávila', 1, 60.00, 'VIA-MIR-01', 'TERM-MIR-AVILA', 'Miranda', 'Chacao', 'Chacao', 'Estación Warairarepano Pico Ávila'),
('Miranda', 'Chacao', 'Ruta del Cacao y Neblina Ávila', 2, 90.00, 'VIA-MIR-01', NULL, 'Miranda', 'Chacao', 'Chacao', 'Mirador Circular Hotel Humboldt'),
('Sucre', 'Sucre', 'Ruta del Cacao y Fortaleza Oriental', 1, 90.00, 'VIA-SUC-01', NULL, 'Sucre', 'Sucre', 'Santa Inés', 'Castillo San Antonio de la Eminencia'),
('Distrito Capital', 'Libertador', 'Mi Paseo por Catedral', 1, 45.00, 'VIA-CCS-03', 'TERM-CCS-CAP', 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas'),
('Distrito Capital', 'Libertador', 'Mi Paseo por Catedral', 2, 60.00, 'VIA-CCS-01', NULL, 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador');

-- 8. Guías Turísticos (HU-03, HU-04, RM-13)
CALL ga_sp_registrar_guia_turistico(
    'RTN-CCS-1042', 'LIC-MINTUR-881', 'GuiaCaracas2026!',
    'Carlos Eduardo', 'Rivas Briceño',
    'Guía Nacional Certificado INATUR Nro. 881', 12, 250.00,
    'Distrito Capital', 'Libertador',
    ARRAY['Historia Colonial', 'Arquitectura Republicana', 'Turismo Accesible'],
    ARRAY['Español', 'Inglés', 'Francés'],
    'Distrito Capital', 'Libertador', 'Ruta Histórica Libertadora',
    'carlos.rivas@guias.ve', '+58-414-2201188', '+58-412-2209900'
);

CALL ga_sp_registrar_guia_turistico(
    'RTN-MIR-2075', 'LIC-MINTUR-914', 'GuiaAvila2026!',
    'Mariana del Valle', 'Quintero Peña',
    'Baqueana Comunitaria Warairarepano - Mintur 914', 8, 220.00,
    'Miranda', 'Chacao',
    ARRAY['Ecoturismo de Montaña', 'Cacao Venezolano', 'Observación de Aves'],
    ARRAY['Español', 'Inglés'],
    'Miranda', 'Chacao', 'Ruta del Cacao y Neblina Ávila',
    'mariana.quintero@guias.ve', '+58-416-3304455', '+58-414-3300011'
);

CALL ga_sp_registrar_guia_turistico(
    'RTN-SUC-3190', 'LIC-MINTUR-502', 'GuiaCumana2026!',
    'Rafael Antonio', 'Salazar Marcano',
    'Cronista y Guía Patrimonial de Cumaná Nro. 502', 15, 190.00,
    'Sucre', 'Sucre',
    ARRAY['Fortificaciones Coloniales', 'Gastronomía Oriental'],
    ARRAY['Español', 'Portugués'],
    'Sucre', 'Sucre', 'Ruta del Cacao y Fortaleza Oriental',
    'rafael.salazar@guias.ve', '+58-424-8807711', '+58-412-8807700'
);

-- 9. Comercios Aliados (HU-05)
CALL ga_sp_registrar_comercio_aliado(
    'J-40123456-7', 'ComercioSanJacinto26!',
    'Chocolatería y Café San Jacinto C.A.', 'Gastronomía y Cacao', 45,
    'PS-DC-2026-0091', '01020111220000123456', 'Lunes a Domingo 08:00-19:00',
    'contacto@cafesanjacinto.ve', '+58-212-5553311', '+58-414-5553312'
);

CALL ga_sp_registrar_comercio_aliado(
    'J-50987654-3', 'ComercioAvila2026!',
    'Posada y Fogón Galipán S.R.L.', 'Gastronomía de Montaña', 60,
    'PS-MIR-2026-0412', '01080222330000654321', 'Miércoles a Domingo 09:00-20:00',
    'reservas@fogongalipan.ve', '+58-212-5554422', '+58-424-5554423'
);

-- 10. Entes Públicos Patrimoniales (HU-06)
CALL ga_sp_registrar_ente_publico(
    'G-20001234-5', 'EnteIpc2026!',
    'Instituto del Patrimonio Cultural de Venezuela', 'nacional',
    'Dra. Beatriz Eugenia Tovar', 'Decreto Nro. 2.145 Gaceta Oficial 41.200',
    'patrimonio@ipc.gob.ve', '+58-212-4821100', '+58-212-4821199'
);

CALL ga_sp_registrar_ente_publico(
    'G-20009876-1', 'EnteCaracas2026!',
    'Fundación para la Cultura y las Artes de Caracas', 'municipal',
    'Lic. Andrés Felipe Zambrano', 'Ordenanza Municipal de Patrimonio 04-2025',
    'enlace@fundarte.gob.ve', '+58-212-5418800', '+58-212-5418899'
);

-- 11. Experiencias Promocionales, Inclusión de Hitos, Visitas, Recorridos, Evaluaciones, Credenciales e Incidencias
INSERT INTO experiencia_promocional (
    titulo_experiencia, fecha_activacion, descripcion_detallada, precio_total, cupo_max_grupo,
    porcentaje_descuento, fecha_vencimiento, codigo_promocional, rif_comercio,
    nro_rtn_guia, cod_licencia_guia, nombre_estado_origen, nombre_municipio_origen, nombre_ruta
) VALUES
('Combo Bolívar y Cacao Mantuanos', '2026-11-01',
 'Recorrido guiado por el Casco Histórico de Caracas con cata de bombones de cacao criollo en Café San Jacinto.',
 850.00, 12, 15.00, '2027-03-31', 'BOLIVAR-CACAO-15', 'J-40123456-7',
 'RTN-CCS-1042', 'LIC-MINTUR-881', 'Distrito Capital', 'Libertador', 'Ruta Histórica Libertadora'),
('Travesía Neblina y Chocolate en el Ávila', '2026-11-10',
 'Visita guiada en la cima del Warairarepano y almuerzo típico de montaña en Posada y Fogón Galipán.',
 1450.00, 8, 10.00, '2027-04-30', 'AVILA-NEBLINA-10', 'J-50987654-3',
 'RTN-MIR-2075', 'LIC-MINTUR-914', 'Miranda', 'Chacao', 'Ruta del Cacao y Neblina Ávila');

INSERT INTO experiencia_incluye_hito (
    titulo_experiencia, fecha_activacion, nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito
) VALUES
('Combo Bolívar y Cacao Mantuanos', '2026-11-01', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador'),
('Combo Bolívar y Cacao Mantuanos', '2026-11-01', 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas'),
('Travesía Neblina y Chocolate en el Ávila', '2026-11-10', 'Miranda', 'Chacao', 'Chacao', 'Estación Warairarepano Pico Ávila');

INSERT INTO visita_hito (
    cedula_pasaporte, nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, fecha_hora_visita
) VALUES
('V-28451902', 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas', '2026-11-12 10:30:00'),
('V-30821466', 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', '2026-11-14 11:00:00'),
('P-FR994821', 'Miranda', 'Chacao', 'Chacao', 'Mirador Circular Hotel Humboldt', '2026-11-18 14:20:00');

INSERT INTO recorrido_realizado (
    cedula_pasaporte, fecha_hora_inicio, fecha_hora_fin, completado,
    nombre_estado_origen, nombre_municipio_origen, nombre_ruta
) VALUES
('V-28451902', '2026-11-12 09:15:00', '2026-11-12 12:10:00', TRUE, 'Distrito Capital', 'Libertador', 'Ruta Histórica Libertadora'),
('P-FR994821', '2026-11-18 10:00:00', '2026-11-18 15:00:00', TRUE, 'Miranda', 'Chacao', 'Ruta del Cacao y Neblina Ávila');

INSERT INTO evaluacion_experiencia (
    codigo_resena, calif_estrellas, indice_seguridad, fecha_emision, opinion_detallada,
    cedula_pasaporte, fecha_hora_inicio_rec,
    nombre_estado_hito, nombre_municipio_hito, nombre_parroquia_hito, nombre_hito
) VALUES
('RES-2026-0001', 5, 5, '2026-11-12 13:00:00',
 'Excelente accesibilidad en el bulevar y muy buena atención en la Casa Natal del Libertador.',
 'V-28451902', '2026-11-12 09:15:00',
 'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas'),
('RES-2026-0002', 5, 4, '2026-11-18 16:30:00',
 'Paisaje inolvidable desde el Mirador del Hotel Humboldt y guía bilingüe muy preparado.',
 'P-FR994821', '2026-11-18 10:00:00',
 'Miranda', 'Chacao', 'Chacao', 'Mirador Circular Hotel Humboldt');

INSERT INTO credencial_acceso (
    codigo_verificacion, fecha_hora_programada, monto_abonado, cantidad_beneficiarios,
    estado_pase, cedula_pasaporte, titulo_experiencia, fecha_activacion
) VALUES
('RVZ-PASS-7741A', '2026-11-12 09:00:00', 722.50, 1, 'canjeado', 'V-28451902', 'Combo Bolívar y Cacao Mantuanos', '2026-11-01'),
('RVZ-PASS-8832B', '2026-11-28 10:00:00', 2610.00, 2, 'emitido', 'P-FR994821', 'Travesía Neblina y Chocolate en el Ávila', '2026-11-10');

INSERT INTO reporte_incidencia (
    fecha_hora_deteccion, fecha_est_resolucion, prorroga_justificada, narrativa_evento,
    estado_reporte, nivel_severidad,
    cedula_pasaporte_reporta, nro_rtn_reporta, cod_licencia_reporta, rif_gub_reporta,
    rif_gub_validador, codigo_via_afectada,
    nombre_estado_hito, nombre_municipio_hito, nombre_parroquia_hito, nombre_hito_afectado
) VALUES
('2026-11-20 08:30:00', '2026-11-27 17:00:00', NULL,
 'Desprendimiento menor de adoquines frente a la esquina de San Jacinto; paso peatonal reducido.',
 'preliminar', 'bajo',
 'V-28451902', NULL, NULL, NULL,
 NULL, 'VIA-CCS-01', NULL, NULL, NULL, NULL),
('2026-11-15 09:00:00', '2026-12-15 18:00:00', 'Prórroga aprobada por trabajos estructurales de drenaje en San José.',
 'Cierre total de Callejón Sur Anauco por sustitución de colector pluvial.',
 'activo', 'medio',
 NULL, NULL, NULL, 'G-20009876-1',
 'G-20009876-1', 'VIA-CCS-04', NULL, NULL, NULL, NULL);

-- 12. Administradores Únicos de Plataforma (1 Admin Patrimonial y 1 Admin de Sistema)
INSERT INTO administrador (
    codigo_usuario, contrasena, nombre_completo, rol_administrativo, correo_contacto, telefono_contacto, estado_cuenta
) VALUES
('ADM-PAT-01', 'PatrimonioVzla2026!', 'Coordinación de Patrimonio Nacional', 'ADMIN_PATRIMONIAL', 'patrimonio.admin@rutasvenezuela.ve', '+58-212-5001001', 'activa'),
('ADM-SYS-01', 'SistemaVzla2026!', 'Supervisión General de Plataforma', 'ADMIN_SISTEMA', 'sistema.admin@rutasvenezuela.ve', '+58-212-5002001', 'activa');

-- ----------------------------------------------------------------------------
-- Fuente: database/07_seeds/ch_10_rutas.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Fixture de demostración. El tramo es ficticio y no aporta topología.
CALL public.ch_sp_guardar_via('DEMO-CCS-SANAGUSTIN', 'Tramo demostrativo de San Agustín',
    'camineria', 'Escalinata de concreto con pasamanos', 12.40, 'habilitada',
    '["a pie"]'::jsonb, true, NULL);

-- ----------------------------------------------------------------------------
-- Fuente: database/07_seeds/ch_12_transporte.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Terminal ficticia para ejercicios de accesibilidad y filtrado. La asociación
-- con la vía de demostración no introduce conectividad entre los puntos.
CALL public.ch_sp_guardar_parada(
    ROW('DEMO-CCS-PARADA','Parada demostrativa Casco Histórico','autobus superficial',18.50,
        'Rampa a nivel y zona de espera señalizada',10.505600,-66.916230,902.20,'06:00','19:30',
        'activa',8,65,true,true,false,false,false,'VIA-CCS-03')::public.parada_transporte,
    '[{"hito":{"estado":"Distrito Capital","municipio":"Libertador","parroquia":"Catedral",
    "nombreHito":"Plaza Bolívar de Caracas"},"distanciaMetros":185}]',true,NULL);

-- ----------------------------------------------------------------------------
-- Fuente: database/07_seeds/ch_30_promocionesincidencias.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
INSERT INTO public.ruta_turistica VALUES
    ('Distrito Capital', 'Libertador', 'Catedral y cacao en San Jacinto', 90, '09:30', 'bajo', 'Cultural');
INSERT INTO public.ruta_fija VALUES
    ('Distrito Capital', 'Libertador', 'Catedral y cacao en San Jacinto', '2026-10-15',
     'Visita peatonal al centro histórico con una cata de cacao de Barlovento.');
INSERT INTO public.paso_itinerario VALUES
    ('Distrito Capital', 'Libertador', 'Catedral y cacao en San Jacinto', 1, 25, 'VIA-CCS-02', NULL,
     'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas'),
    ('Distrito Capital', 'Libertador', 'Catedral y cacao en San Jacinto', 2, 35, 'VIA-CCS-01', NULL,
     'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador');
INSERT INTO public.acompana_ruta (nro_rtn, cod_licencia, nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
VALUES ('RTN-CCS-1042', 'LIC-MINTUR-881', 'Distrito Capital', 'Libertador', 'Catedral y cacao en San Jacinto');
INSERT INTO public.autorizacion_guia_promocion VALUES ('J-40123456-7', 'RTN-CCS-1042', 'LIC-MINTUR-881');

CALL public.ch_sp_guardar_experiencia('COMERCIO_ALIADO', 'J-40123456-7', NULL, true,
    'Cata de Barlovento en San Jacinto', (CURRENT_TIMESTAMP AT TIME ZONE 'America/Caracas')::date - 1,
    (CURRENT_TIMESTAMP AT TIME ZONE 'America/Caracas')::date + 30,
    'Paseo guiado por Catedral y degustación de cacao con el comercio aliado.', 640, 15, 8, ' cacao-san-jacinto ',
    'J-40123456-7', 'RTN-CCS-1042', 'LIC-MINTUR-881', 'Distrito Capital', 'Libertador', 'Catedral y cacao en San Jacinto',
    '[{"estado":"Distrito Capital","municipio":"Libertador","parroquia":"Catedral","nombreHito":"Plaza Bolívar de Caracas"},
      {"estado":"Distrito Capital","municipio":"Libertador","parroquia":"Catedral","nombreHito":"Casa Natal del Libertador"}]');

-- ----------------------------------------------------------------------------
-- Fuente: database/07_seeds/ch_32_incidencias.sql
-- ----------------------------------------------------------------------------
-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CALL public.ch_sp_registrar_incidencia(
    'VISITANTE', 'V-28451902', NULL,
    statement_timestamp() - interval '3 hours', statement_timestamp() + interval '1 day',
    'Adoquines levantados junto al cruce de San Jacinto, frente al bulevar.', 'medio',
    'VIA-CCS-01', NULL, NULL, NULL, NULL, NULL
);
CALL public.ch_sp_registrar_incidencia(
    'GUIA_TURISTICO', 'RTN-CCS-1042', 'LIC-MINTUR-881',
    statement_timestamp() - interval '1 hour', statement_timestamp() + interval '2 days',
    'Cinta de mantenimiento en el acceso lateral a la Casa Natal. El acceso principal sigue abierto.', 'bajo',
    NULL, 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', NULL
);

COMMIT;
