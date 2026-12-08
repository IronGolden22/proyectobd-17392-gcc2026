-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- White_Space de Unicode. No modifica los espacios interiores ni la capitalización.
CREATE OR REPLACE FUNCTION public.ch_fn_recortar_clave(p_valor text)
RETURNS text LANGUAGE sql IMMUTABLE STRICT SET search_path = pg_catalog AS $$
    SELECT btrim(p_valor,
        U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000')
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_clave_visible(p_valor text)
RETURNS boolean LANGUAGE sql IMMUTABLE STRICT SET search_path = pg_catalog AS $$
    SELECT p_valor <> '' AND p_valor COLLATE "C" !~ U&'[\0001-\001F\007F-\009F]'
$$;

CREATE OR REPLACE FUNCTION public.ch_fn_clave_de_ruta_http(p_valor text)
RETURNS boolean LANGUAGE sql IMMUTABLE STRICT SET search_path = pg_catalog AS $$
    SELECT public.ch_fn_clave_visible(p_valor)
        AND p_valor NOT IN ('.','..')
        AND strpos(p_valor, '/') = 0 AND strpos(p_valor, chr(92)) = 0
$$;

-- Funciones puras, usadas también durante la verificación de CHECK en DML directo.
GRANT EXECUTE ON FUNCTION public.ch_fn_recortar_clave(text), public.ch_fn_clave_visible(text),
    public.ch_fn_clave_de_ruta_http(text) TO PUBLIC;
