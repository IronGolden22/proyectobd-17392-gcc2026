import { Component, OnInit, inject, signal } from '@angular/core';
import { RouterLink } from '@angular/router';
import { ApiService } from '../../core/api.service';
import { ResumenPlataforma, extraerMensajeError } from '../../core/models';

interface HistoriaMeta {
  codigo: string;
  subsistema: string;
  titulo: string;
  objetosBd: string;
  ruta: string;
  tab?: string;
}

@Component({
  selector: 'app-dashboard',
  imports: [RouterLink],
  template: `
    <div class="page-header">
      <div>
        <h1>Panel Integral — Historias HU-01 a HU-14</h1>
        <p>
          Gestión de usuarios multi-actor, accesibilidad, división político-territorial y catálogo geodésico 3D de
          hitos sobre PostgreSQL 19 (RutasVenezuela).
        </p>
      </div>
      <button type="button" class="btn" (click)="cargarResumen()">Actualizar métricas</button>
    </div>

    @if (error()) {
      <div class="alert alert-error">{{ error() }}</div>
    }

    @if (resumen(); as r) {
      <section aria-label="Métricas en vivo">
        <div class="grid-cards">
          <article class="card">
            <div class="muted">Visitantes (HU-01 / HU-02)</div>
            <div style="font-size: 2rem; font-weight: 800">{{ r.totalVisitantes }}</div>
            <span class="badge badge-neutral">Perfil + accesibilidad</span>
          </article>
          <article class="card">
            <div class="muted">Guías Turísticos (HU-03 / HU-04)</div>
            <div style="font-size: 2rem; font-weight: 800">{{ r.guiasActivos }} / {{ r.totalGuias }}</div>
            <span class="badge badge-activa">Activos / Total (RM-13)</span>
          </article>
          <article class="card">
            <div class="muted">Comercios y Entes (HU-05 / HU-06)</div>
            <div style="font-size: 2rem; font-weight: 800">{{ r.totalComercios }} · {{ r.totalEntes }}</div>
            <span class="badge badge-neutral">RIF J/V/E/G validados</span>
          </article>
          <article class="card">
            <div class="muted">Territorio (HU-09)</div>
            <div style="font-size: 2rem; font-weight: 800">
              {{ r.totalEstados }} · {{ r.totalMunicipios }} · {{ r.totalParroquias }}
            </div>
            <span class="badge badge-neutral">Estados · Municipios · Parroquias</span>
          </article>
          <article class="card">
            <div class="muted">Hitos 3D (HU-10..HU-14)</div>
            <div style="font-size: 2rem; font-weight: 800">{{ r.totalHitos }}</div>
            <span class="badge badge-disponible">
              {{ r.hitosPorEstadoOperativo['disponible'] ?? 0 }} disponibles · {{ r.gruposCoexistenciaVertical3d }}
              grupos 3D
            </span>
          </article>
          <article class="card">
            <div class="muted">Estado de Cuentas (HU-07)</div>
            <div class="chip-list" style="margin-top: 0.5rem">
              <span class="badge badge-activa">Activas: {{ r.cuentasPorEstado['activa'] ?? 0 }}</span>
              <span class="badge badge-suspendida">Suspendidas: {{ r.cuentasPorEstado['suspendida'] ?? 0 }}</span>
              <span class="badge badge-bloqueada">Bloqueadas: {{ r.cuentasPorEstado['bloqueada'] ?? 0 }}</span>
            </div>
          </article>
        </div>
      </section>
    }

    <section class="card" aria-labelledby="matriz-hu-title">
      <h2 id="matriz-hu-title">Matriz de Cobertura Full-Stack (HU-01 a HU-14)</h2>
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
            @for (h of historias; track h.codigo) {
              <tr>
                <th>{{ h.codigo }}</th>
                <td data-label="Subsistema">{{ h.subsistema }}</td>
                <td data-label="Caso">{{ h.titulo }}</td>
                <td data-label="Objetos BD"><span class="mono">{{ h.objetosBd }}</span></td>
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
  readonly error = signal<string | null>(null);

  readonly historias: HistoriaMeta[] = [
    { codigo: 'HU-01', subsistema: 'Usuarios', titulo: 'Registro y autenticación SHA-256 de Visitante', objetosBd: 'sp_registrar_visitante, fn_autenticar_usuario', ruta: '/acceso' },
    { codigo: 'HU-02', subsistema: 'Usuarios', titulo: 'Parametrización de accesibilidad física y sensorial', objetosBd: 'fn_obtener_perfil_visitante, sp_actualizar_perfil_visitante', ruta: '/usuarios', tab: 'visitantes' },
    { codigo: 'HU-03', subsistema: 'Usuarios', titulo: 'Registro de Guía / Baqueano con ruta inicial (RM-13)', objetosBd: 'sp_registrar_guia_turistico, trg_rm13_*', ruta: '/acceso', tab: 'guia' },
    { codigo: 'HU-04', subsistema: 'Usuarios', titulo: 'Parametrización de idiomas/zona y búsqueda filtrada', objetosBd: 'sp_parametrizar_idiomas_zona_guia, fn_buscar_guias_disponibles', ruta: '/usuarios', tab: 'guias' },
    { codigo: 'HU-05', subsistema: 'Usuarios', titulo: 'Registro de Comercio Aliado con RIF jurídico (RE-15)', objetosBd: 'sp_registrar_comercio_aliado', ruta: '/acceso', tab: 'comercio' },
    { codigo: 'HU-06', subsistema: 'Usuarios', titulo: 'Registro de Ente Público con RIF gubernamental (RE-16)', objetosBd: 'sp_registrar_ente_publico', ruta: '/acceso', tab: 'ente' },
    { codigo: 'HU-07', subsistema: 'Usuarios', titulo: 'Moderación de estado de cuenta (activa/suspendida/bloqueada)', objetosBd: 'sp_cambiar_estado_cuenta_usuario', ruta: '/usuarios', tab: 'moderacion' },
    { codigo: 'HU-08', subsistema: 'Usuarios', titulo: 'Actualización de contacto, emergencia y contraseña', objetosBd: 'sp_actualizar_contacto_actor, trg_*_preparar', ruta: '/usuarios', tab: 'moderacion' },
    { codigo: 'HU-09', subsistema: 'Territorio', titulo: 'Jerarquía Estado → Municipio → Parroquia (RM-01, RM-02)', objetosBd: 'sp_registrar_jerarquia_territorial, fn_listar_jerarquia_territorial', ruta: '/territorio' },
    { codigo: 'HU-10', subsistema: 'Hitos 3D', titulo: 'Registro, categorías y estado operativo irreversible', objetosBd: 'sp_registrar_hito_completo, sp_actualizar_estado_operativo_hito', ruta: '/hitos', tab: 'catalogo' },
    { codigo: 'HU-11', subsistema: 'Hitos 3D', titulo: 'Cálculo de distancia geodésica 3D y búsqueda por radio', objetosBd: 'fn_calcular_distancia_3d_m, fn_buscar_hitos_cercanos_3d', ruta: '/hitos', tab: 'geodesia' },
    { codigo: 'HU-12', subsistema: 'Hitos 3D', titulo: 'Unicidad normalizada del nombre dentro de la parroquia', objetosBd: 'uq_hito_nombre_normalizado_parroquia, trg_hito_coherencia_before', ruta: '/hitos', tab: 'registrar' },
    { codigo: 'HU-13', subsistema: 'Hitos 3D', titulo: 'Coexistencia vertical 3D en misma latitud/longitud', objetosBd: 'uq_hito_coordenada_3d', ruta: '/hitos', tab: 'vertical' },
    { codigo: 'HU-14', subsistema: 'Hitos 3D', titulo: 'Ficha integral, horarios obligatorios si no es libre acceso, RA y paradas', objetosBd: 'fn_consultar_ficha_integral_hito, trg_hito_horario_y_categoria', ruta: '/hitos', tab: 'catalogo' },
  ];

  ngOnInit(): void {
    this.cargarResumen();
  }

  cargarResumen(): void {
    this.error.set(null);
    this.api.obtenerResumen().subscribe({
      next: (data) => this.resumen.set(data),
      error: (err) => this.error.set(extraerMensajeError(err)),
    });
  }
}
