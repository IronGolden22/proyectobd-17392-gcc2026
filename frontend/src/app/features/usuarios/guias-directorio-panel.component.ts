import { Component, ElementRef, OnInit, ViewChild, inject, input, output, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import {
  CuentaResumen,
  Guia,
  RutaAsignada,
  RutaCatalogo,
  extraerMensajeError,
} from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-guias-directorio-panel',
  imports: [FormsModule],
  template: `
    <div class="panel-header">
      <div>
        <h2>Directorio y Parametrización de Guías Turísticos (HU-03, HU-04, RM-13)</h2>
        <p class="muted">
          Búsqueda multi-criterio con <span class="mono">fn_buscar_guias_disponibles</span>,
          parametrización de idiomas/zona y protección <span class="mono">RM-13</span> de rutas
          acompañadas.
        </p>
      </div>
    </div>

    <search>
      <form class="filter-bar" (submit)="buscar($event)">
        <div class="field">
          <label for="fg-idioma">Idioma</label>
          <input
            id="fg-idioma"
            name="idioma"
            type="text"
            placeholder="Ej. Francés, Inglés"
            [(ngModel)]="fIdioma"
          />
        </div>
        <div class="field">
          <label for="fg-estado">Estado de zona</label>
          <select
            id="fg-estado"
            name="estadoZona"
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
          <label for="fg-mun">Municipio de zona</label>
          <select id="fg-mun" name="municipioZona" [(ngModel)]="fMunicipio">
            <option value="">Todos</option>
            @for (m of municipiosFiltro(); track m) {
              <option [value]="m">{{ m }}</option>
            }
          </select>
        </div>
        <div class="field">
          <label for="fg-esp">Especialidad</label>
          <input
            id="fg-esp"
            name="especialidad"
            type="text"
            placeholder="Ej. Cacao, Historia"
            [(ngModel)]="fEspecialidad"
          />
        </div>
        @if (!soloConsulta()) {
          <label class="choice-item">
            <input type="checkbox" name="incluirInactivos" [(ngModel)]="incluirInactivos" />
            <span>Incluir suspendidos/bloqueados</span>
          </label>
        }
        <div class="actions-row">
          <button type="submit" class="btn btn-primary">Buscar</button>
          <button type="button" class="btn" (click)="limpiarFiltros()">Limpiar</button>
        </div>
      </form>
    </search>

    @if (error()) {
      <div class="alert alert-error" role="alert">{{ error() }}</div>
    }

    <div class="table-wrapper" tabindex="0" role="region" aria-label="Listado de guías turísticos">
      <table>
        <thead>
          <tr>
            <th>RTN / Licencia</th>
            <th>Guía y Acreditación</th>
            <th>Zona asignada</th>
            <th>Idiomas / Especialidades</th>
            <th>Tarifa / Trayectoria</th>
            <th>Rutas (RM-13)</th>
            @if (!soloConsulta()) {
              <th>Acciones</th>
            }
          </tr>
        </thead>
        <tbody>
          @for (g of guias(); track g.nroRtn + g.codLicencia) {
            <tr>
              <th>
                <span class="mono">{{ g.nroRtn }}</span><br />
                <span class="muted mono">{{ g.codLicencia }}</span>
              </th>
              <td data-label="Guía">
                <strong>{{ g.nombres }} {{ g.apellidos }}</strong>
                <div class="muted">{{ g.acreditacionOficial }}</div>
                <span
                  class="badge mt-2"
                  [class.badge-activa]="g.estadoCuenta === 'activa'"
                  [class.badge-suspendida]="g.estadoCuenta === 'suspendida'"
                  [class.badge-bloqueada]="g.estadoCuenta === 'bloqueada'"
                >
                  {{ g.estadoCuenta }}
                </span>
              </td>
              <td data-label="Zona">{{ g.nombreMunicipioZona }}, {{ g.nombreEstadoZona }}</td>
              <td data-label="Idiomas / Esp.">
                <div class="chip-list">
                  @for (i of g.idiomasDominados; track i) {
                    <span class="badge badge-activa">{{ i }}</span>
                  }
                  @for (e of g.especialidades; track e) {
                    <span class="badge badge-neutral">{{ e }}</span>
                  }
                </div>
              </td>
              <td data-label="Tarifa">
                <span class="tabular">Bs. {{ g.tarifaHoraria }}/h</span><br />
                <span class="muted tabular">{{ g.anosTrayectoria }} años</span>
              </td>
              <td data-label="Rutas">
                <strong class="tabular">{{ g.cantidadRutas }} ruta(s)</strong>
                @for (r of g.rutasAsignadas; track r.nombreRuta + r.municipioOrigen) {
                  <div class="muted">{{ r.nombreRuta }}</div>
                }
              </td>
              @if (!soloConsulta()) {
                <td data-label="Acciones">
                  <div class="actions-row">
                    <button
                      type="button"
                      class="btn btn-sm btn-primary"
                      (click)="abrirParametrizacion(g)"
                    >
                      Idiomas / Zona / Rutas
                    </button>
                    <button type="button" class="btn btn-sm" (click)="solicitarContacto(g)">
                      Contacto
                    </button>
                  </div>
                </td>
              }
            </tr>
          } @empty {
            <tr>
              <td [attr.colspan]="soloConsulta() ? 6 : 7" class="empty-cell">
                No se encontraron guías para esos criterios.
              </td>
            </tr>
          }
        </tbody>
      </table>
    </div>

    <dialog #guiaDialog aria-labelledby="guia-dialog-title">
      <div class="dialog-header">
        <h1 id="guia-dialog-title">Parametrización y Rutas del Guía (HU-04 / RM-13)</h1>
        <button type="button" class="btn btn-sm" (click)="cerrarDialog()">Cerrar</button>
      </div>
      @if (guiaActiva(); as g) {
        <div class="dialog-body">
          <div class="dialog-meta-strip">
            <strong>{{ g.nombres }} {{ g.apellidos }}</strong>
            <span class="mono">{{ g.nroRtn }} / {{ g.codLicencia }}</span>
          </div>

          <form (submit)="guardarParametrizacion($event)">
            <div class="form-grid">
              <div class="field">
                <label for="pg-est">Estado de zona</label>
                <select
                  id="pg-est"
                  name="pEstado"
                  [(ngModel)]="pEstado"
                  (ngModelChange)="cargarMunicipiosParam($event)"
                  required
                >
                  @for (e of estados(); track e) {
                    <option [value]="e">{{ e }}</option>
                  }
                </select>
              </div>
              <div class="field">
                <label for="pg-mun">Municipio de zona</label>
                <select id="pg-mun" name="pMunicipio" [(ngModel)]="pMunicipio" required>
                  @for (m of municipiosParam(); track m) {
                    <option [value]="m">{{ m }}</option>
                  }
                </select>
              </div>
              <div class="field form-span-all">
                <label for="pg-idio">Idiomas dominados (separados por coma)</label>
                <input id="pg-idio" name="pIdiomas" type="text" [(ngModel)]="pIdiomas" required />
              </div>
              <div class="field form-span-all">
                <label for="pg-esp">Especialidades (separadas por coma)</label>
                <input id="pg-esp" name="pEsp" type="text" [(ngModel)]="pEspecialidades" />
              </div>
            </div>
            <div class="form-actions">
              <button type="submit" class="btn btn-primary" [disabled]="guardando()">
                @if (guardando()) {
                  <span class="spinner" aria-hidden="true"></span>
                }
                <span>{{ guardando() ? 'Guardando…' : 'Guardar idiomas y zona (HU-04)' }}</span>
              </button>
            </div>
          </form>

          <section class="sub-panel mt-4" aria-labelledby="rutas-rm13-title">
            <h3 id="rutas-rm13-title">Rutas acompañadas (<span class="mono">RM-13</span>)</h3>
            <p class="muted">
              La base de datos impide eliminar la última ruta asignada mediante el trigger diferible
              <span class="mono">trg_rm13_acompana_ruta_minimo</span>.
            </p>
            <ul class="detail-list mt-3">
              @for (
                r of g.rutasAsignadas;
                track r.estadoOrigen + r.municipioOrigen + r.nombreRuta
              ) {
                <li class="actions-row">
                  <span
                    ><strong>{{ r.nombreRuta }}</strong> ({{ r.municipioOrigen }},
                    {{ r.estadoOrigen }})</span
                  >
                  <button type="button" class="btn btn-sm btn-danger" (click)="quitarRuta(g, r)">
                    Quitar
                  </button>
                </li>
              }
            </ul>

            <div class="actions-row mt-3">
              <select
                class="select-inline"
                name="rutaAgregar"
                aria-label="Seleccionar ruta para asignar"
                [(ngModel)]="rutaAgregarKey"
              >
                <option value="">Asignar nueva ruta…</option>
                @for (
                  rc of rutasCatalogo();
                  track rc.estadoOrigen + '|' + rc.municipioOrigen + '|' + rc.nombreRuta
                ) {
                  <option
                    [value]="rc.estadoOrigen + '|' + rc.municipioOrigen + '|' + rc.nombreRuta"
                  >
                    {{ rc.nombreRuta }} ({{ rc.municipioOrigen }}, {{ rc.estadoOrigen }})
                  </option>
                }
              </select>
              <button type="button" class="btn btn-sm" (click)="agregarRuta(g)">
                Asignar ruta
              </button>
            </div>
          </section>

          @if (dialogError()) {
            <div class="alert alert-error mt-4" role="alert">{{ dialogError() }}</div>
          }

          <div class="dialog-actions">
            <button type="button" class="btn" autofocus (click)="cerrarDialog()">Cerrar</button>
          </div>
        </div>
      }
    </dialog>
  `,
})
export class GuiasDirectorioPanelComponent implements OnInit {
  private readonly api = inject(ApiService);
  private readonly session = inject(SessionService);

  readonly soloConsulta = input<boolean>(false);
  readonly editarContacto = output<CuentaResumen>();
  @ViewChild('guiaDialog') private guiaDialog?: ElementRef<HTMLDialogElement>;

  readonly guias = signal<Guia[]>([]);
  readonly estados = signal<string[]>([]);
  readonly municipiosFiltro = signal<string[]>([]);
  readonly municipiosParam = signal<string[]>([]);
  readonly rutasCatalogo = signal<RutaCatalogo[]>([]);
  readonly guiaActiva = signal<Guia | null>(null);
  readonly error = signal<string | null>(null);
  readonly dialogError = signal<string | null>(null);
  readonly guardando = signal(false);

  fIdioma = '';
  fEstado = '';
  fMunicipio = '';
  fEspecialidad = '';
  incluirInactivos = false;

  pEstado = '';
  pMunicipio = '';
  pIdiomas = '';
  pEspecialidades = '';
  rutaAgregarKey = '';

  ngOnInit(): void {
    this.api.listarEstados().subscribe((e) => this.estados.set(e));
    if (!this.soloConsulta()) {
      this.api.listarRutasCatalogo().subscribe((r) => this.rutasCatalogo.set(r));
    }
    this.ejecutarBusqueda();
  }

  onFiltroEstado(est: string): void {
    this.fMunicipio = '';
    if (!est) {
      this.municipiosFiltro.set([]);
      return;
    }
    this.api.listarMunicipios(est).subscribe((m) => this.municipiosFiltro.set(m));
  }

  buscar(ev: Event): void {
    ev.preventDefault();
    this.ejecutarBusqueda();
  }

  limpiarFiltros(): void {
    this.fIdioma = '';
    this.fEstado = '';
    this.fMunicipio = '';
    this.fEspecialidad = '';
    this.incluirInactivos = false;
    this.municipiosFiltro.set([]);
    this.ejecutarBusqueda();
  }

  ejecutarBusqueda(): void {
    this.error.set(null);
    this.api
      .buscarGuias({
        idioma: this.fIdioma.trim() || undefined,
        estadoZona: this.fEstado || undefined,
        municipioZona: this.fMunicipio || undefined,
        especialidad: this.fEspecialidad.trim() || undefined,
        incluirInactivos: this.incluirInactivos,
      })
      .subscribe({
        next: (list) => this.guias.set(list),
        error: (err) => this.error.set(extraerMensajeError(err)),
      });
  }

  abrirParametrizacion(g: Guia): void {
    this.guiaActiva.set(g);
    this.pEstado = g.nombreEstadoZona;
    this.pMunicipio = g.nombreMunicipioZona;
    this.pIdiomas = g.idiomasDominados.join(', ');
    this.pEspecialidades = g.especialidades.join(', ');
    this.dialogError.set(null);
    this.api.listarMunicipios(g.nombreEstadoZona).subscribe((m) => this.municipiosParam.set(m));
    this.guiaDialog?.nativeElement.showModal();
  }

  cargarMunicipiosParam(estado: string): void {
    this.pMunicipio = '';
    this.api.listarMunicipios(estado).subscribe((m) => this.municipiosParam.set(m));
  }

  cerrarDialog(): void {
    this.guiaDialog?.nativeElement.close();
  }

  guardarParametrizacion(ev: Event): void {
    ev.preventDefault();
    const g = this.guiaActiva();
    if (!g) return;
    const idiomas = this.pIdiomas
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean);
    const especialidades = this.pEspecialidades
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean);

    this.guardando.set(true);
    this.dialogError.set(null);
    this.api
      .parametrizarGuia(g.nroRtn, g.codLicencia, {
        nombreEstadoZona: this.pEstado,
        nombreMunicipioZona: this.pMunicipio,
        idiomas,
        especialidades,
      })
      .subscribe({
        next: (updated) => {
          this.guardando.set(false);
          this.guiaActiva.set(updated);
          this.ejecutarBusqueda();
          this.session.mostrarNotificacion(
            'success',
            `Parámetros de ${updated.nroRtn} actualizados (HU-04).`,
          );
        },
        error: (err) => {
          this.guardando.set(false);
          this.dialogError.set(extraerMensajeError(err));
        },
      });
  }

  agregarRuta(g: Guia): void {
    const parts = this.rutaAgregarKey.split('|');
    if (parts.length !== 3) return;
    this.dialogError.set(null);
    this.api
      .asignarRutaGuia(g.nroRtn, g.codLicencia, {
        estadoOrigen: parts[0],
        municipioOrigen: parts[1],
        nombreRuta: parts[2],
      })
      .subscribe({
        next: (updated) => {
          this.guiaActiva.set(updated);
          this.rutaAgregarKey = '';
          this.ejecutarBusqueda();
        },
        error: (err) => this.dialogError.set(extraerMensajeError(err)),
      });
  }

  quitarRuta(g: Guia, ruta: RutaAsignada): void {
    this.dialogError.set(null);
    this.api.removerRutaGuia(g.nroRtn, g.codLicencia, ruta).subscribe({
      next: (updated) => {
        this.guiaActiva.set(updated);
        this.ejecutarBusqueda();
      },
      error: (err) => this.dialogError.set(extraerMensajeError(err)),
    });
  }

  solicitarContacto(g: Guia): void {
    this.editarContacto.emit({
      tipoActor: 'GUIA_TURISTICO',
      identificador: g.nroRtn,
      codLicencia: g.codLicencia,
      nombreMostrar: `${g.nombres} ${g.apellidos}`,
      detalleSecundario: `${g.nombreMunicipioZona}, ${g.nombreEstadoZona}`,
      correoContacto: g.correoContacto,
      telefonoContacto: g.telefonoContacto,
      telefonoEmergencia: g.telefonoEmergencia,
      estadoCuenta: g.estadoCuenta,
    });
  }
}
