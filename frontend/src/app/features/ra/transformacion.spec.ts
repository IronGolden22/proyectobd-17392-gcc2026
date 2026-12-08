// Christian Villera · HU-22 a HU-24.
import { describe, expect, it } from 'vitest';
import { orientar } from './transformacion';

const base = { azimut: 0, inclinacion: 0, rotacion: 0, escalaVisual: 1 };

describe('Transformación del recurso de RA', () => {
  it('orienta el avance al este con azimut de 90°', () => {
    const [[x, y, z]] = orientar([[0, 0, 1]], { ...base, azimut: 90 });
    expect(x).toBeCloseTo(1);
    expect(y).toBeCloseTo(0);
    expect(z).toBeCloseTo(0);
  });

  it('eleva el avance con inclinación positiva', () => {
    const [[x, y, z]] = orientar([[0, 0, 1]], { ...base, inclinacion: 90 });
    expect(x).toBeCloseTo(0);
    expect(y).toBeCloseTo(1);
    expect(z).toBeCloseTo(0);
  });

  it('gira alrededor del eje de avance y conserva la escala uniforme', () => {
    const [[x, y, z]] = orientar([[1, 0, 0]], { ...base, rotacion: 90, escalaVisual: 2 });
    expect(x).toBeCloseTo(0);
    expect(y).toBeCloseTo(-2);
    expect(z).toBeCloseTo(0);
  });
});
