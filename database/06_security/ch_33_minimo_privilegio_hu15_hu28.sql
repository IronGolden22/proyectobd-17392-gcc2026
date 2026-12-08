-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- HU-15 a HU-28. Las cuentas web actúan por las entradas del módulo.
-- Las cuentas técnicas son propias del clúster y una elevación previa requiere revisión del instalador.
DO $$
DECLARE
    rol_incompatible name;
    objeto_propio integer;
BEGIN
    SELECT r.rolname INTO rol_incompatible
    FROM pg_catalog.pg_roles r
    LEFT JOIN pg_catalog.pg_auth_members m ON m.member = r.oid
    WHERE rolname IN ('rvz_app','rvz_auth_owner','rvz_rutas_owner','rvz_ra_owner',
        'rvz_promociones_owner','rvz_incidencias_owner')
    AND (rolcanlogin IS DISTINCT FROM (rolname = 'rvz_app')
        OR rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls
        OR m.member IS NOT NULL)
    ORDER BY rolname
    LIMIT 1;
    IF FOUND THEN
        RAISE EXCEPTION 'El rol técnico % tiene atributos o membresías incompatibles', rol_incompatible;
    END IF;
    SELECT 1 INTO objeto_propio FROM pg_catalog.pg_class c JOIN pg_catalog.pg_roles r ON r.oid = c.relowner
        WHERE r.rolname = 'rvz_app' AND c.relnamespace = 'public'::regnamespace
        UNION ALL
        SELECT 1 FROM pg_catalog.pg_proc p JOIN pg_catalog.pg_roles r ON r.oid = p.proowner
        WHERE r.rolname = 'rvz_app' AND p.pronamespace = 'public'::regnamespace
        UNION ALL
        SELECT 1 FROM pg_catalog.pg_namespace n JOIN pg_catalog.pg_roles r ON r.oid = n.nspowner
        WHERE r.rolname = 'rvz_app' AND n.nspname = 'public'
        UNION ALL
        SELECT 1 FROM pg_catalog.pg_database d JOIN pg_catalog.pg_roles r ON r.oid = d.datdba
        WHERE r.rolname = 'rvz_app' AND d.datname = current_database();
    IF FOUND THEN
        RAISE EXCEPTION 'rvz_app no puede ser propietario de la base ni de los objetos de public';
    END IF;
END;
$$;

REVOKE CREATE ON SCHEMA public FROM rvz_app;

-- Conservar las lecturas patrimoniales de hitos/anclajes, usadas también por HU-14.
REVOKE INSERT, UPDATE, DELETE ON public.ruta_dinamica, public.paso_itinerario FROM rol_visitante;
REVOKE INSERT, UPDATE, DELETE ON public.punto_anclaje_ra FROM rol_admin_patrimonial;

-- La ficha promocional por rutina decide qué ofertas y códigos muestra al actor.
REVOKE SELECT, INSERT, UPDATE, DELETE ON public.experiencia_promocional,
    public.experiencia_incluye_hito FROM rol_visitante, rol_guia_turistico, rol_comercio_aliado;

REVOKE ALL ON public.ruta_turistica, public.ruta_fija, public.ruta_dinamica,
    public.paso_itinerario, public.via, public.modo_recorrido_via,
    public.parada_transporte, public.parada_cercana_hito
    FROM PUBLIC, rvz_app;
REVOKE EXECUTE ON FUNCTION public.ch_fn_parada_disponible_transbordo(text) FROM rvz_app;

-- Las rutinas sustituyen estas filas dependientes mediante DELETE e INSERT.
REVOKE UPDATE ON public.parada_cercana_hito, public.modo_recorrido_via FROM rvz_rutas_owner;
GRANT UPDATE (modos_recorrido) ON public.modo_recorrido_via TO rvz_rutas_owner; -- FOR SHARE
REVOKE UPDATE ON public.experiencia_incluye_hito FROM rvz_promociones_owner;
REVOKE UPDATE ON public.punto_anclaje_ra FROM rvz_ra_owner;
GRANT UPDATE (codigo_recurso_3d,latitud_ra,longitud_ra,altitud_suelo,
    azimut,inclinacion,rotacion,radio_activacion_m,escala_visual)
ON public.punto_anclaje_ra TO rvz_ra_owner;
