ALTER TABLE public.via
    ADD CONSTRAINT chk_via_datos_tramo CHECK (
        codigo_via ~ '[^[:space:]]' AND nombre_via ~ '[^[:space:]]'
        AND condicion_terreno ~ '[^[:space:]]'
        AND desnivel_pendiente_3d BETWEEN -9999.99 AND 9999.99
    );
