// Christian Villera · infraestructura común de HU-15 a HU-28.
import { HttpClient } from '@angular/common/http';
import { inject, Injectable, signal } from '@angular/core';
import { catchError, finalize, tap, throwError } from 'rxjs';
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
  private readonly url = apiPrefix + '/sesion';

  private readonly estado = signal<Actor | null>(null);
  private readonly consultada = signal(false);
  readonly actor = this.estado.asReadonly();
  readonly lista = this.consultada.asReadonly();

  iniciar(entrada: InicioSesion) {
    return this.http.post<Actor>(this.url, entrada).pipe(tap(actor => this.estado.set(actor)));
  }

  consultar() {
    return this.http.get<Actor>(this.url).pipe(
      tap(actor => this.estado.set(actor)),
      catchError(error => {
        this.estado.set(null);
        return throwError(() => error);
      }),
      finalize(() => this.consultada.set(true)),
    );
  }

  expirar() { this.estado.set(null); }

  cerrar() {
    return this.http.delete<void>(this.url).pipe(tap(() => this.expirar()));
  }
}
