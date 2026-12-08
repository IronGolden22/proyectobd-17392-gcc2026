import { Component, ElementRef, ViewChild, inject, signal } from '@angular/core';
import { ApiService } from '../../core/api.service';
import { HitoFichaIntegral, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-hito-ficha-dialog',
  template: `
    <dialog #fichaDialog aria-labelledby="ficha-hito-title">
      <div class="dialog-header">
        <h1 id="ficha-hito-title">Ficha Integral del Hito (HU-14)</h1>
        <button type="button" class="btn btn-sm" autofocus (click)="cerrar()">Cerrar</button>
      </div>
      @if (ficha(); as f) {
        <div class="dialog-body">
          <div class="section-bar">
            <div>
              <h2>{{ f.nombreHito }}</h2>
              <div class="muted">
                {{ f.nombreParroquia }}, {{ f.nombreMunicipio }}, {{ f.nombreEstado }}
              </div>
            </div>
            <div class="chip-list">
              <span
                class="badge"
                [class.badge-disponible]="f.estadoOperativo === 'disponible'"
                [class.badge-restauracion]="f.estadoOperativo === 'en restauracion'"
                [class.badge-clausurado]="f.estadoOperativo === 'clausurado temporalmente'"
                [class.badge-cerrado]="f.estadoOperativo === 'cerrado permanentemente'"
              >
                {{ f.estadoOperativo }}
              </span>
              <span class="badge badge-neutral">{{
                f.libreAcceso ? 'Libre acceso' : 'Acceso controlado'
              }}</span>
            </div>
          </div>

          <dl class="meta-grid">
            <div class="meta-item">
              <dt>Latitud</dt>
              <dd>{{ f.latitud }}</dd>
            </div>
            <div class="meta-item">
              <dt>Longitud</dt>
              <dd>{{ f.longitud }}</dd>
            </div>
            <div class="meta-item">
              <dt>Altitud</dt>
              <dd>{{ f.altitudMsnm }} msnm</dd>
            </div>
          </dl>
          <p>{{ f.historia }}</p>

          <div class="chip-list mb-4">
            @for (cat of f.categorias; track cat) {
              <span class="badge badge-accent">{{ cat }}</span>
            }
          </div>

          <div class="detail-grid">
            <div class="detail-section">
              <h3>Horarios de visita</h3>
              <ul class="detail-list">
                @for (h of f.horariosVisita; track h) {
                  <li>{{ h }}</li>
                } @empty {
                  <li class="muted">Sin horarios registrados</li>
                }
              </ul>
              <h3>Cronograma de eventos</h3>
              <ul class="detail-list">
                @for (ev of f.cronogramaEventos; track ev) {
                  <li>{{ ev }}</li>
                } @empty {
                  <li class="muted">Sin eventos programados</li>
                }
              </ul>
            </div>
            <div class="detail-section">
              <h3>Rutas asociadas</h3>
              @if (f.rutasAsociadas.length > 0) {
                <ol class="itinerary-timeline">
                  @for (r of f.rutasAsociadas; track r) {
                    <li class="timeline-step is-active">
                      <span class="timeline-marker">{{ $index + 1 }}</span>
                      <div class="timeline-content">
                        <strong>{{ r }}</strong>
                      </div>
                    </li>
                  }
                </ol>
              } @else {
                <p class="muted">Sin rutas asociadas</p>
              }

              <h3>
                Anclajes RA (<span class="mono">{{ f.cantidadAnclajesRa }}</span
                >)
              </h3>
              @if (f.anclajesRa.length > 0) {
                <div class="ra-grid">
                  @for (ra of f.anclajesRa; track ra.codigoRecurso3d) {
                    <article class="ra-card">
                      <div class="ra-card-header">
                        <span class="mono"
                          ><strong>{{ ra.codigoRecurso3d }}</strong></span
                        >
                        <span class="badge badge-neutral mono">Suelo {{ ra.altitudSuelo }} m</span>
                      </div>
                      <dl class="ra-params">
                        <div class="ra-param">
                          <dt>Azimut</dt>
                          <dd>{{ ra.azimut }}°</dd>
                        </div>
                        <div class="ra-param">
                          <dt>Inclinación</dt>
                          <dd>{{ ra.inclinacion }}°</dd>
                        </div>
                        <div class="ra-param">
                          <dt>Rotación</dt>
                          <dd>{{ ra.rotacion }}°</dd>
                        </div>
                        <div class="ra-param">
                          <dt>Radio activ.</dt>
                          <dd>{{ ra.radioActivacionM }} m</dd>
                        </div>
                        <div class="ra-param">
                          <dt>Escala visual</dt>
                          <dd>{{ ra.escalaVisual }}×</dd>
                        </div>
                      </dl>
                    </article>
                  }
                </div>
              } @else {
                <p class="muted">Sin puntos de anclaje RA</p>
              }

              <h3>Paradas de transporte cercanas</h3>
              @if (f.paradasCercanas.length > 0) {
                <ol class="itinerary-timeline">
                  @for (p of f.paradasCercanas; track p.codigoTerminal) {
                    <li
                      class="timeline-step"
                      [class.is-active]="
                        p.estadoDisponib === 'disponible' || p.estadoDisponib === 'habilitada'
                      "
                    >
                      <span class="timeline-marker">{{ $index + 1 }}</span>
                      <div class="timeline-content">
                        <div class="actions-row">
                          <strong>{{ p.nombreDescriptivo }}</strong>
                          <span class="badge badge-neutral">{{ p.modalidadTransp }}</span>
                          <span
                            class="badge"
                            [class.badge-disponible]="
                              p.estadoDisponib === 'disponible' || p.estadoDisponib === 'habilitada'
                            "
                            [class.badge-mantenimiento]="
                              p.estadoDisponib === 'cierre total por mantenimiento'
                            "
                            [class.badge-neutral]="
                              p.estadoDisponib !== 'disponible' &&
                              p.estadoDisponib !== 'habilitada' &&
                              p.estadoDisponib !== 'cierre total por mantenimiento'
                            "
                          >
                            {{ p.estadoDisponib }}
                          </span>
                        </div>
                        <div class="muted mt-2">
                          Terminal <span class="mono">{{ p.codigoTerminal }}</span> — Distancia:
                          <span class="mono">{{ p.distanciaMetros }} m</span>
                        </div>
                      </div>
                    </li>
                  }
                </ol>
              } @else {
                <p class="muted">Sin paradas vinculadas</p>
              }
            </div>
          </div>

          <div class="dialog-actions">
            <button type="button" class="btn btn-primary" (click)="cerrar()">Listo</button>
          </div>
        </div>
      }
    </dialog>
  `,
})
export class HitoFichaDialogComponent {
  private readonly api = inject(ApiService);
  private readonly session = inject(SessionService);
  @ViewChild('fichaDialog') private dialogRef?: ElementRef<HTMLDialogElement>;

  readonly ficha = signal<HitoFichaIntegral | null>(null);

  abrir(estado: string, municipio: string, parroquia: string, nombreHito: string): void {
    this.api.consultarFichaHito(estado, municipio, parroquia, nombreHito).subscribe({
      next: (f) => {
        this.ficha.set(f);
        this.dialogRef?.nativeElement.showModal();
      },
      error: (err) => this.session.mostrarNotificacion('error', extraerMensajeError(err)),
    });
  }

  cerrar(): void {
    this.dialogRef?.nativeElement.close();
  }
}
