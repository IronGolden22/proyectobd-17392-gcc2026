import { Component, ElementRef, ViewChild, inject, output, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import { HitoFichaIntegral, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-hito-estado-dialog',
  imports: [FormsModule],
  template: `
    <dialog #estadoDialog aria-labelledby="estado-hito-title">
      <div class="dialog-header">
        <h1 id="estado-hito-title">Estado Operativo y Agenda Cultural (HU-10 / HU-14)</h1>
        <button type="button" class="btn btn-sm" (click)="cerrar()">Cerrar</button>
      </div>
      @if (ficha(); as f) {
        <div class="dialog-body">
          <div class="dialog-meta-strip">
            <div>
              <strong>{{ f.nombreHito }}</strong>
              <div class="muted">
                {{ f.nombreParroquia }}, {{ f.nombreMunicipio }}, {{ f.nombreEstado }}
              </div>
            </div>
            <span
              class="badge"
              [class.badge-disponible]="f.estadoOperativo === 'disponible'"
              [class.badge-restauracion]="f.estadoOperativo === 'en restauracion'"
              [class.badge-clausurado]="f.estadoOperativo === 'clausurado temporalmente'"
              [class.badge-cerrado]="f.estadoOperativo === 'cerrado permanentemente'"
            >
              {{ f.estadoOperativo }}
            </span>
          </div>

          @if (f.estadoOperativo === 'cerrado permanentemente') {
            <div class="alert alert-error" role="alert">
              <strong>Regla HU-10:</strong> Este hito está en estado
              <em>cerrado permanentemente</em>. PostgreSQL bloqueará cualquier intento de
              reapertura.
            </div>
          }

          <form (submit)="guardar($event)">
            <fieldset>
              <legend>Estado operativo</legend>
              <div class="choice-group">
                @for (op of estadosOperativos; track op) {
                  <label class="choice-item">
                    <input
                      type="radio"
                      name="nuevoEstadoHito"
                      [value]="op"
                      [(ngModel)]="nuevoEstado"
                    />
                    <span>{{ op }}</span>
                  </label>
                }
              </div>
            </fieldset>

            @if (
              nuevoEstado === 'cerrado permanentemente' &&
              f.estadoOperativo !== 'cerrado permanentemente'
            ) {
              <div class="alert alert-error" role="alert">
                <label class="choice-item">
                  <input type="checkbox" name="confirmarCierre" [(ngModel)]="confirmarCierre" />
                  <span>Confirmo que el cierre permanente es irreversible (HU-10).</span>
                </label>
              </div>
            }

            <div class="field">
              <label for="eh-evento">Añadir evento al cronograma cultural (opcional)</label>
              <input
                id="eh-evento"
                name="nuevoEvento"
                type="text"
                [(ngModel)]="nuevoEvento"
                placeholder="Ej. Recorrido nocturno patrimonial: Viernes 19:00"
              />
            </div>

            <div class="field">
              <label for="eh-horarios"
                >Actualizar horarios de visita (uno por línea, opcional)</label
              >
              <span id="eh-hor-hint" class="hint"
                >Si se modifica, reemplaza la lista actual de horarios. Si el hito no es de libre
                acceso y queda disponible, requiere al menos un horario (HU-14).</span
              >
              <textarea
                id="eh-horarios"
                name="horariosTexto"
                aria-describedby="eh-hor-hint"
                [(ngModel)]="horariosTexto"
              ></textarea>
            </div>

            @if (errorMsg()) {
              <div class="alert alert-error" role="alert">{{ errorMsg() }}</div>
            }

            <div class="dialog-actions">
              <button type="button" class="btn" autofocus (click)="cerrar()">Cancelar</button>
              <button type="submit" class="btn btn-primary" [disabled]="guardando()">
                @if (guardando()) {
                  <span class="spinner" aria-hidden="true"></span>
                }
                <span>{{ guardando() ? 'Guardando…' : 'Actualizar estado y agenda' }}</span>
              </button>
            </div>
          </form>
        </div>
      }
    </dialog>
  `,
})
export class HitoEstadoDialogComponent {
  private readonly api = inject(ApiService);
  private readonly session = inject(SessionService);

  readonly actualizado = output<HitoFichaIntegral>();
  @ViewChild('estadoDialog') private dialogRef?: ElementRef<HTMLDialogElement>;

  readonly estadosOperativos = [
    'disponible',
    'en restauracion',
    'clausurado temporalmente',
    'cerrado permanentemente',
  ];

  readonly ficha = signal<HitoFichaIntegral | null>(null);
  readonly guardando = signal(false);
  readonly errorMsg = signal<string | null>(null);

  nuevoEstado = 'disponible';
  nuevoEvento = '';
  horariosTexto = '';
  confirmarCierre = false;

  abrir(estado: string, municipio: string, parroquia: string, nombreHito: string): void {
    this.errorMsg.set(null);
    this.nuevoEvento = '';
    this.confirmarCierre = false;
    this.api.consultarFichaHito(estado, municipio, parroquia, nombreHito).subscribe({
      next: (f) => {
        this.ficha.set(f);
        this.nuevoEstado = f.estadoOperativo;
        this.horariosTexto = f.horariosVisita.join('\n');
        this.dialogRef?.nativeElement.showModal();
      },
      error: (err) => this.session.mostrarNotificacion('error', extraerMensajeError(err)),
    });
  }

  cerrar(): void {
    this.dialogRef?.nativeElement.close();
  }

  guardar(ev: Event): void {
    ev.preventDefault();
    const f = this.ficha();
    if (!f) return;

    if (
      this.nuevoEstado === 'cerrado permanentemente' &&
      f.estadoOperativo !== 'cerrado permanentemente' &&
      !this.confirmarCierre
    ) {
      this.errorMsg.set(
        'Debes marcar la casilla de confirmación para aplicar un cierre permanente irreversible.',
      );
      return;
    }

    const horarios = this.horariosTexto
      .split('\n')
      .map((s) => s.trim())
      .filter(Boolean);

    this.guardando.set(true);
    this.errorMsg.set(null);

    this.api
      .actualizarEstadoHito({
        nombreEstado: f.nombreEstado,
        nombreMunicipio: f.nombreMunicipio,
        nombreParroquia: f.nombreParroquia,
        nombreHito: f.nombreHito,
        nuevoEstado: this.nuevoEstado,
        nuevoEvento: this.nuevoEvento.trim() || null,
        nuevosHorarios: horarios,
      })
      .subscribe({
        next: (updated) => {
          this.guardando.set(false);
          this.cerrar();
          this.actualizado.emit(updated);
          this.session.mostrarNotificacion(
            'success',
            `Estado operativo de "${updated.nombreHito}" actualizado a ${updated.estadoOperativo}.`,
          );
        },
        error: (err) => {
          this.guardando.set(false);
          this.errorMsg.set(extraerMensajeError(err));
        },
      });
  }
}
