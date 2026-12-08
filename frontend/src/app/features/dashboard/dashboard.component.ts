import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { RouterLink } from '@angular/router';
import { ApiService } from '../../core/api.service';
import {
  ResumenPatrimonial,
  ResumenPlataforma,
  extraerMensajeError,
} from '../../core/models';
import { RolUsuario, SessionService } from '../../core/session.service';

type FiltroSubsistema =
  | 'Todos'
  | 'Usuarios'
  | 'Territorio'
  | 'Hitos 3D'
  | 'Rutas 3D'
  | 'RA'
  | 'Experiencias'
  | 'Incidencias'
  | 'Credenciales'
  | 'Evaluaciones'
  | 'Reportes';

interface HistoriaMeta {
  codigo: string;
  subsistema: Exclude<FiltroSubsistema, 'Todos'>;
  titulo: string;
  objetosBd: string;
  ruta: string;
  tab?: string;
  alcancePorRol: Partial<Record<RolUsuario, string>>;
  rutaPorRol?: Partial<Record<RolUsuario, { ruta: string; tab?: string }>>;
}

@Component({
  selector: 'app-dashboard',
  imports: [RouterLink],
  template: `
    <div class="page-header page-header-hero">
      <div>
        <h1>
          @if (session.esAdminSistema()) {
            Supervisión Total de Plataforma (HU-01 a HU-42)
          } @else if (session.esAdminPatrimonial()) {
            Control Total de Territorio, Hitos 3D, Rutas y AR (HU-09 a HU-42)
          } @else {
            Espacio de {{ session.etiquetaRol(session.rol()) }}
          }
        </h1>
        <p>
          @if (session.esAdminSistema()) {
            Moderación exclusiva de cuentas (<span class="mono">HU-07</span>) y supervisión
            integral de actores, territorio, hitos 3D, rutas, RA, incidencias, credenciales,
            evaluaciones y reportes (<span class="mono">HU-01..HU-42</span>).
          } @else if (session.esAdminPatrimonial()) {
            Gestión integral de división político-territorial, hitos 3D, rutas fijas, vías, paradas,
            anclajes RA, incidencias, moderación de reseñas y reportes (<span class="mono">HU-09..HU-42</span>).
          } @else if (session.esEntePublico()) {
            Gestión institucional (<span class="mono">HU-06/08</span>), territorio (<span
              class="mono"
              >HU-09</span
            >), hitos/vías/paradas/RA, incidencias (<span class="mono">HU-28..31</span>), canje de credenciales y reportes.
          } @else {
            Sesión verificada con separación de privilegios en aplicación y PostgreSQL. Accede a
            tus módulos autorizados desde el menú o la matriz inferior.
          }
        </p>
      </div>
      <div class="actions-row">
        <a class="btn btn-primary" routerLink="/hitos">
          {{ session.puedeGestionarAr() ? 'Gestionar Hitos 3D y AR' : 'Explorar Hitos 3D' }}
        </a>
        @if (session.puedeVerUsuarios()) {
          <a class="btn" routerLink="/usuarios">
            {{ session.esAdminSistema() ? 'Actores y Moderación' : 'Mi Perfil' }}
          </a>
        } @else {
          <a class="btn" routerLink="/territorio">Control Territorial</a>
        }
        @if (session.esAdminSistema() || session.esAdminPatrimonial() || session.esEntePublico()) {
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
              <span>Actualizar</span>
            }
          </button>
        }
      </div>
    </div>

    @if (error()) {
      <div class="alert alert-error" role="alert">
        <span>{{ error() }}</span>
        <button type="button" class="btn btn-sm" (click)="cargarResumen()">Reintentar</button>
      </div>
    }

    @if (session.esAdminSistema() && resumen(); as r) {
      <section aria-label="Métricas globales de plataforma">
        <div class="telemetry-grid">
          <article class="telemetry-item">
            <div class="telemetry-top">
              <span class="telemetry-label">Visitantes (HU-01 / HU-02)</span>
            </div>
            <div class="telemetry-value">{{ r.totalVisitantes }}</div>
            <div class="telemetry-sub">
              <span class="badge badge-neutral">Perfil y accesibilidad</span>
            </div>
          </article>

          <article class="telemetry-item">
            <div class="telemetry-top">
              <span class="telemetry-label">Guías Turísticos (HU-03 / HU-04)</span>
            </div>
            <div class="telemetry-value">{{ r.guiasActivos }} / {{ r.totalGuias }}</div>
            <div class="telemetry-sub">
              <span class="badge badge-activa">Activos / Total (RM-13)</span>
            </div>
          </article>

          <article class="telemetry-item">
            <div class="telemetry-top">
              <span class="telemetry-label">Comercios y Entes (HU-05 / HU-06)</span>
            </div>
            <div class="telemetry-value">{{ r.totalComercios }} / {{ r.totalEntes }}</div>
            <div class="telemetry-sub">
              <span class="badge badge-neutral">RIF J/V/E/G validados</span>
            </div>
          </article>

          <article class="telemetry-item">
            <div class="telemetry-top">
              <span class="telemetry-label">Territorio (HU-09)</span>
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
            </div>
            <div class="telemetry-value">{{ r.totalHitos }}</div>
            <div class="telemetry-sub">
              <span class="badge badge-disponible">
                {{ r.hitosPorEstadoOperativo['disponible'] ?? 0 }} disponibles,
                {{ r.gruposCoexistenciaVertical3d }} grupos 3D
              </span>
            </div>
          </article>

          <article class="telemetry-item">
            <div class="telemetry-top">
              <span class="telemetry-label">Estado de Cuentas (HU-07)</span>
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
    } @else if (resumenPatrimonial(); as rp) {
      <section aria-label="Métricas de territorio, hitos 3D y AR">
        <div class="telemetry-grid">
          <article class="telemetry-item">
            <div class="telemetry-top">
              <span class="telemetry-label">División Territorial (HU-09)</span>
            </div>
            <div class="telemetry-value">
              {{ rp.totalEstados }} / {{ rp.totalMunicipios }} / {{ rp.totalParroquias }}
            </div>
            <div class="telemetry-sub">
              <span class="badge badge-neutral">Estados / Municipios / Parroquias</span>
            </div>
          </article>

          <article class="telemetry-item">
            <div class="telemetry-top">
              <span class="telemetry-label">Hitos Patrimoniales 3D</span>
            </div>
            <div class="telemetry-value">{{ rp.totalHitos }}</div>
            <div class="telemetry-sub">
              <span class="badge badge-disponible"
                >{{ rp.gruposCoexistenciaVertical3d }} grupos de coexistencia vertical</span
              >
            </div>
          </article>

          <article class="telemetry-item">
            <div class="telemetry-top">
              <span class="telemetry-label">Anclajes Realidad Aumentada (AR)</span>
            </div>
            <div class="telemetry-value">{{ rp.totalAnclajesRa }}</div>
            <div class="telemetry-sub">
              <span class="badge badge-accent">Recursos 3D geolocalizados</span>
            </div>
          </article>
        </div>
      </section>
    }

    <section class="card" aria-labelledby="matriz-hu-title">
      <div class="section-bar">
        <h2 id="matriz-hu-title">
          Módulos Autorizados para {{ session.etiquetaRol(session.rol()) }}
        </h2>
        <div class="chip-list" role="group" aria-label="Filtrar historias por subsistema">
          @for (sub of subsistemasDisponibles(); track sub) {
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
              <th>Alcance en este rol</th>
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
                    [class.badge-neutral]="
                      h.subsistema === 'Usuarios' || h.subsistema === 'Evaluaciones'
                    "
                    [class.badge-disponible]="
                      h.subsistema === 'Territorio' ||
                      h.subsistema === 'Rutas 3D' ||
                      h.subsistema === 'Credenciales'
                    "
                    [class.badge-accent]="
                      h.subsistema === 'Hitos 3D' ||
                      h.subsistema === 'RA' ||
                      h.subsistema === 'Experiencias'
                    "
                    [class.badge-activa]="h.subsistema === 'Reportes'"
                    [class.badge-suspendida]="h.subsistema === 'Incidencias'"
                  >
                    {{ h.subsistema }}
                  </span>
                </td>
                <td data-label="Alcance">
                  <span class="badge badge-activa">{{ alcanceHistoria(h) }}</span>
                </td>
                <td data-label="Caso">{{ h.titulo }}</td>
                <td data-label="Objetos BD">
                  <span class="mono">{{ h.objetosBd }}</span>
                </td>
                <td data-label="Acción">
                  <a
                    class="btn btn-sm btn-primary"
                    [routerLink]="rutaParaHistoria(h).ruta"
                    [queryParams]="rutaParaHistoria(h).tab ? { tab: rutaParaHistoria(h).tab } : null"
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
  readonly session = inject(SessionService);

  readonly resumen = signal<ResumenPlataforma | null>(null);
  readonly resumenPatrimonial = signal<ResumenPatrimonial | null>(null);
  readonly cargando = signal(false);
  readonly error = signal<string | null>(null);
  readonly filtroSubsistema = signal<FiltroSubsistema>('Todos');

  readonly historias: HistoriaMeta[] = [
    {
      codigo: 'HU-01',
      subsistema: 'Usuarios',
      titulo: 'Perfil y autenticación SHA-256 de Visitante',
      objetosBd: 'ga_sp_registrar_visitante, ga_fn_autenticar_usuario',
      ruta: '/usuarios',
      alcancePorRol: {
        VISITANTE: 'Perfil propio',
        ADMIN_SISTEMA: 'Supervisión total',
      },
      rutaPorRol: {
        VISITANTE: { ruta: '/usuarios' },
        ADMIN_SISTEMA: { ruta: '/usuarios', tab: 'visitantes' },
      },
    },
    {
      codigo: 'HU-02',
      subsistema: 'Usuarios',
      titulo: 'Parametrización de accesibilidad física y sensorial',
      objetosBd: 'ga_fn_obtener_perfil_visitante, ga_sp_actualizar_perfil_visitante',
      ruta: '/usuarios',
      alcancePorRol: {
        VISITANTE: 'Edición propia',
        ADMIN_SISTEMA: 'Supervisión total',
      },
      rutaPorRol: {
        VISITANTE: { ruta: '/usuarios' },
        ADMIN_SISTEMA: { ruta: '/usuarios', tab: 'visitantes' },
      },
    },
    {
      codigo: 'HU-03',
      subsistema: 'Usuarios',
      titulo: 'Gestión de perfil de Guía / Baqueano y rutas (RM-13)',
      objetosBd: 'ga_sp_registrar_guia_turistico, ga_trg_rm13_*',
      ruta: '/usuarios',
      alcancePorRol: {
        GUIA_TURISTICO: 'Perfil y rutas propias',
        ADMIN_SISTEMA: 'Supervisión y alta',
      },
      rutaPorRol: {
        GUIA_TURISTICO: { ruta: '/usuarios' },
        ADMIN_SISTEMA: { ruta: '/usuarios', tab: 'guias' },
      },
    },
    {
      codigo: 'HU-04',
      subsistema: 'Usuarios',
      titulo: 'Parametrización de idiomas/zona y búsqueda filtrada',
      objetosBd: 'ga_sp_parametrizar_idiomas_zona_guia, ga_fn_buscar_guias_disponibles',
      ruta: '/usuarios',
      alcancePorRol: {
        VISITANTE: 'Solo consulta',
        GUIA_TURISTICO: 'Edición propia',
        ADMIN_SISTEMA: 'Supervisión total',
      },
      rutaPorRol: {
        VISITANTE: { ruta: '/usuarios', tab: 'guias' },
        GUIA_TURISTICO: { ruta: '/usuarios' },
        ADMIN_SISTEMA: { ruta: '/usuarios', tab: 'guias' },
      },
    },
    {
      codigo: 'HU-05',
      subsistema: 'Usuarios',
      titulo: 'Comercio Aliado con RIF jurídico (RE-15)',
      objetosBd: 'ga_sp_registrar_comercio_aliado',
      ruta: '/usuarios',
      alcancePorRol: {
        COMERCIO_ALIADO: 'Perfil comercial propio',
        ADMIN_SISTEMA: 'Supervisión y alta',
      },
      rutaPorRol: {
        COMERCIO_ALIADO: { ruta: '/usuarios' },
        ADMIN_SISTEMA: { ruta: '/usuarios', tab: 'comercios' },
      },
    },
    {
      codigo: 'HU-06',
      subsistema: 'Usuarios',
      titulo: 'Ente Público con RIF gubernamental (RE-16)',
      objetosBd: 'ga_sp_registrar_ente_publico',
      ruta: '/usuarios',
      alcancePorRol: {
        ENTE_PUBLICO: 'Perfil institucional propio',
        ADMIN_SISTEMA: 'Supervisión y alta',
      },
      rutaPorRol: {
        ENTE_PUBLICO: { ruta: '/usuarios' },
        ADMIN_SISTEMA: { ruta: '/usuarios', tab: 'entes' },
      },
    },
    {
      codigo: 'HU-07',
      subsistema: 'Usuarios',
      titulo: 'Moderación exclusiva de estado de cuenta (activa/suspendida/bloqueada)',
      objetosBd: 'ga_sp_cambiar_estado_cuenta_usuario',
      ruta: '/usuarios',
      tab: 'moderacion',
      alcancePorRol: {
        ADMIN_SISTEMA: 'Exclusivo Admin Sistema',
      },
    },
    {
      codigo: 'HU-08',
      subsistema: 'Usuarios',
      titulo: 'Actualización de contacto, emergencia y contraseña',
      objetosBd: 'ga_sp_actualizar_contacto_actor, ga_trg_*_preparar',
      ruta: '/usuarios',
      alcancePorRol: {
        VISITANTE: 'Cuenta propia',
        GUIA_TURISTICO: 'Cuenta propia',
        COMERCIO_ALIADO: 'Cuenta propia',
        ENTE_PUBLICO: 'Cuenta propia',
        ADMIN_SISTEMA: 'Supervisión total',
      },
      rutaPorRol: {
        VISITANTE: { ruta: '/usuarios' },
        GUIA_TURISTICO: { ruta: '/usuarios' },
        COMERCIO_ALIADO: { ruta: '/usuarios' },
        ENTE_PUBLICO: { ruta: '/usuarios' },
        ADMIN_SISTEMA: { ruta: '/usuarios', tab: 'moderacion' },
      },
    },
    {
      codigo: 'HU-09',
      subsistema: 'Territorio',
      titulo: 'Jerarquía Estado → Municipio → Parroquia (RM-01, RM-02)',
      objetosBd: 'ga_sp_registrar_jerarquia_territorial, ga_fn_listar_jerarquia_territorial',
      ruta: '/territorio',
      alcancePorRol: {
        VISITANTE: 'Solo consulta',
        GUIA_TURISTICO: 'Solo consulta',
        COMERCIO_ALIADO: 'Solo consulta',
        ENTE_PUBLICO: 'Consulta y registro',
        ADMIN_PATRIMONIAL: 'Control total',
        ADMIN_SISTEMA: 'Supervisión total',
      },
    },
    {
      codigo: 'HU-10',
      subsistema: 'Hitos 3D',
      titulo: 'Registro, categorías y estado operativo irreversible',
      objetosBd: 'ga_sp_registrar_hito_completo, ga_sp_actualizar_estado_operativo_hito',
      ruta: '/hitos',
      tab: 'catalogo',
      alcancePorRol: {
        VISITANTE: 'Solo consulta',
        GUIA_TURISTICO: 'Solo consulta',
        COMERCIO_ALIADO: 'Solo consulta',
        ENTE_PUBLICO: 'Gestión de hitos',
        ADMIN_PATRIMONIAL: 'Control total 3D y AR',
        ADMIN_SISTEMA: 'Supervisión total',
      },
    },
    {
      codigo: 'HU-11',
      subsistema: 'Hitos 3D',
      titulo: 'Cálculo de distancia geodésica 3D y búsqueda por radio',
      objetosBd: 'ga_fn_calcular_distancia_3d_m, ga_fn_buscar_hitos_cercanos_3d',
      ruta: '/hitos',
      tab: 'geodesia',
      alcancePorRol: {
        VISITANTE: 'Consulta geodesia',
        GUIA_TURISTICO: 'Consulta geodesia',
        COMERCIO_ALIADO: 'Consulta geodesia',
        ENTE_PUBLICO: 'Consulta geodesia',
        ADMIN_PATRIMONIAL: 'Control total',
        ADMIN_SISTEMA: 'Supervisión total',
      },
    },
    {
      codigo: 'HU-12',
      subsistema: 'Hitos 3D',
      titulo: 'Unicidad normalizada del nombre dentro de la parroquia',
      objetosBd: 'ga_uq_hito_nombre_normalizado_parroquia, ga_trg_hito_coherencia_before',
      ruta: '/hitos',
      tab: 'registrar',
      alcancePorRol: {
        VISITANTE: 'Solo consulta',
        GUIA_TURISTICO: 'Solo consulta',
        COMERCIO_ALIADO: 'Solo consulta',
        ENTE_PUBLICO: 'Registro de hitos',
        ADMIN_PATRIMONIAL: 'Control total',
        ADMIN_SISTEMA: 'Supervisión total',
      },
      rutaPorRol: {
        VISITANTE: { ruta: '/hitos', tab: 'catalogo' },
        GUIA_TURISTICO: { ruta: '/hitos', tab: 'catalogo' },
        COMERCIO_ALIADO: { ruta: '/hitos', tab: 'catalogo' },
        ENTE_PUBLICO: { ruta: '/hitos', tab: 'registrar' },
        ADMIN_PATRIMONIAL: { ruta: '/hitos', tab: 'registrar' },
        ADMIN_SISTEMA: { ruta: '/hitos', tab: 'registrar' },
      },
    },
    {
      codigo: 'HU-13',
      subsistema: 'Hitos 3D',
      titulo: 'Coexistencia vertical 3D en misma latitud/longitud',
      objetosBd: 'ga_uq_hito_coordenada_3d',
      ruta: '/hitos',
      tab: 'vertical',
      alcancePorRol: {
        VISITANTE: 'Solo consulta',
        GUIA_TURISTICO: 'Solo consulta',
        COMERCIO_ALIADO: 'Solo consulta',
        ENTE_PUBLICO: 'Consulta y alta vertical',
        ADMIN_PATRIMONIAL: 'Control total',
        ADMIN_SISTEMA: 'Supervisión total',
      },
    },
    {
      codigo: 'HU-14',
      subsistema: 'Hitos 3D',
      titulo: 'Ficha integral, horarios obligatorios, anclajes RA (AR) y paradas',
      objetosBd: 'ga_fn_consultar_ficha_integral_hito, punto_anclaje_ra',
      ruta: '/hitos',
      tab: 'catalogo',
      alcancePorRol: {
        VISITANTE: 'Consulta ficha y RA',
        GUIA_TURISTICO: 'Consulta ficha y RA',
        COMERCIO_ALIADO: 'Consulta ficha y RA',
        ENTE_PUBLICO: 'Agenda y ficha',
        ADMIN_PATRIMONIAL: 'Control total Hitos y AR',
        ADMIN_SISTEMA: 'Supervisión total',
      },
      rutaPorRol: {
        ADMIN_PATRIMONIAL: { ruta: '/hitos', tab: 'ar' },
        ADMIN_SISTEMA: { ruta: '/hitos', tab: 'ar' },
      },
    },
    {
      codigo: 'HU-15..16',
      subsistema: 'Rutas 3D',
      titulo: 'Infraestructura vial y modos de transporte compatibles',
      objetosBd: 'via, modo_recorrido_via, ch_sp_guardar_via',
      ruta: '/infraestructura-vial',
      alcancePorRol: {
        VISITANTE: 'Solo consulta',
        GUIA_TURISTICO: 'Solo consulta',
        COMERCIO_ALIADO: 'Solo consulta',
        ENTE_PUBLICO: 'Operador de vías',
        ADMIN_PATRIMONIAL: 'Operador de vías',
        ADMIN_SISTEMA: 'Supervisión y edición',
      },
    },
    {
      codigo: 'HU-17..18',
      subsistema: 'Rutas 3D',
      titulo: 'Estimación geodésica 3D de trayectos y rutas fijas/dinámicas',
      objetosBd: 'ch_fn_estimar_trayecto_3d, ch_sp_guardar_ruta_fija, ch_sp_guardar_ruta_dinamica',
      ruta: '/rutas-turisticas',
      alcancePorRol: {
        VISITANTE: 'Consulta fijas y crea dinámicas',
        GUIA_TURISTICO: 'Consulta rutas fijas',
        COMERCIO_ALIADO: 'Consulta rutas fijas',
        ENTE_PUBLICO: 'Gestiona rutas fijas',
        ADMIN_PATRIMONIAL: 'Gestiona rutas fijas',
        ADMIN_SISTEMA: 'Supervisión de rutas fijas',
      },
    },
    {
      codigo: 'HU-19',
      subsistema: 'Rutas 3D',
      titulo: 'Historial de recorridos y exportación PDF / Excel',
      objetosBd: 'ch_fn_historial_ruta, recorrido_realizado',
      ruta: '/rutas-turisticas',
      alcancePorRol: {
        VISITANTE: 'Historial propio y exportación',
        GUIA_TURISTICO: 'Consulta general',
        COMERCIO_ALIADO: 'Consulta general',
        ENTE_PUBLICO: 'Consulta global y exportación',
        ADMIN_PATRIMONIAL: 'Consulta global y exportación',
        ADMIN_SISTEMA: 'Consulta global y exportación',
      },
    },
    {
      codigo: 'HU-20..21',
      subsistema: 'Rutas 3D',
      titulo: 'Paradas de transporte público, equipamiento y proximidad a hitos',
      objetosBd: 'parada_transporte, ch_sp_guardar_parada, ch_fn_listar_paradas',
      ruta: '/paradas-transporte',
      alcancePorRol: {
        VISITANTE: 'Solo consulta',
        GUIA_TURISTICO: 'Solo consulta',
        COMERCIO_ALIADO: 'Solo consulta',
        ENTE_PUBLICO: 'Gestión de paradas',
        ADMIN_PATRIMONIAL: 'Gestión de paradas',
        ADMIN_SISTEMA: 'Supervisión y edición',
      },
    },
    {
      codigo: 'HU-22..24',
      subsistema: 'RA',
      titulo: 'Anclajes de Realidad Aumentada 3D y visor de proximidad',
      objetosBd: 'punto_anclaje_ra, ch_fn_buscar_anclajes_cercanos_3d, ch_sp_guardar_anclaje_ra',
      ruta: '/ra/visor',
      alcancePorRol: {
        VISITANTE: 'Visor RA de proximidad',
        GUIA_TURISTICO: 'Visor RA de proximidad',
        COMERCIO_ALIADO: 'Visor RA de proximidad',
        ENTE_PUBLICO: 'Visor y anclajes RA',
        ADMIN_PATRIMONIAL: 'Control total de anclajes RA',
        ADMIN_SISTEMA: 'Supervisión total de anclajes RA',
      },
      rutaPorRol: {
        ENTE_PUBLICO: { ruta: '/ra' },
        ADMIN_PATRIMONIAL: { ruta: '/ra' },
        ADMIN_SISTEMA: { ruta: '/ra' },
      },
    },
    {
      codigo: 'HU-25..27',
      subsistema: 'Experiencias',
      titulo: 'Experiencias promocionales, códigos de descuento y cotización',
      objetosBd: 'experiencia_promocional, ch_sp_guardar_experiencia, ch_fn_cotizar_experiencia',
      ruta: '/experiencias',
      alcancePorRol: {
        VISITANTE: 'Consulta y cotización',
        GUIA_TURISTICO: 'Creación y gestión propia',
        COMERCIO_ALIADO: 'Creación y gestión propia',
        ENTE_PUBLICO: 'Solo consulta',
        ADMIN_PATRIMONIAL: 'Solo consulta',
        ADMIN_SISTEMA: 'Supervisión de catálogo',
      },
    },
    {
      codigo: 'HU-28..31',
      subsistema: 'Incidencias',
      titulo: 'Reporte ciudadano, verificación, ratificación de severidad, prórrogas y cierre',
      objetosBd: 'ch_sp_registrar_incidencia, sp_verificar_incidencia_ente, sp_prorrogar_o_cerrar_incidencia',
      ruta: '/incidencias',
      alcancePorRol: {
        VISITANTE: 'Reportar y ver propios',
        GUIA_TURISTICO: 'Reportar y ver propios',
        ENTE_PUBLICO: 'Validar, prorrogar y cerrar',
        ADMIN_PATRIMONIAL: 'Gestión global y cierre',
        ADMIN_SISTEMA: 'Supervisión total y cierre',
      },
    },
    {
      codigo: 'HU-32..34',
      subsistema: 'Credenciales',
      titulo: 'Emisión de credenciales con descuentos, canje único y vencimientos',
      objetosBd: 'sp_adquirir_credencial_acceso, sp_validar_y_canjear_credencial, sp_marcar_credenciales_vencidas',
      ruta: '/credenciales',
      alcancePorRol: {
        VISITANTE: 'Adquirir y ver pases propios',
        GUIA_TURISTICO: 'Validar y canjear pases',
        COMERCIO_ALIADO: 'Validar y canjear pases',
        ENTE_PUBLICO: 'Validar y consultar pases',
        ADMIN_PATRIMONIAL: 'Supervisión y expirar vencidas',
        ADMIN_SISTEMA: 'Control total y vencimientos',
      },
    },
    {
      codigo: 'HU-35..38',
      subsistema: 'Evaluaciones',
      titulo: 'Evaluaciones verificadas por recorrido/hito y moderación de reseñas',
      objetosBd: 'sp_registrar_evaluacion_verificada, fn_promedio_evaluacion_experiencia, sp_moderar_evaluacion',
      ruta: '/evaluaciones',
      alcancePorRol: {
        VISITANTE: 'Registrar evaluación verificada',
        GUIA_TURISTICO: 'Consulta de reseñas',
        COMERCIO_ALIADO: 'Consulta de reseñas',
        ENTE_PUBLICO: 'Consulta y auditoría',
        ADMIN_PATRIMONIAL: 'Moderar (ocultar/restaurar/eliminar)',
        ADMIN_SISTEMA: 'Control y moderación total',
      },
    },
    {
      codigo: 'HU-39..42',
      subsistema: 'Reportes',
      titulo: 'Auditoría operativa, incidencias críticas y métricas de experiencias',
      objetosBd: 'fn_resumen_incidencias_por_estado, fn_incidencias_activas_criticas, fn_metricas_experiencias_credenciales',
      ruta: '/reportes',
      alcancePorRol: {
        ENTE_PUBLICO: 'Consulta ejecutiva y auditoría',
        ADMIN_PATRIMONIAL: 'Auditoría y cierre de vencimientos',
        ADMIN_SISTEMA: 'Supervisión gerencial completa',
      },
    },
  ];

  readonly historiasDelRol = computed(() => {
    const r = this.session.rol();
    if (!r) return [];
    return this.historias.filter((h) => Boolean(h.alcancePorRol[r]));
  });

  readonly subsistemasDisponibles = computed<FiltroSubsistema[]>(() => {
    const subs = new Set(this.historiasDelRol().map((h) => h.subsistema));
    return ['Todos', ...Array.from(subs)];
  });

  readonly historiasFiltradas = computed(() => {
    const f = this.filtroSubsistema();
    const base = this.historiasDelRol();
    return f === 'Todos' ? base : base.filter((h) => h.subsistema === f);
  });

  ngOnInit(): void {
    this.cargarResumen();
  }

  alcanceHistoria(h: HistoriaMeta): string {
    const r = this.session.rol();
    return (r && h.alcancePorRol[r]) || '';
  }

  rutaParaHistoria(h: HistoriaMeta): { ruta: string; tab?: string } {
    const r = this.session.rol();
    if (r && h.rutaPorRol?.[r]) {
      return h.rutaPorRol[r]!;
    }
    return { ruta: h.ruta, tab: h.tab };
  }

  cargarResumen(): void {
    if (this.session.esAdminSistema()) {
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
    } else if (this.session.esAdminPatrimonial() || this.session.esEntePublico()) {
      this.cargando.set(true);
      this.error.set(null);
      this.api.obtenerResumenPatrimonial().subscribe({
        next: (data) => {
          this.cargando.set(false);
          this.resumenPatrimonial.set(data);
        },
        error: (err) => {
          this.cargando.set(false);
          this.error.set(extraerMensajeError(err));
        },
      });
    }
  }
}
