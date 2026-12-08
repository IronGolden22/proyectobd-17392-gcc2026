import { CommonModule } from '@angular/common';
import { Component, OnInit, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import {
  EvaluacionResumen,
  EvaluacionesConsultaResponse,
  OpcionesEvaluacionResponse,
  extraerMensajeError,
} from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-evaluaciones',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="page-head">
      <div>
        <h1>Evaluaciones Verificadas y Moderación</h1>
        <p class="muted">
          Calificaciones de experiencias, seguridad percibida y moderación de reseñas (HU-35 a HU-38).
        </p>
      </div>
    </div>

    @if (error()) {
      <div class="alert alert-error" role="alert">{{ error() }}</div>
    }

    @if (consulta(); as res) {
      <section class="stats-grid" aria-label="Indicadores de evaluaciones" style="margin-bottom: 1.5rem">
        <article class="stat-card">
          <div class="stat-label">Reseñas registradas</div>
          <div class="stat-value">{{ res.totalEvaluaciones }}</div>
        </article>
        <article class="stat-card">
          <div class="stat-label">Promedio estrellas</div>
          <div class="stat-value">{{ res.promedioEstrellas | number: '1.2-2' }} / 5</div>
        </article>
        <article class="stat-card">
          <div class="stat-label">Índice seguridad promedio</div>
          <div class="stat-value">{{ res.promedioSeguridad | number: '1.2-2' }} / 5</div>
        </article>
      </section>
    }

    @if (session.puedeEvaluar()) {
      <section class="card" aria-labelledby="sec-registrar-eval" style="margin-bottom: 1.5rem">
        <h2 id="sec-registrar-eval">Registrar evaluación verificada (HU-35)</h2>
        <p class="muted">
          Requiere contar con un recorrido realizado, visita registrada o credencial válida vinculada al hito.
        </p>
        <form (ngSubmit)="registrar()" class="stack-form">
          @if (session.esAdminSistema()) {
            <div class="field">
              <label for="ev-cedula">Cédula / Pasaporte del visitante</label>
              <input
                id="ev-cedula"
                type="text"
                name="cedula"
                required
                [(ngModel)]="formCedula"
                placeholder="V-28451902"
              />
            </div>
          }

          <div class="form-row">
            <div class="field">
              <label for="ev-recorrido">Recorrido realizado (opcional si evalúas hito)</label>
              <select id="ev-recorrido" name="recorrido" [(ngModel)]="formRecorrido">
                <option value="">Ninguno / Evaluar por hito</option>
                @for (rec of opciones()?.recorridos ?? []; track rec.fechaHoraInicio) {
                  <option [value]="rec.fechaHoraInicio">
                    {{ rec.nombreRuta }} ({{ rec.nombreMunicipioOrigen }}, {{ rec.fechaHoraInicio }})
                  </option>
                }
              </select>
            </div>

            <div class="field">
              <label for="ev-hito">Hito turístico (opcional si evalúas recorrido)</label>
              <select id="ev-hito" name="hito" [(ngModel)]="formHitoIdx">
                <option value="">Ninguno</option>
                @for (h of opciones()?.hitos ?? []; track h.nombreEstado + '|' + h.nombreHito; let i = $index) {
                  <option [value]="i">
                    {{ h.nombreHito }} · {{ h.nombreParroquia }}, {{ h.nombreEstado }}
                  </option>
                }
              </select>
            </div>
          </div>

          <div class="form-row">
            <div class="field">
              <label for="ev-estrellas">Calificación (1 a 5 estrellas)</label>
              <select id="ev-estrellas" name="estrellas" [(ngModel)]="formEstrellas">
                <option [ngValue]="5">5 - Excelente</option>
                <option [ngValue]="4">4 - Muy bueno</option>
                <option [ngValue]="3">3 - Aceptable</option>
                <option [ngValue]="2">2 - Regular</option>
                <option [ngValue]="1">1 - Deficiente</option>
              </select>
            </div>

            <div class="field">
              <label for="ev-seguridad">Índice de seguridad (1 a 5)</label>
              <select id="ev-seguridad" name="seguridad" [(ngModel)]="formSeguridad">
                <option [ngValue]="5">5 - Muy seguro</option>
                <option [ngValue]="4">4 - Seguro</option>
                <option [ngValue]="3">3 - Moderado</option>
                <option [ngValue]="2">2 - Precaución</option>
                <option [ngValue]="1">1 - Inseguro</option>
              </select>
            </div>
          </div>

          <div class="field">
            <label for="ev-opinion">Opinión detallada</label>
            <textarea
              id="ev-opinion"
              name="opinion"
              rows="3"
              required
              [(ngModel)]="formOpinion"
              placeholder="Comparte tu experiencia sobre accesibilidad, señalización y atención..."
            ></textarea>
          </div>

          <button type="submit" class="btn btn-primary" [disabled]="enviando()">
            {{ enviando() ? 'Registrando…' : 'Publicar evaluación verificada' }}
          </button>
        </form>
      </section>
    }

    <section class="card" aria-labelledby="sec-listado-eval">
      <div class="card-head">
        <h2 id="sec-listado-eval">Historial de evaluaciones (HU-36)</h2>
        <div class="actions-inline">
          @if (session.puedeModerarEvaluaciones()) {
            <input
              type="text"
              aria-label="Motivo de moderación"
              [(ngModel)]="motivoModeracion"
              placeholder="Motivo de moderación (opcional)"
            />
          }
          <button type="button" class="btn btn-sm btn-ghost" (click)="cargar()" [disabled]="cargando()">
            Recargar
          </button>
        </div>
      </div>

      @if (cargando()) {
        <p class="muted">Cargando evaluaciones…</p>
      } @else if (!consulta()?.evaluaciones?.length) {
        <p class="muted">No hay evaluaciones registradas aún.</p>
      } @else {
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th scope="col">Código</th>
                <th scope="col">Visitante</th>
                <th scope="col">Objetivo</th>
                <th scope="col">Estrellas</th>
                <th scope="col">Seguridad</th>
                <th scope="col">Opinión</th>
                <th scope="col">Fecha</th>
                @if (session.puedeModerarEvaluaciones()) {
                  <th scope="col">Moderación (HU-37)</th>
                }
              </tr>
            </thead>
            <tbody>
              @for (ev of consulta()!.evaluaciones; track ev.codigoResena) {
                <tr>
                  <td><code>{{ ev.codigoResena }}</code></td>
                  <td>{{ ev.cedulaPasaporte }}</td>
                  <td>
                    @if (ev.nombreHito) {
                      {{ ev.nombreHito }} ({{ ev.nombreEstadoHito }})
                    } @else if (ev.fechaHoraInicioRec) {
                      Recorrido {{ ev.fechaHoraInicioRec }}
                    }
                  </td>
                  <td>{{ ev.califEstrellas }} / 5</td>
                  <td>{{ ev.indiceSeguridad }} / 5</td>
                  <td>
                    @if (ev.ocultaPorModeracion) {
                      <span class="badge badge-danger" style="margin-right: 0.35rem">Oculta</span>
                    }
                    {{ ev.opinionDetallada }}
                  </td>
                  <td>{{ ev.fechaEmision }}</td>
                  @if (session.puedeModerarEvaluaciones()) {
                    <td>
                      <div class="actions-inline">
                        @if (!ev.ocultaPorModeracion) {
                          <button
                            type="button"
                            class="btn btn-sm btn-secondary"
                            [disabled]="moderando()"
                            (click)="moderar(ev, 'ocultar')"
                          >
                            Ocultar
                          </button>
                        } @else {
                          <button
                            type="button"
                            class="btn btn-sm btn-secondary"
                            [disabled]="moderando()"
                            (click)="moderar(ev, 'restaurar')"
                          >
                            Restaurar
                          </button>
                        }
                        <button
                          type="button"
                          class="btn btn-sm btn-danger"
                          [disabled]="moderando()"
                          (click)="moderar(ev, 'eliminar')"
                        >
                          Eliminar
                        </button>
                      </div>
                    </td>
                  }
                </tr>
              }
            </tbody>
          </table>
        </div>
      }
    </section>
  `,
})
export class EvaluacionesComponent implements OnInit {
  private readonly api = inject(ApiService);
  readonly session = inject(SessionService);

  readonly consulta = signal<EvaluacionesConsultaResponse | null>(null);
  readonly opciones = signal<OpcionesEvaluacionResponse | null>(null);
  readonly cargando = signal(false);
  readonly enviando = signal(false);
  readonly moderando = signal(false);
  readonly error = signal<string | null>(null);

  formCedula = '';
  formRecorrido = '';
  formHitoIdx = '';
  formEstrellas = 5;
  formSeguridad = 5;
  formOpinion = '';
  motivoModeracion = '';

  ngOnInit(): void {
    this.cargar();
  }

  cargar(): void {
    this.cargando.set(true);
    this.error.set(null);
    this.api.listarEvaluaciones().subscribe({
      next: (data) => {
        this.consulta.set(data);
        this.cargando.set(false);
      },
      error: (err) => {
        this.error.set(extraerMensajeError(err));
        this.cargando.set(false);
      },
    });

    if (this.session.puedeEvaluar()) {
      this.api.listarOpcionesEvaluacion().subscribe({
        next: (ops) => this.opciones.set(ops),
        error: () => {},
      });
    }
  }

  registrar(): void {
    if (!this.formOpinion.trim()) {
      this.error.set('Escribe tu opinión detallada.');
      return;
    }
    const hito =
      this.formHitoIdx !== '' ? this.opciones()?.hitos[Number(this.formHitoIdx)] : undefined;
    if (!this.formRecorrido && !hito) {
      this.error.set('Selecciona al menos un recorrido realizado o un hito turístico.');
      return;
    }

    this.enviando.set(true);
    this.error.set(null);

    this.api
      .registrarEvaluacion({
        cedulaPasaporte: this.session.esAdminSistema() ? this.formCedula.trim() : null,
        califEstrellas: Number(this.formEstrellas),
        indiceSeguridad: Number(this.formSeguridad),
        opinionDetallada: this.formOpinion.trim(),
        fechaHoraInicioRec: this.formRecorrido || null,
        nombreEstadoHito: hito?.nombreEstado ?? null,
        nombreMunicipioHito: hito?.nombreMunicipio ?? null,
        nombreParroquiaHito: hito?.nombreParroquia ?? null,
        nombreHito: hito?.nombreHito ?? null,
      })
      .subscribe({
        next: (res) => {
          this.enviando.set(false);
          this.formOpinion = '';
          this.session.mostrarNotificacion('success', res.mensaje);
          this.cargar();
        },
        error: (err) => {
          this.enviando.set(false);
          this.error.set(extraerMensajeError(err));
        },
      });
  }

  moderar(ev: EvaluacionResumen, accion: 'ocultar' | 'restaurar' | 'eliminar'): void {
    if (accion === 'eliminar' && !window.confirm(`¿Eliminar permanentemente la reseña ${ev.codigoResena}?`)) {
      return;
    }
    this.moderando.set(true);
    this.error.set(null);
    this.api
      .moderarEvaluacion(ev.codigoResena, {
        accion,
        motivo: this.motivoModeracion.trim() || null,
      })
      .subscribe({
        next: (res) => {
          this.moderando.set(false);
          this.session.mostrarNotificacion('info', res.mensaje);
          this.cargar();
        },
        error: (err) => {
          this.moderando.set(false);
          this.error.set(extraerMensajeError(err));
        },
      });
  }
}
