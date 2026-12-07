-- Fixture de demostración. El tramo es ficticio y no aporta topología.
CALL public.sp_guardar_via('DEMO-CCS-SANAGUSTIN', 'Tramo demostrativo de San Agustín',
    'camineria', 'Escalinata de concreto con pasamanos', 12.40, 'habilitada',
    '["a pie"]'::jsonb, true, NULL);
