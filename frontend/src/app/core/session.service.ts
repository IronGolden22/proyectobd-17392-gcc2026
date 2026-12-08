import { Injectable, computed, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { AuthResponse } from './models';

export interface NotificacionBanner {
  tipo: 'success' | 'error' | 'info';
  texto: string;
}

export type RolUsuario =
  | 'VISITANTE'
  | 'GUIA_TURISTICO'
  | 'COMERCIO_ALIADO'
  | 'ENTE_PUBLICO'
  | 'ADMIN_PATRIMONIAL'
  | 'ADMIN_SISTEMA';

const STORAGE_KEY = 'rutasvenezuela_sesion';
const AUTO_DISMISS_MS = 4500;

@Injectable({ providedIn: 'root' })
export class SessionService {
  private readonly router = inject(Router);

  readonly usuario = signal<AuthResponse | null>(this.leerSesionInicial());
  readonly notificacion = signal<NotificacionBanner | null>(null);
  private dismissTimer: ReturnType<typeof setTimeout> | null = null;

  readonly estaAutenticado = computed(() => {
    const u = this.usuario();
    return Boolean(u?.autenticado && u?.token && u?.tipoActor);
  });

  readonly rol = computed<RolUsuario | null>(() => {
    const u = this.usuario();
    if (!u?.autenticado || !u?.token || !u?.tipoActor) return null;
    return u.tipoActor as RolUsuario;
  });

  readonly esVisitante = computed(() => this.rol() === 'VISITANTE');
  readonly esGuia = computed(() => this.rol() === 'GUIA_TURISTICO');
  readonly esComercio = computed(() => this.rol() === 'COMERCIO_ALIADO');
  readonly esEntePublico = computed(() => this.rol() === 'ENTE_PUBLICO');
  readonly esAdminPatrimonial = computed(() => this.rol() === 'ADMIN_PATRIMONIAL');
  readonly esAdminSistema = computed(() => this.rol() === 'ADMIN_SISTEMA');

  readonly puedeVerUsuarios = computed(() => {
    const r = this.rol();
    return r !== null && r !== 'ADMIN_PATRIMONIAL';
  });

  readonly puedeGestionarTerritorio = computed(() => {
    const r = this.rol();
    return r === 'ENTE_PUBLICO' || r === 'ADMIN_PATRIMONIAL' || r === 'ADMIN_SISTEMA';
  });

  readonly puedeEliminarTerritorio = computed(() => {
    const r = this.rol();
    return r === 'ADMIN_PATRIMONIAL' || r === 'ADMIN_SISTEMA';
  });

  readonly puedeGestionarHitos = computed(() => {
    const r = this.rol();
    return r === 'ENTE_PUBLICO' || r === 'ADMIN_PATRIMONIAL' || r === 'ADMIN_SISTEMA';
  });

  readonly puedeGestionarAr = computed(() => {
    const r = this.rol();
    return r === 'ADMIN_PATRIMONIAL' || r === 'ADMIN_SISTEMA';
  });

  readonly puedeEliminarHito = computed(() => {
    const r = this.rol();
    return r === 'ADMIN_PATRIMONIAL' || r === 'ADMIN_SISTEMA';
  });

  readonly puedeModerarCuentas = computed(() => this.rol() === 'ADMIN_SISTEMA');

  readonly puedeAdquirirCredenciales = computed(() => {
    const r = this.rol();
    return r === 'VISITANTE' || r === 'ADMIN_SISTEMA';
  });

  readonly puedeCanjearCredenciales = computed(() => {
    const r = this.rol();
    return r === 'GUIA_TURISTICO' || r === 'COMERCIO_ALIADO' || r === 'ENTE_PUBLICO' || r === 'ADMIN_SISTEMA';
  });

  readonly puedeMarcarVencidas = computed(() => {
    const r = this.rol();
    return r === 'ADMIN_PATRIMONIAL' || r === 'ADMIN_SISTEMA';
  });

  readonly puedeEvaluar = computed(() => {
    const r = this.rol();
    return r === 'VISITANTE' || r === 'ADMIN_SISTEMA';
  });

  readonly puedeModerarEvaluaciones = computed(() => {
    const r = this.rol();
    return r === 'ADMIN_PATRIMONIAL' || r === 'ADMIN_SISTEMA';
  });

  readonly puedeVerReportes = computed(() => {
    const r = this.rol();
    return r === 'ENTE_PUBLICO' || r === 'ADMIN_PATRIMONIAL' || r === 'ADMIN_SISTEMA';
  });

  iniciarSesion(auth: AuthResponse): void {
    this.usuario.set(auth);
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(auth));
    } catch {
      // Ignora entornos sin almacenamiento local disponible
    }
  }

  cerrarSesion(mostrarMensaje = true): void {
    this.usuario.set(null);
    try {
      localStorage.removeItem(STORAGE_KEY);
    } catch {
      // Ignora entornos sin almacenamiento local disponible
    }
    if (mostrarMensaje) {
      this.mostrarNotificacion('info', 'Sesión cerrada correctamente.');
    }
    void this.router.navigate(['/acceso']);
  }

  etiquetaRol(rol: string | null): string {
    switch (rol) {
      case 'VISITANTE':
        return 'Visitante';
      case 'GUIA_TURISTICO':
        return 'Guía Turístico';
      case 'COMERCIO_ALIADO':
        return 'Comercio Aliado';
      case 'ENTE_PUBLICO':
        return 'Ente Público';
      case 'ADMIN_PATRIMONIAL':
        return 'Admin Patrimonial';
      case 'ADMIN_SISTEMA':
        return 'Admin Sistema';
      default:
        return rol ?? '';
    }
  }

  mostrarNotificacion(tipo: 'success' | 'error' | 'info', texto: string): void {
    if (this.dismissTimer !== null) {
      clearTimeout(this.dismissTimer);
      this.dismissTimer = null;
    }
    this.notificacion.set({ tipo, texto });
    if (tipo !== 'error') {
      this.dismissTimer = setTimeout(() => {
        this.notificacion.set(null);
        this.dismissTimer = null;
      }, AUTO_DISMISS_MS);
    }
  }

  limpiarNotificacion(): void {
    if (this.dismissTimer !== null) {
      clearTimeout(this.dismissTimer);
      this.dismissTimer = null;
    }
    this.notificacion.set(null);
  }

  private leerSesionInicial(): AuthResponse | null {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (!raw) return null;
      const parsed = JSON.parse(raw) as AuthResponse;
      return parsed.autenticado && parsed.token && parsed.tipoActor ? parsed : null;
    } catch {
      return null;
    }
  }
}
