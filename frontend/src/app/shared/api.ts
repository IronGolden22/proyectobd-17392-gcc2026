// Christian Villera · infraestructura común de HU-15 a HU-28.
import { HttpInterceptorFn } from '@angular/common/http';

export interface RutaKey { estadoOrigen: string; municipioOrigen: string; nombreRuta: string; }
export interface HitoKey { estado: string; municipio: string; parroquia: string; nombreHito: string; }
export interface ExperienciaKey { titulo: string; fechaActivacion: string; }
export interface AnclajeKey { hito: HitoKey; codigoRecurso3d: string; }
export interface GuiaKey { nroRtn: string; codLicencia: string; }
export interface Pagina<T> { items: T[]; page: number; size: number; totalElements: number; }
export interface ApiError { code: string; message: string; fieldErrors: Record<string, string>; }

export const apiPrefix = '/api/v1';
const metodosSeguros = new Set(['GET', 'HEAD', 'OPTIONS']);

export const protegerEscrituras: HttpInterceptorFn = (request, next) => {
  if (request.url.startsWith(apiPrefix + '/') && !metodosSeguros.has(request.method)) {
    return next(request.clone({ setHeaders: { 'X-RVZ-Write': '1' } }));
  }
  return next(request);
};
