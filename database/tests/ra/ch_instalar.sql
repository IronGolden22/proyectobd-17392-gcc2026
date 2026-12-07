-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on
BEGIN;
\ir ../../01_schema/ch_20_ra.sql
\ir ../../01_schema/ch_catalogo_recursos_ra.sql
\ir ../../02_constraints/ch_20_ra.sql
\ir ../../03_functions/ch_20_ra.sql
\ir ../../03_functions/ch_21_ra_cercanos.sql
\ir ../../04_triggers/ch_20_ra.sql
\ir ../../05_procedures/ch_20_ra.sql
\ir ../../06_security/ch_20_ra.sql
\ir ../../06_security/ch_21_ra_cercanos.sql
COMMIT;
