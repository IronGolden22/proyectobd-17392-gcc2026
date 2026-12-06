import { Routes } from '@angular/router';

export const rutasViales: Routes = [{
  path: 'infraestructura-vial',
  loadComponent: () => import('./infraestructura').then(m => m.Infraestructura),
}];
