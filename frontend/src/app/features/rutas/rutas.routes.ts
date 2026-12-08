// Christian Villera · HU-15 a HU-21.
import { Routes } from '@angular/router';

export const rutasViales: Routes = [{
  path: 'infraestructura-vial',
  loadComponent: () => import('./infraestructura').then(m => m.Infraestructura),
}, {
  path: 'estimacion-3d',
  loadComponent: () => import('./infraestructura').then(m => m.Infraestructura),
  data: { estimador: true },
}, {
  path: 'rutas-turisticas',
  loadComponent: () => import('./itinerarios').then(m => m.Itinerarios),
}, {
  path: 'paradas-transporte',
  loadComponent: () => import('./transporte').then(m => m.Transporte),
}];
