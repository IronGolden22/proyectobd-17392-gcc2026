// Christian Villera · HU-25 a HU-27.
import { HttpClient, HttpErrorResponse } from '@angular/common/http';
import { Component, DestroyRef, effect, inject, input, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { finalize } from 'rxjs';
import { recortarClave } from '../../shared/claves';
import { apiPrefix, ExperienciaKey } from '../../shared/api';

interface Cotizacion {
  precioBase: string;
  porcentajeAplicado: string;
  descuento: string;
  total: string;
  moneda: string;
  beneficiarios: number;
  fechaProgramada: string;
}

@Component({
  selector: 'app-cotizacion',
  imports: [ReactiveFormsModule],
  templateUrl: './cotizacion.html',
  styles: [`
    :host { display: block; border-top: var(--border-width) solid var(--border); margin-top: 1rem; padding-top: 1rem; }
    form { display: flex; align-items: end; flex-wrap: wrap; gap: .8rem; }
    label { display: grid; gap: .35rem; font-weight: var(--weight-semibold); font-size: var(--text-sm); }
    input, button { font: inherit; padding: .45rem .7rem; border-radius: var(--radius-sm); border: var(--border-width) solid var(--border-strong); background: var(--surface); color: var(--ink); }
    button { background: var(--primary); color: var(--primary-ink); border-color: var(--primary); font-weight: var(--weight-semibold); box-shadow: var(--neu-raised-sm); cursor: pointer; }
    button:disabled { opacity: .55; cursor: default; }
    dl { display: grid; gap: .5rem; grid-template-columns: max-content auto; }
    dd { margin: 0; }
    [role=alert] { color: var(--danger); font-weight: var(--weight-semibold); }
  `],
})
export class CotizacionExperiencia {
  private readonly http = inject(HttpClient);
  private readonly destruir = inject(DestroyRef);
  private readonly fb = inject(FormBuilder).nonNullable;
  readonly clave = input.required<ExperienciaKey>();
  readonly vencimiento = input.required<string>();
  readonly cupo = input.required<number>();
  readonly hoy = new Intl.DateTimeFormat('sv-SE', { timeZone: 'America/Caracas' }).format(new Date());
  readonly resultado = signal<Cotizacion | null>(null);
  readonly error = signal('');
  readonly enviando = signal(false);
  readonly formulario = this.fb.group({
    fechaProgramada: [this.hoy, Validators.required],
    beneficiarios: [1, [Validators.required, Validators.min(1), Validators.pattern(/^[1-9][0-9]*$/)]],
    codigo: ['', Validators.maxLength(80)],
  });

  constructor() {
    effect(() => {
      this.clave();
      this.formulario.reset();
    });
    this.formulario.valueChanges.pipe(takeUntilDestroyed()).subscribe(() => {
      this.resultado.set(null);
      this.error.set('');
    });
  }

  cotizar() {
    const datos = this.formulario.getRawValue();
    this.resultado.set(null);
    if (this.formulario.invalid || datos.beneficiarios > this.cupo()
        || datos.fechaProgramada < this.hoy || datos.fechaProgramada > this.vencimiento()) {
      this.error.set('Revisa la fecha programada y la cantidad de beneficiarios.');
      return;
    }
    this.error.set('');
    this.enviando.set(true);
    this.formulario.disable({ emitEvent: false });
    const { titulo, fechaActivacion } = this.clave();
    const ruta = [apiPrefix, 'experiencias', encodeURIComponent(titulo), encodeURIComponent(fechaActivacion),
      'cotizaciones'].join('/');
    this.http.post<Cotizacion>(ruta, { ...datos, codigo: datos.codigo === '' ? null : recortarClave(datos.codigo) })
      .pipe(takeUntilDestroyed(this.destruir), finalize(() => {
        this.formulario.enable({ emitEvent: false });
        this.enviando.set(false);
      })).subscribe({
        next: (cotizacion) => {
          if (this.clave().titulo === titulo && this.clave().fechaActivacion === fechaActivacion) {
            this.resultado.set(cotizacion);
          }
        },
        error: (error: HttpErrorResponse) => this.error.set(error.error?.message ?? 'No se pudo calcular la cotización.'),
      });
  }
}
