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
