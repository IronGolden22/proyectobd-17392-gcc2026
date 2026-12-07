import { Routes } from '@angular/router';

export const rutasViales: Routes = [{
  path: 'infraestructura-vial',
  loadComponent: () => import('./infraestructura').then(m => m.Infraestructura),
}, {
  path: 'rutas-turisticas',
  loadComponent: () => import('./itinerarios').then(m => m.Itinerarios),
}, {
  path: 'paradas-transporte',
  loadComponent: () => import('./transporte').then(m => m.Transporte),
}];
