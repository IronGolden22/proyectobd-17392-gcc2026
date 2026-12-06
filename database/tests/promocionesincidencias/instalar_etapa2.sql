\set ON_ERROR_STOP on
BEGIN;
\ir ../../03_functions/31_cotizacion_promocional.sql
\ir ../../04_triggers/31_cotizacion_promocional.sql
\ir ../../06_security/31_cotizacion_promocional.sql
COMMIT;
