import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { RouterLink } from '@angular/router';
import { ApiService } from '../../core/api.service';
import { ResumenPlataforma, extraerMensajeError } from '../../core/models';

type FiltroSubsistema = 'Todos' | 'Usuarios' | 'Territorio' | 'Hitos 3D';

interface HistoriaMeta {
  codigo: string;
  subsistema: Exclude<FiltroSubsistema, 'Todos'>;
  titulo: string;
  objetosBd: string;
  ruta: string;
  tab?: string;
}

@Component({
  selector: 'app-dashboard',
  imports: [RouterLink],
  template: `
    <div class="page-header page-header-hero">
      <div>
        <h1>Panel Integral — Historias HU-01 a HU-14</h1>
        <p>
          Gestión de usuarios multi-actor, accesibilidad inclusiva, división político-territorial y
          catálogo geodésico 3D de hitos patrimoniales de Venezuela.
        </p>
      </div>
      <div class="actions-row">
        <a class="btn btn-primary" routerLink="/hitos">Explorar Hitos 3D</a>
        <a class="btn" routerLink="/acceso">Registrar Actor</a>
        <button
          type="button"
          class="btn btn-ghost"
          [disabled]="cargando()"
          (click)="cargarResumen()"
        >
          @if (cargando()) {
            <span class="spinner" aria-hidden="true"></span>
            <span>Actualizando…</span>
          } @else {
            <svg
              width="16"
              height="16"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              stroke-width="2"
              stroke-linecap="round"
              stroke-linejoin="round"
              aria-hidden="true"
            >
              <path d="M21 12a9 9 0 0 0-9-9 9.75 9.75 0 0 0-6.74 2.74L3 8" />
              <path d="M3 3v5h5" />
              <path d="M3 12a9 9 0 0 0 9 9 9.75 9.75 0 0 0 6.74-2.74L21 16" />
              <path d="M16 16h5v5" />
            </svg>
            <span>Actualizar</span>
          }
        </button>
      </div>
    </div>

    @if (error()) {
      <div class="alert alert-error" role="alert">
        <span>{{ error() }}</span>
        <button type="button" class="btn btn-sm" (click)="cargarResumen()">Reintentar</button>
      </div>
    }

    @if (cargando() && !resumen()) {
      <section aria-label="Cargando métricas" aria-busy="true">
        <div class="telemetry-grid">
          @for (i of [1, 2, 3, 4, 5, 6]; track i) {
            <div class="telemetry-item">
              <div class="skeleton skeleton-line-sm"></div>
              <div class="skeleton skeleton-line-lg"></div>
              <div class="skeleton skeleton-pill"></div>
            </div>
          }
        </div>
      </section>
    } @else if (resumen(); as r) {
      <section aria-label="Métricas en vivo">
        <div class="telemetry-grid">
          <article class="telemetry-item">
            <div class="telemetry-top">
              <span class="telemetry-label">Visitantes (HU-01 / HU-02)</span>
              <span class="telemetry-icon" aria-hidden="true">
                <svg
                  width="18"
                  height="18"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="2"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                >
                  <path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2" />
                  <circle cx="12" cy="7" r="4" />
                </svg>
              </span>
            </div>
            <div class="telemetry-value">{{ r.totalVisitantes }}</div>
            <div class="telemetry-sub">
              <span class="badge badge-neutral">Perfil y accesibilidad</span>
            </div>
          </article>

          <article class="telemetry-item">
            <div class="telemetry-top">
              <span class="telemetry-label">Guías Turísticos (HU-03 / HU-04)</span>
              <span class="telemetry-icon" aria-hidden="true">
                <svg
                  width="18"
                  height="18"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="2"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                >
                  <circle cx="12" cy="12" r="10" />
                  <polygon points="16.24 7.76 14.12 14.12 7.76 16.24 9.88 9.88 16.24 7.76" />
                </svg>
              </span>
            </div>
            <div class="telemetry-value">{{ r.guiasActivos }} / {{ r.totalGuias }}</div>
            <div class="telemetry-sub">
              <span class="badge badge-activa">Activos / Total (RM-13)</span>
            </div>
          </article>

          <article class="telemetry-item">
            <div class="telemetry-top">
              <span class="telemetry-label">Comercios y Entes (HU-05 / HU-06)</span>
              <span class="telemetry-icon telemetry-icon-data" aria-hidden="true">
                <svg
                  width="18"
                  height="18"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="2"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                >
                  <path d="M3 21h18" />
                  <path d="M5 21V7l8-4v18" />
                  <path d="M19 21V11l-6-4" />
                </svg>
              </span>
            </div>
            <div class="telemetry-value">{{ r.totalComercios }} / {{ r.totalEntes }}</div>
            <div class="telemetry-sub">
              <span class="badge badge-neutral">RIF J/V/E/G validados</span>
            </div>
          </article>

          <article class="telemetry-item">
            <div class="telemetry-top">
              <span class="telemetry-label">Territorio (HU-09)</span>
              <span class="telemetry-icon" aria-hidden="true">
                <svg
                  width="18"
                  height="18"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="2"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                >
                  <polygon points="3 6 9 3 15 6 21 3 21 18 15 21 9 18 3 21" />
                  <line x1="9" y1="3" x2="9" y2="18" />
                  <line x1="15" y1="6" x2="15" y2="21" />
                </svg>
              </span>
            </div>
            <div class="telemetry-value">
              {{ r.totalEstados }} / {{ r.totalMunicipios }} / {{ r.totalParroquias }}
            </div>
            <div class="telemetry-sub">
              <span class="badge badge-neutral">Est. / Mun. / Parr.</span>
            </div>
          </article>

          <article class="telemetry-item">
            <div class="telemetry-top">
              <span class="telemetry-label">Hitos 3D (HU-10..HU-14)</span>
              <span class="telemetry-icon telemetry-icon-data" aria-hidden="true">
                <svg
                  width="18"
                  height="18"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="2"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                >
                  <path d="M12 22s8-4.5 8-11.8A8 8 0 0 0 4 10.2C4 17.5 12 22 12 22Z" />
                  <circle cx="12" cy="10" r="3" />
                </svg>
              </span>
            </div>
            <div class="telemetry-value">{{ r.totalHitos }}</div>
            <div class="telemetry-sub">
              <span class="badge badge-disponible">
                {{ r.hitosPorEstadoOperativo['disponible'] ?? 0 }} disponibles,
                {{ r.gruposCoexistenciaVertical3d }}
                grupos 3D
              </span>
            </div>
          </article>

          <article class="telemetry-item">
            <div class="telemetry-top">
              <span class="telemetry-label">Estado de Cuentas (HU-07)</span>
              <span class="telemetry-icon" aria-hidden="true">
                <svg
                  width="18"
                  height="18"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="2"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                >
                  <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10" />
                </svg>
              </span>
            </div>
            <div class="chip-list mt-2">
              <span class="badge badge-activa"
                >Activas: {{ r.cuentasPorEstado['activa'] ?? 0 }}</span
              >
              <span class="badge badge-suspendida"
                >Suspendidas: {{ r.cuentasPorEstado['suspendida'] ?? 0 }}</span
              >
              <span class="badge badge-bloqueada"
                >Bloqueadas: {{ r.cuentasPorEstado['bloqueada'] ?? 0 }}</span
              >
            </div>
          </article>
        </div>
      </section>
    }

    <section class="card" aria-labelledby="matriz-hu-title">
      <div class="section-bar">
        <h2 id="matriz-hu-title">Matriz de Cobertura Full-Stack (HU-01 a HU-14)</h2>
        <div class="chip-list" role="group" aria-label="Filtrar historias por subsistema">
          @for (sub of subsistemas; track sub) {
            <button
              type="button"
              class="filter-chip"
              [attr.aria-pressed]="filtroSubsistema() === sub"
              (click)="filtroSubsistema.set(sub)"
            >
              {{ sub }}
            </button>
          }
        </div>
      </div>

      <div class="table-wrapper" tabindex="0" role="region" aria-labelledby="matriz-hu-title">
        <table>
          <thead>
            <tr>
              <th>Historia</th>
              <th>Subsistema</th>
              <th>Caso cubierto</th>
              <th>Objetos PostgreSQL</th>
              <th>Acción</th>
            </tr>
          </thead>
          <tbody>
            @for (h of historiasFiltradas(); track h.codigo) {
              <tr>
                <th>
                  <span class="mono">{{ h.codigo }}</span>
                </th>
                <td data-label="Subsistema">
                  <span
                    class="badge"
                    [class.badge-neutral]="h.subsistema === 'Usuarios'"
                    [class.badge-disponible]="h.subsistema === 'Territorio'"
                    [class.badge-accent]="h.subsistema === 'Hitos 3D'"
                  >
                    {{ h.subsistema }}
                  </span>
                </td>
                <td data-label="Caso">{{ h.titulo }}</td>
                <td data-label="Objetos BD">
                  <span class="mono">{{ h.objetosBd }}</span>
                </td>
                <td data-label="Acción">
                  <a
                    class="btn btn-sm btn-primary"
                    [routerLink]="h.ruta"
                    [queryParams]="h.tab ? { tab: h.tab } : null"
                  >
                    Abrir módulo
                  </a>
                </td>
              </tr>
            }
          </tbody>
        </table>
      </div>
    </section>
  `,
})
export class DashboardComponent implements OnInit {
  private readonly api = inject(ApiService);
  readonly resumen = signal<ResumenPlataforma | null>(null);
  readonly cargando = signal(false);
  readonly error = signal<string | null>(null);
  readonly filtroSubsistema = signal<FiltroSubsistema>('Todos');

  readonly subsistemas: readonly FiltroSubsistema[] = [
    'Todos',
    'Usuarios',
    'Territorio',
    'Hitos 3D',
  ];

  readonly historias: HistoriaMeta[] = [
    {
      codigo: 'HU-01',
      subsistema: 'Usuarios',
      titulo: 'Registro y autenticación SHA-256 de Visitante',
      objetosBd: 'sp_registrar_visitante, fn_autenticar_usuario',
      ruta: '/acceso',
    },
    {
      codigo: 'HU-02',
      subsistema: 'Usuarios',
      titulo: 'Parametrización de accesibilidad física y sensorial',
      objetosBd: 'fn_obtener_perfil_visitante, sp_actualizar_perfil_visitante',
      ruta: '/usuarios',
      tab: 'visitantes',
    },
    {
      codigo: 'HU-03',
      subsistema: 'Usuarios',
      titulo: 'Registro de Guía / Baqueano con ruta inicial (RM-13)',
      objetosBd: 'sp_registrar_guia_turistico, trg_rm13_*',
      ruta: '/acceso',
      tab: 'guia',
    },
    {
      codigo: 'HU-04',
      subsistema: 'Usuarios',
      titulo: 'Parametrización de idiomas/zona y búsqueda filtrada',
      objetosBd: 'sp_parametrizar_idiomas_zona_guia, fn_buscar_guias_disponibles',
      ruta: '/usuarios',
      tab: 'guias',
    },
    {
      codigo: 'HU-05',
      subsistema: 'Usuarios',
      titulo: 'Registro de Comercio Aliado con RIF jurídico (RE-15)',
      objetosBd: 'sp_registrar_comercio_aliado',
      ruta: '/acceso',
      tab: 'comercio',
    },
    {
      codigo: 'HU-06',
      subsistema: 'Usuarios',
      titulo: 'Registro de Ente Público con RIF gubernamental (RE-16)',
      objetosBd: 'sp_registrar_ente_publico',
      ruta: '/acceso',
      tab: 'ente',
    },
    {
      codigo: 'HU-07',
      subsistema: 'Usuarios',
      titulo: 'Moderación de estado de cuenta (activa/suspendida/bloqueada)',
      objetosBd: 'sp_cambiar_estado_cuenta_usuario',
      ruta: '/usuarios',
      tab: 'moderacion',
    },
    {
      codigo: 'HU-08',
      subsistema: 'Usuarios',
      titulo: 'Actualización de contacto, emergencia y contraseña',
      objetosBd: 'sp_actualizar_contacto_actor, trg_*_preparar',
      ruta: '/usuarios',
      tab: 'moderacion',
    },
    {
      codigo: 'HU-09',
      subsistema: 'Territorio',
      titulo: 'Jerarquía Estado → Municipio → Parroquia (RM-01, RM-02)',
      objetosBd: 'sp_registrar_jerarquia_territorial, fn_listar_jerarquia_territorial',
      ruta: '/territorio',
    },
    {
      codigo: 'HU-10',
      subsistema: 'Hitos 3D',
      titulo: 'Registro, categorías y estado operativo irreversible',
      objetosBd: 'sp_registrar_hito_completo, sp_actualizar_estado_operativo_hito',
      ruta: '/hitos',
      tab: 'catalogo',
    },
    {
      codigo: 'HU-11',
      subsistema: 'Hitos 3D',
      titulo: 'Cálculo de distancia geodésica 3D y búsqueda por radio',
      objetosBd: 'fn_calcular_distancia_3d_m, fn_buscar_hitos_cercanos_3d',
      ruta: '/hitos',
      tab: 'geodesia',
    },
    {
      codigo: 'HU-12',
      subsistema: 'Hitos 3D',
      titulo: 'Unicidad normalizada del nombre dentro de la parroquia',
      objetosBd: 'uq_hito_nombre_normalizado_parroquia, trg_hito_coherencia_before',
      ruta: '/hitos',
      tab: 'registrar',
    },
    {
      codigo: 'HU-13',
      subsistema: 'Hitos 3D',
      titulo: 'Coexistencia vertical 3D en misma latitud/longitud',
      objetosBd: 'uq_hito_coordenada_3d',
      ruta: '/hitos',
      tab: 'vertical',
    },
    {
      codigo: 'HU-14',
      subsistema: 'Hitos 3D',
      titulo: 'Ficha integral, horarios obligatorios si no es libre acceso, RA y paradas',
      objetosBd: 'fn_consultar_ficha_integral_hito, trg_hito_horario_y_categoria',
      ruta: '/hitos',
      tab: 'catalogo',
    },
  ];

  readonly historiasFiltradas = computed(() => {
    const f = this.filtroSubsistema();
    return f === 'Todos' ? this.historias : this.historias.filter((h) => h.subsistema === f);
  });

  ngOnInit(): void {
    this.cargarResumen();
  }

  cargarResumen(): void {
    this.cargando.set(true);
    this.error.set(null);
    this.api.obtenerResumen().subscribe({
      next: (data) => {
        this.cargando.set(false);
        this.resumen.set(data);
      },
      error: (err) => {
        this.cargando.set(false);
        this.error.set(extraerMensajeError(err));
      },
    });
  }
}
