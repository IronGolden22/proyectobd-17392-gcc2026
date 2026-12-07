// Christian Villera · HU-25 a HU-27.
import { HttpClient, HttpErrorResponse } from '@angular/common/http';
import { Component, DestroyRef, effect, inject, input, output, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { FormControl, ReactiveFormsModule } from '@angular/forms';
import { finalize, Subscription } from 'rxjs';
import { apiPrefix, GuiaKey, HitoKey, Pagina, RutaKey } from '../../shared/api';

export interface OpcionPromocion {
  etiqueta: string;
  ruta?: RutaKey;
  guia?: GuiaKey;
  hito?: HitoKey;
}

@Component({
  selector: 'app-selector-promocion',
  imports: [ReactiveFormsModule],
  templateUrl: './selector-promocion.html',
  styles: [`
    details { margin: .5rem 0; }
    summary { cursor: pointer; font-weight: 650; }
    .controles { display: flex; flex-wrap: wrap; align-items: center; gap: .4rem; margin-top: .5rem; }
    select { max-width: 100%; }
  `],
})
export class SelectorPromocion {
  private readonly http = inject(HttpClient);
  private readonly destruir = inject(DestroyRef);
  private consulta?: Subscription;
  readonly tipo = input.required<'ruta' | 'hito'>();
  readonly ruta = input<RutaKey>();
  readonly elegido = output<OpcionPromocion>();
  readonly q = new FormControl('', { nonNullable: true });
  readonly pagina = signal<Pagina<OpcionPromocion> | null>(null);
  readonly orden = signal<'asc' | 'desc'>('asc');
  readonly error = signal('');
  readonly cargando = signal(false);

  constructor() {
    effect(() => {
      this.ruta();
      this.consulta?.unsubscribe();
      this.pagina.set(null);
      this.error.set('');
    });
  }

  buscar(page = 0) {
    const ruta = this.ruta();
    if (this.tipo() === 'hito' && (!ruta?.estadoOrigen || !ruta.municipioOrigen || !ruta.nombreRuta)) {
      this.error.set('Elige o completa la ruta para buscar sus hitos.');
      return;
    }
    this.consulta?.unsubscribe();
    this.cargando.set(true);
    this.error.set('');
    this.consulta = this.http.get<Pagina<OpcionPromocion>>(apiPrefix + '/experiencias/opciones', {
      params: { ...ruta, q: this.q.value, page, size: 10, sort: 'etiqueta,' + this.orden() },
    }).pipe(takeUntilDestroyed(this.destruir), finalize(() => this.cargando.set(false))).subscribe({
      next: (resultado) => this.pagina.set(resultado),
      error: (error: HttpErrorResponse) => {
        this.pagina.set(null);
        this.error.set(error.error?.message ?? 'No se pudo cargar el catálogo.');
      },
    });
  }

  seleccionar(evento: Event) {
    const lista = evento.target as HTMLSelectElement;
    if (lista.value === '') return;
    const opcion = this.pagina()?.items[Number(lista.value)];
    if (opcion) this.elegido.emit(opcion);
    lista.value = '';
  }
}
