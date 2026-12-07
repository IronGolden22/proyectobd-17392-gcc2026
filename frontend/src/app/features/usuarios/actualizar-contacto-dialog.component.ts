import { Component, ElementRef, ViewChild, inject, output, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import {
  actualizarCampoAlSalir,
  limpiarErrorAlEscribir,
  sincronizarValidacionFormulario,
} from '../../core/form-validation.util';
import { CuentaResumen, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-actualizar-contacto-dialog',
  imports: [FormsModule],
  template: `
    <dialog #contactoDialog aria-labelledby="contacto-dialog-title">
      <div class="dialog-header">
        <h1 id="contacto-dialog-title">Actualizar Contacto, Emergencia y Contraseña (HU-08)</h1>
        <button type="button" class="btn btn-sm" (click)="cerrar()">Cerrar</button>
      </div>
      @if (cuenta(); as c) {
        <div class="dialog-body">
          <div class="dialog-meta-strip">
            <div>
              <strong>{{ c.nombreMostrar }}</strong>
              <span class="mono ms-2">{{ c.identificador }}</span>
            </div>
            <span
              class="badge"
              [class.badge-activa]="c.estadoCuenta === 'activa'"
              [class.badge-suspendida]="c.estadoCuenta === 'suspendida'"
              [class.badge-bloqueada]="c.estadoCuenta === 'bloqueada'"
            >
              {{ c.estadoCuenta }}
            </span>
          </div>
          @if (c.estadoCuenta === 'bloqueada') {
            <div class="alert alert-error">
              Esta cuenta está bloqueada: PostgreSQL rechazará la edición (<span class="mono"
                >HU-07/HU-08</span
              >) hasta reactivarla.
            </div>
          }

          <form (submit)="guardar($event)" novalidate>
            <div class="form-grid">
              <div class="field">
                <label for="hc-correo">Correo de contacto</label>
                <input
                  id="hc-correo"
                  name="correoContacto"
                  type="email"
                  autocomplete="email"
                  data-error="hc-correo-err"
                  [(ngModel)]="correoContacto"
                  (blur)="onBlur($event)"
                  (input)="onInput($event)"
                />
                <div id="hc-correo-err" class="error-msg">Formato de correo inválido.</div>
              </div>
              <div class="field">
                <label for="hc-tel">Teléfono de contacto</label>
                <input
                  id="hc-tel"
                  name="telefonoContacto"
                  type="tel"
                  autocomplete="tel"
                  [(ngModel)]="telefonoContacto"
                />
              </div>
              <div class="field">
                <label for="hc-emerg">Teléfono de emergencia</label>
                <input
                  id="hc-emerg"
                  name="telefonoEmergencia"
                  type="tel"
                  autocomplete="tel"
                  [(ngModel)]="telefonoEmergencia"
                />
              </div>
              <div class="field">
                <label for="hc-pass">Nueva contraseña (opcional)</label>
                <span id="hc-pass-hint" class="hint"
                  >Déjala vacía para conservar la actual; mínimo 8 caracteres si se cambia.</span
                >
                <input
                  id="hc-pass"
                  name="nuevaContrasena"
                  type="password"
                  minlength="8"
                  autocomplete="new-password"
                  aria-describedby="hc-pass-hint"
                  data-error="hc-pass-err"
                  [(ngModel)]="nuevaContrasena"
                  (blur)="onBlur($event)"
                  (input)="onInput($event)"
                />
                <div id="hc-pass-err" class="error-msg">Mínimo 8 caracteres.</div>
              </div>
            </div>

            @if (errorMsg()) {
              <div class="alert alert-error mt-4" role="alert">{{ errorMsg() }}</div>
            }

            <div class="dialog-actions">
              <button type="button" class="btn" autofocus (click)="cerrar()">Cancelar</button>
              <button type="submit" class="btn btn-primary" [disabled]="guardando()">
                @if (guardando()) {
                  <span class="spinner" aria-hidden="true"></span>
                }
                <span>{{ guardando() ? 'Actualizando…' : 'Guardar cambios (HU-08)' }}</span>
              </button>
            </div>
          </form>
        </div>
      }
    </dialog>
  `,
})
export class ActualizarContactoDialogComponent {
  private readonly api = inject(ApiService);
  private readonly session = inject(SessionService);

  readonly actualizado = output<void>();
  @ViewChild('contactoDialog') private dialogRef?: ElementRef<HTMLDialogElement>;

  readonly cuenta = signal<CuentaResumen | null>(null);
  readonly guardando = signal(false);
  readonly errorMsg = signal<string | null>(null);

  correoContacto = '';
  telefonoContacto = '';
  telefonoEmergencia = '';
  nuevaContrasena = '';

  abrir(c: CuentaResumen): void {
    this.cuenta.set(c);
    this.correoContacto = c.correoContacto || '';
    this.telefonoContacto = c.telefonoContacto || '';
    this.telefonoEmergencia = c.telefonoEmergencia || '';
    this.nuevaContrasena = '';
    this.errorMsg.set(null);
    this.dialogRef?.nativeElement.showModal();
  }

  cerrar(): void {
    this.dialogRef?.nativeElement.close();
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
    const c = this.cuenta();
    if (!c) return;

    this.guardando.set(true);
    this.errorMsg.set(null);
    this.api
      .actualizarContacto({
        tipoActor: c.tipoActor,
        identificador: c.identificador,
        codLicencia: c.codLicencia,
        correoContacto: this.correoContacto.trim() || null,
        telefonoContacto: this.telefonoContacto.trim() || null,
        telefonoEmergencia: this.telefonoEmergencia.trim() || null,
        nuevaContrasena: this.nuevaContrasena || null,
      })
      .subscribe({
        next: (res) => {
          this.guardando.set(false);
          this.cerrar();
          this.actualizado.emit();
          this.session.mostrarNotificacion(
            'success',
            `Contacto actualizado para ${res.identificador}.`,
          );
        },
        error: (err) => {
          this.guardando.set(false);
          this.errorMsg.set(extraerMensajeError(err));
        },
      });
  }
}
