-- Reconstrucción completa y atómica de Rutas Venezuela.
\set ON_ERROR_STOP on
BEGIN;
\ir 00_drop/00_drop_all.sql
\ir esquema_base.sql
\ir instalar_modulos.sql
\ir 07_seeds/01_datos_prueba_venezuela.sql
\ir 07_seeds/ch_10_rutas.sql
\ir 07_seeds/ch_12_transporte.sql
\ir 07_seeds/ch_30_promocionesincidencias.sql
\ir 07_seeds/ch_32_incidencias.sql
COMMIT;
