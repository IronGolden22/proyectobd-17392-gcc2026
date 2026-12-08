-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
ALTER TABLE public.punto_anclaje_ra
    ADD CONSTRAINT ch_fk_ra_recurso FOREIGN KEY (codigo_recurso_3d)
        REFERENCES public.recurso_3d_ra (codigo_recurso_3d),
    ADD CONSTRAINT ch_chk_ra_parametros_finitos CHECK (
        altitud_suelo < 'Infinity'::numeric AND altitud_suelo > '-Infinity'::numeric
        AND inclinacion < 'Infinity'::numeric AND inclinacion > '-Infinity'::numeric
        AND rotacion < 'Infinity'::numeric AND rotacion > '-Infinity'::numeric
        AND radio_activacion_m < 'Infinity'::numeric
        AND escala_visual < 'Infinity'::numeric
    );

CREATE INDEX ch_ix_ra_anclaje_recurso ON public.punto_anclaje_ra (codigo_recurso_3d);
