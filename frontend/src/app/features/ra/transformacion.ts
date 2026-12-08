// Christian Villera · HU-22 a HU-24.
export type Vertice = [number, number, number];

export interface TransformacionModelo {
  azimut: number;
  inclinacion: number;
  rotacion: number;
  escalaVisual: number;
}

export function orientar(vertices: Vertice[], transformacion: TransformacionModelo): Vertice[] {
  const radianes = Math.PI / 180;
  const azimut = transformacion.azimut * radianes;
  const inclinacion = transformacion.inclinacion * radianes;
  const rotacion = transformacion.rotacion * radianes;
  const [ca, ci, cr] = [azimut, inclinacion, rotacion].map(Math.cos);
  const [sa, si, sr] = [azimut, inclinacion, rotacion].map(Math.sin);
  const escala = transformacion.escalaVisual;

  // Ejes locales: +X derecha, +Y arriba, +Z avance. Al final, +Z apunta al norte con azimut cero.
  return vertices.map(([x, y, z]) => {
    const lateral = x * cr + y * sr;
    const vertical = -x * sr + y * cr;
    const arriba = vertical * ci + z * si;
    const frente = z * ci - vertical * si;
    return [escala * (lateral * ca + frente * sa), escala * arriba, escala * (frente * ca - lateral * sa)];
  });
}
