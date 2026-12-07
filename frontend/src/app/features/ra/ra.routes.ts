// Christian Villera · HU-22 a HU-24.
import { Routes } from '@angular/router';

export const raRoutes: Routes = [
  { path: 'visor', loadComponent: () => import('./visor').then(m => m.Visor) },
  { path: '', loadComponent: () => import('./anclajes').then(m => m.Anclajes) },
];
