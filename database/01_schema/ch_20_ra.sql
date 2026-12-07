-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CREATE TABLE public.recurso_3d_ra (
    codigo_recurso_3d varchar(80) CONSTRAINT ch_pk_recurso_3d_ra PRIMARY KEY,
    nombre varchar(150) NOT NULL,
    tipo_medio text NOT NULL DEFAULT 'model/obj',
    url text NOT NULL CONSTRAINT ch_uq_recurso_3d_ra_url UNIQUE,
    CONSTRAINT ch_chk_ra_recurso_codigo CHECK (codigo_recurso_3d ~ '^[A-Za-z0-9][A-Za-z0-9_-]*$'),
    CONSTRAINT ch_chk_ra_recurso_nombre CHECK (btrim(nombre) <> ''),
    CONSTRAINT ch_chk_ra_recurso_archivo CHECK (
        tipo_medio = 'model/obj' AND url ~ '^/ra/[a-z0-9][a-z0-9-]*[.]obj$'
    )
);

ALTER TABLE public.punto_anclaje_ra
    ADD COLUMN actualizado_en timestamptz NOT NULL DEFAULT statement_timestamp();
