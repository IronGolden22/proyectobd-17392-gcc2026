import { Routes } from '@angular/router';

export const raRoutes: Routes = [
  { path: '', loadComponent: () => import('./anclajes').then(m => m.Anclajes) },
];
