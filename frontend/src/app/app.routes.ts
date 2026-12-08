import { Routes } from '@angular/router';
import { authGuard, guestOnlyGuard, roleGuard } from './core/auth.guard';
import { rutasViales } from './features/rutas/rutas.routes';
import { raRoutes } from './features/ra/ra.routes';
import { promocionesRoutes } from './features/promocionesincidencias/experiencias';
import { incidenciasRoutes } from './features/promocionesincidencias/incidencias';

export const routes: Routes = [
  { path: '', pathMatch: 'full', redirectTo: 'acceso' },
  {
    path: 'acceso',
    title: 'Inicio de Sesión y Registro de Visitantes | RutasVenezuela',
    canActivate: [guestOnlyGuard],
    loadComponent: () =>
      import('./features/acceso/acceso.component').then((m) => m.AccesoComponent),
  },
  {
    path: 'inicio',
    title: 'Inicio | RutasVenezuela',
    canActivate: [authGuard],
    loadComponent: () =>
      import('./features/dashboard/dashboard.component').then((m) => m.DashboardComponent),
  },
  {
    path: 'usuarios',
    title: 'Mi Perfil y Actores | RutasVenezuela',
    canActivate: [
      roleGuard([
        'VISITANTE',
        'GUIA_TURISTICO',
        'COMERCIO_ALIADO',
        'ENTE_PUBLICO',
        'ADMIN_SISTEMA',
      ]),
    ],
    loadComponent: () =>
      import('./features/usuarios/usuarios.component').then((m) => m.UsuariosComponent),
  },
  {
    path: 'territorio',
    title: 'Territorio | RutasVenezuela',
    canActivate: [authGuard],
    loadComponent: () =>
      import('./features/territorio/territorio.component').then((m) => m.TerritorioComponent),
  },
  {
    path: 'hitos',
    title: 'Hitos 3D y AR | RutasVenezuela',
    canActivate: [authGuard],
    loadComponent: () => import('./features/hitos/hitos.component').then((m) => m.HitosComponent),
  },
  ...rutasViales.map((route) => ({ ...route, canActivate: [authGuard] })),
  { path: 'ra', canActivate: [authGuard], children: raRoutes },
  ...promocionesRoutes.map((route) => ({ ...route, canActivate: [authGuard] })),
  ...incidenciasRoutes.map((route) => ({
    ...route,
    canActivate: [
      roleGuard(['VISITANTE', 'GUIA_TURISTICO', 'ENTE_PUBLICO', 'ADMIN_PATRIMONIAL', 'ADMIN_SISTEMA']),
    ],
  })),
  { path: '**', redirectTo: 'acceso' },
];
