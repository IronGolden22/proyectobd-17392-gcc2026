import { provideHttpClient } from '@angular/common/http';
import { provideHttpClientTesting } from '@angular/common/http/testing';
import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { AccesoComponent } from './acceso.component';

describe('AccesoComponent', () => {
  beforeEach(async () => {
    localStorage.clear();
    await TestBed.configureTestingModule({
      imports: [AccesoComponent],
      providers: [provideRouter([]), provideHttpClient(), provideHttpClientTesting()],
    }).compileComponents();
  });

  it('should render only login view with transparent logo by default', async () => {
    const fixture = TestBed.createComponent(AccesoComponent);
    await fixture.whenStable();
    const compiled = fixture.nativeElement as HTMLElement;

    const logo = compiled.querySelector<HTMLImageElement>('img.acceso-logo');
    expect(logo).toBeTruthy();
    expect(logo?.getAttribute('src')).toContain('logo-rutas-venezuela.png');
    expect(compiled.querySelector('#login-id')).toBeTruthy();
    expect(compiled.querySelector('#vis-ced')).toBeNull();
    expect(compiled.querySelector('h1')?.textContent).toContain('Iniciar sesión');
  });

  it('should toggle between login and visitor registration views', async () => {
    const fixture = TestBed.createComponent(AccesoComponent);
    await fixture.whenStable();
    const compiled = fixture.nativeElement as HTMLElement;

    const toRegister = compiled.querySelector<HTMLButtonElement>('.link-btn');
    expect(toRegister).toBeTruthy();
    toRegister?.click();
    fixture.detectChanges();
    await fixture.whenStable();

    expect(compiled.querySelector('#vis-ced')).toBeTruthy();
    expect(compiled.querySelector('#login-id')).toBeNull();
    expect(compiled.querySelector('h1')?.textContent).toContain('Crear cuenta de visitante');

    const toLogin = compiled.querySelector<HTMLButtonElement>('.link-btn');
    toLogin?.click();
    fixture.detectChanges();
    await fixture.whenStable();

    expect(compiled.querySelector('#login-id')).toBeTruthy();
    expect(compiled.querySelector('#vis-ced')).toBeNull();
    expect(compiled.querySelector('h1')?.textContent).toContain('Iniciar sesión');
  });
});
