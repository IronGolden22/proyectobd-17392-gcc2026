-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
UPDATE public.experiencia_promocional
SET codigo_promocional = upper(btrim(codigo_promocional))
WHERE codigo_promocional IS DISTINCT FROM upper(btrim(codigo_promocional));

ALTER TABLE public.experiencia_promocional
    ADD CONSTRAINT ch_chk_exp_valores_finitos CHECK (
        isfinite(fecha_activacion) AND isfinite(fecha_vencimiento)
        AND precio_total < 'Infinity'::numeric AND porcentaje_descuento < 'Infinity'::numeric
    ),
    ADD CONSTRAINT ch_chk_exp_texto CHECK (btrim(titulo_experiencia) <> '' AND btrim(descripcion_detallada) <> ''),
    ADD CONSTRAINT ch_chk_exp_codigo_normalizado CHECK (
        codigo_promocional <> '' AND codigo_promocional = upper(btrim(codigo_promocional))
    );

CREATE INDEX ch_ix_exp_ruta ON public.experiencia_promocional (nombre_estado_origen, nombre_municipio_origen, nombre_ruta);
CREATE INDEX ch_ix_exp_hito ON public.experiencia_incluye_hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito);
CREATE INDEX ch_ix_paso_ruta_hito_promocion ON public.paso_itinerario (
    nombre_estado_origen, nombre_municipio_origen, nombre_ruta,
    nombre_estado_hito, nombre_municipio_hito, nombre_parroquia_hito, nombre_hito
);
CREATE INDEX ch_ix_exp_comercio ON public.experiencia_promocional (rif_comercio);
CREATE INDEX ch_ix_exp_guia ON public.experiencia_promocional (nro_rtn_guia, cod_licencia_guia);
CREATE INDEX ch_ix_autorizacion_promocion_guia ON public.autorizacion_guia_promocion (nro_rtn, cod_licencia);
