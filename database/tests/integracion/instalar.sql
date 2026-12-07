\set ON_ERROR_STOP on

DO $$
BEGIN
    IF current_database() <> 'rvz_correcciones' OR to_regclass('public.ruta_turistica') IS NOT NULL THEN
        RAISE EXCEPTION 'Crea una base nueva y desechable rvz_correcciones para estas pruebas';
    END IF;
END;
$$;

\ir ../../install_all.sql
\ir ../../02_constraints/10_rutas.sql
\ir ../../02_constraints/11_itinerarios.sql
\ir ../../02_constraints/12_transporte.sql
\ir ../../03_functions/10_rutas.sql
\ir ../../03_functions/11_itinerarios.sql
\ir ../../03_functions/12_transporte.sql
\ir ../../04_triggers/10_rutas.sql
\ir ../../04_triggers/11_itinerarios.sql
\ir ../../04_triggers/12_transporte.sql
\ir ../../05_procedures/10_rutas.sql
\ir ../../05_procedures/11_itinerarios.sql
\ir ../../05_procedures/12_transporte.sql
\ir ../../06_security/10_rutas.sql
\ir ../../06_security/11_itinerarios.sql
\ir ../../06_security/12_transporte.sql
\ir ../../07_seeds/10_rutas.sql
\ir ../../07_seeds/11_itinerarios.sql
\ir ../../07_seeds/12_transporte.sql
\ir ../ra/instalar.sql
\ir ../promocionesincidencias/instalar_etapa1.sql
\ir ../promocionesincidencias/instalar_etapa2.sql
\ir ../promocionesincidencias/instalar_etapa3.sql
