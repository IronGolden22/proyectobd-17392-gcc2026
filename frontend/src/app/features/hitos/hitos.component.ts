import { Component, OnInit, ViewChild, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute } from '@angular/router';
import { ApiService } from '../../core/api.service';
import { CoexistenciaVerticalGrupo, HitoCatalogo, extraerMensajeError } from '../../core/models';
import { manejarTecladoTabs } from '../../core/tablist-keyboard.util';
import { CoexistenciaVerticalPanelComponent } from './coexistencia-vertical-panel.component';
import { Geodesia3dPanelComponent } from './geodesia-3d-panel.component';
import { HitoEstadoDialogComponent } from './hito-estado-dialog.component';
import { HitoFichaDialogComponent } from './hito-ficha-dialog.component';
import { HitoRegistroFormComponent } from './hito-registro-form.component';

type TabHitos = 'catalogo' | 'registrar' | 'geodesia' | 'vertical';

const ORDEN_TABS: readonly TabHitos[] = ['catalogo', 'registrar', 'geodesia', 'vertical'];
const IDS_TABS: Record<TabHitos, string> = {
  catalogo: 'th-cat',
  registrar: 'th-reg',
  geodesia: 'th-geo',
  vertical: 'th-vert',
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
  ],
  template: `
    <div class="page-header">
      <div>
        <h1>Hitos Patrimoniales 3D, Geodesia y Ficha Integral (HU-10 a HU-14)</h1>
        <p>
          Catálogo filtrado, registro 3D con unicidad por parroquia, coexistencia vertical, cálculo
          geodésico y control operativo.
        </p>
      </div>
    </div>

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
                <label for="fh-est">Estado</label>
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
                <label for="fh-mun">Municipio</label>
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
                <label for="fh-par">Parroquia</label>
                <select id="fh-par" name="fParroquia" [(ngModel)]="fParroquia">
                  <option value="">Todas</option>
                  @for (p of parroquias(); track p) {
                    <option [value]="p">{{ p }}</option>
                  }
                </select>
              </div>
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
                        <span class="mono">{{ h.latitud }}, {{ h.longitud }}</span>
                        <div class="mono muted">{{ h.altitudMsnm }} msnm</div>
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
                          <button
                            type="button"
                            class="btn btn-sm"
                            (click)="
                              estadoDlg.abrir(
                                h.nombreEstado,
                                h.nombreMunicipio,
                                h.nombreParroquia,
                                h.nombreHito
                              )
                            "
                          >
                            Estado / Agenda
                          </button>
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
    </section>

    <app-hito-ficha-dialog #fichaDlg />
    <app-hito-estado-dialog #estadoDlg (actualizado)="cargarCatalogo()" />
  `,
})
export class HitosComponent implements OnInit {
  private readonly api = inject(ApiService);
  private readonly route = inject(ActivatedRoute);

  @ViewChild('regForm') private regForm?: HitoRegistroFormComponent;
  @ViewChild('vertPanel') private vertPanel?: CoexistenciaVerticalPanelComponent;

  readonly tab = signal<TabHitos>('catalogo');
  readonly hitos = signal<HitoCatalogo[]>([]);
  readonly estados = signal<string[]>([]);
  readonly municipios = signal<string[]>([]);
  readonly parroquias = signal<string[]>([]);
  readonly cargando = signal(false);
  readonly error = signal<string | null>(null);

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
    const t = qp.get('tab');
    if (t === 'catalogo' || t === 'registrar' || t === 'geodesia' || t === 'vertical') {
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
    manejarTecladoTabs(ev, ORDEN_TABS, this.tab(), (t) => this.tab.set(t), IDS_TABS);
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

  onHitoCreado(): void {
    this.cargarCatalogo();
    this.vertPanel?.cargar();
    this.tab.set('catalogo');
  }

  usarCoordenadaVertical(g: CoexistenciaVerticalGrupo): void {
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
