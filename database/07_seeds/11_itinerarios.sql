-- Actualiza únicamente el paso conocido de la semilla base.
-- Capitolio colinda con VIA-CCS-03 y ese tramo ya admite vehículo adaptado.
UPDATE public.paso_itinerario SET codigo_via = 'VIA-CCS-03'
WHERE (nombre_estado_origen,nombre_municipio_origen,nombre_ruta,nro_orden_secuencia) =
    ('Distrito Capital','Libertador','Mi Paseo por Catedral',1)
  AND codigo_via = 'VIA-CCS-02' AND codigo_terminal = 'TERM-CCS-CAP'
  AND EXISTS (SELECT FROM public.ruta_dinamica d
    WHERE (d.nombre_estado_origen,d.nombre_municipio_origen,d.nombre_ruta) =
        ('Distrito Capital','Libertador','Mi Paseo por Catedral')
        AND d.cedula_pasaporte_creador = 'V-28451902' AND d.pref_transporte = 'vehiculo adaptado');

DO $$
DECLARE r record;
BEGIN
    FOR r IN SELECT nombre_estado_origen,nombre_municipio_origen,nombre_ruta FROM public.ruta_turistica LOOP
        PERFORM public.fn_validar_estructura_ruta(r.nombre_estado_origen,r.nombre_municipio_origen,r.nombre_ruta);
    END LOOP;
END;
$$;
