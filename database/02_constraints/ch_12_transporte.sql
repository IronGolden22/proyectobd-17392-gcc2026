-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
ALTER TABLE public.parada_transporte ADD CONSTRAINT ch_chk_parada_datos_finitos CHECK (
    codigo_terminal ~ '[^[:space:]]' AND nombre_descriptivo ~ '[^[:space:]]'
    AND nivel_accesibilidad ~ '[^[:space:]]' AND tarifa_basica_bs <= 9999999999.99
    AND frecuencia_paso_min <= 9999.99 AND altitud_parada BETWEEN -999999.99 AND 999999.99
);

ALTER TABLE public.parada_cercana_hito ADD CONSTRAINT ch_chk_parada_cercania_finita
    CHECK (distancia_metros <= 999999.99);

CREATE INDEX ch_ix_parada_via ON public.parada_transporte (codigo_via);
CREATE INDEX ch_ix_parada_cercana_hito_clave ON public.parada_cercana_hito
    (nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito);
