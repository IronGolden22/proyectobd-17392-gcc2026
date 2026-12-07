import { Component, OnInit, ViewChild, inject, signal } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { CuentaResumen } from '../../core/models';
import { manejarTecladoTabs } from '../../core/tablist-keyboard.util';
import { ActualizarContactoDialogComponent } from './actualizar-contacto-dialog.component';
import { ComerciosPanelComponent } from './comercios-panel.component';
import { EntesPanelComponent } from './entes-panel.component';
import { GuiasDirectorioPanelComponent } from './guias-directorio-panel.component';
import { ModeracionCuentasPanelComponent } from './moderacion-cuentas-panel.component';
import { VisitantesAccesibilidadPanelComponent } from './visitantes-accesibilidad-panel.component';

type TabUsuarios = 'guias' | 'visitantes' | 'comercios' | 'entes' | 'moderacion';

const ORDEN_TABS: readonly TabUsuarios[] = [
  'guias',
  'visitantes',
  'comercios',
  'entes',
  'moderacion',
];
const IDS_TABS: Record<TabUsuarios, string> = {
  guias: 't-guias',
  visitantes: 't-vis',
  comercios: 't-com',
  entes: 't-ent',
  moderacion: 't-mod',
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
  ],
  template: `
    <div class="page-header">
      <div>
        <h1>Actores, Perfiles y Moderación (HU-01 a HU-08)</h1>
        <p>
          Directorio de guías, accesibilidad de visitantes, comercios aliados, entes públicos,
          moderación de cuentas y actualización de contacto.
        </p>
      </div>
    </div>

    <section class="card">
      <div
        class="tablist"
        role="tablist"
        aria-label="Submódulos de usuarios"
        (keydown)="onTabKeydown($event)"
      >
        <button
          type="button"
          role="tab"
          id="t-guias"
          [attr.aria-selected]="tab() === 'guias'"
          [attr.tabindex]="tab() === 'guias' ? 0 : -1"
          (click)="tab.set('guias')"
        >
          Guías (HU-03/04)
        </button>
        <button
          type="button"
          role="tab"
          id="t-vis"
          [attr.aria-selected]="tab() === 'visitantes'"
          [attr.tabindex]="tab() === 'visitantes' ? 0 : -1"
          (click)="tab.set('visitantes')"
        >
          Visitantes (HU-02)
        </button>
        <button
          type="button"
          role="tab"
          id="t-com"
          [attr.aria-selected]="tab() === 'comercios'"
          [attr.tabindex]="tab() === 'comercios' ? 0 : -1"
          (click)="tab.set('comercios')"
        >
          Comercios (HU-05)
        </button>
        <button
          type="button"
          role="tab"
          id="t-ent"
          [attr.aria-selected]="tab() === 'entes'"
          [attr.tabindex]="tab() === 'entes' ? 0 : -1"
          (click)="tab.set('entes')"
        >
          Entes Públicos (HU-06)
        </button>
        <button
          type="button"
          role="tab"
          id="t-mod"
          [attr.aria-selected]="tab() === 'moderacion'"
          [attr.tabindex]="tab() === 'moderacion' ? 0 : -1"
          (click)="tab.set('moderacion')"
        >
          Moderación y Contacto (HU-07/08)
        </button>
      </div>

      <div
        role="tabpanel"
        aria-labelledby="t-guias"
        [hidden]="tab() !== 'guias'"
        [attr.tabindex]="tab() === 'guias' ? 0 : null"
      >
        <div class="tabpanel-inner">
          <app-guias-directorio-panel #guiasPanel (editarContacto)="abrirContacto($event)" />
        </div>
      </div>
      <div
        role="tabpanel"
        aria-labelledby="t-vis"
        [hidden]="tab() !== 'visitantes'"
        [attr.tabindex]="tab() === 'visitantes' ? 0 : null"
      >
        <div class="tabpanel-inner">
          <app-visitantes-accesibilidad-panel #visPanel (editarContacto)="abrirContacto($event)" />
        </div>
      </div>
      <div
        role="tabpanel"
        aria-labelledby="t-com"
        [hidden]="tab() !== 'comercios'"
        [attr.tabindex]="tab() === 'comercios' ? 0 : null"
      >
        <div class="tabpanel-inner">
          <app-comercios-panel #comPanel (editarContacto)="abrirContacto($event)" />
        </div>
      </div>
      <div
        role="tabpanel"
        aria-labelledby="t-ent"
        [hidden]="tab() !== 'entes'"
        [attr.tabindex]="tab() === 'entes' ? 0 : null"
      >
        <div class="tabpanel-inner">
          <app-entes-panel #entPanel (editarContacto)="abrirContacto($event)" />
        </div>
      </div>
      <div
        role="tabpanel"
        aria-labelledby="t-mod"
        [hidden]="tab() !== 'moderacion'"
        [attr.tabindex]="tab() === 'moderacion' ? 0 : null"
      >
        <div class="tabpanel-inner">
          <app-moderacion-cuentas-panel #modPanel (editarContacto)="abrirContacto($event)" />
        </div>
      </div>
    </section>

    <app-actualizar-contacto-dialog #contactoDlg (actualizado)="refrescarTodo()" />
  `,
})
export class UsuariosComponent implements OnInit {
  private readonly route = inject(ActivatedRoute);
  readonly tab = signal<TabUsuarios>('guias');

  @ViewChild('contactoDlg') private contactoDlg?: ActualizarContactoDialogComponent;
  @ViewChild('guiasPanel') private guiasPanel?: GuiasDirectorioPanelComponent;
  @ViewChild('visPanel') private visPanel?: VisitantesAccesibilidadPanelComponent;
  @ViewChild('comPanel') private comPanel?: ComerciosPanelComponent;
  @ViewChild('entPanel') private entPanel?: EntesPanelComponent;
  @ViewChild('modPanel') private modPanel?: ModeracionCuentasPanelComponent;

  ngOnInit(): void {
    const q = this.route.snapshot.queryParamMap.get('tab');
    if (
      q === 'guias' ||
      q === 'visitantes' ||
      q === 'comercios' ||
      q === 'entes' ||
      q === 'moderacion'
    ) {
      this.tab.set(q);
    }
  }

  onTabKeydown(ev: KeyboardEvent): void {
    manejarTecladoTabs(ev, ORDEN_TABS, this.tab(), (t) => this.tab.set(t), IDS_TABS);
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
  }
}
