import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { ApiService } from '../../core/api.service';
import {
  actualizarCampoAlSalir,
  limpiarErrorAlEscribir,
  sincronizarValidacionFormulario,
} from '../../core/form-validation.util';
import { JerarquiaTerritorial, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-territorio',
  imports: [FormsModule, RouterLink],
  template: `
    <div class="page-header">
      <div>
        <h1>Jerarquía Político-Territorial (HU-09, RM-01, RM-02)</h1>
        <p>
          @if (session.puedeGestionarTerritorio()) {
            Consulta y registro atómico
            <span class="mono">Estado → Municipio → Parroquia</span> mediante
            <span class="mono">ga_sp_registrar_jerarquia_territorial</span> garantizando
            participación total (<span class="mono">RM-01</span>, <span class="mono">RM-02</span>) y
            soporte de municipios homónimos.
          } @else {
            Modo consulta de la división político-territorial (<span class="mono"
              >Estado → Municipio → Parroquia</span
            >) y disponibilidad de hitos.
          }
        </p>
      </div>
    </div>

    <div [class.two-col-wide]="session.puedeGestionarTerritorio()">
      <section class="card" aria-labelledby="terr-list-title">
        <h2 id="terr-list-title">
          Explorador Territorial (<span class="mono">fn_listar_jerarquia_territorial</span>)
        </h2>

        <search>
          <form class="filter-bar" (submit)="buscar($event)">
            <div class="field">
              <div class="cascade-label-row">
                <label for="ft-est">Estado</label>
                <span class="cascade-count">{{ estados().length }}</span>
              </div>
              <select
                id="ft-est"
                name="estadoFiltro"
                [(ngModel)]="estadoFiltro"
                (ngModelChange)="onFiltroEstado($event)"
              >
                <option value="">Todos los estados</option>
                @for (e of estados(); track e) {
                  <option [value]="e">{{ e }}</option>
                }
              </select>
            </div>
            <div class="field">
              <label for="ft-mun">Municipio</label>
              <input
                id="ft-mun"
                name="municipioFiltro"
                type="text"
                [(ngModel)]="municipioFiltro"
                placeholder="Ej. Libertador, Sucre"
              />
            </div>
            <button type="submit" class="btn btn-primary">Filtrar</button>
          </form>
        </search>

        @if (homonimos().length > 0) {
          <div class="alert alert-info">
            <div>
              <strong>Municipios homónimos detectados:</strong>
              {{ homonimos().join(', ') }}
            </div>
          </div>
        }

        @if (error()) {
          <div class="alert alert-error" role="alert">{{ error() }}</div>
        }

        <div class="table-wrapper" tabindex="0" role="region" aria-labelledby="terr-list-title">
          <table>
            <caption>
              Parroquias registradas
              <span class="badge badge-neutral ms-2 tabular"
                >{{ jerarquia().length }} resultados</span
              >
            </caption>
            <thead>
              <tr>
                <th>Estado</th>
                <th>Municipio</th>
                <th>Parroquia</th>
                <th>Hitos (Disp. / Total)</th>
                <th>Acción</th>
              </tr>
            </thead>
            <tbody>
              @for (
                item of jerarquia();
                track item.nombreEstado + '|' + item.nombreMunicipio + '|' + item.nombreParroquia
              ) {
                <tr>
                  <th>{{ item.nombreEstado }}</th>
                  <td data-label="Municipio">
                    {{ item.nombreMunicipio }}
                    @if (esHomonimo(item.nombreMunicipio)) {
                      <span class="badge badge-accent ms-2">Homónimo</span>
                    }
                  </td>
                  <td data-label="Parroquia">{{ item.nombreParroquia }}</td>
                  <td data-label="Hitos">
                    <span class="badge badge-disponible tabular">{{ item.hitosDisponibles }}</span>
                    <span class="tabular ms-2">/ {{ item.totalHitos }}</span>
                  </td>
                  <td data-label="Acción">
                    <div class="actions-row">
                      <a
                        class="btn btn-sm"
                        routerLink="/hitos"
                        [queryParams]="{
                          estado: item.nombreEstado,
                          municipio: item.nombreMunicipio,
                          parroquia: item.nombreParroquia,
                        }"
                      >
                        Ver hitos
                      </a>
                      @if (session.puedeEliminarTerritorio()) {
                        <button
                          type="button"
                          class="btn btn-sm btn-danger"
                          (click)="eliminarParroquia(item)"
                        >
                          Eliminar
                        </button>
                      }
                    </div>
                  </td>
                </tr>
              } @empty {
                <tr>
                  <td colspan="5" class="empty-cell">
                    No hay parroquias registradas para este filtro.
                  </td>
                </tr>
              }
            </tbody>
          </table>
        </div>
      </section>

      @if (session.puedeGestionarTerritorio()) {
        <section class="card" aria-labelledby="terr-reg-title">
        <h2 id="terr-reg-title">Registrar Jerarquía Territorial (HU-09)</h2>
        <p class="muted">
          Inserta de forma atómica e idempotente el Estado, el Municipio y la Parroquia en una sola
          transacción para satisfacer los triggers diferibles <span class="mono">RM-01</span> y
          <span class="mono">RM-02</span>.
        </p>

        <form (submit)="registrar($event)" novalidate>
          <div class="field">
            <div class="cascade-label-row">
              <label for="reg-est">Estado <span aria-hidden="true">*</span></label>
              <span class="cascade-count">{{ estados().length }}</span>
            </div>
            <input
              id="reg-est"
              name="nombreEstado"
              type="text"
              list="dl-estados"
              required
              data-error="reg-est-err"
              [(ngModel)]="nuevoEstado"
              (ngModelChange)="cargarMunicipiosSugeridos($event)"
              (blur)="onBlur($event)"
              (input)="onInput($event)"
            />
            <datalist id="dl-estados">
              @for (e of estados(); track e) {
                <option [value]="e"></option>
              }
            </datalist>
            <div id="reg-est-err" class="error-msg">El estado es obligatorio.</div>
          </div>

          <div class="field">
            <div class="cascade-label-row">
              <label for="reg-mun">Municipio <span aria-hidden="true">*</span></label>
              <span class="cascade-count">{{ municipiosSugeridos().length }}</span>
            </div>
            <input
              id="reg-mun"
              name="nombreMunicipio"
              type="text"
              list="dl-municipios"
              required
              data-error="reg-mun-err"
              [(ngModel)]="nuevoMunicipio"
              (blur)="onBlur($event)"
              (input)="onInput($event)"
            />
            <datalist id="dl-municipios">
              @for (m of municipiosSugeridos(); track m) {
                <option [value]="m"></option>
              }
            </datalist>
            <div id="reg-mun-err" class="error-msg">El municipio es obligatorio.</div>
          </div>

          <div class="field">
            <label for="reg-par">Parroquia <span aria-hidden="true">*</span></label>
            <input
              id="reg-par"
              name="nombreParroquia"
              type="text"
              required
              data-error="reg-par-err"
              [(ngModel)]="nuevaParroquia"
              (blur)="onBlur($event)"
              (input)="onInput($event)"
            />
            <div id="reg-par-err" class="error-msg">La parroquia es obligatoria.</div>
          </div>

          @if (regError()) {
            <div class="alert alert-error" role="alert">{{ regError() }}</div>
          }
          @if (registrado(); as r) {
            <div class="alert alert-success">
              Jerarquía registrada: <strong>{{ r.nombreParroquia }}</strong>,
              {{ r.nombreMunicipio }}, {{ r.nombreEstado }}.
            </div>
          }

          <div class="form-actions">
            <button type="submit" class="btn btn-primary" [disabled]="guardando()">
              @if (guardando()) {
                <span class="spinner" aria-hidden="true"></span>
              }
              <span>{{
                guardando() ? 'Registrando…' : 'Registrar Estado → Municipio → Parroquia'
              }}</span>
            </button>
          </div>
        </form>
        </section>
      }
    </div>
  `,
})
export class TerritorioComponent implements OnInit {
  private readonly api = inject(ApiService);
  readonly session = inject(SessionService);

  readonly jerarquia = signal<JerarquiaTerritorial[]>([]);
  readonly estados = signal<string[]>([]);
  readonly municipiosSugeridos = signal<string[]>([]);
  readonly error = signal<string | null>(null);
  readonly regError = signal<string | null>(null);
  readonly registrado = signal<JerarquiaTerritorial | null>(null);
  readonly guardando = signal(false);

  estadoFiltro = '';
  municipioFiltro = '';
  nuevoEstado = '';
  nuevoMunicipio = '';
  nuevaParroquia = '';

  readonly homonimos = computed(() => {
    const mapa = new Map<string, Set<string>>();
    for (const row of this.jerarquia()) {
      const m = row.nombreMunicipio.trim();
      if (!mapa.has(m)) mapa.set(m, new Set());
      mapa.get(m)!.add(row.nombreEstado);
    }
    const res: string[] = [];
    for (const [mun, ests] of mapa.entries()) {
      if (ests.size > 1) {
        res.push(`${mun} (${Array.from(ests).join(', ')})`);
      }
    }
    return res;
  });

  ngOnInit(): void {
    this.cargarCatalogos();
    this.cargarJerarquia();
  }

  cargarCatalogos(): void {
    this.api.listarEstados().subscribe((e) => this.estados.set(e));
    this.api.listarMunicipios().subscribe((m) => this.municipiosSugeridos.set(m));
  }

  onFiltroEstado(_estado: string): void {
    this.cargarJerarquia();
  }

  buscar(ev: Event): void {
    ev.preventDefault();
    this.cargarJerarquia();
  }

  cargarJerarquia(): void {
    this.error.set(null);
    this.api
      .listarJerarquia(this.estadoFiltro || undefined, this.municipioFiltro.trim() || undefined)
      .subscribe({
        next: (list) => this.jerarquia.set(list),
        error: (err) => this.error.set(extraerMensajeError(err)),
      });
  }

  cargarMunicipiosSugeridos(estado: string): void {
    this.api
      .listarMunicipios(estado.trim() || undefined)
      .subscribe((m) => this.municipiosSugeridos.set(m));
  }

  esHomonimo(municipio: string): boolean {
    const estadosSet = new Set(
      this.jerarquia()
        .filter((x) => x.nombreMunicipio === municipio)
        .map((x) => x.nombreEstado),
    );
    return estadosSet.size > 1;
  }

  onBlur(ev: Event): void {
    actualizarCampoAlSalir(ev.target);
  }
  onInput(ev: Event): void {
    limpiarErrorAlEscribir(ev.target);
  }

  registrar(ev: Event): void {
    ev.preventDefault();
    const form = ev.currentTarget as HTMLFormElement;
    if (!sincronizarValidacionFormulario(form)) return;
    this.guardando.set(true);
    this.regError.set(null);
    this.registrado.set(null);

    this.api
      .registrarJerarquia({
        nombreEstado: this.nuevoEstado.trim(),
        nombreMunicipio: this.nuevoMunicipio.trim(),
        nombreParroquia: this.nuevaParroquia.trim(),
      })
      .subscribe({
        next: (res) => {
          this.guardando.set(false);
          this.registrado.set(res);
          this.nuevaParroquia = '';
          this.cargarCatalogos();
          this.cargarJerarquia();
          this.session.mostrarNotificacion(
            'success',
            `Parroquia ${res.nombreParroquia} registrada en ${res.nombreMunicipio}, ${res.nombreEstado}.`,
          );
        },
        error: (err) => {
          this.guardando.set(false);
          this.regError.set(extraerMensajeError(err));
        },
      });
  }

  eliminarParroquia(item: JerarquiaTerritorial): void {
    this.error.set(null);
    this.api
      .eliminarParroquia(item.nombreEstado, item.nombreMunicipio, item.nombreParroquia)
      .subscribe({
        next: () => {
          this.cargarCatalogos();
          this.cargarJerarquia();
          this.session.mostrarNotificacion(
            'info',
            `Parroquia ${item.nombreParroquia} eliminada.`,
          );
        },
        error: (err) => this.error.set(extraerMensajeError(err)),
      });
  }
}
