import { Component, ElementRef, OnInit, ViewChild, inject, output, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import { CuentaResumen, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-moderacion-cuentas-panel',
  imports: [FormsModule],
  template: `
    <div class="panel-header">
      <div>
        <h2>Moderación de Cuentas Multi-Actor (HU-07) y Contacto (HU-08)</h2>
        <p class="muted">
          Activa, suspende o bloquea cualquier cuenta (<span class="mono"
            >sp_cambiar_estado_cuenta_usuario</span
          >). Las cuentas bloqueadas no pueden autenticarse ni editar su perfil.
        </p>
      </div>
    </div>

    <search>
      <form class="filter-bar" (submit)="buscar($event)">
        <div class="field">
          <label for="mc-tipo">Tipo de actor</label>
          <select id="mc-tipo" name="tipo" [(ngModel)]="tipoActor">
            <option value="">Todos</option>
            <option value="VISITANTE">Visitante</option>
            <option value="GUIA_TURISTICO">Guía Turístico</option>
            <option value="COMERCIO_ALIADO">Comercio Aliado</option>
            <option value="ENTE_PUBLICO">Ente Público</option>
          </select>
        </div>
        <div class="field">
          <label for="mc-estado">Estado de cuenta</label>
          <select id="mc-estado" name="estado" [(ngModel)]="estadoCuenta">
            <option value="">Todos</option>
            <option value="activa">Activa</option>
            <option value="suspendida">Suspendida</option>
            <option value="bloqueada">Bloqueada</option>
          </select>
        </div>
        <div class="field">
          <label for="mc-q">Buscar identificador o nombre</label>
          <input
            id="mc-q"
            name="q"
            type="text"
            [(ngModel)]="q"
            placeholder="Cédula, RTN, RIF o nombre…"
          />
        </div>
        <button type="submit" class="btn btn-primary">Filtrar</button>
      </form>
    </search>

    @if (error()) {
      <div class="alert alert-error" role="alert">{{ error() }}</div>
    }

    <div class="table-wrapper" tabindex="0" role="region" aria-label="Cuentas del sistema">
      <table>
        <thead>
          <tr>
            <th>Identificador</th>
            <th>Actor</th>
            <th>Nombre</th>
            <th>Contacto / Emergencia</th>
            <th>Estado</th>
            <th>Operaciones</th>
          </tr>
        </thead>
        <tbody>
          @for (c of cuentas(); track c.tipoActor + c.identificador + (c.codLicencia || '')) {
            <tr>
              <th>
                <span class="mono">{{ c.identificador }}</span>
                @if (c.codLicencia) {
                  <div class="muted mono">{{ c.codLicencia }}</div>
                }
              </th>
              <td data-label="Actor">
                <span class="badge badge-neutral">{{ c.tipoActor }}</span>
              </td>
              <td data-label="Nombre">
                <strong>{{ c.nombreMostrar }}</strong>
                <div class="muted">{{ c.detalleSecundario }}</div>
              </td>
              <td data-label="Contacto">
                {{ c.correoContacto || '—' }}
                <div class="muted mono">
                  {{ c.telefonoContacto || '—' }} / Emerg: {{ c.telefonoEmergencia || '—' }}
                </div>
              </td>
              <td data-label="Estado">
                <span
                  class="badge"
                  [class.badge-activa]="c.estadoCuenta === 'activa'"
                  [class.badge-suspendida]="c.estadoCuenta === 'suspendida'"
                  [class.badge-bloqueada]="c.estadoCuenta === 'bloqueada'"
                >
                  {{ c.estadoCuenta }}
                </span>
              </td>
              <td data-label="Operaciones">
                <div class="actions-row">
                  <button type="button" class="btn btn-sm btn-primary" (click)="abrirModeracion(c)">
                    Moderar (HU-07)
                  </button>
                  <button type="button" class="btn btn-sm" (click)="editarContacto.emit(c)">
                    Contacto / Clave (HU-08)
                  </button>
                </div>
              </td>
            </tr>
          } @empty {
            <tr>
              <td colspan="6" class="empty-cell">No hay cuentas coincidentes.</td>
            </tr>
          }
        </tbody>
      </table>
    </div>

    <dialog #modDialog aria-labelledby="mod-dialog-title">
      <div class="dialog-header">
        <h1 id="mod-dialog-title">Cambiar Estado de Cuenta (HU-07)</h1>
        <button type="button" class="btn btn-sm" (click)="cerrarDialog()">Cerrar</button>
      </div>
      @if (cuentaActiva(); as c) {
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
              Actual: {{ c.estadoCuenta }}
            </span>
          </div>
          <form (submit)="confirmarEstado($event)">
            <fieldset>
              <legend>Nuevo estado operativo de la cuenta</legend>
              <div class="choice-group">
                <label class="choice-item">
                  <input type="radio" name="nuevoEstado" value="activa" [(ngModel)]="nuevoEstado" />
                  <span>Activa</span>
                </label>
                <label class="choice-item">
                  <input
                    type="radio"
                    name="nuevoEstado"
                    value="suspendida"
                    [(ngModel)]="nuevoEstado"
                  />
                  <span>Suspendida</span>
                </label>
                <label class="choice-item">
                  <input
                    type="radio"
                    name="nuevoEstado"
                    value="bloqueada"
                    [(ngModel)]="nuevoEstado"
                  />
                  <span>Bloqueada</span>
                </label>
              </div>
            </fieldset>

            <div class="field">
              <label for="mod-motivo">Motivo administrativo</label>
              <textarea
                id="mod-motivo"
                name="motivo"
                [(ngModel)]="motivo"
                placeholder="Describe la razón del cambio de estado…"
              ></textarea>
            </div>

            @if (dialogError()) {
              <div class="alert alert-error mt-4" role="alert">{{ dialogError() }}</div>
            }

            <div class="dialog-actions">
              <button type="button" class="btn" autofocus (click)="cerrarDialog()">Cancelar</button>
              <button type="submit" class="btn btn-danger" [disabled]="guardando()">
                @if (guardando()) {
                  <span class="spinner" aria-hidden="true"></span>
                }
                <span>{{ guardando() ? 'Aplicando…' : 'Confirmar cambio de estado' }}</span>
              </button>
            </div>
          </form>
        </div>
      }
    </dialog>
  `,
})
export class ModeracionCuentasPanelComponent implements OnInit {
  private readonly api = inject(ApiService);
  private readonly session = inject(SessionService);

  readonly editarContacto = output<CuentaResumen>();
  @ViewChild('modDialog') private modDialog?: ElementRef<HTMLDialogElement>;

  readonly cuentas = signal<CuentaResumen[]>([]);
  readonly cuentaActiva = signal<CuentaResumen | null>(null);
  readonly error = signal<string | null>(null);
  readonly dialogError = signal<string | null>(null);
  readonly guardando = signal(false);

  tipoActor = '';
  estadoCuenta = '';
  q = '';
  nuevoEstado: 'activa' | 'suspendida' | 'bloqueada' = 'activa';
  motivo = '';

  ngOnInit(): void {
    this.cargar();
  }

  buscar(ev: Event): void {
    ev.preventDefault();
    this.cargar();
  }

  cargar(): void {
    this.error.set(null);
    this.api
      .listarCuentas(
        this.tipoActor || undefined,
        this.estadoCuenta || undefined,
        this.q.trim() || undefined,
      )
      .subscribe({
        next: (list) => this.cuentas.set(list),
        error: (err) => this.error.set(extraerMensajeError(err)),
      });
  }

  abrirModeracion(c: CuentaResumen): void {
    this.cuentaActiva.set(c);
    this.nuevoEstado = (c.estadoCuenta as 'activa' | 'suspendida' | 'bloqueada') || 'activa';
    this.motivo = '';
    this.dialogError.set(null);
    this.modDialog?.nativeElement.showModal();
  }

  cerrarDialog(): void {
    this.modDialog?.nativeElement.close();
  }

  confirmarEstado(ev: Event): void {
    ev.preventDefault();
    const c = this.cuentaActiva();
    if (!c) return;
    this.guardando.set(true);
    this.dialogError.set(null);

    this.api
      .cambiarEstadoCuenta({
        tipoActor: c.tipoActor,
        identificador: c.identificador,
        codLicencia: c.codLicencia,
        nuevoEstado: this.nuevoEstado,
        motivo: this.motivo.trim() || null,
      })
      .subscribe({
        next: (updated) => {
          this.guardando.set(false);
          this.cerrarDialog();
          this.cargar();
          this.session.mostrarNotificacion(
            'success',
            `Cuenta ${updated.identificador} actualizada a "${updated.estadoCuenta}".`,
          );
        },
        error: (err) => {
          this.guardando.set(false);
          this.dialogError.set(extraerMensajeError(err));
        },
      });
  }
}
