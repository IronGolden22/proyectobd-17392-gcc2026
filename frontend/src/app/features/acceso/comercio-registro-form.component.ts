import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import {
  actualizarCampoAlSalir,
  limpiarErrorAlEscribir,
  sincronizarValidacionFormulario,
} from '../../core/form-validation.util';
import { Comercio, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-comercio-registro-form',
  imports: [FormsModule],
  template: `
    <form (submit)="onSubmit($event)" novalidate>
      <div class="form-grid">
        <div class="field">
          <label for="com-rif">RIF Comercial <span aria-hidden="true">*</span></label>
          <span id="com-rif-hint" class="hint">Patrón oficial RE-15: [JVEGP]-12345678-9</span>
          <input
            id="com-rif"
            name="rif"
            type="text"
            required
            pattern="^[JVEGPjvegp]-[0-9]{8}-[0-9]$"
            autocorrect="off"
            autocapitalize="none"
            spellcheck="false"
            aria-describedby="com-rif-hint"
            data-error="com-rif-err"
            [(ngModel)]="rif"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="com-rif-err" class="error-msg">Formato requerido: J-12345678-9.</div>
        </div>

        <div class="field">
          <label for="com-pass">Contraseña <span aria-hidden="true">*</span></label>
          <input
            id="com-pass"
            name="contrasena"
            type="password"
            required
            minlength="8"
            autocomplete="new-password"
            data-error="com-pass-err"
            [(ngModel)]="contrasena"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="com-pass-err" class="error-msg">Mínimo 8 caracteres.</div>
        </div>

        <div class="field">
          <label for="com-razon">Razón Social (única) <span aria-hidden="true">*</span></label>
          <input
            id="com-razon"
            name="razonSocial"
            type="text"
            required
            data-error="com-razon-err"
            [(ngModel)]="razonSocial"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="com-razon-err" class="error-msg">Obligatorio.</div>
        </div>

        <div class="field">
          <label for="com-cat">Categoría Comercial <span aria-hidden="true">*</span></label>
          <input
            id="com-cat"
            name="categoriaComercial"
            type="text"
            required
            data-error="com-cat-err"
            [(ngModel)]="categoriaComercial"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="com-cat-err" class="error-msg">Obligatorio.</div>
        </div>

        <div class="field">
          <label for="com-aforo">Aforo máximo <span aria-hidden="true">*</span></label>
          <input
            id="com-aforo"
            name="aforoMax"
            type="number"
            min="1"
            required
            data-error="com-aforo-err"
            [(ngModel)]="aforoMax"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="com-aforo-err" class="error-msg">Debe ser mayor que 0.</div>
        </div>

        <div class="field">
          <label for="com-perm">Permiso Sanitario <span aria-hidden="true">*</span></label>
          <input
            id="com-perm"
            name="permisoSanitario"
            type="text"
            required
            data-error="com-perm-err"
            [(ngModel)]="permisoSanitario"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="com-perm-err" class="error-msg">Obligatorio.</div>
        </div>

        <div class="field">
          <label for="com-cta">Cuenta Bancaria <span aria-hidden="true">*</span></label>
          <input
            id="com-cta"
            name="cuentaBancaria"
            type="text"
            required
            data-error="com-cta-err"
            [(ngModel)]="cuentaBancaria"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="com-cta-err" class="error-msg">Obligatorio.</div>
        </div>

        <div class="field">
          <label for="com-hor">Horario Comercial <span aria-hidden="true">*</span></label>
          <input
            id="com-hor"
            name="horarioComercial"
            type="text"
            required
            data-error="com-hor-err"
            [(ngModel)]="horarioComercial"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="com-hor-err" class="error-msg">Obligatorio.</div>
        </div>

        <div class="field">
          <label for="com-correo">Correo de contacto</label>
          <input id="com-correo" name="correoContacto" type="email" [(ngModel)]="correoContacto" />
        </div>

        <div class="field">
          <label for="com-tel">Teléfono de contacto</label>
          <input id="com-tel" name="telefonoContacto" type="tel" [(ngModel)]="telefonoContacto" />
        </div>

        <div class="field">
          <label for="com-emerg">Teléfono de emergencia</label>
          <input
            id="com-emerg"
            name="telefonoEmergencia"
            type="tel"
            [(ngModel)]="telefonoEmergencia"
          />
        </div>
      </div>

      @if (errorMsg()) {
        <div class="alert alert-error mt-4" role="alert">{{ errorMsg() }}</div>
      }
      @if (creado(); as c) {
        <div class="alert alert-success mt-4">
          Comercio aliado <strong>{{ c.razonSocial }}</strong> (<span class="mono">{{ c.rif }}</span
          >) registrado exitosamente.
        </div>
      }

      <div class="form-actions">
        <button type="submit" class="btn btn-primary" [disabled]="guardando()">
          @if (guardando()) {
            <span class="spinner" aria-hidden="true"></span>
          }
          <span>{{ guardando() ? 'Registrando…' : 'Registrar comercio aliado (HU-05)' }}</span>
        </button>
      </div>
    </form>
  `,
})
export class ComercioRegistroFormComponent {
  private readonly api = inject(ApiService);
  private readonly session = inject(SessionService);

  rif = '';
  contrasena = '';
  razonSocial = '';
  categoriaComercial = 'Gastronomía y Cultura';
  aforoMax = 30;
  permisoSanitario = '';
  cuentaBancaria = '';
  horarioComercial = 'Lunes a Domingo 08:00-19:00';
  correoContacto = '';
  telefonoContacto = '';
  telefonoEmergencia = '';

  readonly guardando = signal(false);
  readonly errorMsg = signal<string | null>(null);
  readonly creado = signal<Comercio | null>(null);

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
      .registrarComercio({
        rif: this.rif.trim(),
        contrasena: this.contrasena,
        razonSocial: this.razonSocial.trim(),
        categoriaComercial: this.categoriaComercial.trim(),
        aforoMax: Number(this.aforoMax),
        permisoSanitario: this.permisoSanitario.trim(),
        cuentaBancaria: this.cuentaBancaria.trim(),
        horarioComercial: this.horarioComercial.trim(),
        correoContacto: this.correoContacto.trim() || null,
        telefonoContacto: this.telefonoContacto.trim() || null,
        telefonoEmergencia: this.telefonoEmergencia.trim() || null,
      })
      .subscribe({
        next: (c) => {
          this.guardando.set(false);
          this.creado.set(c);
          this.session.mostrarNotificacion('success', `Comercio ${c.rif} registrado.`);
        },
        error: (err) => {
          this.guardando.set(false);
          this.errorMsg.set(extraerMensajeError(err));
        },
      });
  }
}
