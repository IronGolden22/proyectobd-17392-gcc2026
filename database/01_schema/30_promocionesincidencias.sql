-- Delegación explícita del comercio al guía. Solo se administra con el rol instalador.
CREATE TABLE public.autorizacion_guia_promocion (
    rif_comercio varchar(20) REFERENCES public.comercio_aliado(rif) ON UPDATE CASCADE ON DELETE CASCADE,
    nro_rtn varchar(30),
    cod_licencia varchar(30),
    PRIMARY KEY (rif_comercio, nro_rtn, cod_licencia),
    CONSTRAINT fk_autorizacion_promocion_guia FOREIGN KEY (nro_rtn, cod_licencia)
        REFERENCES public.guia_turistico(nro_rtn, cod_licencia) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Una fila bloquea escrituras cruzadas incluso con snapshots de REPEATABLE READ.
CREATE TABLE public.control_integridad_promocion (
    id boolean PRIMARY KEY CHECK (id),
    turno boolean NOT NULL
);
INSERT INTO public.control_integridad_promocion VALUES (true, false);
