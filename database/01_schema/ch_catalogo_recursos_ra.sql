-- Christian Villera · Infraestructura y módulos HU-15 a HU-28.
-- Cargar el catálogo antes de instalar su FK, también sobre una base existente.
INSERT INTO public.recurso_3d_ra (codigo_recurso_3d, nombre, url) VALUES
    ('AR-CASA-NATAL-PATIO-01', 'Patio de la Casa Natal', '/ra/casa-natal.obj'),
    ('AR-BOLIVAR-EC-1874', 'Estatua ecuestre de Bolívar', '/ra/estatua-ecuestre.obj'),
    ('AR-CASTILLO-CUMANA-3D', 'Castillo de la Eminencia', '/ra/castillo-cumana.obj')
ON CONFLICT (codigo_recurso_3d) DO NOTHING;
