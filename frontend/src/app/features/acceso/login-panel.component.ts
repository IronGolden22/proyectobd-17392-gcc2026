import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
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
    <section class="card" aria-labelledby="login-title">
      <h2 id="login-title">Autenticación Unificada Multi-Actor</h2>
      <p class="muted">
        Valida credenciales SHA-256 y estado de cuenta (<span class="mono"
          >fn_autenticar_usuario</span
        >).
      </p>

      <div class="seed-bar">
        <span class="muted">Carga rápida semilla:</span>
        <button
          type="button"
          class="btn btn-sm"
          (click)="cargarSeed('UNICO', 'V-30821466', '', 'GabrielClave2026!')"
        >
          Visitante
        </button>
        <button
          type="button"
          class="btn btn-sm"
          (click)="cargarSeed('GUIA', 'RTN-CCS-1042', 'LIC-MINTUR-881', 'GuiaCaracas2026!')"
        >
          Guía
        </button>
        <button
          type="button"
          class="btn btn-sm"
          (click)="cargarSeed('UNICO', 'J-40123456-7', '', 'ComercioSanJacinto26!')"
        >
          Comercio
        </button>
        <button
          type="button"
          class="btn btn-sm"
          (click)="cargarSeed('UNICO', 'G-20001234-5', '', 'EnteIpc2026!')"
        >
          Ente
        </button>
      </div>

      <form (submit)="onSubmit($event)" novalidate>
        <fieldset>
          <legend>Modo de acceso</legend>
          <div class="choice-group">
            <label class="choice-item">
              <input type="radio" name="modoLogin" value="UNICO" [(ngModel)]="modo" />
              <span>Visitante / Comercio / Ente (Identificador único)</span>
            </label>
            <label class="choice-item">
              <input type="radio" name="modoLogin" value="GUIA" [(ngModel)]="modo" />
              <span>Guía Turístico (RTN + Licencia)</span>
            </label>
          </div>
        </fieldset>

        <div class="field">
          <label for="login-id"
            >{{ modo === 'GUIA' ? 'Número de RTN' : 'Cédula / Pasaporte / RIF' }}
            <span aria-hidden="true">*</span></label
          >
          <span id="login-id-hint" class="hint">{{
            modo === 'GUIA' ? 'Ej.: RTN-CCS-1042' : 'Ej.: V-30821466, J-40123456-7 o G-20001234-5'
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
                  >{{ res.tipoActor }} ({{ res.estadoCuenta }})</span
                >
              }
            </div>
          </div>
        }

        <div class="form-actions">
          <button type="submit" class="btn btn-primary" [disabled]="cargando()">
            @if (cargando()) {
              <span class="spinner" aria-hidden="true"></span>
            }
            <span>{{ cargando() ? 'Verificando…' : 'Autenticar usuario' }}</span>
          </button>
        </div>
      </form>
    </section>
  `,
})
export class LoginPanelComponent {
  private readonly api = inject(ApiService);
  private readonly session = inject(SessionService);

  modo: 'UNICO' | 'GUIA' = 'UNICO';
  identificador = '';
  codLicencia = '';
  contrasena = '';
  readonly mostrarClave = signal(false);
  readonly cargando = signal(false);
  readonly resultado = signal<AuthResponse | null>(null);

  cargarSeed(modo: 'UNICO' | 'GUIA', id: string, lic: string, pass: string): void {
    this.modo = modo;
    this.identificador = id;
    this.codLicencia = lic;
    this.contrasena = pass;
    this.resultado.set(null);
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
          this.resultado.set(res);
          if (res.autenticado) {
            this.session.iniciarSesion(res);
            this.session.mostrarNotificacion(
              'success',
              `Bienvenido(a), ${res.nombreMostrar} (${res.tipoActor}).`,
            );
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
