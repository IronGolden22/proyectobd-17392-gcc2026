import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { App } from './app';

describe('Navegación principal', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [App],
      providers: [provideRouter([]), provideHttpClient(), provideHttpClientTesting()],
    }).compileComponents();
  });

  it('muestra las rutas públicas y un único acceso', async () => {
    const fixture = TestBed.createComponent(App);
    TestBed.inject(HttpTestingController).expectOne('/api/v1/sesion')
      .flush(null, { status: 401, statusText: 'Unauthorized' });
    await fixture.whenStable();
    const pagina = fixture.nativeElement as HTMLElement;
    expect(pagina.querySelector('nav')?.textContent).toContain('Estimación 3D');
    expect(pagina.querySelector('nav')?.textContent).not.toContain('Anclajes RA');
    expect(pagina.querySelectorAll('button')).toHaveLength(1);
  });

  it('muestra gestión de anclajes al administrador patrimonial', async () => {
    const fixture = TestBed.createComponent(App);
    TestBed.inject(HttpTestingController).expectOne('/api/v1/sesion').flush({
      tipo: 'ENTE_PUBLICO', identificador: 'G-TEST', codigoLicencia: null,
      nombreMostrar: 'Cuenta de prueba', permisos: ['ADMIN_PATRIMONIAL'],
    });
    await fixture.whenStable();
    const pagina = fixture.nativeElement as HTMLElement;
    expect(pagina.querySelector('nav')?.textContent).toContain('Anclajes RA');
    expect(pagina.querySelector('nav')?.textContent).not.toContain('Reportar incidencia');
  });
});
