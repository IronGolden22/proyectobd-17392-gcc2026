import { Component, OnInit, inject, output, signal } from '@angular/core';
import { ApiService } from '../../core/api.service';
import { CoexistenciaVerticalGrupo, extraerMensajeError } from '../../core/models';

@Component({
  selector: 'app-coexistencia-vertical-panel',
  template: `
    <section class="card" aria-labelledby="vert-title">
      <div class="actions-row" style="justify-content: space-between; margin-block-end: 0.75rem">
        <div>
          <h2 id="vert-title" style="margin: 0">Coexistencia Vertical en 3D (HU-13)</h2>
          <p class="muted" style="margin: 0.25rem 0 0">
            Hitos que comparten exactamente la misma <span class="mono">(latitud, longitud)</span> gracias a la clave única tridimensional <span class="mono">uq_hito_coordenada_3d</span>.
          </p>
        </div>
        <button type="button" class="btn" (click)="cargar()">Actualizar</button>
      </div>

      @if (error()) { <div class="alert alert-error">{{ error() }}</div> }

      <div class="two-col">
        @for (g of grupos(); track g.latitud + '|' + g.longitud) {
          <article class="card">
            <div class="actions-row" style="justify-content: space-between; margin-block-end: 0.75rem">
              <div>
                <div class="mono"><strong>Lat {{ g.latitud }} · Lon {{ g.longitud }}</strong></div>
                <div class="muted">Rango vertical: {{ g.altitudMinMsnm }} m – {{ g.altitudMaxMsnm }} m (Δz = {{ g.desnivelTotalM }} m)</div>
              </div>
              <button type="button" class="btn btn-sm btn-primary" (click)="usarCoordenada(g)">
                Registrar otro nivel en este punto
              </button>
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
                      <td data-label="Altitud"><strong>{{ h.altitudMsnm }} msnm</strong></td>
                      <td data-label="Parroquia">{{ h.nombreParroquia }}, {{ h.nombreMunicipio }}</td>
                      <td data-label="Estado"><span class="badge badge-disponible">{{ h.estadoOperativo }}</span></td>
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
