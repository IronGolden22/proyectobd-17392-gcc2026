import { Component, inject, input, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import { Distancia3d, HitoCatalogo, HitoCercano3d, extraerMensajeError } from '../../core/models';

@Component({
  selector: 'app-geodesia-3d-panel',
  imports: [FormsModule],
  template: `
    <div class="two-col">
      <section class="sub-panel" aria-labelledby="cercanos-title">
        <div class="panel-header">
          <div>
            <h2 id="cercanos-title">Búsqueda de Hitos Cercanos en 3D (HU-11)</h2>
            <p class="muted">
              Ejecuta <span class="mono">fn_buscar_hitos_cercanos_3d</span> combinando distancia
              Haversine sobre latitud/longitud con el desnivel vertical
              <span class="mono">altitud_msnm</span>.
            </p>
          </div>
        </div>

        <div class="actions-row mb-3">
          <span class="muted">Presets:</span>
          <button
            type="button"
            class="btn btn-sm"
            (click)="usarPreset(10.50618, -66.91463, 910, 1000)"
          >
            Plaza Bolívar Ccs
          </button>
          <button
            type="button"
            class="btn btn-sm"
            (click)="usarPreset(10.5432, -66.8855, 2105, 5000)"
          >
            Pico Ávila
          </button>
          <button
            type="button"
            class="btn btn-sm"
            (click)="usarPreset(8.597778, -71.144167, 1630, 2000)"
          >
            Mérida
          </button>
        </div>

        <form (submit)="buscarCercanos($event)">
          <div class="form-grid">
            <div class="field">
              <label for="g-lat">Latitud</label>
              <input
                id="g-lat"
                name="lat"
                type="number"
                step="0.000001"
                required
                [(ngModel)]="latRef"
              />
            </div>
            <div class="field">
              <label for="g-lon">Longitud</label>
              <input
                id="g-lon"
                name="lon"
                type="number"
                step="0.000001"
                required
                [(ngModel)]="lonRef"
              />
            </div>
            <div class="field">
              <label for="g-alt">Altitud (msnm)</label>
              <input
                id="g-alt"
                name="alt"
                type="number"
                step="0.01"
                required
                [(ngModel)]="altRef"
              />
            </div>
            <div class="field">
              <label for="g-rad">Radio 3D máx. (m)</label>
              <input
                id="g-rad"
                name="rad"
                type="number"
                min="1"
                step="1"
                required
                [(ngModel)]="radioMaxM"
              />
            </div>
          </div>
          <div class="form-actions">
            <button type="submit" class="btn btn-primary">Buscar en radio 3D</button>
          </div>
        </form>

        @if (errorCercanos()) {
          <div class="alert alert-error mt-4" role="alert">{{ errorCercanos() }}</div>
        }

        <div
          class="table-wrapper mt-4"
          tabindex="0"
          role="region"
          aria-label="Hitos cercanos en 3D"
        >
          <table>
            <thead>
              <tr>
                <th>Hito</th>
                <th>Ubicación</th>
                <th>Altitud</th>
                <th>Desnivel Δz</th>
                <th>Distancia 3D</th>
              </tr>
            </thead>
            <tbody>
              @for (c of cercanos(); track c.nombreHito + c.nombreParroquia) {
                <tr>
                  <th>{{ c.nombreHito }}</th>
                  <td data-label="Ubicación">{{ c.nombreParroquia }}, {{ c.nombreMunicipio }}</td>
                  <td data-label="Altitud">
                    <span class="mono">{{ c.altitudMsnm }} m</span>
                  </td>
                  <td data-label="Desnivel">
                    <span class="mono">{{ c.diferenciaAltM }} m</span>
                  </td>
                  <td data-label="Distancia 3D">
                    <strong class="mono">{{ c.distancia3dM }} m</strong>
                  </td>
                </tr>
              } @empty {
                <tr>
                  <td colspan="5" class="empty-cell">
                    Sin resultados para ese radio o aún no ejecutado.
                  </td>
                </tr>
              }
            </tbody>
          </table>
        </div>
      </section>

      <section class="sub-panel" aria-labelledby="calc-title">
        <div class="panel-header">
          <div>
            <h2 id="calc-title">Calculadora Geodésica 3D Comparativa (HU-11)</h2>
            <p class="muted">
              Compara la distancia horizontal 2D, el desnivel vertical y la distancia real 3D (<span
                class="mono"
                >fn_calcular_distancia_3d_m</span
              >).
            </p>
          </div>
        </div>

        <div class="form-grid mb-3">
          <div class="field">
            <label for="c-h1">Cargar Punto A desde catálogo</label>
            <select
              id="c-h1"
              name="selA"
              [(ngModel)]="selA"
              (ngModelChange)="aplicarHito('A', $event)"
            >
              <option value="">Personalizado…</option>
              @for (
                h of hitos();
                track h.nombreEstado + h.nombreMunicipio + h.nombreParroquia + h.nombreHito
              ) {
                <option [value]="hitoKey(h)">{{ h.nombreHito }} ({{ h.altitudMsnm }} m)</option>
              }
            </select>
          </div>
          <div class="field">
            <label for="c-h2">Cargar Punto B desde catálogo</label>
            <select
              id="c-h2"
              name="selB"
              [(ngModel)]="selB"
              (ngModelChange)="aplicarHito('B', $event)"
            >
              <option value="">Personalizado…</option>
              @for (
                h of hitos();
                track h.nombreEstado + h.nombreMunicipio + h.nombreParroquia + h.nombreHito
              ) {
                <option [value]="hitoKey(h)">{{ h.nombreHito }} ({{ h.altitudMsnm }} m)</option>
              }
            </select>
          </div>
        </div>

        <form (submit)="calcular($event)">
          <div class="form-grid">
            <div class="field">
              <label for="a-lat">Latitud A</label
              ><input id="a-lat" name="lat1" type="number" step="0.000001" [(ngModel)]="lat1" />
            </div>
            <div class="field">
              <label for="a-lon">Longitud A</label
              ><input id="a-lon" name="lon1" type="number" step="0.000001" [(ngModel)]="lon1" />
            </div>
            <div class="field">
              <label for="a-alt">Altitud A (m)</label
              ><input id="a-alt" name="alt1" type="number" step="0.01" [(ngModel)]="alt1" />
            </div>
            <div class="field">
              <label for="b-lat">Latitud B</label
              ><input id="b-lat" name="lat2" type="number" step="0.000001" [(ngModel)]="lat2" />
            </div>
            <div class="field">
              <label for="b-lon">Longitud B</label
              ><input id="b-lon" name="lon2" type="number" step="0.000001" [(ngModel)]="lon2" />
            </div>
            <div class="field">
              <label for="b-alt">Altitud B (m)</label
              ><input id="b-alt" name="alt2" type="number" step="0.01" [(ngModel)]="alt2" />
            </div>
          </div>

          <div class="form-actions">
            <button type="submit" class="btn btn-primary">Calcular distancia 3D</button>
          </div>
        </form>

        @if (distancia(); as d) {
          <div class="telemetry-grid mt-4">
            <div class="telemetry-item">
              <div class="telemetry-label">Distancia horizontal 2D</div>
              <div class="telemetry-value">{{ d.distanciaHorizontal2dM }} m</div>
            </div>
            <div class="telemetry-item">
              <div class="telemetry-label">Desnivel vertical |Δz|</div>
              <div class="telemetry-value">{{ d.desnivelVerticalM }} m</div>
            </div>
            <div class="telemetry-item">
              <div class="telemetry-label">Distancia real 3D</div>
              <div class="telemetry-value telemetry-value-primary">{{ d.distancia3dM }} m</div>
            </div>
          </div>
        }
      </section>
    </div>
  `,
})
export class Geodesia3dPanelComponent {
  private readonly api = inject(ApiService);
  readonly hitos = input<HitoCatalogo[]>([]);

  latRef = 10.50618;
  lonRef = -66.91463;
  altRef = 910;
  radioMaxM = 1000;

  selA = '';
  selB = '';
  lat1 = 10.50618;
  lon1 = -66.91463;
  alt1 = 910;
  lat2 = 10.5432;
  lon2 = -66.8855;
  alt2 = 2140;

  readonly cercanos = signal<HitoCercano3d[]>([]);
  readonly distancia = signal<Distancia3d | null>(null);
  readonly errorCercanos = signal<string | null>(null);

  hitoKey(h: HitoCatalogo): string {
    return `${h.nombreEstado}|${h.nombreMunicipio}|${h.nombreParroquia}|${h.nombreHito}`;
  }

  aplicarHito(target: 'A' | 'B', key: string): void {
    const found = this.hitos().find((h) => this.hitoKey(h) === key);
    if (!found) return;
    if (target === 'A') {
      this.lat1 = found.latitud;
      this.lon1 = found.longitud;
      this.alt1 = found.altitudMsnm;
    } else {
      this.lat2 = found.latitud;
      this.lon2 = found.longitud;
      this.alt2 = found.altitudMsnm;
    }
  }

  usarPreset(lat: number, lon: number, alt: number, radio: number): void {
    this.latRef = lat;
    this.lonRef = lon;
    this.altRef = alt;
    this.radioMaxM = radio;
    this.ejecutarCercanos();
  }

  buscarCercanos(ev: Event): void {
    ev.preventDefault();
    this.ejecutarCercanos();
  }

  ejecutarCercanos(): void {
    this.errorCercanos.set(null);
    this.api
      .buscarCercanos3d(
        Number(this.latRef),
        Number(this.lonRef),
        Number(this.altRef),
        Number(this.radioMaxM),
      )
      .subscribe({
        next: (list) => this.cercanos.set(list),
        error: (err) => this.errorCercanos.set(extraerMensajeError(err)),
      });
  }

  calcular(ev: Event): void {
    ev.preventDefault();
    this.api
      .calcularDistancia3d(
        Number(this.lat1),
        Number(this.lon1),
        Number(this.alt1),
        Number(this.lat2),
        Number(this.lon2),
        Number(this.alt2),
      )
      .subscribe({
        next: (d) => this.distancia.set(d),
        error: (err) => this.errorCercanos.set(extraerMensajeError(err)),
      });
  }
}
