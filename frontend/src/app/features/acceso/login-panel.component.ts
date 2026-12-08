import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { ApiService } from '../../core/api.service';
import {
  actualizarCampoAlSalir,
  limpiarErrorAlEscribir,
  sincronizarValidacionFormulario,
} from '../../core/form-validation.util';
import { AuthResponse, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-login-panel',
  imports: [FormsModule],
  template: `
    <form (submit)="onSubmit($event)" novalidate>
      <fieldset>
        <legend>Tipo de acceso</legend>
        <div class="choice-group">
          <label class="choice-item">
            <input type="radio" name="modoLogin" value="UNICO" [(ngModel)]="modo" />
            <span>Visitante / Comercio / Ente / Administrador</span>
          </label>
          <label class="choice-item">
            <input type="radio" name="modoLogin" value="GUIA" [(ngModel)]="modo" />
            <span>Guía Turístico (RTN + Licencia)</span>
          </label>
        </div>
      </fieldset>

      <div class="field">
        <label for="login-id"
          >{{ modo === 'GUIA' ? 'Número de RTN' : 'Cédula / Pasaporte / RIF / Usuario' }}
          <span aria-hidden="true">*</span></label
        >
        <span id="login-id-hint" class="hint">{{
          modo === 'GUIA'
            ? 'Ej.: RTN-CCS-1042'
            : 'Ej.: V-30821466, J-40123456-7, G-20001234-5 o usuario administrador'
        }}</span>
        <input
          id="login-id"
          name="identificador"
          type="text"
          required
          autocomplete="username"
          autocorrect="off"
          autocapitalize="none"
          spellcheck="false"
          enterkeyhint="next"
          aria-describedby="login-id-hint"
          data-error="login-id-err"
          [(ngModel)]="identificador"
          (blur)="onBlur($event)"
          (input)="onInput($event)"
        />
        <div id="login-id-err" class="error-msg">Ingresa un identificador válido.</div>
      </div>

      @if (modo === 'GUIA') {
        <div class="field">
          <label for="login-lic">Código de Licencia <span aria-hidden="true">*</span></label>
          <input
            id="login-lic"
            name="codLicencia"
            type="text"
            required
            autocorrect="off"
            autocapitalize="none"
            spellcheck="false"
            enterkeyhint="next"
            data-error="login-lic-err"
            [(ngModel)]="codLicencia"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="login-lic-err" class="error-msg">
            El código de licencia es obligatorio para guías.
          </div>
        </div>
      }

      <div class="field">
        <label for="login-pass">Contraseña <span aria-hidden="true">*</span></label>
        <div class="password-row">
          <input
            id="login-pass"
            name="contrasena"
            [type]="mostrarClave() ? 'text' : 'password'"
            required
            autocomplete="current-password"
            enterkeyhint="done"
            data-error="login-pass-err"
            [(ngModel)]="contrasena"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <button
            type="button"
            class="btn"
            [attr.aria-pressed]="mostrarClave()"
            (click)="mostrarClave.set(!mostrarClave())"
          >
            {{ mostrarClave() ? 'Ocultar' : 'Mostrar' }}
          </button>
        </div>
        <div id="login-pass-err" class="error-msg">Ingresa tu contraseña.</div>
      </div>

      @if (resultado(); as res) {
        <div
          class="alert mt-4"
          [class.alert-success]="res.autenticado"
          [class.alert-error]="!res.autenticado"
          role="alert"
        >
          <div>
            <strong>{{ res.autenticado ? 'Acceso concedido' : 'Acceso denegado' }}:</strong>
            {{ res.mensaje }}
            @if (res.tipoActor) {
              <span class="badge badge-neutral ms-2"
                >{{ session.etiquetaRol(res.tipoActor) }} ({{ res.estadoCuenta }})</span
              >
            }
          </div>
        </div>
      }

      <div class="form-actions">
        <button type="submit" class="btn btn-primary btn-block" [disabled]="cargando()">
          @if (cargando()) {
            <span class="spinner" aria-hidden="true"></span>
          }
          <span>{{ cargando() ? 'Verificando…' : 'Iniciar sesión' }}</span>
        </button>
      </div>
    </form>
  `,
})
export class LoginPanelComponent {
  private readonly api = inject(ApiService);
  private readonly router = inject(Router);
  readonly session = inject(SessionService);

  modo: 'UNICO' | 'GUIA' = 'UNICO';
  identificador = '';
  codLicencia = '';
  contrasena = '';
  readonly mostrarClave = signal(false);
  readonly cargando = signal(false);
  readonly resultado = signal<AuthResponse | null>(null);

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
    this.cargando.set(true);
    this.resultado.set(null);
    this.api
      .login({
        identificador: this.identificador.trim(),
        contrasena: this.contrasena,
        codLicencia: this.modo === 'GUIA' ? this.codLicencia.trim() : null,
      })
      .subscribe({
        next: (res) => {
          this.cargando.set(false);
          if (res.autenticado && res.token) {
            this.resultado.set(res);
            this.session.iniciarSesion(res);
            this.session.mostrarNotificacion(
              'success',
              `Bienvenido(a), ${res.nombreMostrar} (${this.session.etiquetaRol(res.tipoActor)}).`,
            );
            void this.router.navigate(['/inicio']);
          } else if (res.autenticado && !res.token) {
            const mensaje =
              'El servidor backend no emitió un token de sesión (instancia desactualizada). Reinicia el backend e intenta nuevamente.';
            this.resultado.set({
              ...res,
              autenticado: false,
              mensaje,
            });
            this.session.mostrarNotificacion('error', mensaje);
          } else {
            this.resultado.set(res);
          }
        },
        error: (err) => {
          this.cargando.set(false);
          const body = (err as { error?: AuthResponse }).error;
          if (body && typeof body === 'object' && 'mensaje' in body) {
            this.resultado.set(body);
          } else {
            this.resultado.set({
              tipoActor: null,
              identificador: this.identificador,
              codLicencia: null,
              nombreMostrar: null,
              estadoCuenta: null,
              autenticado: false,
              mensaje: extraerMensajeError(err),
            });
          }
        },
      });
  }
}
