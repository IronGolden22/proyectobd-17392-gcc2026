-- Reconstrucción completa y atómica de Rutas Venezuela.
\set ON_ERROR_STOP on
BEGIN;
\ir 00_drop/00_drop_all.sql
\ir esquema_base.sql
\ir instalar_modulos.sql
\ir 07_seeds/01_datos_prueba_venezuela.sql
\ir 07_seeds/10_rutas.sql
\ir 07_seeds/12_transporte.sql
\ir 07_seeds/30_promocionesincidencias.sql
\ir 07_seeds/32_incidencias.sql
COMMIT;
