-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
CALL public.ch_sp_registrar_incidencia(
    'VISITANTE', 'V-28451902', NULL,
    statement_timestamp() - interval '3 hours', statement_timestamp() + interval '1 day',
    'Adoquines levantados junto al cruce de San Jacinto, frente al bulevar.', 'medio',
    'VIA-CCS-01', NULL, NULL, NULL, NULL, NULL
);
CALL public.ch_sp_registrar_incidencia(
    'GUIA_TURISTICO', 'RTN-CCS-1042', 'LIC-MINTUR-881',
    statement_timestamp() - interval '1 hour', statement_timestamp() + interval '2 days',
    'Cinta de mantenimiento en el acceso lateral a la Casa Natal. El acceso principal sigue abierto.', 'bajo',
    NULL, 'Distrito Capital', 'Libertador', 'Catedral', 'Casa Natal del Libertador', NULL
);
