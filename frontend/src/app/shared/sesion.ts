import { HttpClient } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';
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

  iniciar(entrada: InicioSesion) { return this.http.post<Actor>(this.url, entrada); }
  consultar() { return this.http.get<Actor>(this.url); }
  cerrar() { return this.http.delete<void>(this.url); }
}
