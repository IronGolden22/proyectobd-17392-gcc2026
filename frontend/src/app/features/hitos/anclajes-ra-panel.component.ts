import { Component, OnInit, inject, input, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import {
  actualizarCampoAlSalir,
  limpiarErrorAlEscribir,
  sincronizarValidacionFormulario,
} from '../../core/form-validation.util';
import { AnclajeRaAdmin, HitoCatalogo, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-anclajes-ra-panel',
  imports: [FormsModule],
  template: `
    <section class="sub-panel-plain" aria-labelledby="ar-title">
      <div class="panel-header">
        <div>
          <h2 id="ar-title">Control Total de Anclajes de Realidad Aumentada (AR)</h2>
          <p class="muted">
            Administración de recursos 3D geolocalizados (<span class="mono"
              >punto_anclaje_ra</span
            >) vinculados a hitos patrimoniales.
          </p>
        </div>
        <button type="button" class="btn btn-sm" (click)="cargar()">Actualizar</button>
      </div>

      @if (error()) {
        <div class="alert alert-error" role="alert">{{ error() }}</div>
      }

      <div class="two-col-wide">
        <div>
          <div class="table-wrapper" tabindex="0" role="region" aria-label="Anclajes RA">
            <table>
              <caption>
                Puntos de anclaje RA registrados
                <span class="badge badge-neutral ms-2">{{ anclajes().length }} recursos</span>
              </caption>
              <thead>
                <tr>
                  <th>Recurso 3D</th>
                  <th>Hito asociado</th>
                  <th>Coordenadas RA / Suelo</th>
                  <th>Orientación (Az / Inc / Rot)</th>
                  <th>Radio / Escala</th>
                  <th>Acciones</th>
                </tr>
              </thead>
              <tbody>
                @for (
                  a of anclajes();
                  track a.nombreEstado +
                    '|' +
                    a.nombreMunicipio +
                    '|' +
                    a.nombreParroquia +
                    '|' +
                    a.nombreHito +
                    '|' +
                    a.codigoRecurso3d
                ) {
                  <tr>
                    <th>
                      <span class="mono">{{ a.codigoRecurso3d }}</span>
                    </th>
                    <td data-label="Hito">
                      <strong>{{ a.nombreHito }}</strong>
                      <div class="muted">
                        {{ a.nombreParroquia }}, {{ a.nombreMunicipio }}, {{ a.nombreEstado }}
                      </div>
                    </td>
                    <td data-label="Coordenadas">
                      <span class="mono">{{ a.latitudRa }}, {{ a.longitudRa }}</span>
                      <div class="muted mono">Suelo: {{ a.altitudSuelo }} m</div>
                    </td>
                    <td data-label="Orientación">
                      <span class="mono"
                        >{{ a.azimut }}° / {{ a.inclinacion }}° / {{ a.rotacion }}°</span
                      >
                    </td>
                    <td data-label="Radio / Escala">
                      <span class="mono">{{ a.radioActivacionM }} m</span>
                      <div class="muted mono">{{ a.escalaVisual }}×</div>
                    </td>
                    <td data-label="Acciones">
                      <div class="actions-row">
                        <button type="button" class="btn btn-sm" (click)="editar(a)">Editar</button>
                        <button type="button" class="btn btn-sm btn-danger" (click)="eliminar(a)">
                          Eliminar
                        </button>
                      </div>
                    </td>
                  </tr>
                } @empty {
                  <tr>
                    <td colspan="6" class="empty-cell">No hay anclajes RA registrados.</td>
                  </tr>
                }
              </tbody>
            </table>
          </div>
        </div>

        <section class="sub-panel" aria-labelledby="ar-form-title">
          <h3 id="ar-form-title">
            {{ modoEdicion() ? 'Editar Anclaje RA' : 'Registrar Nuevo Anclaje RA' }}
          </h3>

          <form (submit)="guardar($event)" novalidate>
            <div class="field">
              <label for="ar-hito">Hito 3D destino <span aria-hidden="true">*</span></label>
              <select
                id="ar-hito"
                name="hitoKey"
                required
                [disabled]="modoEdicion()"
                data-error="ar-hito-err"
                [(ngModel)]="hitoKey"
                (ngModelChange)="onHitoSeleccionado($event)"
              >
                <option value="">Selecciona un hito…</option>
                @for (
                  h of hitos();
                  track h.nombreEstado +
                    '|' +
                    h.nombreMunicipio +
                    '|' +
                    h.nombreParroquia +
                    '|' +
                    h.nombreHito
                ) {
                  <option
                    [value]="
                      h.nombreEstado +
                      '|' +
                      h.nombreMunicipio +
                      '|' +
                      h.nombreParroquia +
                      '|' +
                      h.nombreHito
                    "
                  >
                    {{ h.nombreHito }} ({{ h.nombreParroquia }}, {{ h.nombreEstado }})
                  </option>
                }
              </select>
              <div id="ar-hito-err" class="error-msg">Selecciona un hito.</div>
            </div>

            <div class="field">
              <label for="ar-cod">Código recurso 3D <span aria-hidden="true">*</span></label>
              <input
                id="ar-cod"
                name="codigoRecurso3d"
                type="text"
                required
                [readonly]="modoEdicion()"
                autocorrect="off"
                autocapitalize="characters"
                spellcheck="false"
                data-error="ar-cod-err"
                [(ngModel)]="codigoRecurso3d"
                placeholder="Ej. AR-PANTEON-3D-01"
                (blur)="onBlur($event)"
                (input)="onInput($event)"
              />
              <div id="ar-cod-err" class="error-msg">El código de recurso 3D es obligatorio.</div>
            </div>

            <div class="form-grid">
              <div class="field">
                <label for="ar-lat">Latitud RA <span aria-hidden="true">*</span></label>
                <input
                  id="ar-lat"
                  name="latitudRa"
                  type="number"
                  step="0.000001"
                  min="-90"
                  max="90"
                  required
                  [(ngModel)]="latitudRa"
                />
              </div>
              <div class="field">
                <label for="ar-lon">Longitud RA <span aria-hidden="true">*</span></label>
                <input
                  id="ar-lon"
                  name="longitudRa"
                  type="number"
                  step="0.000001"
                  min="-180"
                  max="180"
                  required
                  [(ngModel)]="longitudRa"
                />
              </div>
              <div class="field">
                <label for="ar-alt">Altitud suelo (m) <span aria-hidden="true">*</span></label>
                <input
                  id="ar-alt"
                  name="altitudSuelo"
                  type="number"
                  step="0.01"
                  required
                  [(ngModel)]="altitudSuelo"
                />
              </div>
              <div class="field">
                <label for="ar-az">Azimut (0-360°) <span aria-hidden="true">*</span></label>
                <input
                  id="ar-az"
                  name="azimut"
                  type="number"
                  step="0.01"
                  min="0"
                  max="360"
                  required
                  [(ngModel)]="azimut"
                />
              </div>
              <div class="field">
                <label for="ar-inc">Inclinación (°) <span aria-hidden="true">*</span></label>
                <input
                  id="ar-inc"
                  name="inclinacion"
                  type="number"
                  step="0.01"
                  required
                  [(ngModel)]="inclinacion"
                />
              </div>
              <div class="field">
                <label for="ar-rot">Rotación (°) <span aria-hidden="true">*</span></label>
                <input
                  id="ar-rot"
                  name="rotacion"
                  type="number"
                  step="0.01"
                  required
                  [(ngModel)]="rotacion"
                />
              </div>
              <div class="field">
                <label for="ar-rad">Radio activ. (m) <span aria-hidden="true">*</span></label>
                <input
                  id="ar-rad"
                  name="radioActivacionM"
                  type="number"
                  step="0.01"
                  min="0.01"
                  required
                  [(ngModel)]="radioActivacionM"
                />
              </div>
              <div class="field">
                <label for="ar-esc">Escala visual <span aria-hidden="true">*</span></label>
                <input
                  id="ar-esc"
                  name="escalaVisual"
                  type="number"
                  step="0.001"
                  min="0.001"
                  required
                  [(ngModel)]="escalaVisual"
                />
              </div>
            </div>

            @if (formError()) {
              <div class="alert alert-error mt-4" role="alert">{{ formError() }}</div>
            }

            <div class="form-actions">
              @if (modoEdicion()) {
                <button type="button" class="btn" (click)="resetForm()">Cancelar edición</button>
              }
              <button type="submit" class="btn btn-primary" [disabled]="guardando()">
                @if (guardando()) {
                  <span class="spinner" aria-hidden="true"></span>
                }
                <span>{{
                  guardando()
                    ? 'Guardando…'
                    : modoEdicion()
                      ? 'Actualizar anclaje RA'
                      : 'Registrar anclaje RA'
                }}</span>
              </button>
            </div>
          </form>
        </section>
      </div>
    </section>
  `,
})
export class AnclajesRaPanelComponent implements OnInit {
  private readonly api = inject(ApiService);
  private readonly session = inject(SessionService);

  readonly hitos = input<HitoCatalogo[]>([]);
  readonly anclajes = signal<AnclajeRaAdmin[]>([]);
  readonly error = signal<string | null>(null);
  readonly formError = signal<string | null>(null);
  readonly guardando = signal(false);
  readonly modoEdicion = signal(false);

  hitoKey = '';
  codigoRecurso3d = '';
  latitudRa = 10.506082;
  longitudRa = -66.912688;
  altitudSuelo = 1.5;
  azimut = 180;
  inclinacion = 0;
  rotacion = 0;
  radioActivacionM = 25;
  escalaVisual = 1.0;

  ngOnInit(): void {
    this.cargar();
  }

  cargar(): void {
    this.error.set(null);
    this.api.listarAnclajesRa().subscribe({
      next: (list) => this.anclajes.set(list),
      error: (err) => this.error.set(extraerMensajeError(err)),
    });
  }

  onHitoSeleccionado(key: string): void {
    const parts = key.split('|');
    if (parts.length !== 4) return;
    const hito = this.hitos().find(
      (h) =>
        h.nombreEstado === parts[0] &&
        h.nombreMunicipio === parts[1] &&
        h.nombreParroquia === parts[2] &&
        h.nombreHito === parts[3],
    );
    if (hito && !this.modoEdicion()) {
      this.latitudRa = Number(hito.latitud);
      this.longitudRa = Number(hito.longitud);
    }
  }

  editar(a: AnclajeRaAdmin): void {
    this.modoEdicion.set(true);
    this.formError.set(null);
    this.hitoKey = `${a.nombreEstado}|${a.nombreMunicipio}|${a.nombreParroquia}|${a.nombreHito}`;
    this.codigoRecurso3d = a.codigoRecurso3d;
    this.latitudRa = Number(a.latitudRa);
    this.longitudRa = Number(a.longitudRa);
    this.altitudSuelo = Number(a.altitudSuelo);
    this.azimut = Number(a.azimut);
    this.inclinacion = Number(a.inclinacion);
    this.rotacion = Number(a.rotacion);
    this.radioActivacionM = Number(a.radioActivacionM);
    this.escalaVisual = Number(a.escalaVisual);
  }

  resetForm(): void {
    this.modoEdicion.set(false);
    this.formError.set(null);
    this.codigoRecurso3d = '';
  }

  eliminar(a: AnclajeRaAdmin): void {
    this.error.set(null);
    this.api
      .eliminarAnclajeRa(
        a.nombreEstado,
        a.nombreMunicipio,
        a.nombreParroquia,
        a.nombreHito,
        a.codigoRecurso3d,
      )
      .subscribe({
        next: () => {
          this.cargar();
          this.session.mostrarNotificacion(
            'info',
            `Anclaje RA ${a.codigoRecurso3d} eliminado correctamente.`,
          );
        },
        error: (err) => this.error.set(extraerMensajeError(err)),
      });
  }

  onBlur(ev: Event): void {
    actualizarCampoAlSalir(ev.target);
  }

  onInput(ev: Event): void {
    limpiarErrorAlEscribir(ev.target);
  }

  guardar(ev: Event): void {
    ev.preventDefault();
    const form = ev.currentTarget as HTMLFormElement;
    if (!sincronizarValidacionFormulario(form)) return;
    const parts = this.hitoKey.split('|');
    if (parts.length !== 4) {
      this.formError.set('Debes seleccionar un hito destino.');
      return;
    }

    const req = {
      nombreEstado: parts[0],
      nombreMunicipio: parts[1],
      nombreParroquia: parts[2],
      nombreHito: parts[3],
      codigoRecurso3d: this.codigoRecurso3d.trim(),
      latitudRa: Number(this.latitudRa),
      longitudRa: Number(this.longitudRa),
      altitudSuelo: Number(this.altitudSuelo),
      azimut: Number(this.azimut),
      inclinacion: Number(this.inclinacion),
      rotacion: Number(this.rotacion),
      radioActivacionM: Number(this.radioActivacionM),
      escalaVisual: Number(this.escalaVisual),
    };

    this.guardando.set(true);
    this.formError.set(null);
    const op$ = this.modoEdicion()
      ? this.api.actualizarAnclajeRa(req)
      : this.api.crearAnclajeRa(req);

    op$.subscribe({
      next: (saved) => {
        this.guardando.set(false);
        this.resetForm();
        this.cargar();
        this.session.mostrarNotificacion(
          'success',
          `Anclaje RA ${saved.codigoRecurso3d} guardado en ${saved.nombreHito}.`,
        );
      },
      error: (err) => {
        this.guardando.set(false);
        this.formError.set(extraerMensajeError(err));
      },
    });
  }
}
