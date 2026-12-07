-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
ALTER TABLE public.reporte_incidencia
    ADD CONSTRAINT ch_chk_incidencia_narrativa CHECK (narrativa_evento ~ '[^[:space:]]'),
    ADD CONSTRAINT ch_chk_incidencia_fechas_finitas CHECK (
        isfinite(fecha_hora_deteccion) AND isfinite(fecha_est_resolucion)
    ),
    ADD CONSTRAINT ch_chk_incidencia_preliminar_sin_validador CHECK (
        estado_reporte <> 'preliminar' OR rif_gub_validador IS NULL
    ),
    DROP CONSTRAINT fk_incidencia_visitante,
    DROP CONSTRAINT fk_incidencia_guia,
    DROP CONSTRAINT fk_incidencia_ente_reporta,
    DROP CONSTRAINT fk_incidencia_ente_validador,
    DROP CONSTRAINT fk_incidencia_via,
    DROP CONSTRAINT fk_incidencia_hito,
    ADD CONSTRAINT fk_incidencia_visitante FOREIGN KEY (cedula_pasaporte_reporta)
        REFERENCES public.visitante (cedula_pasaporte) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_guia FOREIGN KEY (nro_rtn_reporta, cod_licencia_reporta)
        REFERENCES public.guia_turistico (nro_rtn, cod_licencia) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_ente_reporta FOREIGN KEY (rif_gub_reporta)
        REFERENCES public.ente_publico (rif_gubernamental) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_ente_validador FOREIGN KEY (rif_gub_validador)
        REFERENCES public.ente_publico (rif_gubernamental) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_via FOREIGN KEY (codigo_via_afectada)
        REFERENCES public.via (codigo_via) ON DELETE RESTRICT ON UPDATE CASCADE,
    ADD CONSTRAINT fk_incidencia_hito FOREIGN KEY (nombre_estado_hito, nombre_municipio_hito,
        nombre_parroquia_hito, nombre_hito_afectado)
        REFERENCES public.hito (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito)
        MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

CREATE INDEX ch_ix_incidencia_visitante ON public.reporte_incidencia (cedula_pasaporte_reporta, fecha_hora_deteccion, nro_reporte)
    WHERE cedula_pasaporte_reporta IS NOT NULL;
CREATE INDEX ch_ix_incidencia_guia ON public.reporte_incidencia (nro_rtn_reporta, cod_licencia_reporta, fecha_hora_deteccion, nro_reporte)
    WHERE nro_rtn_reporta IS NOT NULL;
CREATE INDEX ch_ix_incidencia_ente_reporta ON public.reporte_incidencia (rif_gub_reporta) WHERE rif_gub_reporta IS NOT NULL;
CREATE INDEX ch_ix_incidencia_ente_validador ON public.reporte_incidencia (rif_gub_validador) WHERE rif_gub_validador IS NOT NULL;
CREATE INDEX ch_ix_incidencia_via ON public.reporte_incidencia (codigo_via_afectada) WHERE codigo_via_afectada IS NOT NULL;
CREATE INDEX ch_ix_incidencia_hito ON public.reporte_incidencia
    (nombre_estado_hito, nombre_municipio_hito, nombre_parroquia_hito, nombre_hito_afectado)
    WHERE nombre_estado_hito IS NOT NULL;
