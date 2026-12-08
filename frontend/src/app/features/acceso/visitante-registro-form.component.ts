import { Component, inject, output, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import {
  actualizarCampoAlSalir,
  limpiarErrorAlEscribir,
  sincronizarValidacionFormulario,
} from '../../core/form-validation.util';
import { VisitantePerfil, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-visitante-registro-form',
  imports: [FormsModule],
  template: `
    <form (submit)="onSubmit($event)" novalidate>
      <div class="form-grid">
        <div class="field">
          <label for="vis-ced">Cédula o Pasaporte <span aria-hidden="true">*</span></label>
          <span id="vis-ced-hint" class="hint"
            >Ej.: V-29112233 o P-ES112233 (disyunción RM-12)</span
          >
          <input
            id="vis-ced"
            name="cedulaPasaporte"
            type="text"
            required
            autocorrect="off"
            autocapitalize="none"
            spellcheck="false"
            aria-describedby="vis-ced-hint"
            data-error="vis-ced-err"
            [(ngModel)]="cedulaPasaporte"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="vis-ced-err" class="error-msg">Campo obligatorio.</div>
        </div>

        <div class="field">
          <label for="vis-pass">Contraseña <span aria-hidden="true">*</span></label>
          <span id="vis-pass-hint" class="hint">Mínimo 8 caracteres (hash SHA-256 en trigger)</span>
          <input
            id="vis-pass"
            name="contrasena"
            type="password"
            required
            minlength="8"
            autocomplete="new-password"
            aria-describedby="vis-pass-hint"
            data-error="vis-pass-err"
            [(ngModel)]="contrasena"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="vis-pass-err" class="error-msg">Debe tener al menos 8 caracteres.</div>
        </div>

        <div class="field">
          <label for="vis-nom">Nombres <span aria-hidden="true">*</span></label>
          <input
            id="vis-nom"
            name="nombres"
            type="text"
            required
            autocomplete="given-name"
            data-error="vis-nom-err"
            [(ngModel)]="nombres"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="vis-nom-err" class="error-msg">Indica los nombres.</div>
        </div>

        <div class="field">
          <label for="vis-ape">Apellidos <span aria-hidden="true">*</span></label>
          <input
            id="vis-ape"
            name="apellidos"
            type="text"
            required
            autocomplete="family-name"
            data-error="vis-ape-err"
            [(ngModel)]="apellidos"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="vis-ape-err" class="error-msg">Indica los apellidos.</div>
        </div>

        <div class="field">
          <label for="vis-pais">País de origen <span aria-hidden="true">*</span></label>
          <input
            id="vis-pais"
            name="paisOrigen"
            type="text"
            required
            autocomplete="country-name"
            data-error="vis-pais-err"
            [(ngModel)]="paisOrigen"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="vis-pais-err" class="error-msg">Campo obligatorio.</div>
        </div>

        <div class="field">
          <label for="vis-idio">Idioma nativo <span aria-hidden="true">*</span></label>
          <input
            id="vis-idio"
            name="idiomaNativo"
            type="text"
            required
            data-error="vis-idio-err"
            [(ngModel)]="idiomaNativo"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="vis-idio-err" class="error-msg">Campo obligatorio.</div>
        </div>

        <div class="field">
          <label for="vis-emerg">Teléfono de emergencia <span aria-hidden="true">*</span></label>
          <input
            id="vis-emerg"
            name="telefonoEmergencia"
            type="tel"
            required
            autocomplete="tel"
            data-error="vis-emerg-err"
            [(ngModel)]="telefonoEmergencia"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="vis-emerg-err" class="error-msg">Teléfono de emergencia requerido.</div>
        </div>

        <div class="field">
          <label for="vis-sangre">Grupo sanguíneo <span aria-hidden="true">*</span></label>
          <select
            id="vis-sangre"
            name="grupoSanguineo"
            required
            data-error="vis-sangre-err"
            [(ngModel)]="grupoSanguineo"
            (blur)="onBlur($event)"
            (change)="onInput($event)"
          >
            @for (g of grupos; track g) {
              <option [value]="g">{{ g }}</option>
            }
          </select>
          <div id="vis-sangre-err" class="error-msg">Selecciona un grupo sanguíneo.</div>
        </div>

        <div class="field">
          <label for="vis-correo">Correo de contacto</label>
          <input
            id="vis-correo"
            name="correoContacto"
            type="email"
            autocomplete="email"
            data-error="vis-correo-err"
            [(ngModel)]="correoContacto"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="vis-correo-err" class="error-msg">Formato de correo inválido.</div>
        </div>

        <div class="field">
          <label for="vis-tel">Teléfono de contacto</label>
          <input
            id="vis-tel"
            name="telefonoContacto"
            type="tel"
            autocomplete="tel"
            [(ngModel)]="telefonoContacto"
          />
        </div>
      </div>

      <fieldset class="mt-4">
        <legend>Requerimientos de accesibilidad física o sensorial (HU-02)</legend>
        <div class="choice-group">
          @for (op of opcionesAcc; track op) {
            <label class="choice-item">
              <input
                type="checkbox"
                [checked]="seleccionadas().includes(op)"
                (change)="toggleAcc(op)"
              />
              <span>{{ op }}</span>
            </label>
          }
        </div>
        <div class="actions-row mt-3">
          <input
            type="text"
            class="input-inline"
            name="extraAcc"
            placeholder="Agregar requerimiento personalizado…"
            aria-label="Agregar requerimiento personalizado"
            [(ngModel)]="extraAcc"
          />
          <button type="button" class="btn btn-sm" (click)="agregarExtra()">Añadir</button>
        </div>
        @if (seleccionadas().length > 0) {
          <div class="chip-list mt-2">
            @for (s of seleccionadas(); track s) {
              <span class="badge badge-neutral">{{ s }}</span>
            }
          </div>
        }
      </fieldset>

      @if (errorMsg()) {
        <div class="alert alert-error mt-4" role="alert">{{ errorMsg() }}</div>
      }
      @if (creado(); as c) {
        <div class="alert alert-success mt-4">
          Visitante <strong>{{ c.nombres }} {{ c.apellidos }}</strong> (<span class="mono">{{
            c.cedulaPasaporte
          }}</span
          >) registrado con {{ c.requerimientosAcc.length }} requerimiento(s).
        </div>
      }

      <div class="form-actions">
        <button type="submit" class="btn btn-primary" [disabled]="guardando()">
          @if (guardando()) {
            <span class="spinner" aria-hidden="true"></span>
          }
          <span>{{ guardando() ? 'Registrando…' : 'Registrar visitante (HU-01 / HU-02)' }}</span>
        </button>
      </div>
    </form>
  `,
})
export class VisitanteRegistroFormComponent {
  private readonly api = inject(ApiService);
  private readonly session = inject(SessionService);

  readonly registrado = output<VisitantePerfil>();

  readonly grupos = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];
  readonly opcionesAcc = [
    'Silla de ruedas',
    'Rampas de acceso continuo',
    'Audio guía descriptiva',
    'Asistencia visual',
    'Intérprete lengua de señas',
  ];

  cedulaPasaporte = '';
  contrasena = '';
  nombres = '';
  apellidos = '';
  paisOrigen = 'Venezuela';
  idiomaNativo = 'Español';
  telefonoEmergencia = '';
  grupoSanguineo = 'O+';
  correoContacto = '';
  telefonoContacto = '';
  extraAcc = '';

  readonly seleccionadas = signal<string[]>([]);
  readonly guardando = signal(false);
  readonly errorMsg = signal<string | null>(null);
  readonly creado = signal<VisitantePerfil | null>(null);

  toggleAcc(item: string): void {
    this.seleccionadas.update((list) =>
      list.includes(item) ? list.filter((x) => x !== item) : [...list, item],
    );
  }

  agregarExtra(): void {
    const clean = this.extraAcc.trim();
    if (!clean) return;
    if (!this.seleccionadas().includes(clean)) {
      this.seleccionadas.update((list) => [...list, clean]);
    }
    this.extraAcc = '';
  }

  onBlur(ev: Event): void {
    actualizarCampoAlSalir(ev.target);
  }
  onInput(ev: Event): void {
    limpiarErrorAlEscribir(ev.target);
  }

  onSubmit(ev: Event): void {
    ev.preventDefault();
    const form = ev.currentTarget as HTMLFormElement;
    if (!sincronizarValidacionFormulario(form)) return;
    this.guardando.set(true);
    this.errorMsg.set(null);
    this.creado.set(null);

    this.api
      .registrarVisitante({
        cedulaPasaporte: this.cedulaPasaporte.trim(),
        contrasena: this.contrasena,
        nombres: this.nombres.trim(),
        apellidos: this.apellidos.trim(),
        paisOrigen: this.paisOrigen.trim(),
        idiomaNativo: this.idiomaNativo.trim(),
        telefonoEmergencia: this.telefonoEmergencia.trim(),
        grupoSanguineo: this.grupoSanguineo,
        correoContacto: this.correoContacto.trim() || null,
        telefonoContacto: this.telefonoContacto.trim() || null,
        accesibilidades: this.seleccionadas(),
      })
      .subscribe({
        next: (perfil) => {
          this.guardando.set(false);
          this.creado.set(perfil);
          this.session.mostrarNotificacion(
            'success',
            `Visitante ${perfil.cedulaPasaporte} registrado correctamente.`,
          );
          this.registrado.emit(perfil);
        },
        error: (err) => {
          this.guardando.set(false);
          this.errorMsg.set(extraerMensajeError(err));
        },
      });
  }
}
