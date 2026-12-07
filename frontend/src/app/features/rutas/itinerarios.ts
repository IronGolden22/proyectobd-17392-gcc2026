// Christian Villera · HU-15 a HU-21.
import { nombreClave, recortarClave } from '../../shared/claves';
import { ChangeDetectorRef, Component, inject } from '@angular/core';
import { HttpClient, HttpErrorResponse } from '@angular/common/http';
import { FormArray, FormControl, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { firstValueFrom } from 'rxjs';
import { apiPrefix, HitoKey, Pagina, RutaKey } from '../../shared/api';
import { Sesion } from '../../shared/sesion';

type Tipo = 'fijas' | 'dinamicas';
type Origen = Pick<RutaKey, 'estadoOrigen' | 'municipioOrigen'>;
interface Resumen extends RutaKey {
  duracionEstimada: number;
  mejorHoraInicio: string;
  nivelDificultad: string;
  categoriaTematica: string;
  disponible: boolean;
}
interface Paso {
  orden: number;
  hito: HitoKey | null;
  codigoVia: string;
  codigoTerminal: string | null;
  tiempoEstanciaMin: number;
  estado?: string;
}
interface Detalle extends Resumen {
  fechaCuraduria: string | null;
  resenaExperto: string | null;
  preferenciaTransporte: string | null;
  fechaGeneracion: string | null;
  pasos: Paso[];
}
interface Recorrido {
  fechaInicio: string;
  fechaFin: string | null;
  completado: boolean;
}
interface Punto {
  hito: HitoKey | null;
  codigoTerminal: string | null;
  nombre: string;
  clave: string;
}
interface Via {
  codigoVia: string;
  nombreVia: string;
}
interface Opcion {
  etiqueta: string;
  seleccionar: () => void;
}
function texto() { return new FormControl('', { nonNullable: true, validators: Validators.required }); }

function formularioPaso(paso?: Paso) {
  return new FormGroup({
    codigoVia: new FormControl(paso?.codigoVia ?? '', { nonNullable: true, validators: Validators.required }),
    hito: new FormControl<HitoKey | null>(paso?.hito ?? null),
    codigoTerminal: new FormControl<string | null>(paso?.codigoTerminal ?? null),
    tiempoEstanciaMin: new FormControl(paso?.tiempoEstanciaMin ?? 0, {
      nonNullable: true, validators: [Validators.required, Validators.min(0), Validators.max(9999.99)],
    }),
  }, { validators: control => control.get('hito')?.value || control.get('codigoTerminal')?.value
    ? null : { objetivo: true } });
}

@Component({
  imports: [ReactiveFormsModule],
  templateUrl: './itinerarios.html',
  styleUrl: './itinerarios.css',
})
export class Itinerarios {
  private readonly http = inject(HttpClient);
  private readonly sesiones = inject(Sesion);
  private readonly cambios = inject(ChangeDetectorRef);
  private readonly url = apiPrefix + '/rutas';
  tipo: Tipo = 'fijas';
  get actor() { return this.sesiones.actor(); }
  lista?: Pagina<Resumen>;
  detalle?: Detalle;
  historial?: Pagina<Recorrido> & { totalCompletados: number };
  private filtrosHistorialAplicados = { q: '', sort: 'fechaInicio,desc' };
  cargando = false;
  error = '';
  aviso = '';
  editarClave?: RutaKey;
  alta = false;
  confirmarBaja = false;

  readonly filtros = new FormGroup({
    q: new FormControl('', { nonNullable: true }),
    estado: new FormControl('', { nonNullable: true }),
    municipio: new FormControl('', { nonNullable: true }),
    categoria: new FormControl('', { nonNullable: true }),
  });
  readonly columnas = {
    estadoOrigen: 'Estado', municipioOrigen: 'Municipio', nombreRuta: 'Ruta',
    duracionEstimada: 'Duración (min)', mejorHoraInicio: 'Hora de inicio',
    nivelDificultad: 'Dificultad', categoriaTematica: 'Categoría', disponible: 'Disponibilidad',
  } satisfies Record<keyof Resumen, string>;
  readonly campos = Object.keys(this.columnas) as (keyof Resumen)[];
  campo: keyof Resumen = 'nombreRuta';
  sentido = 'asc';

  readonly pasos = new FormArray<ReturnType<typeof formularioPaso>>([]);
  readonly formulario = new FormGroup({
    origen: new FormControl<Origen | null>(null, Validators.required),
    nombreRuta: new FormControl('', { nonNullable: true, validators: [nombreClave] }),
    duracionEstimada: new FormControl(30, { nonNullable: true, validators: [Validators.required, Validators.min(.01), Validators.max(999999.99)] }),
    mejorHoraInicio: new FormControl('09:00', { nonNullable: true, validators: Validators.required }),
    nivelDificultad: new FormControl('bajo', { nonNullable: true }),
    categoriaTematica: texto(),
    fechaCuraduria: new FormControl('', { nonNullable: true }),
    resenaExperto: new FormControl('', { nonNullable: true }),
    preferenciaTransporte: new FormControl('a pie', { nonNullable: true }),
    pasos: this.pasos,
  });
  readonly modos = ['a pie', 'bicicleta', 'transporte publico', 'vehiculo adaptado'];

  selector?: 'origen' | 'via' | 'punto';
  pasoSeleccion?: ReturnType<typeof formularioPaso>;
  opciones?: Pagina<Opcion>;
  readonly qSelector = new FormControl('', { nonNullable: true });

  readonly qPasos = new FormControl('', { nonNullable: true });
  readonly columnasPaso = {
    orden: 'Orden', codigoVia: 'Vía', codigoTerminal: 'Parada', hito: 'Hito',
    tiempoEstanciaMin: 'Estancia (min)', estado: 'Estado',
  } satisfies Record<keyof Paso, string>;
  readonly camposPaso = Object.keys(this.columnasPaso) as (keyof Paso)[];
  campoPaso: keyof Paso = 'orden';
  sentidoPaso = 1;
  paginaPasos = 0;
  readonly tamanoPasos = 5;

  readonly qHistorial = new FormControl('', { nonNullable: true });
  readonly columnasHistorial = { fechaInicio: 'Inicio', fechaFin: 'Fin', completado: 'Completado' };
  readonly camposHistorial = Object.keys(this.columnasHistorial) as (keyof Recorrido)[];
  campoHistorial: keyof Recorrido = 'fechaInicio';
  sentidoHistorial = 'desc';

  constructor() {
    void this.cargar();
  }

  get puedeEditar() {
    return this.tipo === 'fijas' ? this.actor?.permisos.includes('ADMIN_PATRIMONIAL') : this.actor?.tipo === 'VISITANTE';
  }

  private async ejecutar(accion: () => Promise<void>) {
    if (this.cargando) return;
    this.cargando = true;
    this.error = '';
    try {
      await accion();
    } catch (error) {
      this.error = error instanceof HttpErrorResponse ? error.error?.message ?? 'Error de comunicación.' : 'Error de comunicación.';
    } finally {
      this.cargando = false;
      this.cambios.markForCheck();
    }
  }

  cambiarTipo(tipo: Tipo) {
    this.tipo = tipo;
    this.lista = undefined;
    this.cerrarDetalle();
    return this.cargar();
  }

  private cerrarDetalle() {
    this.detalle = undefined;
    this.historial = undefined;
    this.alta = false;
    this.editarClave = undefined;
    this.confirmarBaja = false;
    this.selector = undefined;
    this.aviso = '';
  }

  private leerRutas(page: number) {
    const params = { page, sort: this.campo + ',' + this.sentido,
      ...Object.fromEntries(Object.entries(this.filtros.getRawValue()).filter(([, valor]) => valor !== '')) };
    return firstValueFrom(this.http.get<Pagina<Resumen>>(this.url + '/' + this.tipo, { params }))
      .then(rutas => { this.lista = rutas; });
  }

  cargar(page = 0) { return this.ejecutar(() => this.leerRutas(page)); }

  ordenar(campo: keyof Resumen) {
    this.sentido = campo === this.campo && this.sentido === 'asc' ? 'desc' : 'asc';
    this.campo = campo;
    return this.cargar();
  }

  private clave(ruta: RutaKey): RutaKey {
    const { estadoOrigen, municipioOrigen, nombreRuta } = ruta;
    return { estadoOrigen, municipioOrigen, nombreRuta };
  }

  private segmentos(clave: RutaKey) {
    return [clave.estadoOrigen, clave.municipioOrigen, clave.nombreRuta].map(encodeURIComponent).join('/');
  }

  ver(clave: RutaKey) {
    this.cerrarDetalle();
    return this.ejecutar(async () => {
      this.detalle = await firstValueFrom(this.http.get<Detalle>(this.url + '/' + this.tipo + '/' + this.segmentos(clave)));
      this.paginaPasos = 0;
      this.qPasos.reset();
      this.qHistorial.reset();
      await this.leerHistorial(clave, 0);
    });
  }

  abrirFormulario(detalle?: Detalle) {
    this.alta = detalle === undefined;
    this.editarClave = detalle && this.clave(detalle);
    this.selector = undefined;
    this.formulario.reset(detalle ? {
      origen: { estadoOrigen: detalle.estadoOrigen, municipioOrigen: detalle.municipioOrigen },
      nombreRuta: detalle.nombreRuta, duracionEstimada: detalle.duracionEstimada,
      mejorHoraInicio: detalle.mejorHoraInicio, nivelDificultad: detalle.nivelDificultad,
      categoriaTematica: detalle.categoriaTematica, fechaCuraduria: detalle.fechaCuraduria ?? '',
      resenaExperto: detalle.resenaExperto ?? '', preferenciaTransporte: detalle.preferenciaTransporte ?? 'a pie',
    } : undefined);
    this.pasos.clear();
    for (const paso of detalle?.pasos ?? [undefined]) this.pasos.push(formularioPaso(paso));
  }

  cancelar() {
    this.alta = false;
    this.editarClave = undefined;
    this.selector = undefined;
  }

  agregarPaso() { this.pasos.push(formularioPaso()); }

  quitarPaso(i: number) {
    this.selector = undefined;
    this.pasos.removeAt(i);
  }

  mover(i: number, destino: number) {
    if (destino < 0 || destino >= this.pasos.length) return;
    const control = this.pasos.at(i);
    this.pasos.removeAt(i);
    this.pasos.insert(destino, control);
  }

  guardar() {
    if (this.formulario.invalid) return;
    const { origen, nombreRuta, pasos, fechaCuraduria, resenaExperto, preferenciaTransporte, ...datos }
      = this.formulario.getRawValue();
    if (!origen) return;
    const entrada = {
      ...datos,
      clave: { ...origen, nombreRuta: recortarClave(nombreRuta) },
      fechaCuraduria: this.tipo === 'fijas' ? fechaCuraduria || null : null,
      resenaExperto: this.tipo === 'fijas' ? resenaExperto : null,
      preferenciaTransporte: this.tipo === 'dinamicas' ? preferenciaTransporte : null,
      pasos: pasos.map((paso, orden) => ({ ...paso, orden: orden + 1 })),
    };
    return this.ejecutar(async () => {
      const url = this.url + '/' + this.tipo;
      this.detalle = await firstValueFrom(this.editarClave
        ? this.http.put<Detalle>(url + '/' + this.segmentos(this.editarClave), entrada)
        : this.http.post<Detalle>(url, entrada));
      this.historial = undefined;
      this.cancelar();
      this.paginaPasos = 0;
      this.qPasos.reset();
      this.qHistorial.reset();
      this.aviso = 'Ruta guardada.';
      await this.leerRutas(this.lista?.page ?? 0);
      await this.leerHistorial(this.detalle, 0);
    });
  }

  eliminar() {
    const ruta = this.detalle;
    if (!ruta) return;
    return this.ejecutar(async () => {
      await firstValueFrom(this.http.delete(this.url + '/' + this.tipo + '/' + this.segmentos(ruta)));
      this.cerrarDetalle();
      this.aviso = 'Ruta eliminada.';
      await this.leerRutas(0);
    });
  }

  seleccionar(tipo: NonNullable<Itinerarios['selector']>, paso?: ReturnType<typeof formularioPaso>) {
    this.selector = tipo;
    this.pasoSeleccion = paso;
    this.qSelector.reset();
    this.opciones = undefined;
    return this.cargarOpciones();
  }

  private async opcionesDe<T>(url: string, params: Record<string, string | number>, map: (item: T) => Opcion) {
    const resultado = await firstValueFrom(this.http.get<Pagina<T>>(url, { params }));
    this.opciones = { ...resultado, items: resultado.items.map(map) };
  }

  cargarOpciones(page = 0) {
    return this.ejecutar(async () => {
      const params = { page, size: 8, q: this.qSelector.value };
      const paso = this.pasoSeleccion;
      if (this.selector === 'origen') {
        await this.opcionesDe<Origen>(this.url + '/origenes', params, origen => ({
          etiqueta: origen.municipioOrigen + ' · ' + origen.estadoOrigen,
          seleccionar: () => this.formulario.controls.origen.setValue(origen),
        }));
      } else if (this.selector === 'via' && paso) {
        await this.opcionesDe<Via>(apiPrefix + '/vias', {
          ...params, estado: 'habilitada', ...(this.tipo === 'dinamicas' ? { modo: this.formulario.controls.preferenciaTransporte.value } : {}),
        }, via => ({ etiqueta: via.codigoVia + ' · ' + via.nombreVia,
          seleccionar: () => paso.controls.codigoVia.setValue(via.codigoVia) }));
      } else if (paso) {
        await this.opcionesDe<Punto>(apiPrefix + '/trayectos/puntos', params, punto => ({
          etiqueta: punto.nombre + ' · ' + punto.clave,
          seleccionar: () => {
            if (punto.hito) paso.controls.hito.setValue(punto.hito);
            if (punto.codigoTerminal) paso.controls.codigoTerminal.setValue(punto.codigoTerminal);
          },
        }));
      }
    });
  }

  elegir(opcion: Opcion) {
    opcion.seleccionar();
    this.selector = undefined;
  }

  pasoValor(paso: Paso, campo: keyof Paso) {
    if (campo === 'hito') return paso.hito?.nombreHito ?? '—';
    return paso[campo] ?? (campo === 'estado' ? 'Disponible' : '—');
  }

  ordenarPasos(campo: keyof Paso) {
    this.sentidoPaso = this.campoPaso === campo ? -this.sentidoPaso : 1;
    this.campoPaso = campo;
    this.paginaPasos = 0;
  }

  get pasosFiltrados() {
    const q = this.qPasos.value.trim().toLowerCase();
    return (this.detalle?.pasos ?? []).filter(paso => this.camposPaso.some(campo =>
      String(this.pasoValor(paso, campo)).toLowerCase().includes(q))).sort((a, b) => {
        const x = this.pasoValor(a, this.campoPaso);
        const y = this.pasoValor(b, this.campoPaso);
        return x === y ? a.orden - b.orden : (x < y ? -1 : 1) * this.sentidoPaso;
      });
  }

  get pasosPagina() {
    const inicio = this.paginaPasos * this.tamanoPasos;
    return this.pasosFiltrados.slice(inicio, inicio + this.tamanoPasos);
  }

  private async leerHistorial(clave: RutaKey, page: number) {
    const filtros = { q: this.qHistorial.value, sort: this.campoHistorial + ',' + this.sentidoHistorial };
    this.historial = await firstValueFrom(this.http.get<Pagina<Recorrido> & { totalCompletados: number }>(
      this.url + '/' + this.segmentos(clave) + '/historial', { params: { page, ...filtros } },
    ));
    this.filtrosHistorialAplicados = filtros;
  }

  descargarHistorial(formato: 'pdf' | 'xlsx') {
    const ruta = this.detalle;
    if (!ruta || !this.historial) return;
    return this.ejecutar(async () => {
      let archivo: Blob;
      try {
        archivo = await firstValueFrom(this.http.get(
          this.url + '/' + this.segmentos(ruta) + '/historial/exportar/' + formato,
          { params: this.filtrosHistorialAplicados, responseType: 'blob' },
        ));
      } catch (error) {
        if (error instanceof HttpErrorResponse && error.error instanceof Blob) {
          const cuerpo = await error.error.text();
          let detalle;
          try { detalle = JSON.parse(cuerpo); } catch { detalle = null; }
          throw new HttpErrorResponse({ status: error.status, error: {
            message: detalle?.message ?? 'No se pudo descargar el historial.',
          } });
        }
        throw error;
      }
      const url = URL.createObjectURL(archivo);
      const enlace = document.createElement('a');
      enlace.href = url;
      enlace.download = 'historial-recorridos.' + formato;
      enlace.click();
      setTimeout(() => URL.revokeObjectURL(url), 30_000);
    });
  }

  cargarHistorial(page = 0): Promise<void> | undefined {
    const ruta = this.detalle;
    if (ruta) return this.ejecutar(() => this.leerHistorial(ruta, page));
    return undefined;
  }

  ordenarHistorial(campo: keyof Recorrido) {
    this.sentidoHistorial = campo === this.campoHistorial && this.sentidoHistorial === 'asc' ? 'desc' : 'asc';
    this.campoHistorial = campo;
    return this.cargarHistorial();
  }
}
