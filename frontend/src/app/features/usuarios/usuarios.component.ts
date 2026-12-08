import { Component, OnInit, ViewChild, computed, inject, signal } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { CuentaResumen } from '../../core/models';
import { SessionService } from '../../core/session.service';
import { manejarTecladoTabs } from '../../core/tablist-keyboard.util';
import { ComercioRegistroFormComponent } from '../acceso/comercio-registro-form.component';
import { EnteRegistroFormComponent } from '../acceso/ente-registro-form.component';
import { GuiaRegistroFormComponent } from '../acceso/guia-registro-form.component';
import { VisitanteRegistroFormComponent } from '../acceso/visitante-registro-form.component';
import { ActualizarContactoDialogComponent } from './actualizar-contacto-dialog.component';
import { ComerciosPanelComponent } from './comercios-panel.component';
import { EntesPanelComponent } from './entes-panel.component';
import { GuiasDirectorioPanelComponent } from './guias-directorio-panel.component';
import { MiPerfilPanelComponent } from './mi-perfil-panel.component';
import { ModeracionCuentasPanelComponent } from './moderacion-cuentas-panel.component';
import { VisitantesAccesibilidadPanelComponent } from './visitantes-accesibilidad-panel.component';

type TabAdmin = 'moderacion' | 'guias' | 'visitantes' | 'comercios' | 'entes' | 'registrar';
type TabVisitante = 'mi-perfil' | 'guias';
type TipoAltaAdmin = 'visitante' | 'guia' | 'comercio' | 'ente';

const ORDEN_ADMIN: readonly TabAdmin[] = [
  'moderacion',
  'guias',
  'visitantes',
  'comercios',
  'entes',
  'registrar',
];
const IDS_ADMIN: Record<TabAdmin, string> = {
  moderacion: 't-mod',
  guias: 't-guias',
  visitantes: 't-vis',
  comercios: 't-com',
  entes: 't-ent',
  registrar: 't-reg',
};

const ORDEN_VISITANTE: readonly TabVisitante[] = ['mi-perfil', 'guias'];
const IDS_VISITANTE: Record<TabVisitante, string> = {
  'mi-perfil': 'tv-perfil',
  guias: 'tv-guias',
};

@Component({
  selector: 'app-usuarios',
  imports: [
    GuiasDirectorioPanelComponent,
    VisitantesAccesibilidadPanelComponent,
    ComerciosPanelComponent,
    EntesPanelComponent,
    ModeracionCuentasPanelComponent,
    ActualizarContactoDialogComponent,
    MiPerfilPanelComponent,
    VisitanteRegistroFormComponent,
    GuiaRegistroFormComponent,
    ComercioRegistroFormComponent,
    EnteRegistroFormComponent,
  ],
  template: `
    <div class="page-header">
      <div>
        <h1>{{ tituloPagina() }}</h1>
        <p>{{ subtituloPagina() }}</p>
      </div>
    </div>

    @if (session.esAdminSistema()) {
      <section class="card">
        <div
          class="tablist"
          role="tablist"
          aria-label="Supervisión de actores y moderación"
          (keydown)="onAdminTabKeydown($event)"
        >
          <button
            type="button"
            role="tab"
            id="t-mod"
            [attr.aria-selected]="tabAdmin() === 'moderacion'"
            [attr.tabindex]="tabAdmin() === 'moderacion' ? 0 : -1"
            (click)="tabAdmin.set('moderacion')"
          >
            Moderación HU-07 (Exclusivo)
          </button>
          <button
            type="button"
            role="tab"
            id="t-guias"
            [attr.aria-selected]="tabAdmin() === 'guias'"
            [attr.tabindex]="tabAdmin() === 'guias' ? 0 : -1"
            (click)="tabAdmin.set('guias')"
          >
            Guías (HU-03/04)
          </button>
          <button
            type="button"
            role="tab"
            id="t-vis"
            [attr.aria-selected]="tabAdmin() === 'visitantes'"
            [attr.tabindex]="tabAdmin() === 'visitantes' ? 0 : -1"
            (click)="tabAdmin.set('visitantes')"
          >
            Visitantes (HU-01/02)
          </button>
          <button
            type="button"
            role="tab"
            id="t-com"
            [attr.aria-selected]="tabAdmin() === 'comercios'"
            [attr.tabindex]="tabAdmin() === 'comercios' ? 0 : -1"
            (click)="tabAdmin.set('comercios')"
          >
            Comercios (HU-05)
          </button>
          <button
            type="button"
            role="tab"
            id="t-ent"
            [attr.aria-selected]="tabAdmin() === 'entes'"
            [attr.tabindex]="tabAdmin() === 'entes' ? 0 : -1"
            (click)="tabAdmin.set('entes')"
          >
            Entes Públicos (HU-06)
          </button>
          <button
            type="button"
            role="tab"
            id="t-reg"
            [attr.aria-selected]="tabAdmin() === 'registrar'"
            [attr.tabindex]="tabAdmin() === 'registrar' ? 0 : -1"
            (click)="tabAdmin.set('registrar')"
          >
            Registrar Actor
          </button>
        </div>

        <div
          role="tabpanel"
          aria-labelledby="t-mod"
          [hidden]="tabAdmin() !== 'moderacion'"
          [attr.tabindex]="tabAdmin() === 'moderacion' ? 0 : null"
        >
          <div class="tabpanel-inner">
            <app-moderacion-cuentas-panel #modPanel (editarContacto)="abrirContacto($event)" />
          </div>
        </div>
        <div
          role="tabpanel"
          aria-labelledby="t-guias"
          [hidden]="tabAdmin() !== 'guias'"
          [attr.tabindex]="tabAdmin() === 'guias' ? 0 : null"
        >
          <div class="tabpanel-inner">
            <app-guias-directorio-panel #guiasPanel (editarContacto)="abrirContacto($event)" />
          </div>
        </div>
        <div
          role="tabpanel"
          aria-labelledby="t-vis"
          [hidden]="tabAdmin() !== 'visitantes'"
          [attr.tabindex]="tabAdmin() === 'visitantes' ? 0 : null"
        >
          <div class="tabpanel-inner">
            <app-visitantes-accesibilidad-panel
              #visPanel
              (editarContacto)="abrirContacto($event)"
            />
          </div>
        </div>
        <div
          role="tabpanel"
          aria-labelledby="t-com"
          [hidden]="tabAdmin() !== 'comercios'"
          [attr.tabindex]="tabAdmin() === 'comercios' ? 0 : null"
        >
          <div class="tabpanel-inner">
            <app-comercios-panel #comPanel (editarContacto)="abrirContacto($event)" />
          </div>
        </div>
        <div
          role="tabpanel"
          aria-labelledby="t-ent"
          [hidden]="tabAdmin() !== 'entes'"
          [attr.tabindex]="tabAdmin() === 'entes' ? 0 : null"
        >
          <div class="tabpanel-inner">
            <app-entes-panel #entPanel (editarContacto)="abrirContacto($event)" />
          </div>
        </div>
        <div
          role="tabpanel"
          aria-labelledby="t-reg"
          [hidden]="tabAdmin() !== 'registrar'"
          [attr.tabindex]="tabAdmin() === 'registrar' ? 0 : null"
        >
          <div class="tabpanel-inner">
            <div class="chip-list mb-4" role="group" aria-label="Tipo de actor a registrar">
              <button
                type="button"
                class="filter-chip"
                [attr.aria-pressed]="tipoAltaAdmin() === 'visitante'"
                (click)="tipoAltaAdmin.set('visitante')"
              >
                Visitante (HU-01/02)
              </button>
              <button
                type="button"
                class="filter-chip"
                [attr.aria-pressed]="tipoAltaAdmin() === 'guia'"
                (click)="tipoAltaAdmin.set('guia')"
              >
                Guía Turístico (HU-03)
              </button>
              <button
                type="button"
                class="filter-chip"
                [attr.aria-pressed]="tipoAltaAdmin() === 'comercio'"
                (click)="tipoAltaAdmin.set('comercio')"
              >
                Comercio Aliado (HU-05)
              </button>
              <button
                type="button"
                class="filter-chip"
                [attr.aria-pressed]="tipoAltaAdmin() === 'ente'"
                (click)="tipoAltaAdmin.set('ente')"
              >
                Ente Público (HU-06)
              </button>
            </div>

            @if (tipoAltaAdmin() === 'visitante') {
              <app-visitante-registro-form />
            } @else if (tipoAltaAdmin() === 'guia') {
              <app-guia-registro-form />
            } @else if (tipoAltaAdmin() === 'comercio') {
              <app-comercio-registro-form />
            } @else {
              <app-ente-registro-form />
            }
          </div>
        </div>
      </section>
    } @else if (session.esVisitante()) {
      <section class="card">
        <div
          class="tablist"
          role="tablist"
          aria-label="Opciones de visitante"
          (keydown)="onVisitanteTabKeydown($event)"
        >
          <button
            type="button"
            role="tab"
            id="tv-perfil"
            [attr.aria-selected]="tabVisitante() === 'mi-perfil'"
            [attr.tabindex]="tabVisitante() === 'mi-perfil' ? 0 : -1"
            (click)="tabVisitante.set('mi-perfil')"
          >
            Mi Perfil y Accesibilidad (HU-01/02/08)
          </button>
          <button
            type="button"
            role="tab"
            id="tv-guias"
            [attr.aria-selected]="tabVisitante() === 'guias'"
            [attr.tabindex]="tabVisitante() === 'guias' ? 0 : -1"
            (click)="tabVisitante.set('guias')"
          >
            Directorio de Guías (Consulta HU-04)
          </button>
        </div>

        <div
          role="tabpanel"
          aria-labelledby="tv-perfil"
          [hidden]="tabVisitante() !== 'mi-perfil'"
          [attr.tabindex]="tabVisitante() === 'mi-perfil' ? 0 : null"
        >
          <div class="tabpanel-inner">
            <app-mi-perfil-panel #miPerfilPanel (editarContacto)="abrirContacto($event)" />
          </div>
        </div>
        <div
          role="tabpanel"
          aria-labelledby="tv-guias"
          [hidden]="tabVisitante() !== 'guias'"
          [attr.tabindex]="tabVisitante() === 'guias' ? 0 : null"
        >
          <div class="tabpanel-inner">
            <app-guias-directorio-panel [soloConsulta]="true" />
          </div>
        </div>
      </section>
    } @else {
      <section class="card">
        <app-mi-perfil-panel #miPerfilPanel (editarContacto)="abrirContacto($event)" />
      </section>
    }

    <app-actualizar-contacto-dialog #contactoDlg (actualizado)="refrescarTodo()" />
  `,
})
export class UsuariosComponent implements OnInit {
  private readonly route = inject(ActivatedRoute);
  readonly session = inject(SessionService);

  readonly tabAdmin = signal<TabAdmin>('moderacion');
  readonly tabVisitante = signal<TabVisitante>('mi-perfil');
  readonly tipoAltaAdmin = signal<TipoAltaAdmin>('guia');

  readonly tituloPagina = computed(() => {
    if (this.session.esAdminSistema()) return 'Supervisión de Actores y Moderación (HU-01 a HU-08)';
    if (this.session.esVisitante()) return 'Mi Perfil de Visitante y Consulta de Guías';
    if (this.session.esGuia()) return 'Mi Perfil de Guía, Idiomas y Rutas (HU-03, HU-04, HU-08)';
    if (this.session.esComercio()) return 'Mi Comercio Aliado y Contacto (HU-05, HU-08)';
    return 'Mi Ente Público y Contacto (HU-06, HU-08)';
  });

  readonly subtituloPagina = computed(() => {
    if (this.session.esAdminSistema()) {
      return 'Moderación exclusiva de cuentas (HU-07), registro administrativo y supervisión multi-actor.';
    }
    if (this.session.esVisitante()) {
      return 'Gestiona tu accesibilidad y contacto (HU-01, HU-02, HU-08) y consulta guías disponibles (HU-04).';
    }
    return 'Consulta y actualización autorizada exclusivamente sobre tu propia cuenta.';
  });

  @ViewChild('contactoDlg') private contactoDlg?: ActualizarContactoDialogComponent;
  @ViewChild('guiasPanel') private guiasPanel?: GuiasDirectorioPanelComponent;
  @ViewChild('visPanel') private visPanel?: VisitantesAccesibilidadPanelComponent;
  @ViewChild('comPanel') private comPanel?: ComerciosPanelComponent;
  @ViewChild('entPanel') private entPanel?: EntesPanelComponent;
  @ViewChild('modPanel') private modPanel?: ModeracionCuentasPanelComponent;
  @ViewChild('miPerfilPanel') private miPerfilPanel?: MiPerfilPanelComponent;

  ngOnInit(): void {
    const q = this.route.snapshot.queryParamMap.get('tab');
    if (this.session.esAdminSistema()) {
      if (
        q === 'moderacion' ||
        q === 'guias' ||
        q === 'visitantes' ||
        q === 'comercios' ||
        q === 'entes' ||
        q === 'registrar'
      ) {
        this.tabAdmin.set(q);
      }
    } else if (this.session.esVisitante() && q === 'guias') {
      this.tabVisitante.set('guias');
    }
  }

  onAdminTabKeydown(ev: KeyboardEvent): void {
    manejarTecladoTabs(
      ev,
      ORDEN_ADMIN,
      this.tabAdmin(),
      (t) => this.tabAdmin.set(t),
      IDS_ADMIN,
    );
  }

  onVisitanteTabKeydown(ev: KeyboardEvent): void {
    manejarTecladoTabs(
      ev,
      ORDEN_VISITANTE,
      this.tabVisitante(),
      (t) => this.tabVisitante.set(t),
      IDS_VISITANTE,
    );
  }

  abrirContacto(c: CuentaResumen): void {
    this.contactoDlg?.abrir(c);
  }

  refrescarTodo(): void {
    this.guiasPanel?.ejecutarBusqueda();
    this.visPanel?.cargar();
    this.comPanel?.cargar();
    this.entPanel?.cargar();
    this.modPanel?.cargar();
    this.miPerfilPanel?.cargar();
  }
}
