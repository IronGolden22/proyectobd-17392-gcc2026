import { HttpClient } from '@angular/common/http';
import { computed, inject, Injectable } from '@angular/core';
import { of, tap } from 'rxjs';
import { SessionService } from '../core/session.service';
import { apiPrefix } from './api';

export interface Actor {
  tipo: 'VISITANTE' | 'GUIA_TURISTICO' | 'COMERCIO_ALIADO' | 'ENTE_PUBLICO';
  identificador: string;
  codigoLicencia: string | null;
  nombreMostrar: string;
  permisos: ('ADMIN_PATRIMONIAL' | 'OPERADOR_TRANSPORTE')[];
}

export interface InicioSesion {
  identificador: string;
  contrasena: string;
  codigoLicencia?: string;
}

@Injectable({ providedIn: 'root' })
export class Sesion {
  private readonly http = inject(HttpClient);
  private readonly session = inject(SessionService);
  private readonly url = apiPrefix + '/sesion';

  readonly actor = computed<Actor | null>(() => {
    const u = this.session.usuario();
    if (!u?.autenticado || !u?.token || !u?.tipoActor) {
      return null;
    }

    const identificador = u.identificador.trim().toUpperCase();
    const codigoLicencia = u.codLicencia ? u.codLicencia.trim().toUpperCase() : null;
    const nombreMostrar = u.nombreMostrar ?? identificador;

    switch (u.tipoActor) {
      case 'VISITANTE':
        return {
          tipo: 'VISITANTE',
          identificador,
          codigoLicencia: null,
          nombreMostrar,
          permisos: [],
        };
      case 'GUIA_TURISTICO':
        return {
          tipo: 'GUIA_TURISTICO',
          identificador,
          codigoLicencia,
          nombreMostrar,
          permisos: [],
        };
      case 'COMERCIO_ALIADO':
        return {
          tipo: 'COMERCIO_ALIADO',
          identificador,
          codigoLicencia: null,
          nombreMostrar,
          permisos: [],
        };
      case 'ENTE_PUBLICO':
      case 'ADMIN_PATRIMONIAL':
      case 'ADMIN_SISTEMA':
        return {
          tipo: 'ENTE_PUBLICO',
          identificador,
          codigoLicencia: null,
          nombreMostrar,
          permisos: ['ADMIN_PATRIMONIAL', 'OPERADOR_TRANSPORTE'],
        };
      default:
        return null;
    }
  });

  readonly lista = computed(() => true);

  iniciar(entrada: InicioSesion) {
    return this.http.post<Actor>(this.url, entrada);
  }

  consultar() {
    return of(this.actor());
  }

  expirar(): void {
    this.session.cerrarSesion(false);
  }

  cerrar() {
    return of(void 0).pipe(tap(() => this.session.cerrarSesion(true)));
  }
}
