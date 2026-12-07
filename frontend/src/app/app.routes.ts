import { Routes } from '@angular/router';

export const routes: Routes = [
  { path: '', pathMatch: 'full', redirectTo: 'inicio' },
  {
    path: 'inicio',
    title: 'Inicio | RutasVenezuela',
    loadComponent: () =>
      import('./features/dashboard/dashboard.component').then((m) => m.DashboardComponent),
  },
  {
    path: 'acceso',
    title: 'Acceso y Registro | RutasVenezuela',
    loadComponent: () =>
      import('./features/acceso/acceso.component').then((m) => m.AccesoComponent),
  },
  {
    path: 'usuarios',
    title: 'Actores y Cuentas | RutasVenezuela',
    loadComponent: () =>
      import('./features/usuarios/usuarios.component').then((m) => m.UsuariosComponent),
  },
  {
    path: 'territorio',
    title: 'Territorio | RutasVenezuela',
    loadComponent: () =>
      import('./features/territorio/territorio.component').then((m) => m.TerritorioComponent),
  },
  {
    path: 'hitos',
    title: 'Hitos 3D y Geodesia | RutasVenezuela',
    loadComponent: () => import('./features/hitos/hitos.component').then((m) => m.HitosComponent),
  },
  { path: '**', redirectTo: 'inicio' },
];
