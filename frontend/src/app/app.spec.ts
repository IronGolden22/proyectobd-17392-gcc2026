import { provideHttpClient } from '@angular/common/http';
import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { App } from './app';
import { routes } from './app.routes';
import { SessionService } from './core/session.service';

describe('App', () => {
  beforeEach(async () => {
    localStorage.clear();
    await TestBed.configureTestingModule({
      imports: [App],
      providers: [provideRouter(routes), provideHttpClient()],
    }).compileComponents();
  });

  it('should create the app', () => {
    const fixture = TestBed.createComponent(App);
    const app = fixture.componentInstance;
    expect(app).toBeTruthy();
  });

  it('should hide module navigation when unauthenticated', async () => {
    const fixture = TestBed.createComponent(App);
    await fixture.whenStable();
    const compiled = fixture.nativeElement as HTMLElement;
    expect(compiled.querySelector('.site-logo')?.textContent).toContain('RutasVenezuela');
    expect(compiled.querySelectorAll('nav a').length).toBe(0);
    expect(compiled.querySelector('.session-pill')?.textContent).toContain('Acceso restringido');
  });

  it('should hide Usuarios module for ADMIN_PATRIMONIAL and show AR label on Hitos', async () => {
    const session = TestBed.inject(SessionService);
    session.iniciarSesion({
      tipoActor: 'ADMIN_PATRIMONIAL',
      identificador: 'ADM-PAT-01',
      codLicencia: null,
      nombreMostrar: 'Coordinación de Patrimonio Nacional',
      estadoCuenta: 'activa',
      autenticado: true,
      mensaje: 'Autenticación exitosa.',
      token: 'fake-token',
    });

    const fixture = TestBed.createComponent(App);
    await fixture.whenStable();
    const compiled = fixture.nativeElement as HTMLElement;
    const links = Array.from(compiled.querySelectorAll('nav a')).map((a) =>
      a.textContent?.trim(),
    );
    expect(links).toEqual([
      'Inicio',
      'Territorio',
      'Hitos 3D y AR',
      'Rutas',
      'Vías',
      'Estimación 3D',
      'Paradas',
      'Visor RA',
      'Anclajes RA',
      'Experiencias',
      'Incidencias',
      'Credenciales',
      'Evaluaciones',
      'Reportes',
    ]);
  });

  it('should show full navigation for ADMIN_SISTEMA', async () => {
    const session = TestBed.inject(SessionService);
    session.iniciarSesion({
      tipoActor: 'ADMIN_SISTEMA',
      identificador: 'ADM-SYS-01',
      codLicencia: null,
      nombreMostrar: 'Supervisión General de Plataforma',
      estadoCuenta: 'activa',
      autenticado: true,
      mensaje: 'Autenticación exitosa.',
      token: 'fake-token',
    });

    const fixture = TestBed.createComponent(App);
    await fixture.whenStable();
    const compiled = fixture.nativeElement as HTMLElement;
    const links = Array.from(compiled.querySelectorAll('nav a')).map((a) =>
      a.textContent?.trim(),
    );
    expect(links).toEqual([
      'Inicio',
      'Actores y Moderación',
      'Territorio',
      'Hitos 3D y AR',
      'Rutas',
      'Vías',
      'Estimación 3D',
      'Paradas',
      'Visor RA',
      'Anclajes RA',
      'Experiencias',
      'Incidencias',
      'Credenciales',
      'Evaluaciones',
      'Reportes',
    ]);
  });
});
