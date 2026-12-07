// Christian Villera · infraestructura común de HU-15 a HU-28.
import type { ValidatorFn } from '@angular/forms';

const extremos = /^[\u0009-\u000d \u0085\u00a0\u1680\u2000-\u200a\u2028\u2029\u202f\u205f\u3000]+|[\u0009-\u000d \u0085\u00a0\u1680\u2000-\u200a\u2028\u2029\u202f\u205f\u3000]+$/g;

export function recortarClave(valor: string): string {
  return valor.replace(extremos, '');
}

export const nombreClave: ValidatorFn = ({ value }) => {
  const nombre = typeof value === 'string' ? recortarClave(value) : '';
  return !nombre || nombre === '.' || nombre === '..' || /[\p{Cc}/\\]/u.test(nombre)
    ? { nombreClave: true }
    : null;
};
