import {
  Component,
  ElementRef,
  Injector,
  OnInit,
  afterNextRender,
  inject,
  signal,
  viewChild,
} from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { LoginPanelComponent } from './login-panel.component';
import { VisitanteRegistroFormComponent } from './visitante-registro-form.component';

@Component({
  selector: 'app-acceso',
  imports: [LoginPanelComponent, VisitanteRegistroFormComponent],
  template: `
    <div class="acceso-shell">
      <section
        class="card acceso-card"
        [class.acceso-card--wide]="vista() === 'registro'"
        aria-labelledby="acceso-title"
      >
        <img
          class="acceso-logo"
          src="logo-rutas-venezuela.png"
          alt="RutasVenezuela"
          width="1024"
          height="769"
          fetchpriority="high"
          decoding="async"
        />
        @if (vista() === 'login') {
          <h1 #titulo id="acceso-title" class="acceso-title" tabindex="-1">Iniciar sesión</h1>
          <p class="acceso-lead">
            Accede con tu cédula, pasaporte, RIF o tus credenciales de guía.
          </p>
          <app-login-panel />
          <p class="acceso-switch">
            ¿Eres visitante y aún no tienes cuenta?
            <button type="button" class="link-btn" (click)="mostrarRegistro()">
              Crear cuenta de visitante
            </button>
          </p>
        } @else {
          <h1 #titulo id="acceso-title" class="acceso-title" tabindex="-1">
            Crear cuenta de visitante
          </h1>
          <p class="acceso-lead">
            Registra tus datos de contacto, emergencia y necesidades de accesibilidad.
          </p>
          <app-visitante-registro-form (registrado)="onRegistrado()" />
          <p class="acceso-switch">
            ¿Ya tienes cuenta?
            <button type="button" class="link-btn" (click)="mostrarLogin()">Iniciar sesión</button>
          </p>
        }
      </section>
    </div>
  `,
})
export class AccesoComponent implements OnInit {
  private readonly route = inject(ActivatedRoute);
  private readonly injector = inject(Injector);
  private readonly titulo = viewChild<ElementRef<HTMLHeadingElement>>('titulo');

  readonly vista = signal<'login' | 'registro'>('login');

  ngOnInit(): void {
    if (this.route.snapshot.queryParamMap.get('vista') === 'registro') {
      this.vista.set('registro');
    }
  }

  mostrarRegistro(): void {
    this.vista.set('registro');
    this.enfocarTitulo();
  }

  mostrarLogin(): void {
    this.vista.set('login');
    this.enfocarTitulo();
  }

  onRegistrado(): void {
    this.mostrarLogin();
  }

  private enfocarTitulo(): void {
    afterNextRender(() => this.titulo()?.nativeElement.focus(), { injector: this.injector });
  }
}
