-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on
BEGIN;
\ir ../../02_constraints/ch_32_incidencias.sql
\ir ../../03_functions/ch_32_incidencias.sql
\ir ../../05_procedures/ch_32_incidencias.sql
\ir ../../06_security/ch_32_incidencias.sql
COMMIT;
