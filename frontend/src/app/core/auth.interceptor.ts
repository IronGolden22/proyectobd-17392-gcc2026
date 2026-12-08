import { HttpErrorResponse, HttpInterceptorFn } from '@angular/common/http';
import { inject } from '@angular/core';
import { catchError, throwError } from 'rxjs';
import { SessionService } from './session.service';

export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const session = inject(SessionService);
  const token = session.usuario()?.token;

  const authReq =
    token && !req.url.endsWith('/api/auth/login')
      ? req.clone({
          setHeaders: {
            Authorization: `Bearer ${token}`,
          },
        })
      : req;

  return next(authReq).pipe(
    catchError((err: unknown) => {
      if (
        err instanceof HttpErrorResponse &&
        err.status === 401 &&
        !req.url.endsWith('/api/auth/login') &&
        session.estaAutenticado()
      ) {
        session.cerrarSesion(false);
        session.mostrarNotificacion(
          'error',
          'Tu sesión expiró o dejó de ser válida. Inicia sesión nuevamente.',
        );
      }
      return throwError(() => err);
    }),
  );
};
