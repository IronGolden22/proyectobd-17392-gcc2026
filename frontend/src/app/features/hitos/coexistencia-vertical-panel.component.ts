import { Component, OnInit, inject, output, signal } from '@angular/core';
import { ApiService } from '../../core/api.service';
import { CoexistenciaVerticalGrupo, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-coexistencia-vertical-panel',
  template: `
    <section class="sub-panel-plain" aria-labelledby="vert-title">
      <div class="panel-header">
        <div>
          <h2 id="vert-title">Coexistencia Vertical en 3D (HU-13)</h2>
          <p class="muted">
            Hitos que comparten exactamente la misma
            <span class="mono">(latitud, longitud)</span> gracias a la clave única tridimensional
            <span class="mono">uq_hito_coordenada_3d</span>.
          </p>
        </div>
        <button type="button" class="btn btn-sm" (click)="cargar()">Actualizar</button>
      </div>

      @if (error()) {
        <div class="alert alert-error" role="alert">{{ error() }}</div>
      }

      <div class="elevation-grid">
        @for (g of grupos(); track g.latitud + '|' + g.longitud) {
          <article class="elevation-group">
            <div class="elevation-header">
              <div>
                <div class="elevation-coords">Lat {{ g.latitud }} · Lon {{ g.longitud }}</div>
                <div class="elevation-range">
                  Rango vertical: <span class="mono">{{ g.altitudMinMsnm }} m</span> –
                  <span class="mono">{{ g.altitudMaxMsnm }} m</span> (Δz =
                  <span class="mono">{{ g.desnivelTotalM }} m</span>)
                </div>
              </div>
              @if (session.puedeGestionarHitos()) {
                <button type="button" class="btn btn-sm btn-primary" (click)="usarCoordenada(g)">
                  Registrar otro nivel en este punto
                </button>
              }
            </div>

            <div class="table-wrapper" tabindex="0" role="region" aria-label="Niveles verticales">
              <table>
                <thead>
                  <tr>
                    <th>Hito</th>
                    <th>Altitud</th>
                    <th>Parroquia</th>
                    <th>Estado</th>
                  </tr>
                </thead>
                <tbody>
                  @for (h of g.hitos; track h.nombreHito + h.altitudMsnm) {
                    <tr>
                      <th>{{ h.nombreHito }}</th>
                      <td data-label="Altitud">
                        <strong class="mono">{{ h.altitudMsnm }} msnm</strong>
                      </td>
                      <td data-label="Parroquia">
                        {{ h.nombreParroquia }}, {{ h.nombreMunicipio }}
                      </td>
                      <td data-label="Estado">
                        <span
                          class="badge"
                          [class.badge-disponible]="h.estadoOperativo === 'disponible'"
                          [class.badge-restauracion]="h.estadoOperativo === 'en restauracion'"
                          [class.badge-clausurado]="
                            h.estadoOperativo === 'clausurado temporalmente'
                          "
                          [class.badge-cerrado]="h.estadoOperativo === 'cerrado permanentemente'"
                        >
                          {{ h.estadoOperativo }}
                        </span>
                      </td>
                    </tr>
                  }
                </tbody>
              </table>
            </div>
          </article>
        } @empty {
          <p class="muted">No se detectaron grupos verticales aún.</p>
        }
      </div>
    </section>
  `,
})
export class CoexistenciaVerticalPanelComponent implements OnInit {
  private readonly api = inject(ApiService);
  readonly session = inject(SessionService);
  readonly seleccionarCoordenada = output<CoexistenciaVerticalGrupo>();

  readonly grupos = signal<CoexistenciaVerticalGrupo[]>([]);
  readonly error = signal<string | null>(null);

  ngOnInit(): void {
    this.cargar();
  }

  cargar(): void {
    this.error.set(null);
    this.api.listarCoexistenciaVertical().subscribe({
      next: (list) => this.grupos.set(list),
      error: (err) => this.error.set(extraerMensajeError(err)),
    });
  }

  usarCoordenada(g: CoexistenciaVerticalGrupo): void {
    this.seleccionarCoordenada.emit(g);
  }
}
