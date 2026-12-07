import { Component, OnInit, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/api.service';
import {
  actualizarCampoAlSalir,
  limpiarErrorAlEscribir,
  sincronizarValidacionFormulario,
} from '../../core/form-validation.util';
import { Guia, RutaCatalogo, extraerMensajeError } from '../../core/models';
import { SessionService } from '../../core/session.service';

@Component({
  selector: 'app-guia-registro-form',
  imports: [FormsModule],
  template: `
    <form (submit)="onSubmit($event)" novalidate>
      <div class="form-grid">
        <div class="field">
          <label for="guia-rtn">Nro. RTN <span aria-hidden="true">*</span></label>
          <input
            id="guia-rtn"
            name="nroRtn"
            type="text"
            required
            autocorrect="off"
            autocapitalize="none"
            spellcheck="false"
            data-error="guia-rtn-err"
            [(ngModel)]="nroRtn"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="guia-rtn-err" class="error-msg">Campo obligatorio.</div>
        </div>

        <div class="field">
          <label for="guia-lic">Código de Licencia <span aria-hidden="true">*</span></label>
          <input
            id="guia-lic"
            name="codLicencia"
            type="text"
            required
            autocorrect="off"
            autocapitalize="none"
            spellcheck="false"
            data-error="guia-lic-err"
            [(ngModel)]="codLicencia"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="guia-lic-err" class="error-msg">Campo obligatorio.</div>
        </div>

        <div class="field">
          <label for="guia-pass">Contraseña <span aria-hidden="true">*</span></label>
          <input
            id="guia-pass"
            name="contrasena"
            type="password"
            required
            minlength="8"
            autocomplete="new-password"
            data-error="guia-pass-err"
            [(ngModel)]="contrasena"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="guia-pass-err" class="error-msg">Mínimo 8 caracteres.</div>
        </div>

        <div class="field">
          <label for="guia-nom">Nombres <span aria-hidden="true">*</span></label>
          <input
            id="guia-nom"
            name="nombres"
            type="text"
            required
            data-error="guia-nom-err"
            [(ngModel)]="nombres"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="guia-nom-err" class="error-msg">Obligatorio.</div>
        </div>

        <div class="field">
          <label for="guia-ape">Apellidos <span aria-hidden="true">*</span></label>
          <input
            id="guia-ape"
            name="apellidos"
            type="text"
            required
            data-error="guia-ape-err"
            [(ngModel)]="apellidos"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="guia-ape-err" class="error-msg">Obligatorio.</div>
        </div>

        <div class="field">
          <label for="guia-acre">Acreditación Oficial <span aria-hidden="true">*</span></label>
          <input
            id="guia-acre"
            name="acreditacionOficial"
            type="text"
            required
            data-error="guia-acre-err"
            [(ngModel)]="acreditacionOficial"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="guia-acre-err" class="error-msg">Obligatorio.</div>
        </div>

        <div class="field">
          <label for="guia-anos">Años de trayectoria <span aria-hidden="true">*</span></label>
          <input
            id="guia-anos"
            name="anosTrayectoria"
            type="number"
            min="0"
            required
            data-error="guia-anos-err"
            [(ngModel)]="anosTrayectoria"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="guia-anos-err" class="error-msg">Valor >= 0.</div>
        </div>

        <div class="field">
          <label for="guia-tarifa">Tarifa horaria (Bs.) <span aria-hidden="true">*</span></label>
          <input
            id="guia-tarifa"
            name="tarifaHoraria"
            type="number"
            min="0"
            step="0.01"
            required
            data-error="guia-tarifa-err"
            [(ngModel)]="tarifaHoraria"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="guia-tarifa-err" class="error-msg">Valor >= 0.</div>
        </div>

        <div class="field">
          <label for="guia-est">Estado de zona asignada <span aria-hidden="true">*</span></label>
          <select
            id="guia-est"
            name="estadoZona"
            required
            data-error="guia-est-err"
            [(ngModel)]="estadoZona"
            (ngModelChange)="cargarMunicipios($event)"
            (blur)="onBlur($event)"
          >
            <option value="">Selecciona un estado…</option>
            @for (e of estados(); track e) {
              <option [value]="e">{{ e }}</option>
            }
          </select>
          <div id="guia-est-err" class="error-msg">Selecciona un estado.</div>
        </div>

        <div class="field">
          <label for="guia-mun">Municipio de zona asignada <span aria-hidden="true">*</span></label>
          <select
            id="guia-mun"
            name="municipioZona"
            required
            data-error="guia-mun-err"
            [(ngModel)]="municipioZona"
            (blur)="onBlur($event)"
            (change)="onInput($event)"
          >
            <option value="">Selecciona un municipio…</option>
            @for (m of municipios(); track m) {
              <option [value]="m">{{ m }}</option>
            }
          </select>
          <div id="guia-mun-err" class="error-msg">Selecciona un municipio.</div>
        </div>

        <div class="field form-span-all">
          <label for="guia-ruta"
            >Ruta turística inicial obligatoria (RM-13) <span aria-hidden="true">*</span></label
          >
          <span id="guia-ruta-hint" class="hint"
            >Todo guía debe quedar adscrito al menos a una ruta en ACOMPANA_RUTA dentro de la misma
            transacción.</span
          >
          <select
            id="guia-ruta"
            name="rutaIdx"
            required
            aria-describedby="guia-ruta-hint"
            data-error="guia-ruta-err"
            [(ngModel)]="rutaSeleccionadaKey"
            (blur)="onBlur($event)"
            (change)="onInput($event)"
          >
            <option value="">Selecciona ruta inicial…</option>
            @for (
              r of rutasCatalogo();
              track r.estadoOrigen + '|' + r.municipioOrigen + '|' + r.nombreRuta
            ) {
              <option [value]="r.estadoOrigen + '|' + r.municipioOrigen + '|' + r.nombreRuta">
                {{ r.nombreRuta }} — {{ r.municipioOrigen }}, {{ r.estadoOrigen }} ({{
                  r.nivelDificultad
                }})
              </option>
            }
          </select>
          <div id="guia-ruta-err" class="error-msg">La ruta inicial es obligatoria (RM-13).</div>
        </div>

        <div class="field">
          <label for="guia-idiomas"
            >Idiomas dominados (separados por coma) <span aria-hidden="true">*</span></label
          >
          <input
            id="guia-idiomas"
            name="idiomasTexto"
            type="text"
            required
            placeholder="Español, Inglés"
            data-error="guia-idio-err"
            [(ngModel)]="idiomasTexto"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="guia-idio-err" class="error-msg">Indica al menos un idioma.</div>
        </div>

        <div class="field">
          <label for="guia-esp"
            >Especialidades (separadas por coma) <span aria-hidden="true">*</span></label
          >
          <input
            id="guia-esp"
            name="especialidadesTexto"
            type="text"
            required
            placeholder="Historia Colonial, Ecoturismo"
            data-error="guia-esp-err"
            [(ngModel)]="especialidadesTexto"
            (blur)="onBlur($event)"
            (input)="onInput($event)"
          />
          <div id="guia-esp-err" class="error-msg">Indica al menos una especialidad.</div>
        </div>

        <div class="field">
          <label for="guia-correo">Correo de contacto</label>
          <input id="guia-correo" name="correoContacto" type="email" [(ngModel)]="correoContacto" />
        </div>

        <div class="field">
          <label for="guia-tel">Teléfono de contacto</label>
          <input id="guia-tel" name="telefonoContacto" type="tel" [(ngModel)]="telefonoContacto" />
        </div>

        <div class="field">
          <label for="guia-emerg">Teléfono de emergencia</label>
          <input
            id="guia-emerg"
            name="telefonoEmergencia"
            type="tel"
            [(ngModel)]="telefonoEmergencia"
          />
        </div>
      </div>

      @if (errorMsg()) {
        <div class="alert alert-error mt-4" role="alert">{{ errorMsg() }}</div>
      }
      @if (creado(); as g) {
        <div class="alert alert-success mt-4">
          Guía <strong>{{ g.nombres }} {{ g.apellidos }}</strong> (<span class="mono"
            >{{ g.nroRtn }} / {{ g.codLicencia }}</span
          >) registrado con {{ g.cantidadRutas }} ruta(s).
        </div>
      }

      <div class="form-actions">
        <button type="submit" class="btn btn-primary" [disabled]="guardando()">
          @if (guardando()) {
            <span class="spinner" aria-hidden="true"></span>
          }
          <span>{{ guardando() ? 'Registrando…' : 'Registrar guía turístico (HU-03)' }}</span>
        </button>
      </div>
    </form>
  `,
})
export class GuiaRegistroFormComponent implements OnInit {
  private readonly api = inject(ApiService);
  private readonly session = inject(SessionService);

  readonly estados = signal<string[]>([]);
  readonly municipios = signal<string[]>([]);
  readonly rutasCatalogo = signal<RutaCatalogo[]>([]);
  readonly guardando = signal(false);
  readonly errorMsg = signal<string | null>(null);
  readonly creado = signal<Guia | null>(null);

  nroRtn = '';
  codLicencia = '';
  contrasena = '';
  nombres = '';
  apellidos = '';
  acreditacionOficial = '';
  anosTrayectoria = 1;
  tarifaHoraria = 150;
  estadoZona = '';
  municipioZona = '';
  rutaSeleccionadaKey = '';
  idiomasTexto = 'Español';
  especialidadesTexto = 'Historia Colonial';
  correoContacto = '';
  telefonoContacto = '';
  telefonoEmergencia = '';

  ngOnInit(): void {
    this.api.listarEstados().subscribe((e) => this.estados.set(e));
    this.api.listarRutasCatalogo().subscribe((r) => this.rutasCatalogo.set(r));
  }

  cargarMunicipios(estado: string): void {
    this.municipioZona = '';
    if (!estado) {
      this.municipios.set([]);
      return;
    }
    this.api.listarMunicipios(estado).subscribe((m) => this.municipios.set(m));
  }

  onBlur(ev: Event): void {
    actualizarCampoAlSalir(ev.target);
  }
  onInput(ev: Event): void {
    limpiarErrorAlEscribir(ev.target);
  }

  onSubmit(ev: Event): void {
    ev.preventDefault();
    const form = ev.currentTarget as HTMLFormElement;
    if (!sincronizarValidacionFormulario(form)) return;
    const partesRuta = this.rutaSeleccionadaKey.split('|');
    if (partesRuta.length !== 3) return;

    const idiomas = this.idiomasTexto
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean);
    const especialidades = this.especialidadesTexto
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean);

    this.guardando.set(true);
    this.errorMsg.set(null);
    this.creado.set(null);

    this.api
      .registrarGuia({
        nroRtn: this.nroRtn.trim(),
        codLicencia: this.codLicencia.trim(),
        contrasena: this.contrasena,
        nombres: this.nombres.trim(),
        apellidos: this.apellidos.trim(),
        acreditacionOficial: this.acreditacionOficial.trim(),
        anosTrayectoria: Number(this.anosTrayectoria),
        tarifaHoraria: Number(this.tarifaHoraria),
        nombreEstadoZona: this.estadoZona,
        nombreMunicipioZona: this.municipioZona,
        idiomas,
        especialidades,
        estadoRutaInicial: partesRuta[0],
        municipioRutaInicial: partesRuta[1],
        nombreRutaInicial: partesRuta[2],
        correoContacto: this.correoContacto.trim() || null,
        telefonoContacto: this.telefonoContacto.trim() || null,
        telefonoEmergencia: this.telefonoEmergencia.trim() || null,
      })
      .subscribe({
        next: (guia) => {
          this.guardando.set(false);
          this.creado.set(guia);
          this.session.mostrarNotificacion(
            'success',
            `Guía ${guia.nroRtn} / ${guia.codLicencia} registrado.`,
          );
        },
        error: (err) => {
          this.guardando.set(false);
          this.errorMsg.set(extraerMensajeError(err));
        },
      });
  }
}
