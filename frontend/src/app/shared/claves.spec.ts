// Christian Villera · infraestructura común de HU-15 a HU-28.
import { FormControl } from '@angular/forms';
import { nombreClave, recortarClave } from './claves';

describe('Claves visibles', () => {
  it('recorta solo el exterior sin alterar la escritura interna', () => {
    expect(recortarClave('\t\u00a0 Ruta  Mixta \r')).toBe('Ruta  Mixta');
    expect(nombreClave(new FormControl(' Ruta Mixta\t'))).toBeNull();
  });

  it('rechaza controles internos, claves vacías y segmentos ambiguos', () => {
    for (const clave of ['Ruta\tmixta', '\t\u00a0', 'Ruta/mixta', 'Ruta\\mixta', '..']) {
      expect(nombreClave(new FormControl(clave))).toEqual({ nombreClave: true });
    }
  });
});
