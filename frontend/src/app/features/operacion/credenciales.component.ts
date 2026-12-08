import { CommonModule } from '@angular/common';
import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import {
  CredencialResumen,
  ExperienciaOfertaItem,
  extraerMensajeError,
} from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-credenciales',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-head">
      <div>
        <h1>Credenciales de Acceso y Canje Digital</h1>
        <p class="muted">
          Gestión de pases QR/digitales, validación de códigos promocionales y control de uso único (HU-32 a HU-34).
        </p>
      </div>
      @if (session.puedeMarcarVencidas()) {
        <button
          type="button"
          class="btn btn-secondary"
          [disabled]="procesandoVencidas()"
          (click)="marcarVencidas()"
        >
          {{ procesandoVencidas() ? 'Actualizando…' : 'Marcar pases vencidos' }}
        </button>
      }
    </div>

    @if (error()) {
      <div class="alert alert-error" role="alert">{{ error() }}</div>
    }

    <div class="grid-2" style="margin-bottom: 1.5rem">
      @if (session.puedeAdquirirCredenciales()) {
        <section class="card" aria-labelledby="sec-adquirir">
          <h2 id="sec-adquirir">Adquirir nueva credencial (HU-32 / HU-33)</h2>
          <form (ngSubmit)="adquirir()" class="stack-form">
            @if (session.esAdminSistema()) {
              <div class="field">
                <label for="cred-cedula">Cédula / Pasaporte del visitante</label>
                <input
                  id="cred-cedula"
                  type="text"
                  name="cedula"
                  required
                  [(ngModel)]="formCedula"
                  placeholder="V-28451902"
                />
              </div>
            }

            <div class="field">
              <label for="cred-exp">Experiencia promocional (opcional)</label>
              <select
                id="cred-exp"
                name="experiencia"
                [(ngModel)]="experienciaSeleccionadaIdx"
                (ngModelChange)="alCambiarExperiencia($event)"
              >
                <option value="">Acceso general (sin experiencia vinculada)</option>
                @for (exp of experiencias(); track exp.tituloExperiencia + '|' + exp.fechaActivacion; let i = $index) {
                  <option [value]="i">
                    {{ exp.tituloExperiencia }} ({{ exp.fechaActivacion }} · {{ exp.precioTotal }} Bs · cupo {{ exp.cupoMaxGrupo }})
                  </option>
                }
              </select>
            </div>

            <div class="form-row">
              <div class="field">
                <label for="cred-fecha">Fecha y hora programada</label>
                <input
                  id="cred-fecha"
                  type="datetime-local"
                  name="fechaHoraProgramada"
                  required
                  [(ngModel)]="formFechaHora"
                />
              </div>
              <div class="field">
                <label for="cred-benef">Beneficiarios</label>
                <input
                  id="cred-benef"
                  type="number"
                  name="beneficiarios"
                  min="1"
                  required
                  [(ngModel)]="formBeneficiarios"
                />
              </div>
            </div>

            <div class="form-row">
              <div class="field">
                <label for="cred-monto">Monto unitario base (Bs)</label>
                <input
                  id="cred-monto"
                  type="number"
                  step="0.01"
                  min="0"
                  name="montoUnitario"
                  required
                  [(ngModel)]="formMontoUnitario"
                />
              </div>
              <div class="field">
                <label for="cred-promo">Código promocional (opcional)</label>
                <input
                  id="cred-promo"
                  type="text"
                  name="codigoPromocional"
                  [(ngModel)]="formCodigoPromo"
                  placeholder="Ej. PROMO20"
                />
              </div>
            </div>

            <button type="submit" class="btn btn-primary" [disabled]="enviandoAlta()">
              {{ enviandoAlta() ? 'Emitiendo pase…' : 'Emitir credencial' }}
            </button>
          </form>
        </section>
      }

      @if (session.puedeCanjearCredenciales()) {
        <section class="card" aria-labelledby="sec-canjear">
          <h2 id="sec-canjear">Validar y canjear credencial (HU-34)</h2>
          <p class="muted">
            Verifica la vigencia del pase y ejecuta el canje irreversible de uso único en base de datos.
          </p>
          <form (ngSubmit)="canjear()" class="stack-form">
            <div class="field">
              <label for="cred-codigo-canje">Código de verificación</label>
              <input
                id="cred-codigo-canje"
                type="text"
                name="codigoCanje"
                required
                [(ngModel)]="codigoCanje"
                placeholder="RVZ-PASS-8832B"
              />
            </div>
            <button type="submit" class="btn btn-primary" [disabled]="canjeando()">
              {{ canjeando() ? 'Validando…' : 'Validar y canjear' }}
            </button>
          </form>
        </section>
      }
    </div>

    <section class="card" aria-labelledby="sec-listado-cred">
      <div class="card-head">
        <h2 id="sec-listado-cred">{{ tituloListado() }} ({{ credenciales().length }})</h2>
        <button type="button" class="btn btn-sm btn-ghost" (click)="cargarDatos()" [disabled]="cargando()">
          Recargar
        </button>
      </div>

      @if (cargando()) {
        <p class="muted">Cargando credenciales…</p>
      } @else if (credenciales().length === 0) {
        <p class="muted">No hay credenciales registradas para tu perfil.</p>
      } @else {
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th scope="col">Código</th>
                <th scope="col">Visitante</th>
                <th scope="col">Experiencia</th>
                <th scope="col">Fecha programada</th>
                <th scope="col">Beneficiarios</th>
                <th scope="col">Monto abonado</th>
                <th scope="col">Estado</th>
                @if (session.puedeCanjearCredenciales()) {
                  <th scope="col">Acción</th>
                }
              </tr>
            </thead>
            <tbody>
              @for (c of credenciales(); track c.codigoVerificacion) {
                <tr>
                  <td><code>{{ c.codigoVerificacion }}</code></td>
                  <td>{{ c.cedulaPasaporte }}</td>
                  <td>{{ c.tituloExperiencia ?? 'Acceso general' }}</td>
                  <td>{{ c.fechaHoraProgramada }}</td>
                  <td>{{ c.cantidadBeneficiarios }}</td>
                  <td>{{ c.montoAbonado | number: '1.2-2' }} Bs</td>
                  <td>
                    <span
                      class="badge"
                      [class.badge-activa]="c.estadoPase === 'emitido' || c.estadoPase === 'canjeado'"
                      [class.badge-neutral]="c.estadoPase === 'vencido'"
                      [class.badge-danger]="c.estadoPase === 'cancelado'"
                    >
                      {{ c.estadoPase }}
                    </span>
                  </td>
                  @if (session.puedeCanjearCredenciales()) {
                    <td>
                      @if (c.estadoPase === 'emitido') {
                        <button
                          type="button"
                          class="btn btn-sm btn-secondary"
                          [disabled]="canjeando()"
                          (click)="canjearDirecto(c.codigoVerificacion)"
                        >
                          Canjear
                        </button>
                      } @else {
                        <span class="muted">—</span>
                      }
                    </td>
                  }
                </tr>
              }
            </tbody>
          </table>
        </div>
      }
    </section>
  `,
})
export class CredencialesComponent implements OnInit {
  private readonly api = inject(ApiService);
  readonly session = inject(SessionService);

  readonly credenciales = signal<CredencialResumen[]>([]);
  readonly experiencias = signal<ExperienciaOfertaItem[]>([]);
  readonly cargando = signal(false);
  readonly enviandoAlta = signal(false);
  readonly canjeando = signal(false);
  readonly procesandoVencidas = signal(false);
  readonly error = signal<string | null>(null);

  formCedula = '';
  experienciaSeleccionadaIdx = '';
  formFechaHora = '';
  formBeneficiarios = 1;
  formMontoUnitario = 150;
  formCodigoPromo = '';
  codigoCanje = '';

  readonly tituloListado = computed(() => {
    if (this.session.esVisitante()) return 'Mis credenciales';
    if (this.session.esGuia() || this.session.esComercio()) return 'Credenciales de mis experiencias';
    return 'Credenciales registradas en el sistema';
  });

  ngOnInit(): void {
    this.cargarDatos();
  }

  cargarDatos(): void {
    this.cargando.set(true);
    this.error.set(null);
    this.api.listarCredenciales().subscribe({
      next: (data) => {
        this.credenciales.set(data);
        this.cargando.set(false);
      },
      error: (err) => {
        this.error.set(extraerMensajeError(err));
        this.cargando.set(false);
      },
    });

    if (this.session.puedeAdquirirCredenciales()) {
      this.api.listarExperienciasDisponibles().subscribe({
        next: (exps) => this.experiencias.set(exps),
        error: () => {},
      });
    }
  }

  alCambiarExperiencia(idxStr: string): void {
    if (idxStr === '') return;
    const exp = this.experiencias()[Number(idxStr)];
    if (exp) {
      this.formMontoUnitario = exp.precioTotal;
    }
  }

  adquirir(): void {
    if (!this.formFechaHora) {
      this.error.set('Indica la fecha y hora programada.');
      return;
    }
    const exp =
      this.experienciaSeleccionadaIdx !== ''
        ? this.experiencias()[Number(this.experienciaSeleccionadaIdx)]
        : undefined;

    this.enviandoAlta.set(true);
    this.error.set(null);

    this.api
      .adquirirCredencial({
        cedulaPasaporte: this.session.esAdminSistema() ? this.formCedula.trim() : null,
        fechaHoraProgramada: this.formFechaHora,
        cantidadBeneficiarios: Number(this.formBeneficiarios),
        montoBaseUnitario: Number(this.formMontoUnitario),
        tituloExperiencia: exp?.tituloExperiencia ?? null,
        fechaActivacion: exp?.fechaActivacion ?? null,
        codigoPromocional: this.formCodigoPromo.trim() || null,
      })
      .subscribe({
        next: (res) => {
          this.enviandoAlta.set(false);
          this.session.mostrarNotificacion(
            'success',
            `${res.mensaje} Monto abonado: ${res.montoAbonado.toFixed(2)} Bs.`,
          );
          this.formCodigoPromo = '';
          this.cargarDatos();
        },
        error: (err) => {
          this.enviandoAlta.set(false);
          this.error.set(extraerMensajeError(err));
        },
      });
  }

  canjear(): void {
    const cod = this.codigoCanje.trim();
    if (!cod) return;
    this.ejecutarCanje(cod);
  }

  canjearDirecto(codigo: string): void {
    this.ejecutarCanje(codigo);
  }

  private ejecutarCanje(codigo: string): void {
    this.canjeando.set(true);
    this.error.set(null);
    this.api.canjearCredencial(codigo).subscribe({
      next: (res) => {
        this.canjeando.set(false);
        this.codigoCanje = '';
        this.session.mostrarNotificacion(
          'success',
          `Credencial ${res.codigoVerificacion} canjeada correctamente.`,
        );
        this.cargarDatos();
      },
      error: (err) => {
        this.canjeando.set(false);
        this.error.set(extraerMensajeError(err));
      },
    });
  }

  marcarVencidas(): void {
    this.procesandoVencidas.set(true);
    this.error.set(null);
    this.api.expirarCredencialesVencidas().subscribe({
      next: (res) => {
        this.procesandoVencidas.set(false);
        this.session.mostrarNotificacion('info', res.mensaje);
        this.cargarDatos();
      },
      error: (err) => {
        this.procesandoVencidas.set(false);
        this.error.set(extraerMensajeError(err));
      },
    });
  }
}
