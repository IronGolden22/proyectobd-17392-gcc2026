-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on
BEGIN;
\ir ../../01_schema/ch_30_promocionesincidencias.sql
\ir ../../02_constraints/ch_30_promocionesincidencias.sql
\ir ../../03_functions/ch_09_claves_textuales.sql
\ir ../../03_functions/ch_30_promocionesincidencias.sql
\ir ../../04_triggers/ch_30_promocionesincidencias.sql
\ir ../../05_procedures/ch_30_promocionesincidencias.sql
\ir ../../06_security/ch_30_promocionesincidencias.sql
\ir ../../07_seeds/ch_30_promocionesincidencias.sql
COMMIT;
