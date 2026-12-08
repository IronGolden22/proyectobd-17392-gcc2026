/**
 * Utilidad de navegación por teclado para listas de pestañas WAI-ARIA APG.
 * Soporta ArrowLeft, ArrowRight, Home y End moviendo foco y activando la pestaña destino.
 */
export function manejarTecladoTabs<T extends string>(
  event: KeyboardEvent,
  orden: readonly T[],
  actual: T,
  seleccionar: (siguiente: T) => void,
  idsPorTab: Record<T, string>,
): void {
  const idx = orden.indexOf(actual);
  if (idx < 0) return;

  let nextIdx = -1;
  switch (event.key) {
    case 'ArrowRight':
      nextIdx = (idx + 1) % orden.length;
      break;
    case 'ArrowLeft':
      nextIdx = (idx - 1 + orden.length) % orden.length;
      break;
    case 'Home':
      nextIdx = 0;
      break;
    case 'End':
      nextIdx = orden.length - 1;
      break;
    default:
      return;
  }

  event.preventDefault();
  const destino = orden[nextIdx];
  seleccionar(destino);
  const el = document.getElementById(idsPorTab[destino]);
  el?.focus();
}
