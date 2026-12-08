import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import {
  actualizarCampoAlSalir,
  limpiarErrorAlEscribir,
  sincronizarValidacionFormulario,
} from '../../core/form-validation.util';
import { EntePublico, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-ente-registro-form',
  imports: [FormsModule],
  template: `
    <form (submit)="onSubmit($event)" novalidate>
      <div class="form-grid">
        <div class="field">
          <label for="ente-rif">RIF Gubernamental <span aria-hidden="true">*</span></label>
          <span id="ente-rif-hint" class="hint">Patrón oficial RE-16: G-12345678-9</span>
          <input
            id="ente-rif"
            name="rifGubernamental"
            type="text"
            required
            pattern="^[Gg]-[0-9]{8}-[0-9]$"
            autocorrect="off"
            autocapitalize="none"
            spellcheck="false"
            aria-describedby="ente-rif-hint"
            data-error="ente-rif-err"
            [(ngModel)]="rifGubernamental"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="ente-rif-err" class="error-msg">Formato requerido: G-20001234-5.</div>
        </div>

        <div class="field">
          <label for="ente-pass">Contraseña <span aria-hidden="true">*</span></label>
          <input
            id="ente-pass"
            name="contrasena"
            type="password"
            required
            minlength="8"
            autocomplete="new-password"
            data-error="ente-pass-err"
            [(ngModel)]="contrasena"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="ente-pass-err" class="error-msg">Mínimo 8 caracteres.</div>
        </div>

        <div class="field form-span-all">
          <label for="ente-denom"
            >Denominación Oficial (única) <span aria-hidden="true">*</span></label
          >
          <input
            id="ente-denom"
            name="denominacionOficial"
            type="text"
            required
            data-error="ente-denom-err"
            [(ngModel)]="denominacionOficial"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="ente-denom-err" class="error-msg">Obligatorio.</div>
        </div>

        <fieldset class="form-span-all">
          <legend>Nivel de competencia <span aria-hidden="true">*</span></legend>
          <div class="choice-group">
            <label class="choice-item">
              <input
                type="radio"
                name="nivelCompetencia"
                value="nacional"
                [(ngModel)]="nivelCompetencia"
              />
              <span>Nacional</span>
            </label>
            <label class="choice-item">
              <input
                type="radio"
                name="nivelCompetencia"
                value="estadal"
                [(ngModel)]="nivelCompetencia"
              />
              <span>Estadal</span>
            </label>
            <label class="choice-item">
              <input
                type="radio"
                name="nivelCompetencia"
                value="municipal"
                [(ngModel)]="nivelCompetencia"
              />
              <span>Municipal</span>
            </label>
          </div>
        </fieldset>

        <div class="field">
          <label for="ente-func">Funcionario Enlace <span aria-hidden="true">*</span></label>
          <input
            id="ente-func"
            name="funcionarioEnlace"
            type="text"
            required
            data-error="ente-func-err"
            [(ngModel)]="funcionarioEnlace"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="ente-func-err" class="error-msg">Obligatorio.</div>
        </div>

        <div class="field">
          <label for="ente-dec">Decreto de Adscripción <span aria-hidden="true">*</span></label>
          <input
            id="ente-dec"
            name="decretoAdscripcion"
            type="text"
            required
            data-error="ente-dec-err"
            [(ngModel)]="decretoAdscripcion"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="ente-dec-err" class="error-msg">Obligatorio.</div>
        </div>

        <div class="field">
          <label for="ente-correo">Correo de contacto</label>
          <input id="ente-correo" name="correoContacto" type="email" [(ngModel)]="correoContacto" />
        </div>

        <div class="field">
          <label for="ente-tel">Teléfono de contacto</label>
          <input id="ente-tel" name="telefonoContacto" type="tel" [(ngModel)]="telefonoContacto" />
        </div>

        <div class="field">
          <label for="ente-emerg">Teléfono de emergencia</label>
          <input
            id="ente-emerg"
            name="telefonoEmergencia"
            type="tel"
            [(ngModel)]="telefonoEmergencia"
          />
        </div>
      </div>

      @if (errorMsg()) {
        <div class="alert alert-error mt-4" role="alert">{{ errorMsg() }}</div>
      }
      @if (creado(); as e) {
        <div class="alert alert-success mt-4">
          Ente público <strong>{{ e.denominacionOficial }}</strong> (<span class="mono">{{
            e.rifGubernamental
          }}</span
          >) registrado.
        </div>
      }

      <div class="form-actions">
        <button type="submit" class="btn btn-primary" [disabled]="guardando()">
          @if (guardando()) {
            <span class="spinner" aria-hidden="true"></span>
          }
          <span>{{ guardando() ? 'Registrando…' : 'Registrar ente público (HU-06)' }}</span>
        </button>
      </div>
    </form>
  `,
})
export class EnteRegistroFormComponent {
  private readonly api = inject(ApiService);
  private readonly session = inject(SessionService);

  rifGubernamental = '';
  contrasena = '';
  denominacionOficial = '';
  nivelCompetencia: 'nacional' | 'estadal' | 'municipal' = 'municipal';
  funcionarioEnlace = '';
  decretoAdscripcion = '';
  correoContacto = '';
  telefonoContacto = '';
  telefonoEmergencia = '';

  readonly guardando = signal(false);
  readonly errorMsg = signal<string | null>(null);
  readonly creado = signal<EntePublico | null>(null);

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
      .registrarEnte({
        rifGubernamental: this.rifGubernamental.trim(),
        contrasena: this.contrasena,
        denominacionOficial: this.denominacionOficial.trim(),
        nivelCompetencia: this.nivelCompetencia,
        funcionarioEnlace: this.funcionarioEnlace.trim(),
        decretoAdscripcion: this.decretoAdscripcion.trim(),
        correoContacto: this.correoContacto.trim() || null,
        telefonoContacto: this.telefonoContacto.trim() || null,
        telefonoEmergencia: this.telefonoEmergencia.trim() || null,
      })
      .subscribe({
        next: (e) => {
          this.guardando.set(false);
          this.creado.set(e);
          this.session.mostrarNotificacion('success', `Ente ${e.rifGubernamental} registrado.`);
        },
        error: (err) => {
          this.guardando.set(false);
          this.errorMsg.set(extraerMensajeError(err));
        },
      });
  }
}
