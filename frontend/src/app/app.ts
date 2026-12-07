// Christian Villera · integración de sesión y módulos HU-15 a HU-28 en archivo compartido.
import { HttpErrorResponse } from '@angular/common/http';
import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { Router, RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { firstValueFrom } from 'rxjs';
import { Sesion } from './shared/sesion';

@Component({
  imports: [ReactiveFormsModule, RouterLink, RouterLinkActive, RouterOutlet],
  selector: 'app-root',
  styleUrl: './app.css',
  templateUrl: './app.html',
})
export class App {
  readonly sesion = inject(Sesion);
  private readonly router = inject(Router);
  readonly acceso = signal(false);
  readonly ocupado = signal(false);
  readonly error = signal('');
  readonly login = inject(FormBuilder).nonNullable.group({
    identificador: ['', [Validators.required, Validators.maxLength(30)]],
    contrasena: ['', Validators.required],
    codigoLicencia: ['', Validators.maxLength(30)],
  });

  constructor() {
    this.sesion.consultar().subscribe({
      error: (error: HttpErrorResponse) => {
        if (error.status !== 401) this.error.set('No se pudo consultar la sesión.');
      },
    });
  }

  async entrar() {
    if (this.login.invalid || this.ocupado()) return;
    await this.operar(async () => {
      await firstValueFrom(this.sesion.iniciar(this.login.getRawValue()));
      this.login.reset();
      this.acceso.set(false);
    });
    this.login.controls.contrasena.reset();
  }

  async salir() {
    await this.operar(async () => {
      await firstValueFrom(this.sesion.cerrar());
      await this.router.navigateByUrl('/');
    });
  }

  private async operar(accion: () => Promise<void>) {
    this.ocupado.set(true);
    this.error.set('');
    try {
      await accion();
    } catch (error) {
      this.error.set(error instanceof HttpErrorResponse
        ? error.error?.message ?? 'No se pudo completar la solicitud.'
        : 'No se pudo completar la solicitud.');
    } finally {
      this.ocupado.set(false);
    }
  }
}
