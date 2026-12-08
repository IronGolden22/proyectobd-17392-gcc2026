-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Fixture de demostración. El tramo es ficticio y no aporta topología.
CALL public.ch_sp_guardar_via('DEMO-CCS-SANAGUSTIN', 'Tramo demostrativo de San Agustín',
    'camineria', 'Escalinata de concreto con pasamanos', 12.40, 'habilitada',
    '["a pie"]'::jsonb, true, NULL);
