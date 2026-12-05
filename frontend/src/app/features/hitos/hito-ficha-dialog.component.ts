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
          <div class="actions-row" style="justify-content: space-between; margin-block-end: 0.75rem">
            <div>
              <h2 style="margin: 0">{{ f.nombreHito }}</h2>
              <div class="muted">{{ f.nombreParroquia }}, {{ f.nombreMunicipio }}, {{ f.nombreEstado }}</div>
            </div>
            <div class="chip-list">
              <span class="badge" [class.badge-disponible]="f.estadoOperativo === 'disponible'" [class.badge-restauracion]="f.estadoOperativo === 'en restauracion'" [class.badge-cerrado]="f.estadoOperativo === 'cerrado permanentemente'">
                {{ f.estadoOperativo }}
              </span>
              <span class="badge badge-neutral">{{ f.libreAcceso ? 'Libre acceso' : 'Acceso controlado' }}</span>
            </div>
          </div>

          <p class="mono">Coordenadas 3D: Lat {{ f.latitud }}, Lon {{ f.longitud }}, Altitud {{ f.altitudMsnm }} msnm</p>
          <p>{{ f.historia }}</p>

          <div class="chip-list" style="margin-block-end: 1rem">
            @for (cat of f.categorias; track cat) {
              <span class="badge badge-accent">{{ cat }}</span>
            }
          </div>

          <div class="two-col">
            <div>
              <h3>Horarios de visita</h3>
              <ul>
                @for (h of f.horariosVisita; track h) { <li>{{ h }}</li> } @empty { <li class="muted">Sin horarios registrados</li> }
              </ul>
              <h3>Cronograma de eventos</h3>
              <ul>
                @for (ev of f.cronogramaEventos; track ev) { <li>{{ ev }}</li> } @empty { <li class="muted">Sin eventos programados</li> }
              </ul>
            </div>
            <div>
              <h3>Rutas asociadas</h3>
              <ul>
                @for (r of f.rutasAsociadas; track r) { <li>{{ r }}</li> } @empty { <li class="muted">Sin rutas asociadas</li> }
              </ul>
              <h3>Anclajes RA ({{ f.cantidadAnclajesRa }})</h3>
              <ul>
                @for (ra of f.anclajesRa; track ra.codigoRecurso3d) {
                  <li><span class="mono">{{ ra.codigoRecurso3d }}</span> (radio {{ ra.radioActivacionM }} m, azimut {{ ra.azimut }}°)</li>
                } @empty { <li class="muted">Sin puntos de anclaje RA</li> }
              </ul>
              <h3>Paradas de transporte cercanas</h3>
              <ul>
                @for (p of f.paradasCercanas; track p.codigoTerminal) {
                  <li>{{ p.nombreDescriptivo }} ({{ p.modalidadTransp }}) — {{ p.distanciaMetros }} m</li>
                } @empty { <li class="muted">Sin paradas vinculadas</li> }
              </ul>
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
