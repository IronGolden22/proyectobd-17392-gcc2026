-- La validación es deliberadamente inmediata: una migración con claves legadas
-- incompatibles se revierte completa para permitir conciliarlas sin fusionar filas.
ALTER TABLE public.ruta_turistica DROP CONSTRAINT IF EXISTS chk_ruta_nombre_canonico;
ALTER TABLE public.ruta_turistica ADD CONSTRAINT chk_ruta_nombre_canonico CHECK (
    nombre_ruta = public.fn_recortar_clave(nombre_ruta)
    AND public.fn_clave_de_ruta_http(nombre_ruta)
);
ALTER TABLE public.experiencia_promocional DROP CONSTRAINT IF EXISTS chk_exp_titulo_canonico;
ALTER TABLE public.experiencia_promocional ADD CONSTRAINT chk_exp_titulo_canonico CHECK (
    titulo_experiencia = public.fn_recortar_clave(titulo_experiencia)
    AND public.fn_clave_de_ruta_http(titulo_experiencia)
);
ALTER TABLE public.experiencia_promocional DROP CONSTRAINT IF EXISTS chk_exp_codigo_visible;
ALTER TABLE public.experiencia_promocional ADD CONSTRAINT chk_exp_codigo_visible CHECK (
    codigo_promocional = public.fn_recortar_clave(codigo_promocional)
    AND public.fn_clave_visible(codigo_promocional)
);
ALTER TABLE public.via DROP CONSTRAINT IF EXISTS chk_via_codigo_api;
ALTER TABLE public.via ADD CONSTRAINT chk_via_codigo_api CHECK (
    codigo_via COLLATE "C" ~ '^[A-Za-z0-9_.-]{1,50}$' AND codigo_via NOT IN ('.','..')
);
ALTER TABLE public.parada_transporte DROP CONSTRAINT IF EXISTS chk_parada_codigo_api;
ALTER TABLE public.parada_transporte ADD CONSTRAINT chk_parada_codigo_api CHECK (
    codigo_terminal COLLATE "C" ~ '^[A-Za-z0-9][A-Za-z0-9_.-]{0,49}$'
);
