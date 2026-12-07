-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Terminal ficticia para ejercicios de accesibilidad y filtrado. La asociación
-- con la vía de demostración no introduce conectividad entre los puntos.
CALL public.ch_sp_guardar_parada(
    ROW('DEMO-CCS-PARADA','Parada demostrativa Casco Histórico','autobus superficial',18.50,
        'Rampa a nivel y zona de espera señalizada',10.505600,-66.916230,902.20,'06:00','19:30',
        'activa',8,65,true,true,false,false,false,'VIA-CCS-03')::public.parada_transporte,
    '[{"hito":{"estado":"Distrito Capital","municipio":"Libertador","parroquia":"Catedral",
    "nombreHito":"Plaza Bolívar de Caracas"},"distanciaMetros":185}]',true,NULL);
