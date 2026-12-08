-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
INSERT INTO public.ruta_turistica VALUES
    ('Distrito Capital', 'Libertador', 'Catedral y cacao en San Jacinto', 90, '09:30', 'bajo', 'Cultural');
INSERT INTO public.ruta_fija VALUES
    ('Distrito Capital', 'Libertador', 'Catedral y cacao en San Jacinto', '2026-10-15',
     'Visita peatonal al centro histórico con una cata de cacao de Barlovento.');
INSERT INTO public.paso_itinerario VALUES
    ('Distrito Capital', 'Libertador', 'Catedral y cacao en San Jacinto', 1, 25, 'VIA-CCS-02', NULL,
     'Distrito Capital', 'Libertador', 'Catedral', 'Plaza Bolívar de Caracas'),
    ('Distrito Capital', 'Libertador', 'Catedral y cacao en San Jacinto', 2, 35, 'VIA-CCS-01', NULL,
     'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador');
INSERT INTO public.acompana_ruta (nro_rtn, cod_licencia, nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
VALUES ('RTN-CCS-1042', 'LIC-MINTUR-881', 'Distrito Capital', 'Libertador', 'Catedral y cacao en San Jacinto');
INSERT INTO public.autorizacion_guia_promocion VALUES ('J-40123456-7', 'RTN-CCS-1042', 'LIC-MINTUR-881');

CALL public.ch_sp_guardar_experiencia('COMERCIO_ALIADO', 'J-40123456-7', NULL, true,
    'Cata de Barlovento en San Jacinto', (CURRENT_TIMESTAMP AT TIME ZONE 'America/Caracas')::date - 1,
    (CURRENT_TIMESTAMP AT TIME ZONE 'America/Caracas')::date + 30,
    'Paseo guiado por Catedral y degustación de cacao con el comercio aliado.', 640, 15, 8, ' cacao-san-jacinto ',
    'J-40123456-7', 'RTN-CCS-1042', 'LIC-MINTUR-881', 'Distrito Capital', 'Libertador', 'Catedral y cacao en San Jacinto',
    '[{"estado":"Distrito Capital","municipio":"Libertador","parroquia":"Catedral","nombreHito":"Plaza Bolívar de Caracas"},
      {"estado":"Distrito Capital","municipio":"Libertador","parroquia":"Catedral","nombreHito":"Casa Natal del Libertador"}]');
