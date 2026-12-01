import { Injectable, signal } from '@angular/core';
import { AuthResponse } from './models';

export interface NotificacionBanner {
  tipo: 'success' | 'error' | 'info';
  texto: string;
}

const STORAGE_KEY = 'rutasvenezuela_sesion';

@Injectable({ providedIn: 'root' })
export class SessionService {
  readonly usuario = signal<AuthResponse | null>(this.leerSesionInicial());
  readonly notificacion = signal<NotificacionBanner | null>(null);

  iniciarSesion(auth: AuthResponse): void {
    this.usuario.set(auth);
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(auth));
    } catch {
      // Ignora entornos sin almacenamiento local disponible
    }
  }

  cerrarSesion(): void {
    this.usuario.set(null);
    try {
      localStorage.removeItem(STORAGE_KEY);
    } catch {
      // Ignora entornos sin almacenamiento local disponible
    }
    this.mostrarNotificacion('info', 'Sesión cerrada correctamente.');
  }

  mostrarNotificacion(tipo: 'success' | 'error' | 'info', texto: string): void {
    this.notificacion.set({ tipo, texto });
  }

  limpiarNotificacion(): void {
    this.notificacion.set(null);
  }

  private leerSesionInicial(): AuthResponse | null {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (!raw) return null;
      const parsed = JSON.parse(raw) as AuthResponse;
      return parsed.autenticado ? parsed : null;
    } catch {
      return null;
    }
  }
}
