import { Component, OnInit, inject, output, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import {
  actualizarCampoAlSalir,
  limpiarErrorAlEscribir,
  sincronizarValidacionFormulario,
} from '../../core/form-validation.util';
import { HitoFichaIntegral, ValidacionUnicidadHito, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-hito-registro-form',
  imports: [FormsModule],
  template: `
    <section class="sub-panel-plain" aria-labelledby="reg-hito-title">
      <div class="panel-header">
        <div>
          <h2 id="reg-hito-title">Registrar Nuevo Hito 3D (HU-10, HU-12, HU-13, HU-14)</h2>
          <p class="muted">
            Invoca <span class="mono">sp_registrar_hito_completo</span> validando categorías (<span
              class="mono"
              >HU-10</span
            >), unicidad local (<span class="mono">HU-12</span>), coordenada 3D (<span class="mono"
              >HU-13</span
            >) y horarios obligatorios si no es de libre acceso (<span class="mono">HU-14</span>).
          </p>
        </div>
      </div>

      <form (submit)="registrar($event)" novalidate>
        <div class="form-grid">
          <div class="field">
            <label for="rh-est">Estado <span aria-hidden="true">*</span></label>
            <select
              id="rh-est"
              name="estado"
              required
              data-error="rh-est-err"
              [(ngModel)]="estado"
              (ngModelChange)="onEstado($event)"
              (blur)="onBlur($event)"
            >
              <option value="">Selecciona estado…</option>
              @for (e of estados(); track e) {
                <option [value]="e">{{ e }}</option>
              }
            </select>
            <div id="rh-est-err" class="error-msg">Obligatorio.</div>
          </div>

          <div class="field">
            <label for="rh-mun">Municipio <span aria-hidden="true">*</span></label>
            <select
              id="rh-mun"
              name="municipio"
              required
              data-error="rh-mun-err"
              [(ngModel)]="municipio"
              (ngModelChange)="onMunicipio($event)"
              (blur)="onBlur($event)"
            >
              <option value="">Selecciona municipio…</option>
              @for (m of municipios(); track m) {
                <option [value]="m">{{ m }}</option>
              }
            </select>
            <div id="rh-mun-err" class="error-msg">Obligatorio.</div>
          </div>

          <div class="field">
            <label for="rh-par">Parroquia <span aria-hidden="true">*</span></label>
            <select
              id="rh-par"
              name="parroquia"
              required
              data-error="rh-par-err"
              [(ngModel)]="parroquia"
              (ngModelChange)="verificarUnicidad()"
              (blur)="onBlur($event)"
            >
              <option value="">Selecciona parroquia…</option>
              @for (p of parroquias(); track p) {
                <option [value]="p">{{ p }}</option>
              }
            </select>
            <div id="rh-par-err" class="error-msg">Obligatorio.</div>
          </div>

          <div class="field">
            <label for="rh-nom"
              >Nombre del Hito (único en parroquia HU-12) <span aria-hidden="true">*</span></label
            >
            <input
              id="rh-nom"
              name="nombreHito"
              type="text"
              required
              data-error="rh-nom-err"
              [(ngModel)]="nombreHito"
              (blur)="onBlur($event); verificarUnicidad()"
              (input)="onInput($event)"
            />
            <div id="rh-nom-err" class="error-msg">Obligatorio.</div>
          </div>

          <div class="field">
            <label for="rh-lat">Latitud [-90, 90] <span aria-hidden="true">*</span></label>
            <input
              id="rh-lat"
              name="latitud"
              type="number"
              step="0.000001"
              min="-90"
              max="90"
              required
              data-error="rh-lat-err"
              [(ngModel)]="latitud"
              (blur)="onBlur($event); verificarUnicidad()"
              (input)="onInput($event)"
            />
            <div id="rh-lat-err" class="error-msg">Rango [-90, 90].</div>
          </div>

          <div class="field">
            <label for="rh-lon">Longitud [-180, 180] <span aria-hidden="true">*</span></label>
            <input
              id="rh-lon"
              name="longitud"
              type="number"
              step="0.000001"
              min="-180"
              max="180"
              required
              data-error="rh-lon-err"
              [(ngModel)]="longitud"
              (blur)="onBlur($event); verificarUnicidad()"
              (input)="onInput($event)"
            />
            <div id="rh-lon-err" class="error-msg">Rango [-180, 180].</div>
          </div>

          <div class="field">
            <label for="rh-alt"
              >Altitud (msnm) [-500, 9000] <span aria-hidden="true">*</span></label
            >
            <input
              id="rh-alt"
              name="altitudMsnm"
              type="number"
              step="0.01"
              min="-500"
              max="9000"
              required
              data-error="rh-alt-err"
              [(ngModel)]="altitudMsnm"
              (blur)="onBlur($event); verificarUnicidad()"
              (input)="onInput($event)"
            />
            <div id="rh-alt-err" class="error-msg">Rango [-500, 9000].</div>
          </div>

          <div class="field field-end">
            <button type="button" class="btn" (click)="verificarUnicidad()">
              Comprobar unicidad HU-12 / HU-13
            </button>
          </div>
        </div>

        @if (unicidad(); as u) {
          <div
            class="alert mt-4"
            [class.alert-error]="u.nombreDuplicadoEnParroquia || u.coordenada3dExactaDuplicada"
            [class.alert-success]="!u.nombreDuplicadoEnParroquia && !u.coordenada3dExactaDuplicada"
          >
            <div>
              {{ u.mensaje }}
              @if (u.hitosMismaCoordenadaHorizontal.length > 0) {
                <div class="muted">
                  En la misma coordenada horizontal:
                  {{ u.hitosMismaCoordenadaHorizontal.join(', ') }}
                </div>
              }
            </div>
          </div>
        }

        <fieldset class="mt-4">
          <legend>Estado operativo inicial <span aria-hidden="true">*</span></legend>
          <div class="choice-group">
            @for (op of estadosOperativos; track op) {
              <label class="choice-item">
                <input type="radio" name="estadoOp" [value]="op" [(ngModel)]="estadoOperativo" />
                <span>{{ op }}</span>
              </label>
            }
          </div>
          <label class="choice-item mt-2">
            <input type="checkbox" name="libreAcceso" [(ngModel)]="libreAcceso" />
            <span>Libre acceso (sin restricción de entrada)</span>
          </label>
          @if (!libreAcceso && estadoOperativo === 'disponible') {
            <div class="alert alert-info mt-2">
              <div>
                <strong>Regla HU-14:</strong> Un hito disponible sin libre acceso debe incluir al
                menos un horario de visita en <span class="mono">HORARIO_HITO</span>.
              </div>
            </div>
          }
        </fieldset>

        <fieldset>
          <legend>Categorías oficiales (mínimo 1 — HU-10) <span aria-hidden="true">*</span></legend>
          <div class="choice-group">
            @for (cat of catalogoCategorias; track cat) {
              <label class="choice-item">
                <input
                  type="checkbox"
                  [checked]="categorias().includes(cat)"
                  (change)="toggleCategoria(cat)"
                />
                <span>{{ cat }}</span>
              </label>
            }
          </div>
        </fieldset>

        <div class="form-grid">
          <div class="field form-span-all">
            <label for="rh-hist">Historia patrimonial <span aria-hidden="true">*</span></label>
            <textarea
              id="rh-hist"
              name="historia"
              required
              data-error="rh-hist-err"
              [(ngModel)]="historia"
              (blur)="onBlur($event)"
              (input)="onInput($event)"
            ></textarea>
            <div id="rh-hist-err" class="error-msg">La historia no puede estar vacía.</div>
          </div>

          <div class="field">
            <label for="rh-hor">Horarios de visita (uno por línea)</label>
            <textarea
              id="rh-hor"
              name="horariosTexto"
              [(ngModel)]="horariosTexto"
              placeholder="Martes a Domingo 09:00-16:30"
            ></textarea>
          </div>

          <div class="field">
            <label for="rh-ev">Cronograma de eventos (uno por línea)</label>
            <textarea
              id="rh-ev"
              name="eventosTexto"
              [(ngModel)]="eventosTexto"
              placeholder="Visita guiada: Sábados 11:00"
            ></textarea>
          </div>
        </div>

        @if (errorMsg()) {
          <div class="alert alert-error mt-4" role="alert">{{ errorMsg() }}</div>
        }

        <div class="form-actions">
          <button type="submit" class="btn btn-primary" [disabled]="guardando()">
            @if (guardando()) {
              <span class="spinner" aria-hidden="true"></span>
            }
            <span>{{
              guardando() ? 'Guardando hito 3D…' : 'Registrar hito completo (HU-10..HU-14)'
            }}</span>
          </button>
        </div>
      </form>
    </section>
  `,
})
export class HitoRegistroFormComponent implements OnInit {
  private readonly api = inject(ApiService);
  private readonly session = inject(SessionService);

  readonly registrado = output<HitoFichaIntegral>();

  readonly estados = signal<string[]>([]);
  readonly municipios = signal<string[]>([]);
  readonly parroquias = signal<string[]>([]);
  readonly categorias = signal<string[]>(['historico']);
  readonly unicidad = signal<ValidacionUnicidadHito | null>(null);
  readonly guardando = signal(false);
  readonly errorMsg = signal<string | null>(null);

  readonly estadosOperativos = [
    'disponible',
    'en restauracion',
    'clausurado temporalmente',
    'cerrado permanentemente',
  ];
  readonly catalogoCategorias = [
    'historico',
    'religioso',
    'natural',
    'gastronomico',
    'recreativo',
    'descanso',
  ];

  estado = '';
  municipio = '';
  parroquia = '';
  nombreHito = '';
  latitud = 10.50618;
  longitud = -66.91463;
  altitudMsnm = 918;
  estadoOperativo = 'disponible';
  libreAcceso = true;
  historia = '';
  horariosTexto = '';
  eventosTexto = '';

  ngOnInit(): void {
    this.api.listarEstados().subscribe((e) => this.estados.set(e));
  }

  precargarCoordenadaVertical(
    lat: number,
    lon: number,
    altSugerida: number,
    est: string,
    mun: string,
    par: string,
  ): void {
    this.latitud = lat;
    this.longitud = lon;
    this.altitudMsnm = altSugerida;
    this.estado = est;
    this.api.listarMunicipios(est).subscribe((m) => {
      this.municipios.set(m);
      this.municipio = mun;
      this.api.listarParroquias(est, mun).subscribe((p) => {
        this.parroquias.set(p);
        this.parroquia = par;
        this.verificarUnicidad();
      });
    });
  }

  onEstado(est: string): void {
    this.municipio = '';
    this.parroquia = '';
    this.parroquias.set([]);
    if (!est) {
      this.municipios.set([]);
      return;
    }
    this.api.listarMunicipios(est).subscribe((m) => this.municipios.set(m));
  }

  onMunicipio(mun: string): void {
    this.parroquia = '';
    if (!this.estado || !mun) {
      this.parroquias.set([]);
      return;
    }
    this.api.listarParroquias(this.estado, mun).subscribe((p) => this.parroquias.set(p));
  }

  toggleCategoria(cat: string): void {
    this.categorias.update((list) =>
      list.includes(cat) ? list.filter((x) => x !== cat) : [...list, cat],
    );
  }

  verificarUnicidad(): void {
    this.api
      .validarUnicidadHito({
        estado: this.estado || undefined,
        municipio: this.municipio || undefined,
        parroquia: this.parroquia || undefined,
        nombreHito: this.nombreHito.trim() || undefined,
        latitud: this.latitud,
        longitud: this.longitud,
        altitudMsnm: this.altitudMsnm,
      })
      .subscribe((u) => this.unicidad.set(u));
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
    if (this.categorias().length === 0) {
      this.errorMsg.set('Debes seleccionar al menos una categoría oficial para el hito (HU-10).');
      return;
    }

    const horarios = this.horariosTexto
      .split('\n')
      .map((s) => s.trim())
      .filter(Boolean);
    const eventos = this.eventosTexto
      .split('\n')
      .map((s) => s.trim())
      .filter(Boolean);

    this.guardando.set(true);
    this.errorMsg.set(null);

    this.api
      .registrarHito({
        nombreEstado: this.estado,
        nombreMunicipio: this.municipio,
        nombreParroquia: this.parroquia,
        nombreHito: this.nombreHito.trim(),
        latitud: Number(this.latitud),
        longitud: Number(this.longitud),
        altitudMsnm: Number(this.altitudMsnm),
        estadoOperativo: this.estadoOperativo,
        libreAcceso: this.libreAcceso,
        historia: this.historia.trim(),
        categorias: this.categorias(),
        horarios,
        cronogramaEventos: eventos,
      })
      .subscribe({
        next: (ficha) => {
          this.guardando.set(false);
          this.registrado.emit(ficha);
          this.session.mostrarNotificacion(
            'success',
            `Hito "${ficha.nombreHito}" registrado en ${ficha.altitudMsnm} msnm.`,
          );
        },
        error: (err) => {
          this.guardando.set(false);
          this.errorMsg.set(extraerMensajeError(err));
        },
      });
  }
}
