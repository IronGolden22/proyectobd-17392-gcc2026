\set ON_ERROR_STOP on
BEGIN;
\ir ../../01_schema/30_promocionesincidencias.sql
\ir ../../02_constraints/30_promocionesincidencias.sql
\ir ../../03_functions/09_claves_textuales.sql
\ir ../../03_functions/30_promocionesincidencias.sql
\ir ../../04_triggers/30_promocionesincidencias.sql
\ir ../../05_procedures/30_promocionesincidencias.sql
\ir ../../06_security/30_promocionesincidencias.sql
\ir ../../07_seeds/30_promocionesincidencias.sql
COMMIT;
