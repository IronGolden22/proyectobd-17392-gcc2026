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

\getenv app_password DB_PASSWORD
\if :{?app_password}
SELECT format('ALTER ROLE rvz_app PASSWORD %L', :'app_password')
WHERE :'app_password' <> ''
\gexec
\endif
