CREATE VIEW public.v_ra_anclajes AS
SELECT a.nombre_estado AS estado, a.nombre_municipio AS municipio,
       a.nombre_parroquia AS parroquia, a.nombre_hito AS "nombreHito",
       a.codigo_recurso_3d AS "codigoRecurso3d",
       a.latitud_ra AS latitud, a.longitud_ra AS longitud, a.altitud_suelo AS "altitudSueloM",
       a.azimut, a.inclinacion, a.rotacion, a.radio_activacion_m AS "radioActivacionM",
       a.escala_visual AS "escalaVisual", a.actualizado_en AS "actualizadoEn",
       r.nombre AS "nombreRecurso", r.tipo_medio AS "tipoMedio", r.url
FROM public.punto_anclaje_ra a
JOIN public.recurso_3d_ra r USING (codigo_recurso_3d);

CREATE VIEW public.v_ra_hitos AS
SELECT nombre_estado AS estado, nombre_municipio AS municipio, nombre_parroquia AS parroquia,
       nombre_hito AS "nombreHito"
FROM public.hito;

CREATE VIEW public.v_ra_recursos AS
SELECT codigo_recurso_3d AS "codigoRecurso3d", nombre AS "nombreRecurso", tipo_medio AS "tipoMedio", url
FROM public.recurso_3d_ra;

CREATE FUNCTION public.fn_ra_listar(
    p_lista text, p_page integer, p_size integer, p_q text, p_campo text, p_sentido text,
    p_estado text, p_municipio text, p_parroquia text, p_hito text
) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_clave text;
    v_campos text[];
    v_busqueda text;
    v_filtro text := '';
    v_resultado jsonb;
BEGIN
    CASE p_lista
        WHEN 'anclajes' THEN
            v_clave := 'estado, municipio, parroquia, "nombreHito", "codigoRecurso3d"';
            v_campos := ARRAY['estado','municipio','parroquia','nombreHito','codigoRecurso3d',
                'nombreRecurso','latitud','longitud','altitudSueloM','azimut','inclinacion',
                'rotacion','radioActivacionM','escalaVisual','actualizadoEn'];
            v_busqueda := v_clave || ', "nombreRecurso"';
            v_filtro := 'AND ($4 IS NULL OR (estado, municipio, parroquia, "nombreHito") = ($4,$5,$6,$7))';
        WHEN 'hitos' THEN
            v_clave := 'estado, municipio, parroquia, "nombreHito"';
            v_campos := ARRAY['estado','municipio','parroquia','nombreHito'];
            v_busqueda := v_clave;
        WHEN 'recursos' THEN
            v_clave := '"codigoRecurso3d"';
            v_campos := ARRAY['codigoRecurso3d','nombreRecurso','tipoMedio','url'];
            v_busqueda := v_clave || ', "nombreRecurso"';
        ELSE RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Listado desconocido';
    END CASE;
    IF p_page IS NULL OR p_page < 0 OR p_size IS NULL OR p_size NOT BETWEEN 1 AND 100
        OR p_campo IS NULL OR NOT (p_campo = ANY(v_campos))
        OR p_sentido IS NULL OR p_sentido NOT IN ('asc', 'desc')
        OR num_nonnulls(p_estado, p_municipio, p_parroquia, p_hito) NOT IN (0, 4) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Parámetros de listado inválidos';
    END IF;

    EXECUTE format($consulta$
        WITH filtrados AS (
            SELECT * FROM public.%I
            WHERE strpos(lower(concat_ws(' ', %s)), lower(coalesce($1, ''))) > 0 %s
        ), pagina AS (
            SELECT *, row_number() OVER (ORDER BY %I %s, %s) AS posicion FROM filtrados
            ORDER BY posicion LIMIT $2 OFFSET $3
        )
        SELECT jsonb_build_object(
            'items', coalesce((SELECT jsonb_agg(to_jsonb(p) - 'posicion' ORDER BY posicion) FROM pagina p), '[]'),
            'totalElements', (SELECT count(*) FROM filtrados))
        $consulta$, 'v_ra_' || p_lista, v_busqueda, v_filtro, p_campo, p_sentido, v_clave)
    INTO v_resultado USING p_q, p_size, p_page::bigint * p_size, p_estado, p_municipio, p_parroquia, p_hito;
    RETURN v_resultado || jsonb_build_object('page', p_page, 'size', p_size);
END;
$$;

CREATE FUNCTION public.fn_ra_detalle(text, text, text, text, text)
RETURNS SETOF public.v_ra_anclajes
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
    SELECT * FROM public.v_ra_anclajes
    WHERE (estado, municipio, parroquia, "nombreHito", "codigoRecurso3d") = ($1,$2,$3,$4,$5);
$$;
