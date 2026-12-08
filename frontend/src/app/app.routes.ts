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
  {
    path: 'credenciales',
    title: 'Credenciales Digitales | RutasVenezuela',
    canActivate: [authGuard],
    loadComponent: () =>
      import('./features/operacion/credenciales.component').then((m) => m.CredencialesComponent),
  },
  {
    path: 'evaluaciones',
    title: 'Evaluaciones y Moderación | RutasVenezuela',
    canActivate: [authGuard],
    loadComponent: () =>
      import('./features/operacion/evaluaciones.component').then((m) => m.EvaluacionesComponent),
  },
  {
    path: 'reportes',
    title: 'Reportes de Gestión | RutasVenezuela',
    canActivate: [roleGuard(['ENTE_PUBLICO', 'ADMIN_PATRIMONIAL', 'ADMIN_SISTEMA'])],
    loadComponent: () =>
      import('./features/operacion/reportes.component').then((m) => m.ReportesComponent),
  },
  { path: '**', redirectTo: 'acceso' },
];
