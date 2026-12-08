/**
 * Utilidad de accesibilidad para formularios basada en modern-web-guidance:
 * - Mantiene aria-invalid="false" hasta que :user-invalid o envio falle.
 * - Vincula data-error en aria-describedby solo mientras el campo es invalido.
 * - Enfoca el primer campo invalido al fallar el submit.
 */
export function sincronizarValidacionFormulario(form: HTMLFormElement): boolean {
  const controls = Array.from(
    form.querySelectorAll<HTMLInputElement | HTMLSelectElement | HTMLTextAreaElement>(
      'input, select, textarea',
    ),
  );
  let firstInvalid: HTMLElement | null = null;
  let allValid = true;

  for (const el of controls) {
    const valid = el.checkValidity();
    el.setAttribute('aria-invalid', valid ? 'false' : 'true');
    el.classList.toggle('user-invalid-fallback', !valid);
    vincularErrorDescribedBy(el, !valid);
    if (!valid) {
      allValid = false;
      if (!firstInvalid) {
        firstInvalid = el;
      }
    }
  }

  if (!allValid && firstInvalid) {
    firstInvalid.focus();
  }
  return allValid;
}

export function actualizarCampoAlSalir(target: EventTarget | null): void {
  if (
    !(target instanceof HTMLInputElement) &&
    !(target instanceof HTMLSelectElement) &&
    !(target instanceof HTMLTextAreaElement)
  ) {
    return;
  }
  const invalid = target.matches(':user-invalid') || !target.validity.valid;
  target.setAttribute('aria-invalid', invalid ? 'true' : 'false');
  target.classList.toggle('user-invalid-fallback', invalid);
  vincularErrorDescribedBy(target, invalid);
}

export function limpiarErrorAlEscribir(target: EventTarget | null): void {
  if (
    !(target instanceof HTMLInputElement) &&
    !(target instanceof HTMLSelectElement) &&
    !(target instanceof HTMLTextAreaElement)
  ) {
    return;
  }
  if (target.validity.valid) {
    target.setAttribute('aria-invalid', 'false');
    target.classList.remove('user-invalid-fallback');
    vincularErrorDescribedBy(target, false);
  }
}

function vincularErrorDescribedBy(el: HTMLElement, shown: boolean): void {
  const errorId = el.dataset['error'];
  if (!errorId) return;
  const ids = (el.getAttribute('aria-describedby') || '')
    .split(/\s+/)
    .filter((id) => id && id !== errorId);
  if (shown) {
    ids.push(errorId);
  }
  if (ids.length > 0) {
    el.setAttribute('aria-describedby', ids.join(' '));
  } else {
    el.removeAttribute('aria-describedby');
  }
}
