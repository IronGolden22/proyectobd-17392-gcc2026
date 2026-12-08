import { Component, OnInit, inject, output, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import {
  Comercio,
  CuentaResumen,
  EntePublico,
  Guia,
  RutaAsignada,
  RutaCatalogo,
  VisitantePerfil,
  extraerMensajeError,
} from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-mi-perfil-panel',
  imports: [FormsModule],
  template: `
    @if (error()) {
      <div class="alert alert-error" role="alert">{{ error() }}</div>
    }

    @if (visitante(); as v) {
      <div class="panel-header">
        <div>
          <h2>Mi Perfil de Visitante (HU-01, HU-02, HU-08)</h2>
          <p class="muted">
            Documento <span class="mono">{{ v.cedulaPasaporte }}</span> · Estado:
            <span class="badge badge-activa">{{ v.estadoCuenta }}</span>
          </p>
        </div>
        <button type="button" class="btn btn-primary" (click)="abrirContactoVisitante(v)">
          Actualizar contacto / clave (HU-08)
        </button>
      </div>

      <dl class="meta-grid">
        <div class="meta-item">
          <dt>Nombre completo</dt>
          <dd>{{ v.nombres }} {{ v.apellidos }}</dd>
        </div>
        <div class="meta-item">
          <dt>País / Idioma nativo</dt>
          <dd>{{ v.paisOrigen }} · {{ v.idiomaNativo }}</dd>
        </div>
        <div class="meta-item">
          <dt>Grupo sanguíneo</dt>
          <dd>{{ v.grupoSanguineo }}</dd>
        </div>
        <div class="meta-item">
          <dt>Correo</dt>
          <dd>{{ v.correoContacto || 'No indicado' }}</dd>
        </div>
        <div class="meta-item">
          <dt>Teléfono contacto</dt>
          <dd>{{ v.telefonoContacto || 'No indicado' }}</dd>
        </div>
        <div class="meta-item">
          <dt>Teléfono emergencia</dt>
          <dd>{{ v.telefonoEmergencia }}</dd>
        </div>
      </dl>

      <section class="sub-panel mt-4" aria-labelledby="mi-acc-title">
        <h3 id="mi-acc-title">Requerimientos de Accesibilidad (HU-02)</h3>
        <fieldset>
          <legend>Selecciona tus necesidades físicas o sensoriales</legend>
          <div class="choice-group">
            @for (op of opcionesAcc; track op) {
              <label class="choice-item">
                <input
                  type="checkbox"
                  [checked]="accSeleccionadas().includes(op)"
                  (change)="toggleAcc(op)"
                />
                <span>{{ op }}</span>
              </label>
            }
          </div>
          <div class="actions-row mt-3">
            <input
              type="text"
              class="input-inline"
              name="nuevaAcc"
              [(ngModel)]="nuevaAcc"
              placeholder="Otro requerimiento…"
              aria-label="Otro requerimiento de accesibilidad"
            />
            <button type="button" class="btn btn-sm" (click)="agregarCustomAcc()">Añadir</button>
          </div>
          @if (accSeleccionadas().length > 0) {
            <div class="chip-list mt-3">
              @for (item of accSeleccionadas(); track item) {
                <span class="badge badge-accent">
                  {{ item }}
                  <button
                    type="button"
                    class="chip-remove"
                    [attr.aria-label]="'Quitar ' + item"
                    (click)="toggleAcc(item)"
                  >
                    ×
                  </button>
                </span>
              }
            </div>
          }
        </fieldset>
        <div class="form-actions">
          <button
            type="button"
            class="btn btn-primary"
            [disabled]="guardando()"
            (click)="guardarAccesibilidad()"
          >
            {{ guardando() ? 'Guardando…' : 'Guardar accesibilidad (HU-02)' }}
          </button>
        </div>
      </section>
    } @else if (guia(); as g) {
      <div class="panel-header">
        <div>
          <h2>Mi Perfil de Guía Turístico (HU-03, HU-04, HU-08)</h2>
          <p class="muted">
            <span class="mono">{{ g.nroRtn }} / {{ g.codLicencia }}</span> · {{ g.acreditacionOficial }}
          </p>
        </div>
        <button type="button" class="btn btn-primary" (click)="abrirContactoGuia(g)">
          Actualizar contacto / clave (HU-08)
        </button>
      </div>

      <dl class="meta-grid">
        <div class="meta-item">
          <dt>Nombre</dt>
          <dd>{{ g.nombres }} {{ g.apellidos }}</dd>
        </div>
        <div class="meta-item">
          <dt>Tarifa / Trayectoria</dt>
          <dd>Bs. {{ g.tarifaHoraria }}/h · {{ g.anosTrayectoria }} años</dd>
        </div>
        <div class="meta-item">
          <dt>Zona asignada</dt>
          <dd>{{ g.nombreMunicipioZona }}, {{ g.nombreEstadoZona }}</dd>
        </div>
        <div class="meta-item">
          <dt>Correo / Teléfono</dt>
          <dd>{{ g.correoContacto || '—' }} · {{ g.telefonoContacto || '—' }}</dd>
        </div>
      </dl>

      <div class="two-col mt-4">
        <section class="sub-panel" aria-labelledby="mg-param-title">
          <h3 id="mg-param-title">Parametrización de Zona e Idiomas (HU-04)</h3>
          <form (submit)="guardarParamGuia($event)">
            <div class="form-grid">
              <div class="field">
                <label for="mg-est">Estado de zona</label>
                <select
                  id="mg-est"
                  name="gEstado"
                  [(ngModel)]="gEstado"
                  (ngModelChange)="cargarMunicipiosGuia($event)"
                  required
                >
                  @for (e of estados(); track e) {
                    <option [value]="e">{{ e }}</option>
                  }
                </select>
              </div>
              <div class="field">
                <label for="mg-mun">Municipio de zona</label>
                <select id="mg-mun" name="gMunicipio" [(ngModel)]="gMunicipio" required>
                  @for (m of municipiosGuia(); track m) {
                    <option [value]="m">{{ m }}</option>
                  }
                </select>
              </div>
              <div class="field form-span-all">
                <label for="mg-idio">Idiomas dominados (separados por coma)</label>
                <input id="mg-idio" name="gIdiomas" type="text" [(ngModel)]="gIdiomas" required />
              </div>
              <div class="field form-span-all">
                <label for="mg-esp">Especialidades (separadas por coma)</label>
                <input id="mg-esp" name="gEsp" type="text" [(ngModel)]="gEspecialidades" />
              </div>
            </div>
            <div class="form-actions">
              <button type="submit" class="btn btn-primary" [disabled]="guardando()">
                {{ guardando() ? 'Guardando…' : 'Guardar idiomas y zona (HU-04)' }}
              </button>
            </div>
          </form>
        </section>

        <section class="sub-panel" aria-labelledby="mg-rutas-title">
          <h3 id="mg-rutas-title">Rutas Acompañadas (HU-03 / RM-13)</h3>
          <p class="muted">
            El sistema exige al menos una ruta asignada (<span class="mono">RM-13</span>).
          </p>
          <ul class="detail-list mt-3">
            @for (
              r of g.rutasAsignadas;
              track r.estadoOrigen + r.municipioOrigen + r.nombreRuta
            ) {
              <li class="actions-row">
                <span
                  ><strong>{{ r.nombreRuta }}</strong> ({{ r.municipioOrigen }},
                  {{ r.estadoOrigen }})</span
                >
                <button type="button" class="btn btn-sm btn-danger" (click)="quitarRutaGuia(g, r)">
                  Quitar
                </button>
              </li>
            }
          </ul>

          <div class="actions-row mt-3">
            <select
              class="select-inline"
              name="rutaAgregar"
              aria-label="Seleccionar ruta para asignar"
              [(ngModel)]="rutaAgregarKey"
            >
              <option value="">Asignar nueva ruta…</option>
              @for (
                rc of rutasCatalogo();
                track rc.estadoOrigen + '|' + rc.municipioOrigen + '|' + rc.nombreRuta
              ) {
                <option [value]="rc.estadoOrigen + '|' + rc.municipioOrigen + '|' + rc.nombreRuta">
                  {{ rc.nombreRuta }} ({{ rc.municipioOrigen }}, {{ rc.estadoOrigen }})
                </option>
              }
            </select>
            <button type="button" class="btn btn-sm" (click)="agregarRutaGuia(g)">
              Asignar ruta
            </button>
          </div>
        </section>
      </div>
    } @else if (comercio(); as c) {
      <div class="panel-header">
        <div>
          <h2>Mi Comercio Aliado (HU-05, HU-08)</h2>
          <p class="muted">
            RIF <span class="mono">{{ c.rif }}</span> · Estado:
            <span class="badge badge-activa">{{ c.estadoCuenta }}</span>
          </p>
        </div>
        <button type="button" class="btn btn-primary" (click)="abrirContactoComercio(c)">
          Actualizar contacto / clave (HU-08)
        </button>
      </div>

      <dl class="meta-grid">
        <div class="meta-item">
          <dt>Razón Social</dt>
          <dd>{{ c.razonSocial }}</dd>
        </div>
        <div class="meta-item">
          <dt>Categoría Comercial</dt>
          <dd>{{ c.categoriaComercial }}</dd>
        </div>
        <div class="meta-item">
          <dt>Aforo Máximo / Permiso Sanitario</dt>
          <dd>{{ c.aforoMax }} personas · {{ c.permisoSanitario }}</dd>
        </div>
        <div class="meta-item">
          <dt>Horario Comercial</dt>
          <dd>{{ c.horarioComercial }}</dd>
        </div>
        <div class="meta-item">
          <dt>Experiencias Promocionales</dt>
          <dd>{{ c.cantidadExperiencias }}</dd>
        </div>
        <div class="meta-item">
          <dt>Contacto</dt>
          <dd>{{ c.correoContacto || '—' }} · {{ c.telefonoContacto || '—' }}</dd>
        </div>
      </dl>
    } @else if (ente(); as e) {
      <div class="panel-header">
        <div>
          <h2>Mi Ente Público (HU-06, HU-08)</h2>
          <p class="muted">
            RIF Gubernamental <span class="mono">{{ e.rifGubernamental }}</span> · Estado:
            <span class="badge badge-activa">{{ e.estadoCuenta }}</span>
          </p>
        </div>
        <button type="button" class="btn btn-primary" (click)="abrirContactoEnte(e)">
          Actualizar contacto / clave (HU-08)
        </button>
      </div>

      <dl class="meta-grid">
        <div class="meta-item">
          <dt>Denominación Oficial</dt>
          <dd>{{ e.denominacionOficial }}</dd>
        </div>
        <div class="meta-item">
          <dt>Nivel de Competencia</dt>
          <dd>{{ e.nivelCompetencia }}</dd>
        </div>
        <div class="meta-item">
          <dt>Funcionario Enlace</dt>
          <dd>{{ e.funcionarioEnlace }}</dd>
        </div>
        <div class="meta-item">
          <dt>Decreto de Adscripción</dt>
          <dd>{{ e.decretoAdscripcion }}</dd>
        </div>
        <div class="meta-item">
          <dt>Contacto</dt>
          <dd>{{ e.correoContacto || '—' }} · {{ e.telefonoContacto || '—' }}</dd>
        </div>
      </dl>
    }
  `,
})
export class MiPerfilPanelComponent implements OnInit {
  private readonly api = inject(ApiService);
  readonly session = inject(SessionService);

  readonly editarContacto = output<CuentaResumen>();

  readonly visitante = signal<VisitantePerfil | null>(null);
  readonly guia = signal<Guia | null>(null);
  readonly comercio = signal<Comercio | null>(null);
  readonly ente = signal<EntePublico | null>(null);

  readonly estados = signal<string[]>([]);
  readonly municipiosGuia = signal<string[]>([]);
  readonly rutasCatalogo = signal<RutaCatalogo[]>([]);
  readonly accSeleccionadas = signal<string[]>([]);
  readonly guardando = signal(false);
  readonly error = signal<string | null>(null);

  readonly opcionesAcc = [
    'Silla de ruedas',
    'Rampas de acceso continuo',
    'Audio guía descriptiva',
    'Asistencia visual',
    'Intérprete lengua de señas',
  ];

  nuevaAcc = '';
  gEstado = '';
  gMunicipio = '';
  gIdiomas = '';
  gEspecialidades = '';
  rutaAgregarKey = '';

  ngOnInit(): void {
    this.cargar();
  }

  cargar(): void {
    const user = this.session.usuario();
    if (!user) return;
    this.error.set(null);

    if (user.tipoActor === 'VISITANTE') {
      this.api.obtenerPerfilVisitante(user.identificador).subscribe({
        next: (p) => {
          this.visitante.set(p);
          this.accSeleccionadas.set([...p.requerimientosAcc]);
        },
        error: (err) => this.error.set(extraerMensajeError(err)),
      });
    } else if (user.tipoActor === 'GUIA_TURISTICO' && user.codLicencia) {
      this.api.listarEstados().subscribe((e) => this.estados.set(e));
      this.api.listarRutasCatalogo().subscribe((r) => this.rutasCatalogo.set(r));
      this.api.obtenerGuia(user.identificador, user.codLicencia).subscribe({
        next: (g) => {
          this.guia.set(g);
          this.gEstado = g.nombreEstadoZona;
          this.gMunicipio = g.nombreMunicipioZona;
          this.gIdiomas = g.idiomasDominados.join(', ');
          this.gEspecialidades = g.especialidades.join(', ');
          this.api.listarMunicipios(g.nombreEstadoZona).subscribe((m) => this.municipiosGuia.set(m));
        },
        error: (err) => this.error.set(extraerMensajeError(err)),
      });
    } else if (user.tipoActor === 'COMERCIO_ALIADO') {
      this.api.obtenerComercio(user.identificador).subscribe({
        next: (c) => this.comercio.set(c),
        error: (err) => this.error.set(extraerMensajeError(err)),
      });
    } else if (user.tipoActor === 'ENTE_PUBLICO') {
      this.api.obtenerEnte(user.identificador).subscribe({
        next: (e) => this.ente.set(e),
        error: (err) => this.error.set(extraerMensajeError(err)),
      });
    }
  }

  toggleAcc(item: string): void {
    this.accSeleccionadas.update((l) =>
      l.includes(item) ? l.filter((x) => x !== item) : [...l, item],
    );
  }

  agregarCustomAcc(): void {
    const t = this.nuevaAcc.trim();
    if (t && !this.accSeleccionadas().includes(t)) {
      this.accSeleccionadas.update((l) => [...l, t]);
    }
    this.nuevaAcc = '';
  }

  guardarAccesibilidad(): void {
    const v = this.visitante();
    if (!v) return;
    this.guardando.set(true);
    this.error.set(null);
    this.api.actualizarAccesibilidadVisitante(v.cedulaPasaporte, this.accSeleccionadas()).subscribe({
      next: (updated) => {
        this.guardando.set(false);
        this.visitante.set(updated);
        this.session.mostrarNotificacion('success', 'Accesibilidad actualizada correctamente.');
      },
      error: (err) => {
        this.guardando.set(false);
        this.error.set(extraerMensajeError(err));
      },
    });
  }

  cargarMunicipiosGuia(estado: string): void {
    this.gMunicipio = '';
    this.api.listarMunicipios(estado).subscribe((m) => this.municipiosGuia.set(m));
  }

  guardarParamGuia(ev: Event): void {
    ev.preventDefault();
    const g = this.guia();
    if (!g) return;
    const idiomas = this.gIdiomas
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean);
    const especialidades = this.gEspecialidades
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean);

    this.guardando.set(true);
    this.error.set(null);
    this.api
      .parametrizarGuia(g.nroRtn, g.codLicencia, {
        nombreEstadoZona: this.gEstado,
        nombreMunicipioZona: this.gMunicipio,
        idiomas,
        especialidades,
      })
      .subscribe({
        next: (updated) => {
          this.guardando.set(false);
          this.guia.set(updated);
          this.session.mostrarNotificacion('success', 'Idiomas y zona actualizados (HU-04).');
        },
        error: (err) => {
          this.guardando.set(false);
          this.error.set(extraerMensajeError(err));
        },
      });
  }

  agregarRutaGuia(g: Guia): void {
    const parts = this.rutaAgregarKey.split('|');
    if (parts.length !== 3) return;
    this.error.set(null);
    this.api
      .asignarRutaGuia(g.nroRtn, g.codLicencia, {
        estadoOrigen: parts[0],
        municipioOrigen: parts[1],
        nombreRuta: parts[2],
      })
      .subscribe({
        next: (updated) => {
          this.guia.set(updated);
          this.rutaAgregarKey = '';
          this.session.mostrarNotificacion('success', 'Ruta asignada al guía.');
        },
        error: (err) => this.error.set(extraerMensajeError(err)),
      });
  }

  quitarRutaGuia(g: Guia, ruta: RutaAsignada): void {
    this.error.set(null);
    this.api.removerRutaGuia(g.nroRtn, g.codLicencia, ruta).subscribe({
      next: (updated) => {
        this.guia.set(updated);
        this.session.mostrarNotificacion('info', 'Ruta removida.');
      },
      error: (err) => this.error.set(extraerMensajeError(err)),
    });
  }

  abrirContactoVisitante(v: VisitantePerfil): void {
    this.editarContacto.emit({
      tipoActor: 'VISITANTE',
      identificador: v.cedulaPasaporte,
      codLicencia: null,
      nombreMostrar: `${v.nombres} ${v.apellidos}`,
      detalleSecundario: `${v.paisOrigen} · ${v.grupoSanguineo}`,
      correoContacto: v.correoContacto,
      telefonoContacto: v.telefonoContacto,
      telefonoEmergencia: v.telefonoEmergencia,
      estadoCuenta: v.estadoCuenta,
    });
  }

  abrirContactoGuia(g: Guia): void {
    this.editarContacto.emit({
      tipoActor: 'GUIA_TURISTICO',
      identificador: g.nroRtn,
      codLicencia: g.codLicencia,
      nombreMostrar: `${g.nombres} ${g.apellidos}`,
      detalleSecundario: `${g.nombreMunicipioZona}, ${g.nombreEstadoZona}`,
      correoContacto: g.correoContacto,
      telefonoContacto: g.telefonoContacto,
      telefonoEmergencia: g.telefonoEmergencia,
      estadoCuenta: g.estadoCuenta,
    });
  }

  abrirContactoComercio(c: Comercio): void {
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

  abrirContactoEnte(e: EntePublico): void {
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
