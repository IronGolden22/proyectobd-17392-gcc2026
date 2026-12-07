import { Component, OnInit, inject, output, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import { CuentaResumen, EntePublico, extraerMensajeError } from '../../core/models';

@Component({
  selector: 'app-entes-panel',
  imports: [FormsModule],
  template: `
    <div class="panel-header">
      <div>
        <h2>Entes Públicos y Fundaciones Patrimoniales (HU-06, RE-16)</h2>
        <p class="muted">
          Instituciones con RIF gubernamental (<span class="mono">G-</span>), denominación única y
          nivel de competencia.
        </p>
      </div>
    </div>

    <search>
      <form class="filter-bar" (submit)="buscar($event)">
        <div class="field">
          <label for="fe-nivel">Nivel de competencia</label>
          <select id="fe-nivel" name="nivel" [(ngModel)]="nivel">
            <option value="">Todos</option>
            <option value="nacional">Nacional</option>
            <option value="estadal">Estadal</option>
            <option value="municipal">Municipal</option>
          </select>
        </div>
        <div class="field">
          <label for="fe-q">RIF o Denominación</label>
          <input
            id="fe-q"
            name="q"
            type="text"
            [(ngModel)]="q"
            placeholder="Ej. Patrimonio, G-200…"
          />
        </div>
        <button type="submit" class="btn btn-primary">Filtrar</button>
      </form>
    </search>

    @if (error()) {
      <div class="alert alert-error" role="alert">{{ error() }}</div>
    }

    <div class="table-wrapper" tabindex="0" role="region" aria-label="Entes públicos">
      <table>
        <thead>
          <tr>
            <th>RIF Gub.</th>
            <th>Denominación Oficial</th>
            <th>Competencia</th>
            <th>Enlace / Decreto</th>
            <th>Estado</th>
            <th>Acción</th>
          </tr>
        </thead>
        <tbody>
          @for (e of entes(); track e.rifGubernamental) {
            <tr>
              <th>
                <span class="mono">{{ e.rifGubernamental }}</span>
              </th>
              <td data-label="Denominación">
                <strong>{{ e.denominacionOficial }}</strong>
              </td>
              <td data-label="Competencia">
                <span class="badge badge-neutral">{{ e.nivelCompetencia }}</span>
              </td>
              <td data-label="Enlace / Decreto">
                {{ e.funcionarioEnlace }}
                <div class="muted">{{ e.decretoAdscripcion }}</div>
              </td>
              <td data-label="Estado">
                <span
                  class="badge"
                  [class.badge-activa]="e.estadoCuenta === 'activa'"
                  [class.badge-suspendida]="e.estadoCuenta === 'suspendida'"
                  [class.badge-bloqueada]="e.estadoCuenta === 'bloqueada'"
                  >{{ e.estadoCuenta }}</span
                >
              </td>
              <td data-label="Acción">
                <button type="button" class="btn btn-sm" (click)="solicitarContacto(e)">
                  Contacto (HU-08)
                </button>
              </td>
            </tr>
          } @empty {
            <tr>
              <td colspan="6" class="empty-cell">No hay entes públicos coincidentes.</td>
            </tr>
          }
        </tbody>
      </table>
    </div>
  `,
})
export class EntesPanelComponent implements OnInit {
  private readonly api = inject(ApiService);
  readonly editarContacto = output<CuentaResumen>();

  readonly entes = signal<EntePublico[]>([]);
  readonly error = signal<string | null>(null);
  nivel = '';
  q = '';

  ngOnInit(): void {
    this.cargar();
  }

  buscar(ev: Event): void {
    ev.preventDefault();
    this.cargar();
  }

  cargar(): void {
    this.error.set(null);
    this.api.listarEntes(this.nivel || undefined, this.q.trim() || undefined).subscribe({
      next: (list) => this.entes.set(list),
      error: (err) => this.error.set(extraerMensajeError(err)),
    });
  }

  solicitarContacto(e: EntePublico): void {
    this.editarContacto.emit({
      tipoActor: 'ENTE_PUBLICO',
      identificador: e.rifGubernamental,
      codLicencia: null,
      nombreMostrar: e.denominacionOficial,
      detalleSecundario: `Competencia ${e.nivelCompetencia}`,
      correoContacto: e.correoContacto,
      telefonoContacto: e.telefonoContacto,
      telefonoEmergencia: e.telefonoEmergencia,
      estadoCuenta: e.estadoCuenta,
    });
  }
}
