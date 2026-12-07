\set ON_ERROR_STOP on
BEGIN;
\ir ../../01_schema/20_ra.sql
\ir ../../01_schema/catalogo_recursos_ra.sql
\ir ../../02_constraints/20_ra.sql
\ir ../../03_functions/20_ra.sql
\ir ../../03_functions/21_ra_cercanos.sql
\ir ../../04_triggers/20_ra.sql
\ir ../../05_procedures/20_ra.sql
\ir ../../06_security/20_ra.sql
\ir ../../06_security/21_ra_cercanos.sql
COMMIT;
