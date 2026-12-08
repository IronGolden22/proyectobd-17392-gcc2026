import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { RolUsuario, SessionService } from './session.service';

export const authGuard: CanActivateFn = () => {
  const session = inject(SessionService);
  const router = inject(Router);
  if (session.estaAutenticado()) {
    return true;
  }
  return router.createUrlTree(['/acceso']);
};

export const guestOnlyGuard: CanActivateFn = () => {
  const session = inject(SessionService);
  const router = inject(Router);
  if (!session.estaAutenticado()) {
    return true;
  }
  return router.createUrlTree(['/inicio']);
};

export const roleGuard =
  (allowed: readonly RolUsuario[]): CanActivateFn =>
  () => {
    const session = inject(SessionService);
    const router = inject(Router);
    if (!session.estaAutenticado()) {
      return router.createUrlTree(['/acceso']);
    }
    const rol = session.rol();
    if (rol && allowed.includes(rol)) {
      return true;
    }
    return router.createUrlTree(['/inicio']);
  };
