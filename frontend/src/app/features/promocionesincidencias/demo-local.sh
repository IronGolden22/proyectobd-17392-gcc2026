#!/usr/bin/env bash
# Monta la ruta del módulo en una copia temporal del shell de desarrollo.
set -euo pipefail
frontend="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)"
demo="$(mktemp -d -t rvz-a3-angular.XXXXXXXX)"
cp -r "$frontend"/{src,public,angular.json,tsconfig*.json,package.json} "$demo/"
ln -s "$frontend/node_modules" "$demo/node_modules"
cd "$demo"
cat > src/app/app.routes.ts <<'TS'
import { Routes } from '@angular/router';
import { promocionesRoutes } from './features/promocionesincidencias/experiencias';
import { incidenciasRoutes } from './features/promocionesincidencias/incidencias';
export const routes: Routes = [...promocionesRoutes, ...incidenciasRoutes, { path: '', pathMatch: 'full', redirectTo: 'experiencias' }];
TS
printf '<router-outlet />\n' > src/app/app.html
printf '{"/api":{"target":"http://127.0.0.1:8083","secure":false}}\n' > proxy.a3.json
if [[ "${1:-}" == build ]]; then
    node_modules/.bin/ng build
else
    node_modules/.bin/ng serve --host 127.0.0.1 --port 4203 --proxy-config proxy.a3.json
fi
