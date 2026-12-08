import { CommonModule } from '@angular/common';
import { Component, OnInit, inject, signal } from '@angular/core';
import { ApiService } from '../../core/api.service';
import { ReportesGestionResponse, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-reportes-gestion',
  standalone: true,
  imports: [CommonModule],
  template: `
    <div class="page-head">
      <div>
        <h1>Reportes de Gestión y Auditoría Operativa</h1>
        <p class="muted">
          Indicadores consolidados de incidencias críticas, credenciales y rendimiento de experiencias (HU-39 a HU-42).
        </p>
      </div>
      <div class="actions-inline">
        <label style="display: flex; align-items: center; gap: 0.4rem; font-size: 0.9rem">
          <input
            type="checkbox"
            [checked]="soloCriticas()"
            (change)="alternarCriticas($any($event.target).checked)"
          />
          Solo incidencias críticas
        </label>
        <button type="button" class="btn btn-sm btn-ghost" (click)="cargar()" [disabled]="cargando()">
          Actualizar
        </button>
        @if (session.puedeMarcarVencidas()) {
          <button
            type="button"
            class="btn btn-sm btn-secondary"
            [disabled]="procesandoVencidas()"
            (click)="expirarVencidas()"
          >
            {{ procesandoVencidas() ? 'Procesando…' : 'Marcar pases vencidos (HU-42)' }}
          </button>
        }
      </div>
    </div>

    @if (error()) {
      <div class="alert alert-error" role="alert">{{ error() }}</div>
    }

    @if (cargando()) {
      <section class="card">
        <p class="muted">Generando reportes desde funciones PostgreSQL…</p>
      </section>
    } @else if (reportes(); as rep) {
      <div class="grid-2" style="margin-bottom: 1.5rem">
        <section class="card" aria-labelledby="rep-inc-estado">
          <h2 id="rep-inc-estado">Resumen de incidencias por estado (HU-39)</h2>
          <div class="table-wrap">
            <table>
              <thead>
                <tr>
                  <th scope="col">Estado</th>
                  <th scope="col">Total</th>
                  <th scope="col">Con validador</th>
                  <th scope="col">Prorrogadas</th>
                </tr>
              </thead>
              <tbody>
                @for (item of rep.resumenIncidencias; track item.estadoReporte) {
                  <tr>
                    <td>{{ item.estadoReporte }}</td>
                    <td><strong>{{ item.totalReportes }}</strong></td>
                    <td>{{ item.reportesConValidador }}</td>
                    <td>{{ item.reportesProrrogados }}</td>
                  </tr>
                }
              </tbody>
            </table>
          </div>
        </section>

        <section class="card" aria-labelledby="rep-cred-estado">
          <h2 id="rep-cred-estado">Resumen de credenciales por estado (HU-39 / HU-41)</h2>
          <div class="table-wrap">
            <table>
              <thead>
                <tr>
                  <th scope="col">Estado pase</th>
                  <th scope="col">Credenciales</th>
                  <th scope="col">Beneficiarios</th>
                  <th scope="col">Recaudado (Bs)</th>
                </tr>
              </thead>
              <tbody>
                @for (c of rep.resumenCredenciales; track c.estadoPase) {
                  <tr>
                    <td>{{ c.estadoPase }}</td>
                    <td><strong>{{ c.totalCredenciales }}</strong></td>
                    <td>{{ c.totalBeneficiarios }}</td>
                    <td>{{ c.montoTotalRecaudado | number: '1.2-2' }} Bs</td>
                  </tr>
                }
              </tbody>
            </table>
          </div>
        </section>
      </div>

      <section class="card" aria-labelledby="rep-inc-criticas" style="margin-bottom: 1.5rem">
        <h2 id="rep-inc-criticas">
          Incidencias activas / preliminares priorizadas (HU-40)
        </h2>
        @if (rep.incidenciasActivasCriticas.length === 0) {
          <p class="muted">No hay incidencias activas o preliminares con el filtro actual.</p>
        } @else {
          <div class="table-wrap">
            <table>
              <thead>
                <tr>
                  <th scope="col">Folio</th>
                  <th scope="col">Estado</th>
                  <th scope="col">Severidad</th>
                  <th scope="col">Ubicación</th>
                  <th scope="col">Detección</th>
                  <th scope="col">Resolución est.</th>
                  <th scope="col">Validador</th>
                  <th scope="col">Prórroga</th>
                </tr>
              </thead>
              <tbody>
                @for (inc of rep.incidenciasActivasCriticas; track inc.nroReporte) {
                  <tr>
                    <td>#{{ inc.nroReporte }}</td>
                    <td>{{ inc.estadoReporte }}</td>
                    <td>
                      <span
                        class="badge"
                        [class.badge-danger]="inc.nivelSeveridad === 'critico'"
                        [class.badge-neutral]="inc.nivelSeveridad !== 'critico'"
                      >
                        {{ inc.nivelSeveridad }}
                      </span>
                    </td>
                    <td>{{ inc.codigoViaAfectada ?? inc.nombreHitoAfectado ?? '—' }}</td>
                    <td>{{ inc.fechaHoraDeteccion }}</td>
                    <td>{{ inc.fechaEstResolucion }}</td>
                    <td>{{ inc.rifGubValidador ?? 'Sin asignar' }}</td>
                    <td>{{ inc.tieneProrroga ? 'Sí' : 'No' }}</td>
                  </tr>
                }
              </tbody>
            </table>
          </div>
        }
      </section>

      <section class="card" aria-labelledby="rep-exp-metricas">
        <h2 id="rep-exp-metricas">Métricas por experiencia promocional (HU-41)</h2>
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th scope="col">Experiencia</th>
                <th scope="col">Activación</th>
                <th scope="col">Cupo máx.</th>
                <th scope="col">Emitidos</th>
                <th scope="col">Canjeados</th>
                <th scope="col">Beneficiarios</th>
                <th scope="col">Ingresos (Bs)</th>
                <th scope="col">Eval. prom.</th>
              </tr>
            </thead>
            <tbody>
              @for (m of rep.metricasExperiencias; track m.tituloExperiencia + '|' + m.fechaActivacion) {
                <tr>
                  <td><strong>{{ m.tituloExperiencia }}</strong></td>
                  <td>{{ m.fechaActivacion }}</td>
                  <td>{{ m.cupoMaxGrupo }}</td>
                  <td>{{ m.pasesEmitidos }}</td>
                  <td>{{ m.pasesCanjeados }}</td>
                  <td>{{ m.beneficiariosTotales }}</td>
                  <td>{{ m.ingresosTotales | number: '1.2-2' }} Bs</td>
                  <td>{{ m.promedioEvaluacion | number: '1.2-2' }} / 5</td>
                </tr>
              }
            </tbody>
          </table>
        </div>
      </section>
    }
  `,
})
export class ReportesComponent implements OnInit {
  private readonly api = inject(ApiService);
  readonly session = inject(SessionService);

  readonly reportes = signal<ReportesGestionResponse | null>(null);
  readonly soloCriticas = signal(false);
  readonly cargando = signal(false);
  readonly procesandoVencidas = signal(false);
  readonly error = signal<string | null>(null);

  ngOnInit(): void {
    this.cargar();
  }

  alternarCriticas(valor: boolean): void {
    this.soloCriticas.set(valor);
    this.cargar();
  }

  cargar(): void {
    this.cargando.set(true);
    this.error.set(null);
    this.api.obtenerReportesGestion(this.soloCriticas()).subscribe({
      next: (data) => {
        this.reportes.set(data);
        this.cargando.set(false);
      },
      error: (err) => {
        this.error.set(extraerMensajeError(err));
        this.cargando.set(false);
      },
    });
  }

  expirarVencidas(): void {
    this.procesandoVencidas.set(true);
    this.api.expirarCredencialesVencidas().subscribe({
      next: (res) => {
        this.procesandoVencidas.set(false);
        this.session.mostrarNotificacion('info', res.mensaje);
        this.cargar();
      },
      error: (err) => {
        this.procesandoVencidas.set(false);
        this.error.set(extraerMensajeError(err));
      },
    });
  }
}
