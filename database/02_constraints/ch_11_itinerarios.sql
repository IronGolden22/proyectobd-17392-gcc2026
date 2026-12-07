-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
ALTER TABLE public.ruta_turistica ADD CONSTRAINT ch_chk_ruta_datos_itinerario CHECK (
    nombre_ruta ~ '[^[:space:]]' AND categoria_tematica ~ '[^[:space:]]'
    AND duracion_estimada <= 999999.99
);
ALTER TABLE public.ruta_fija ADD CONSTRAINT ch_chk_ruta_resena_curaduria CHECK (
    resena_experto ~ '[^[:space:]]' AND isfinite(fecha_curaduria)
);
ALTER TABLE public.ruta_dinamica ADD CONSTRAINT ch_chk_ruta_preferencia_catalogo CHECK (
    pref_transporte IN ('a pie', 'bicicleta', 'transporte publico', 'vehiculo adaptado')
);
ALTER TABLE public.paso_itinerario ADD CONSTRAINT ch_chk_paso_estancia_finita CHECK (
    tiempo_estancia_min <= 9999.99
);
CREATE INDEX ch_ix_ruta_dinamica_creador ON public.ruta_dinamica (cedula_pasaporte_creador);
CREATE INDEX ch_ix_recorrido_ruta_inicio ON public.recorrido_realizado
    (nombre_estado_origen, nombre_municipio_origen, nombre_ruta, fecha_hora_inicio, cedula_pasaporte);
