-- Christian Villera · Pruebas HU-15 a HU-28.
\set ON_ERROR_STOP on
BEGIN;
\ir ../../03_functions/ch_31_cotizacion_promocional.sql
\ir ../../04_triggers/ch_31_cotizacion_promocional.sql
\ir ../../06_security/ch_31_cotizacion_promocional.sql
COMMIT;
