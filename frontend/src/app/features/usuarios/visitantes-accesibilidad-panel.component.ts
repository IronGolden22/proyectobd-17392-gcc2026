import { Component, ElementRef, OnInit, ViewChild, inject, output, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import { CuentaResumen, VisitantePerfil, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-visitantes-accesibilidad-panel',
  imports: [FormsModule],
  template: `
    <div class="panel-header">
      <div>
        <h2>Visitantes y Accesibilidad (HU-01, HU-02)</h2>
        <p class="muted">
          Consulta de perfil (<span class="mono">fn_obtener_perfil_visitante</span>) y
          parametrización física/sensorial.
        </p>
      </div>
      <button type="button" class="btn btn-sm" (click)="cargar()">Recargar</button>
    </div>

    @if (error()) {
      <div class="alert alert-error" role="alert">{{ error() }}</div>
    }

    <div class="table-wrapper" tabindex="0" role="region" aria-label="Tabla de visitantes">
      <table>
        <thead>
          <tr>
            <th>Documento</th>
            <th>Nombre</th>
            <th>País / Idioma</th>
            <th>Grupo / Emergencia</th>
            <th>Accesibilidad (HU-02)</th>
            <th>Estado</th>
            <th>Acciones</th>
          </tr>
        </thead>
        <tbody>
          @for (v of visitantes(); track v.cedulaPasaporte) {
            <tr>
              <th>
                <span class="mono">{{ v.cedulaPasaporte }}</span>
              </th>
              <td data-label="Nombre">{{ v.nombres }} {{ v.apellidos }}</td>
              <td data-label="País / Idioma">{{ v.paisOrigen }} / {{ v.idiomaNativo }}</td>
              <td data-label="Grupo / Emergencia">
                <strong>{{ v.grupoSanguineo }}</strong>
                <div class="muted mono">{{ v.telefonoEmergencia }}</div>
              </td>
              <td data-label="Accesibilidad">
                @if (v.requerimientosAcc.length > 0) {
                  <div class="chip-list">
                    @for (req of v.requerimientosAcc; track req) {
                      <span class="badge badge-accent">{{ req }}</span>
                    }
                  </div>
                } @else {
                  <span class="muted">Sin requerimientos</span>
                }
              </td>
              <td data-label="Estado">
                <span
                  class="badge"
                  [class.badge-activa]="v.estadoCuenta === 'activa'"
                  [class.badge-suspendida]="v.estadoCuenta === 'suspendida'"
                  [class.badge-bloqueada]="v.estadoCuenta === 'bloqueada'"
                >
                  {{ v.estadoCuenta }}
                </span>
              </td>
              <td data-label="Acciones">
                <div class="actions-row">
                  <button
                    type="button"
                    class="btn btn-sm btn-primary"
                    (click)="abrirAccesibilidad(v.cedulaPasaporte)"
                  >
                    Accesibilidad
                  </button>
                  <button type="button" class="btn btn-sm" (click)="solicitarEditarContacto(v)">
                    Contacto (HU-08)
                  </button>
                </div>
              </td>
            </tr>
          } @empty {
            <tr>
              <td colspan="7" class="empty-cell">No hay visitantes registrados.</td>
            </tr>
          }
        </tbody>
      </table>
    </div>

    <dialog #accDialog aria-labelledby="acc-dialog-title">
      <div class="dialog-header">
        <h1 id="acc-dialog-title">Perfil y Accesibilidad del Visitante (HU-02)</h1>
        <button type="button" class="btn btn-sm" (click)="cerrarDialog()">Cerrar</button>
      </div>
      @if (perfilActivo(); as p) {
        <div class="dialog-body">
          <div class="dialog-meta-strip">
            <div>
              <strong>{{ p.nombres }} {{ p.apellidos }}</strong>
              <span class="mono ms-2">{{ p.cedulaPasaporte }}</span>
              <div class="muted">
                Correo: {{ p.correoContacto || 'No indicado' }} · Teléfono:
                {{ p.telefonoContacto || 'No indicado' }} · Emergencia: {{ p.telefonoEmergencia }}
              </div>
            </div>
            <span
              class="badge"
              [class.badge-activa]="p.estadoCuenta === 'activa'"
              [class.badge-suspendida]="p.estadoCuenta === 'suspendida'"
              [class.badge-bloqueada]="p.estadoCuenta === 'bloqueada'"
            >
              {{ p.estadoCuenta }}
            </span>
          </div>

          <fieldset>
            <legend>Requerimientos de accesibilidad física o sensorial</legend>
            <div class="choice-group">
              @for (op of opcionesAcc; track op) {
                <label class="choice-item">
                  <input
                    type="checkbox"
                    [checked]="accSeleccionadas().includes(op)"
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
                name="nuevaAcc"
                [(ngModel)]="nuevaAcc"
                placeholder="Otro requerimiento…"
                aria-label="Otro requerimiento de accesibilidad"
              />
              <button type="button" class="btn btn-sm" (click)="agregarCustom()">Añadir</button>
              <button type="button" class="btn btn-sm" (click)="accSeleccionadas.set([])">
                Limpiar todos
              </button>
            </div>
            @if (accSeleccionadas().length > 0) {
              <div class="chip-list mt-3">
                @for (item of accSeleccionadas(); track item) {
                  <span class="badge badge-accent">
                    {{ item }}
                    <button
                      type="button"
                      class="chip-remove"
                      [attr.aria-label]="'Quitar ' + item"
                      (click)="toggleAcc(item)"
                    >
                      ×
                    </button>
                  </span>
                }
              </div>
            }
          </fieldset>

          @if (dialogError()) {
            <div class="alert alert-error mt-4" role="alert">{{ dialogError() }}</div>
          }

          <div class="dialog-actions">
            <button type="button" class="btn" autofocus (click)="cerrarDialog()">Cancelar</button>
            <button
              type="button"
              class="btn btn-primary"
              [disabled]="guardando()"
              (click)="guardarAccesibilidad()"
            >
              @if (guardando()) {
                <span class="spinner" aria-hidden="true"></span>
              }
              <span>{{ guardando() ? 'Guardando…' : 'Guardar accesibilidad' }}</span>
            </button>
          </div>
        </div>
      }
    </dialog>
  `,
})
export class VisitantesAccesibilidadPanelComponent implements OnInit {
  private readonly api = inject(ApiService);
  private readonly session = inject(SessionService);

  readonly editarContacto = output<CuentaResumen>();
  @ViewChild('accDialog') private accDialog?: ElementRef<HTMLDialogElement>;

  readonly opcionesAcc = [
    'Silla de ruedas',
    'Rampas de acceso continuo',
    'Audio guía descriptiva',
    'Asistencia visual',
    'Intérprete lengua de señas',
  ];

  readonly visitantes = signal<VisitantePerfil[]>([]);
  readonly perfilActivo = signal<VisitantePerfil | null>(null);
  readonly accSeleccionadas = signal<string[]>([]);
  readonly guardando = signal(false);
  readonly error = signal<string | null>(null);
  readonly dialogError = signal<string | null>(null);
  nuevaAcc = '';

  ngOnInit(): void {
    this.cargar();
  }

  cargar(): void {
    this.error.set(null);
    this.api.listarVisitantes().subscribe({
      next: (list) => this.visitantes.set(list),
      error: (err) => this.error.set(extraerMensajeError(err)),
    });
  }

  abrirAccesibilidad(cedula: string): void {
    this.dialogError.set(null);
    this.api.obtenerPerfilVisitante(cedula).subscribe({
      next: (perfil) => {
        this.perfilActivo.set(perfil);
        this.accSeleccionadas.set([...perfil.requerimientosAcc]);
        this.accDialog?.nativeElement.showModal();
      },
      error: (err) => this.error.set(extraerMensajeError(err)),
    });
  }

  cerrarDialog(): void {
    this.accDialog?.nativeElement.close();
  }

  toggleAcc(item: string): void {
    this.accSeleccionadas.update((l) =>
      l.includes(item) ? l.filter((x) => x !== item) : [...l, item],
    );
  }

  agregarCustom(): void {
    const t = this.nuevaAcc.trim();
    if (t && !this.accSeleccionadas().includes(t)) {
      this.accSeleccionadas.update((l) => [...l, t]);
    }
    this.nuevaAcc = '';
  }

  guardarAccesibilidad(): void {
    const perfil = this.perfilActivo();
    if (!perfil) return;
    this.guardando.set(true);
    this.dialogError.set(null);
    this.api
      .actualizarAccesibilidadVisitante(perfil.cedulaPasaporte, this.accSeleccionadas())
      .subscribe({
        next: () => {
          this.guardando.set(false);
          this.cerrarDialog();
          this.cargar();
          this.session.mostrarNotificacion(
            'success',
            `Accesibilidad de ${perfil.cedulaPasaporte} actualizada.`,
          );
        },
        error: (err) => {
          this.guardando.set(false);
          this.dialogError.set(extraerMensajeError(err));
        },
      });
  }

  solicitarEditarContacto(v: VisitantePerfil): void {
    this.editarContacto.emit({
      tipoActor: 'VISITANTE',
      identificador: v.cedulaPasaporte,
      codLicencia: null,
      nombreMostrar: `${v.nombres} ${v.apellidos}`,
      detalleSecundario: `${v.paisOrigen} · ${v.grupoSanguineo}`,
      correoContacto: v.correoContacto,
      telefonoContacto: v.telefonoContacto,
      telefonoEmergencia: v.telefonoEmergencia,
      estadoCuenta: v.estadoCuenta,
    });
  }
}
