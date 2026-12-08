import { Component, OnInit, ViewChild, computed, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute } from '@angular/router';
import { ApiService } from '../../core/api.service';
import { CoexistenciaVerticalGrupo, HitoCatalogo, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';
import { manejarTecladoTabs } from '../../core/tablist-keyboard.util';
import { AnclajesRaPanelComponent } from './anclajes-ra-panel.component';
import { CoexistenciaVerticalPanelComponent } from './coexistencia-vertical-panel.component';
import { Geodesia3dPanelComponent } from './geodesia-3d-panel.component';
import { HitoEstadoDialogComponent } from './hito-estado-dialog.component';
import { HitoFichaDialogComponent } from './hito-ficha-dialog.component';
import { HitoRegistroFormComponent } from './hito-registro-form.component';

type TabHitos = 'catalogo' | 'registrar' | 'geodesia' | 'vertical' | 'ar';

const IDS_TABS: Record<TabHitos, string> = {
  catalogo: 'th-cat',
  registrar: 'th-reg',
  geodesia: 'th-geo',
  vertical: 'th-vert',
  ar: 'th-ar',
};

@Component({
  selector: 'app-hitos',
  imports: [
    FormsModule,
    HitoFichaDialogComponent,
    HitoEstadoDialogComponent,
    HitoRegistroFormComponent,
    Geodesia3dPanelComponent,
    CoexistenciaVerticalPanelComponent,
    AnclajesRaPanelComponent,
  ],
  template: `
    <div class="page-header">
      <div>
        <h1>
          {{
            session.puedeGestionarAr()
              ? 'Control Total de Hitos 3D, Geodesia y AR (HU-10 a HU-14)'
              : session.puedeGestionarHitos()
                ? 'Gestión de Hitos 3D, Geodesia y Ficha Integral (HU-10 a HU-14)'
                : 'Consulta de Hitos Patrimoniales 3D y Geodesia (HU-10 a HU-14)'
          }}
        </h1>
        <p>
          Catálogo filtrado, ficha integral (<span class="mono">HU-14</span>), geodesia 3D (<span
            class="mono"
            >HU-11</span
          >) y coexistencia vertical (<span class="mono">HU-13</span>).
        </p>
      </div>
    </div>

    @if (tab() === 'catalogo') {
      <section class="cascade-bar" aria-label="Selector territorial en cascada">
        <div class="cascade-bar-grid">
          <div class="field">
            <div class="cascade-label-row">
              <label for="fh-est">Estado</label>
              <span class="cascade-count">{{ estados().length }}</span>
            </div>
            <select
              id="fh-est"
              name="fEstado"
              [(ngModel)]="fEstado"
              (ngModelChange)="onFiltroEstado($event)"
            >
              <option value="">Todos</option>
              @for (e of estados(); track e) {
                <option [value]="e">{{ e }}</option>
              }
            </select>
          </div>
          <div class="field">
            <div class="cascade-label-row">
              <label for="fh-mun">Municipio</label>
              <span class="cascade-count">{{ municipios().length }}</span>
            </div>
            <select
              id="fh-mun"
              name="fMunicipio"
              [(ngModel)]="fMunicipio"
              (ngModelChange)="onFiltroMunicipio($event)"
            >
              <option value="">Todos</option>
              @for (m of municipios(); track m) {
                <option [value]="m">{{ m }}</option>
              }
            </select>
          </div>
          <div class="field">
            <div class="cascade-label-row">
              <label for="fh-par">Parroquia</label>
              <span class="cascade-count">{{ parroquias().length }}</span>
            </div>
            <select id="fh-par" name="fParroquia" [(ngModel)]="fParroquia">
              <option value="">Todas</option>
              @for (p of parroquias(); track p) {
                <option [value]="p">{{ p }}</option>
              }
            </select>
          </div>
        </div>
      </section>
    }

    <section class="card">
      <div
        class="tablist"
        role="tablist"
        aria-label="Submódulos de hitos 3D"
        (keydown)="onTabKeydown($event)"
      >
        <button
          type="button"
          role="tab"
          id="th-cat"
          [attr.aria-selected]="tab() === 'catalogo'"
          [attr.tabindex]="tab() === 'catalogo' ? 0 : -1"
          (click)="tab.set('catalogo')"
        >
          Catálogo y Ficha (HU-10/14)
        </button>

        @if (session.puedeGestionarHitos()) {
          <button
            type="button"
            role="tab"
            id="th-reg"
            [attr.aria-selected]="tab() === 'registrar'"
            [attr.tabindex]="tab() === 'registrar' ? 0 : -1"
            (click)="tab.set('registrar')"
          >
            Registrar Hito 3D (HU-12)
          </button>
        }

        <button
          type="button"
          role="tab"
          id="th-geo"
          [attr.aria-selected]="tab() === 'geodesia'"
          [attr.tabindex]="tab() === 'geodesia' ? 0 : -1"
          (click)="tab.set('geodesia')"
        >
          Geodesia 3D (HU-11)
        </button>

        <button
          type="button"
          role="tab"
          id="th-vert"
          [attr.aria-selected]="tab() === 'vertical'"
          [attr.tabindex]="tab() === 'vertical' ? 0 : -1"
          (click)="tab.set('vertical')"
        >
          Coexistencia Vertical (HU-13)
        </button>

        @if (session.puedeGestionarAr()) {
          <button
            type="button"
            role="tab"
            id="th-ar"
            [attr.aria-selected]="tab() === 'ar'"
            [attr.tabindex]="tab() === 'ar' ? 0 : -1"
            (click)="tab.set('ar')"
          >
            Anclajes RA (AR)
          </button>
        }
      </div>

      <div
        role="tabpanel"
        aria-labelledby="th-cat"
        [hidden]="tab() !== 'catalogo'"
        [attr.tabindex]="tab() === 'catalogo' ? 0 : null"
      >
        <div class="tabpanel-inner">
          <search>
            <form class="filter-bar" (submit)="buscar($event)">
              <div class="field">
                <label for="fh-cat">Categoría</label>
                <select id="fh-cat" name="fCategoria" [(ngModel)]="fCategoria">
                  <option value="">Todas</option>
                  @for (c of categorias; track c) {
                    <option [value]="c">{{ c }}</option>
                  }
                </select>
              </div>
              <div class="field">
                <label for="fh-op">Estado operativo</label>
                <select id="fh-op" name="fEstadoOp" [(ngModel)]="fEstadoOp">
                  <option value="">Todos</option>
                  @for (op of estadosOperativos; track op) {
                    <option [value]="op">{{ op }}</option>
                  }
                </select>
              </div>
              <div class="actions-row">
                <button type="submit" class="btn btn-primary" [disabled]="cargando()">
                  @if (cargando()) {
                    <span class="spinner" aria-hidden="true"></span>
                  }
                  <span>Filtrar</span>
                </button>
                <button type="button" class="btn" (click)="limpiarFiltros()">Limpiar</button>
              </div>
            </form>
          </search>

          @if (error()) {
            <div class="alert alert-error" role="alert">{{ error() }}</div>
          }

          <div
            class="table-wrapper"
            tabindex="0"
            role="region"
            aria-label="Catálogo de hitos 3D"
            [attr.aria-busy]="cargando()"
          >
            <table>
              <caption>
                Catálogo de Hitos 3D
                <span class="badge badge-neutral ms-2">{{ hitos().length }} resultados</span>
              </caption>
              <thead>
                <tr>
                  <th>Hito</th>
                  <th>Ubicación territorial</th>
                  <th>Coordenadas 3D</th>
                  <th>Categorías</th>
                  <th>Estado / Acceso</th>
                  <th>Acciones</th>
                </tr>
              </thead>
              <tbody>
                @if (cargando() && hitos().length === 0) {
                  @for (row of [1, 2, 3, 4]; track row) {
                    <tr>
                      <td data-label="Hito"><div class="skeleton skeleton-cell"></div></td>
                      <td data-label="Ubicación"><div class="skeleton skeleton-cell"></div></td>
                      <td data-label="Coordenadas 3D">
                        <div class="skeleton skeleton-cell"></div>
                      </td>
                      <td data-label="Categorías"><div class="skeleton skeleton-pill"></div></td>
                      <td data-label="Estado"><div class="skeleton skeleton-pill"></div></td>
                      <td data-label="Acciones"><div class="skeleton skeleton-cell"></div></td>
                    </tr>
                  }
                } @else {
                  @for (
                    h of hitos();
                    track h.nombreEstado + h.nombreMunicipio + h.nombreParroquia + h.nombreHito
                  ) {
                    <tr>
                      <th>{{ h.nombreHito }}</th>
                      <td data-label="Ubicación">
                        {{ h.nombreParroquia }}, {{ h.nombreMunicipio }}
                        <div class="muted">{{ h.nombreEstado }}</div>
                      </td>
                      <td data-label="Coordenadas 3D">
                        <div class="coord-cells">
                          <div class="coord-cell">
                            <span class="coord-key">Lat</span>
                            <span class="coord-val">{{ h.latitud }}</span>
                          </div>
                          <div class="coord-cell">
                            <span class="coord-key">Lon</span>
                            <span class="coord-val">{{ h.longitud }}</span>
                          </div>
                          <div class="coord-cell">
                            <span class="coord-key">Elev</span>
                            <span class="coord-val">{{ h.altitudMsnm }} m</span>
                          </div>
                        </div>
                      </td>
                      <td data-label="Categorías">
                        <div class="chip-list">
                          @for (c of h.categorias; track c) {
                            <span class="badge badge-accent">{{ c }}</span>
                          }
                        </div>
                      </td>
                      <td data-label="Estado">
                        <span
                          class="badge"
                          [class.badge-disponible]="h.estadoOperativo === 'disponible'"
                          [class.badge-restauracion]="h.estadoOperativo === 'en restauracion'"
                          [class.badge-clausurado]="
                            h.estadoOperativo === 'clausurado temporalmente'
                          "
                          [class.badge-cerrado]="h.estadoOperativo === 'cerrado permanentemente'"
                        >
                          {{ h.estadoOperativo }}
                        </span>
                        <div class="muted">
                          {{ h.libreAcceso ? 'Libre acceso' : 'Horario controlado' }}
                        </div>
                      </td>
                      <td data-label="Acciones">
                        <div class="actions-row">
                          <button
                            type="button"
                            class="btn btn-sm btn-primary"
                            (click)="
                              fichaDlg.abrir(
                                h.nombreEstado,
                                h.nombreMunicipio,
                                h.nombreParroquia,
                                h.nombreHito
                              )
                            "
                          >
                            Ficha (HU-14)
                          </button>
                          @if (session.puedeGestionarHitos()) {
                            <button
                              type="button"
                              class="btn btn-sm"
                              (click)="abrirEstado(h)"
                            >
                              Estado / Agenda
                            </button>
                          }
                          @if (session.puedeEliminarHito()) {
                            <button
                              type="button"
                              class="btn btn-sm btn-danger"
                              (click)="eliminarHito(h)"
                            >
                              Eliminar
                            </button>
                          }
                        </div>
                      </td>
                    </tr>
                  } @empty {
                    <tr>
                      <td colspan="6" class="empty-cell">
                        No hay hitos coincidentes con los filtros aplicados.
                      </td>
                    </tr>
                  }
                }
              </tbody>
            </table>
          </div>
        </div>
      </div>

      @if (session.puedeGestionarHitos()) {
        <div
          role="tabpanel"
          aria-labelledby="th-reg"
          [hidden]="tab() !== 'registrar'"
          [attr.tabindex]="tab() === 'registrar' ? 0 : null"
        >
          <div class="tabpanel-inner">
            <app-hito-registro-form #regForm (registrado)="onHitoCreado()" />
          </div>
        </div>
      }

      <div
        role="tabpanel"
        aria-labelledby="th-geo"
        [hidden]="tab() !== 'geodesia'"
        [attr.tabindex]="tab() === 'geodesia' ? 0 : null"
      >
        <div class="tabpanel-inner">
          <app-geodesia-3d-panel [hitos]="hitos()" />
        </div>
      </div>

      <div
        role="tabpanel"
        aria-labelledby="th-vert"
        [hidden]="tab() !== 'vertical'"
        [attr.tabindex]="tab() === 'vertical' ? 0 : null"
      >
        <div class="tabpanel-inner">
          <app-coexistencia-vertical-panel
            #vertPanel
            (seleccionarCoordenada)="usarCoordenadaVertical($event)"
          />
        </div>
      </div>

      @if (session.puedeGestionarAr()) {
        <div
          role="tabpanel"
          aria-labelledby="th-ar"
          [hidden]="tab() !== 'ar'"
          [attr.tabindex]="tab() === 'ar' ? 0 : null"
        >
          <div class="tabpanel-inner">
            <app-anclajes-ra-panel #arPanel [hitos]="hitos()" />
          </div>
        </div>
      }
    </section>

    <app-hito-ficha-dialog #fichaDlg />
    @if (session.puedeGestionarHitos()) {
      <app-hito-estado-dialog #estadoDlg (actualizado)="cargarCatalogo()" />
    }
  `,
})
export class HitosComponent implements OnInit {
  private readonly api = inject(ApiService);
  private readonly route = inject(ActivatedRoute);
  readonly session = inject(SessionService);

  @ViewChild('regForm') private regForm?: HitoRegistroFormComponent;
  @ViewChild('vertPanel') private vertPanel?: CoexistenciaVerticalPanelComponent;
  @ViewChild('arPanel') private arPanel?: AnclajesRaPanelComponent;
  @ViewChild('estadoDlg') private estadoDlg?: HitoEstadoDialogComponent;

  readonly tab = signal<TabHitos>('catalogo');
  readonly hitos = signal<HitoCatalogo[]>([]);
  readonly estados = signal<string[]>([]);
  readonly municipios = signal<string[]>([]);
  readonly parroquias = signal<string[]>([]);
  readonly cargando = signal(false);
  readonly error = signal<string | null>(null);

  readonly tabsVisibles = computed<TabHitos[]>(() => {
    const list: TabHitos[] = ['catalogo'];
    if (this.session.puedeGestionarHitos()) list.push('registrar');
    list.push('geodesia', 'vertical');
    if (this.session.puedeGestionarAr()) list.push('ar');
    return list;
  });

  readonly categorias = [
    'historico',
    'religioso',
    'natural',
    'gastronomico',
    'recreativo',
    'descanso',
  ];
  readonly estadosOperativos = [
    'disponible',
    'en restauracion',
    'clausurado temporalmente',
    'cerrado permanentemente',
  ];

  fEstado = '';
  fMunicipio = '';
  fParroquia = '';
  fCategoria = '';
  fEstadoOp = '';

  ngOnInit(): void {
    const qp = this.route.snapshot.queryParamMap;
    const t = qp.get('tab') as TabHitos | null;
    if (t && this.tabsVisibles().includes(t)) {
      this.tab.set(t);
    }
    this.fEstado = qp.get('estado') || '';
    this.fMunicipio = qp.get('municipio') || '';
    this.fParroquia = qp.get('parroquia') || '';

    this.api.listarEstados().subscribe((e) => this.estados.set(e));
    if (this.fEstado) {
      this.api.listarMunicipios(this.fEstado).subscribe((m) => this.municipios.set(m));
    }
    if (this.fEstado && this.fMunicipio) {
      this.api
        .listarParroquias(this.fEstado, this.fMunicipio)
        .subscribe((p) => this.parroquias.set(p));
    }
    this.cargarCatalogo();
  }

  onFiltroEstado(est: string): void {
    this.fMunicipio = '';
    this.fParroquia = '';
    this.parroquias.set([]);
    if (!est) {
      this.municipios.set([]);
      return;
    }
    this.api.listarMunicipios(est).subscribe((m) => this.municipios.set(m));
  }

  onFiltroMunicipio(mun: string): void {
    this.fParroquia = '';
    if (!this.fEstado || !mun) {
      this.parroquias.set([]);
      return;
    }
    this.api.listarParroquias(this.fEstado, mun).subscribe((p) => this.parroquias.set(p));
  }

  buscar(ev: Event): void {
    ev.preventDefault();
    this.cargarCatalogo();
  }

  limpiarFiltros(): void {
    this.fEstado = '';
    this.fMunicipio = '';
    this.fParroquia = '';
    this.fCategoria = '';
    this.fEstadoOp = '';
    this.municipios.set([]);
    this.parroquias.set([]);
    this.cargarCatalogo();
  }

  onTabKeydown(ev: KeyboardEvent): void {
    manejarTecladoTabs(ev, this.tabsVisibles(), this.tab(), (t) => this.tab.set(t), IDS_TABS);
  }

  cargarCatalogo(): void {
    this.cargando.set(true);
    this.error.set(null);
    this.api
      .listarHitos({
        estado: this.fEstado || undefined,
        municipio: this.fMunicipio || undefined,
        parroquia: this.fParroquia || undefined,
        categoria: this.fCategoria || undefined,
        estadoOperativo: this.fEstadoOp || undefined,
      })
      .subscribe({
        next: (list) => {
          this.cargando.set(false);
          this.hitos.set(list);
        },
        error: (err) => {
          this.cargando.set(false);
          this.error.set(extraerMensajeError(err));
        },
      });
  }

  abrirEstado(h: HitoCatalogo): void {
    this.estadoDlg?.abrir(
      h.nombreEstado,
      h.nombreMunicipio,
      h.nombreParroquia,
      h.nombreHito,
    );
  }

  eliminarHito(h: HitoCatalogo): void {
    this.error.set(null);
    this.api
      .eliminarHito(h.nombreEstado, h.nombreMunicipio, h.nombreParroquia, h.nombreHito)
      .subscribe({
        next: () => {
          this.cargarCatalogo();
          this.vertPanel?.cargar();
          this.arPanel?.cargar();
          this.session.mostrarNotificacion('info', `Hito "${h.nombreHito}" eliminado.`);
        },
        error: (err) => this.error.set(extraerMensajeError(err)),
      });
  }

  onHitoCreado(): void {
    this.cargarCatalogo();
    this.vertPanel?.cargar();
    this.arPanel?.cargar();
    this.tab.set('catalogo');
  }

  usarCoordenadaVertical(g: CoexistenciaVerticalGrupo): void {
    if (!this.session.puedeGestionarHitos()) return;
    const primero = g.hitos[0];
    if (!primero) return;
    this.regForm?.precargarCoordenadaVertical(
      g.latitud,
      g.longitud,
      Number(g.altitudMaxMsnm) + 5,
      primero.nombreEstado,
      primero.nombreMunicipio,
      primero.nombreParroquia,
    );
    this.tab.set('registrar');
  }
}
