import { Component, OnInit, inject, signal } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { manejarTecladoTabs } from '../../core/tablist-keyboard.util';
import { ComercioRegistroFormComponent } from './comercio-registro-form.component';
import { EnteRegistroFormComponent } from './ente-registro-form.component';
import { GuiaRegistroFormComponent } from './guia-registro-form.component';
import { LoginPanelComponent } from './login-panel.component';
import { VisitanteRegistroFormComponent } from './visitante-registro-form.component';

type TabRegistro = 'visitante' | 'guia' | 'comercio' | 'ente';

const ORDEN_TABS: readonly TabRegistro[] = ['visitante', 'guia', 'comercio', 'ente'];
const IDS_TABS: Record<TabRegistro, string> = {
  visitante: 'tab-reg-visitante',
  guia: 'tab-reg-guia',
  comercio: 'tab-reg-comercio',
  ente: 'tab-reg-ente',
};

@Component({
  selector: 'app-acceso',
  imports: [
    LoginPanelComponent,
    VisitanteRegistroFormComponent,
    GuiaRegistroFormComponent,
    ComercioRegistroFormComponent,
    EnteRegistroFormComponent,
  ],
  template: `
    <div class="page-header">
      <div>
        <h1>Acceso y Registro Multi-Actor (HU-01, HU-03, HU-05, HU-06)</h1>
        <p>
          Autenticación unificada y alta transaccional respetando la disyunción de claves naturales
          (<span class="mono">RM-12</span>) y ruta inicial de guías (<span class="mono">RM-13</span
          >).
        </p>
      </div>
    </div>

    <div class="two-col">
      <app-login-panel />

      <section class="card" aria-labelledby="registro-title">
        <h2 id="registro-title">Registro de Nuevos Actores</h2>

        <div
          class="tablist"
          role="tablist"
          aria-label="Tipo de actor a registrar"
          (keydown)="onTabKeydown($event)"
        >
          <button
            type="button"
            role="tab"
            id="tab-reg-visitante"
            [attr.aria-selected]="tab() === 'visitante'"
            [attr.tabindex]="tab() === 'visitante' ? 0 : -1"
            (click)="tab.set('visitante')"
          >
            Visitante (HU-01/02)
          </button>
          <button
            type="button"
            role="tab"
            id="tab-reg-guia"
            [attr.aria-selected]="tab() === 'guia'"
            [attr.tabindex]="tab() === 'guia' ? 0 : -1"
            (click)="tab.set('guia')"
          >
            Guía Turístico (HU-03)
          </button>
          <button
            type="button"
            role="tab"
            id="tab-reg-comercio"
            [attr.aria-selected]="tab() === 'comercio'"
            [attr.tabindex]="tab() === 'comercio' ? 0 : -1"
            (click)="tab.set('comercio')"
          >
            Comercio Aliado (HU-05)
          </button>
          <button
            type="button"
            role="tab"
            id="tab-reg-ente"
            [attr.aria-selected]="tab() === 'ente'"
            [attr.tabindex]="tab() === 'ente' ? 0 : -1"
            (click)="tab.set('ente')"
          >
            Ente Público (HU-06)
          </button>
        </div>

        <div
          role="tabpanel"
          aria-labelledby="tab-reg-visitante"
          [hidden]="tab() !== 'visitante'"
          [attr.tabindex]="tab() === 'visitante' ? 0 : null"
        >
          <div class="tabpanel-inner"><app-visitante-registro-form /></div>
        </div>
        <div
          role="tabpanel"
          aria-labelledby="tab-reg-guia"
          [hidden]="tab() !== 'guia'"
          [attr.tabindex]="tab() === 'guia' ? 0 : null"
        >
          <div class="tabpanel-inner"><app-guia-registro-form /></div>
        </div>
        <div
          role="tabpanel"
          aria-labelledby="tab-reg-comercio"
          [hidden]="tab() !== 'comercio'"
          [attr.tabindex]="tab() === 'comercio' ? 0 : null"
        >
          <div class="tabpanel-inner"><app-comercio-registro-form /></div>
        </div>
        <div
          role="tabpanel"
          aria-labelledby="tab-reg-ente"
          [hidden]="tab() !== 'ente'"
          [attr.tabindex]="tab() === 'ente' ? 0 : null"
        >
          <div class="tabpanel-inner"><app-ente-registro-form /></div>
        </div>
      </section>
    </div>
  `,
})
export class AccesoComponent implements OnInit {
  private readonly route = inject(ActivatedRoute);
  readonly tab = signal<TabRegistro>('visitante');

  ngOnInit(): void {
    const q = this.route.snapshot.queryParamMap.get('tab');
    if (q === 'visitante' || q === 'guia' || q === 'comercio' || q === 'ente') {
      this.tab.set(q);
    }
  }

  onTabKeydown(ev: KeyboardEvent): void {
    manejarTecladoTabs(ev, ORDEN_TABS, this.tab(), (t) => this.tab.set(t), IDS_TABS);
  }
}
