// Christian Villera · integración de sesión y módulos HU-15 a HU-28 en archivo compartido.
import { Routes } from '@angular/router';
import { rutasViales } from './features/rutas/rutas.routes';
import { raRoutes } from './features/ra/ra.routes';
import { promocionesRoutes } from './features/promocionesincidencias/experiencias';
import { incidenciasRoutes } from './features/promocionesincidencias/incidencias';

export const routes: Routes = [
  ...rutasViales,
  { path: 'ra', children: raRoutes },
  ...promocionesRoutes,
  ...incidenciasRoutes,
  { path: '', pathMatch: 'full', redirectTo: 'rutas-turisticas' },
  { path: '**', redirectTo: 'rutas-turisticas' },
];
