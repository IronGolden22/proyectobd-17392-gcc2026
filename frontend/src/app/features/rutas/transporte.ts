import { ChangeDetectorRef, Component, inject } from '@angular/core';
import { HttpClient, HttpErrorResponse } from '@angular/common/http';
import { FormArray, FormControl, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { firstValueFrom } from 'rxjs';
import { apiPrefix, HitoKey, Pagina } from '../../shared/api';
import { Actor, Sesion } from '../../shared/sesion';

interface Cercania { hito: HitoKey; distanciaMetros: number; }
interface Punto { hito: HitoKey | null; nombre: string; clave: string; }
interface Via { codigoVia: string; nombreVia: string; estadoVia: string; }
interface Opcion { etiqueta: string; elegir: () => void; }

const equipo = {
  tieneTecho: 'Marquesina o techo', iluminacionNocturna: 'Iluminación nocturna',
  tieneTaquilla: 'Taquilla', vigilanciaPermanente: 'Vigilancia permanente',
  estacionamientoTransferencia: 'Estacionamiento de transferencia',
};
const camposEquipo = Object.keys(equipo) as (keyof typeof equipo)[];

function texto(valor = '') { return new FormControl(valor, { nonNullable: true, validators: Validators.required }); }
function numero(valor: number) { return new FormControl(valor, { nonNullable: true, validators: Validators.required }); }
function booleano() { return new FormControl(false, { nonNullable: true }); }
function cercaniaForm(cercania?: Cercania) {
  return new FormGroup({
    hito: new FormControl<HitoKey | null>(cercania?.hito ?? null, Validators.required),
    distanciaMetros: new FormControl(cercania?.distanciaMetros ?? 1, {
      nonNullable: true, validators: [Validators.required, Validators.min(.01), Validators.max(999999.99)],
    }),
  });
}

function paradaForm() {
  return new FormGroup({
    codigoTerminal: new FormControl('', { nonNullable: true, validators: [
      Validators.required, Validators.pattern('[A-Za-z0-9][A-Za-z0-9_.-]{0,49}'),
    ] }),
    nombreDescriptivo: texto(),
    modalidadTransporte: texto('autobus superficial'),
    tarifaBasicaBs: new FormControl('0.00', { nonNullable: true, validators: [
      Validators.required, Validators.pattern('[0-9]{1,10}(\\.[0-9]{1,2})?'),
    ] }),
    nivelAccesibilidad: texto(),
    latitud: numero(0),
    longitud: numero(0),
    altitudMsnm: numero(0),
    horaApertura: texto('06:00'),
    horaCierre: texto('19:00'),
    estadoDisponibilidad: texto('activa'),
    frecuenciaPasoMin: numero(10),
    capacidadMaxEspera: numero(50),
    tieneTecho: booleano(), iluminacionNocturna: booleano(), tieneTaquilla: booleano(),
    vigilanciaPermanente: booleano(), estacionamientoTransferencia: booleano(),
    codigoVia: texto(),
    cercanias: new FormArray<ReturnType<typeof cercaniaForm>>([]),
  });
}
type Entrada = ReturnType<ReturnType<typeof paradaForm>['getRawValue']>;
type Resumen = Omit<Entrada, 'cercanias'> & { disponibleTransbordo: boolean };
type Parada = Resumen & { cercanias: Cercania[] };

@Component({
  imports: [ReactiveFormsModule],
  templateUrl: './transporte.html',
  styleUrls: ['./infraestructura.css', './transporte.css'],
})
export class Transporte {
  private readonly http = inject(HttpClient);
  private readonly sesiones = inject(Sesion);
  private readonly cambios = inject(ChangeDetectorRef);
  private readonly url = apiPrefix + '/paradas';
  readonly modalidades = ['metro', 'ferrocarril', 'autobus superficial', 'teleferico', 'transporte acuatico'];
  readonly estados = ['activa', 'en mantenimiento', 'fuera de servicio'];
  readonly equipo = equipo;
  readonly camposEquipo = camposEquipo;
  readonly columnas = {
    codigoTerminal: 'Terminal', nombreDescriptivo: 'Parada',
    modalidadTransporte: 'Modalidad', nivelAccesibilidad: 'Accesibilidad',
    capacidadMaxEspera: 'Aforo', horaApertura: 'Apertura', horaCierre: 'Cierre',
    estadoDisponibilidad: 'Estado', disponibleTransbordo: 'Transbordo',
  };
  readonly campos = Object.keys(this.columnas) as (keyof typeof this.columnas)[];
  orden: keyof Resumen = 'codigoTerminal';
  sentido = 'asc';
  actor?: Actor;
  cargando = false;
  error = '';
  aviso = '';
  lista?: Pagina<Resumen>;
  detalle?: Parada;
  alta = false;
  editarCodigo?: string;
  confirmarBaja = false;
  selector?: 'via' | 'hito';
  seleccionCercania?: ReturnType<typeof cercaniaForm>;
  opciones?: Pagina<Opcion>;
  readonly qSelector = new FormControl('', { nonNullable: true });
  readonly qCercanias = new FormControl('', { nonNullable: true });
  paginaCercanias = 0;
  readonly tamanoCercanias = 5;
  ordenCercanias: 'hito' | 'distanciaMetros' = 'hito';
  sentidoCercanias = 1;

  readonly credenciales = new FormGroup({
    identificador: texto(), contrasena: texto(), codigoLicencia: new FormControl('', { nonNullable: true }),
  });
  readonly filtros = new FormGroup({
    q: new FormControl('', { nonNullable: true }), modalidad: new FormControl('', { nonNullable: true }),
    accesibilidad: new FormControl('', { nonNullable: true }), equipamiento: new FormControl('', { nonNullable: true }),
    disponible: new FormControl('', { nonNullable: true }),
  });
  readonly formulario = paradaForm();
  readonly cercanias = this.formulario.controls.cercanias;

  constructor() {
    this.sesiones.consultar().subscribe({
      next: actor => { this.actor = actor; this.cambios.markForCheck(); },
      error: () => undefined,
    });
    void this.cargar();
  }

  get operador() { return this.actor?.permisos.includes('OPERADOR_TRANSPORTE'); }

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

  iniciar() {
    return this.ejecutar(async () => {
      try {
        this.actor = await firstValueFrom(this.sesiones.iniciar(this.credenciales.getRawValue()));
      } finally {
        this.credenciales.controls.contrasena.reset();
      }
    });
  }

  cerrar() {
    return this.ejecutar(async () => {
      await firstValueFrom(this.sesiones.cerrar());
      this.actor = undefined;
      this.cancelar();
      this.confirmarBaja = false;
    });
  }

  private async leerParadas(page: number) {
    const params = { page, sort: this.orden + ',' + this.sentido,
      ...Object.fromEntries(Object.entries(this.filtros.getRawValue()).filter(([, valor]) => valor !== '')) };
    this.lista = await firstValueFrom(this.http.get<Pagina<Resumen>>(this.url, { params }));
  }

  cargar(page = 0) { return this.ejecutar(() => this.leerParadas(page)); }

  ordenar(campo: keyof Resumen) {
    this.sentido = campo === this.orden && this.sentido === 'asc' ? 'desc' : 'asc';
    this.orden = campo;
    return this.cargar();
  }

  private mostrarDetalle(parada: Parada) {
    this.detalle = parada;
    this.paginaCercanias = 0;
    this.qCercanias.reset();
    this.confirmarBaja = false;
  }

  ver(codigo: string) {
    return this.ejecutar(async () => {
      this.cancelar();
      this.aviso = '';
      this.mostrarDetalle(await firstValueFrom(this.http.get<Parada>(this.url + '/' + encodeURIComponent(codigo))));
    });
  }

  abrir(parada?: Parada) {
    this.alta = !parada;
    this.editarCodigo = parada?.codigoTerminal;
    this.confirmarBaja = false;
    this.selector = undefined;
    this.aviso = '';
    this.cercanias.clear();
    this.formulario.reset(parada);
    for (const item of parada?.cercanias ?? []) this.cercanias.push(cercaniaForm(item));
  }

  cancelar() {
    this.alta = false;
    this.editarCodigo = undefined;
    this.selector = undefined;
  }

  agregarCercania() { this.cercanias.push(cercaniaForm()); }

  quitarCercania(i: number) {
    this.selector = undefined;
    this.cercanias.removeAt(i);
  }

  guardar() {
    if (this.formulario.invalid) return;
    const parada = this.formulario.getRawValue();
    return this.ejecutar(async () => {
      const salida = await firstValueFrom(this.editarCodigo
        ? this.http.put<Parada>(this.url + '/' + encodeURIComponent(this.editarCodigo), parada)
        : this.http.post<Parada>(this.url, parada));
      this.cancelar();
      this.mostrarDetalle(salida);
      this.aviso = 'Parada guardada.';
      await this.leerParadas(this.lista?.page ?? 0);
    });
  }

  eliminar() {
    const parada = this.detalle;
    if (parada) {
      void this.ejecutar(async () => {
        await firstValueFrom(this.http.delete(this.url + '/' + encodeURIComponent(parada.codigoTerminal)));
        this.detalle = undefined;
        this.confirmarBaja = false;
        this.aviso = 'Parada eliminada.';
        await this.leerParadas(0);
      });
    }
  }

  seleccionar(tipo: 'via' | 'hito', cercania?: ReturnType<typeof cercaniaForm>) {
    this.selector = tipo;
    this.seleccionCercania = cercania;
    this.qSelector.reset();
    this.opciones = undefined;
    return this.cargarOpciones();
  }

  cargarOpciones(page = 0) {
    return this.ejecutar(async () => {
      const params = { page, size: 12, q: this.qSelector.value };
      if (this.selector === 'via') {
        const resultado = await firstValueFrom(this.http.get<Pagina<Via>>(apiPrefix + '/vias', { params }));
        this.opciones = { ...resultado, items: resultado.items.map(via => ({
          etiqueta: via.codigoVia + ' · ' + via.nombreVia + ' · ' + via.estadoVia,
          elegir: () => this.formulario.controls.codigoVia.setValue(via.codigoVia),
        })) };
      } else {
        const resultado = await firstValueFrom(this.http.get<Pagina<Punto>>(apiPrefix + '/trayectos/puntos', { params }));
        this.opciones = { ...resultado, items: resultado.items.filter(p => p.hito).map(punto => ({
          etiqueta: punto.clave, elegir: () => this.seleccionCercania?.controls.hito.setValue(punto.hito),
        })) };
      }
    });
  }

  elegir(opcion: Opcion) {
    opcion.elegir();
    this.selector = undefined;
  }

  hitoTexto(hito: HitoKey) {
    return [hito.nombreHito, hito.parroquia, hito.municipio, hito.estado].join(' · ');
  }

  ordenarCercanias(campo: 'hito' | 'distanciaMetros') {
    this.sentidoCercanias = this.ordenCercanias === campo ? -this.sentidoCercanias : 1;
    this.ordenCercanias = campo;
    this.paginaCercanias = 0;
  }

  get cercaniasFiltradas() {
    const q = this.qCercanias.value.trim().toLowerCase();
    return (this.detalle?.cercanias ?? []).filter(c =>
      this.hitoTexto(c.hito).toLowerCase().includes(q) || String(c.distanciaMetros).includes(q))
      .sort((a, b) => {
        const hito = this.hitoTexto(a.hito).localeCompare(this.hitoTexto(b.hito));
        return this.ordenCercanias === 'hito'
          ? hito * this.sentidoCercanias
          : (a.distanciaMetros - b.distanciaMetros) * this.sentidoCercanias || hito;
      });
  }

  get cercaniasPagina() {
    const inicio = this.paginaCercanias * this.tamanoCercanias;
    return this.cercaniasFiltradas.slice(inicio, inicio + this.tamanoCercanias);
  }
}
