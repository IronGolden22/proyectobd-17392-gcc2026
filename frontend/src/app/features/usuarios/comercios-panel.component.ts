import { Component, OnInit, inject, output, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import { Comercio, CuentaResumen, extraerMensajeError } from '../../core/models';

@Component({
  selector: 'app-comercios-panel',
  imports: [FormsModule],
  template: `
    <div class="panel-header">
      <div>
        <h2>Comercios Aliados (HU-05, RE-15)</h2>
        <p class="muted">
          Empresas afiliadas con RIF jurídico válido, razón social única y experiencias vinculadas.
        </p>
      </div>
    </div>

    <search>
      <form class="filter-bar" (submit)="buscar($event)">
        <div class="field">
          <label for="fc-q">RIF o Razón Social</label>
          <input id="fc-q" name="q" type="text" [(ngModel)]="q" placeholder="Ej. Cacao, J-40…" />
        </div>
        <div class="field">
          <label for="fc-cat">Categoría</label>
          <input
            id="fc-cat"
            name="categoria"
            type="text"
            [(ngModel)]="categoria"
            placeholder="Ej. Gastronomía"
          />
        </div>
        <button type="submit" class="btn btn-primary">Filtrar</button>
      </form>
    </search>

    @if (error()) {
      <div class="alert alert-error" role="alert">{{ error() }}</div>
    }

    <div class="table-wrapper" tabindex="0" role="region" aria-label="Comercios aliados">
      <table>
        <thead>
          <tr>
            <th>RIF</th>
            <th>Razón Social</th>
            <th>Categoría</th>
            <th>Aforo / Permiso</th>
            <th>Horario</th>
            <th>Estado</th>
            <th>Acción</th>
          </tr>
        </thead>
        <tbody>
          @for (c of comercios(); track c.rif) {
            <tr>
              <th>
                <span class="mono">{{ c.rif }}</span>
              </th>
              <td data-label="Razón Social">
                <strong>{{ c.razonSocial }}</strong>
                <div class="muted tabular">{{ c.cantidadExperiencias }} exp.</div>
              </td>
              <td data-label="Categoría">{{ c.categoriaComercial }}</td>
              <td data-label="Aforo / Permiso">
                <span class="tabular">{{ c.aforoMax }} pers.</span>
                <div class="muted mono">{{ c.permisoSanitario }}</div>
              </td>
              <td data-label="Horario">{{ c.horarioComercial }}</td>
              <td data-label="Estado">
                <span
                  class="badge"
                  [class.badge-activa]="c.estadoCuenta === 'activa'"
                  [class.badge-suspendida]="c.estadoCuenta === 'suspendida'"
                  [class.badge-bloqueada]="c.estadoCuenta === 'bloqueada'"
                  >{{ c.estadoCuenta }}</span
                >
              </td>
              <td data-label="Acción">
                <button type="button" class="btn btn-sm" (click)="solicitarContacto(c)">
                  Contacto (HU-08)
                </button>
              </td>
            </tr>
          } @empty {
            <tr>
              <td colspan="7" class="empty-cell">No hay comercios aliados coincidentes.</td>
            </tr>
          }
        </tbody>
      </table>
    </div>
  `,
})
export class ComerciosPanelComponent implements OnInit {
  private readonly api = inject(ApiService);
  readonly editarContacto = output<CuentaResumen>();

  readonly comercios = signal<Comercio[]>([]);
  readonly error = signal<string | null>(null);
  q = '';
  categoria = '';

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
      .listarComercios(this.categoria.trim() || undefined, this.q.trim() || undefined)
      .subscribe({
        next: (list) => this.comercios.set(list),
        error: (err) => this.error.set(extraerMensajeError(err)),
      });
  }

  solicitarContacto(c: Comercio): void {
    this.editarContacto.emit({
      tipoActor: 'COMERCIO_ALIADO',
      identificador: c.rif,
      codLicencia: null,
      nombreMostrar: c.razonSocial,
      detalleSecundario: c.categoriaComercial,
      correoContacto: c.correoContacto,
      telefonoContacto: c.telefonoContacto,
      telefonoEmergencia: c.telefonoEmergencia,
      estadoCuenta: c.estadoCuenta,
    });
  }
}
