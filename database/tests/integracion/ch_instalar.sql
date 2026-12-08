-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on

DO $$
BEGIN
    IF current_database() <> 'rvz_correcciones' OR to_regclass('public.ruta_turistica') IS NOT NULL THEN
        RAISE EXCEPTION 'Crea una base nueva y desechable rvz_correcciones para estas pruebas';
    END IF;
END;
$$;

\ir ../../install_all.sql
