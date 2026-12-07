import { HttpClient, HttpErrorResponse, HttpParams } from '@angular/common/http';
import { ChangeDetectorRef, Component, inject } from '@angular/core';
import { FormArray, FormControl, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { firstValueFrom } from 'rxjs';
import { apiPrefix, HitoKey, Pagina } from '../../shared/api';
import { Actor, Sesion } from '../../shared/sesion';

interface Via {
  codigoVia: string;
  nombreVia: string;
  tipoVia: string;
  condicionTerreno: string;
  desnivelPendiente3d: number;
  estadoVia: string;
  modos: string[];
}

interface Punto {
  nombre: string;
  clave: string;
  hito: HitoKey | null;
  codigoTerminal: string | null;
}

interface Segmento {
  desdeOrden: number;
  hastaOrden: number;
  codigoVia: string;
  distanciaHorizontalM: number | null;
  diferenciaAltitudM: number | null;
  distancia3dM: number | null;
  minutosMarcha: number | null;
  estadoOrigen: string | null;
  estadoDestino: string | null;
}

interface Estimacion {
  segmentos: Segmento[];
  minutosMarcha: number | null;
  minutosEstancia: number;
  minutosTotal: number | null;
}

function pasoForm() {
  return new FormGroup({
    codigoVia: new FormControl('', { nonNullable: true, validators: [Validators.required] }),
    punto: new FormControl<Punto | null>(null, Validators.required),
    tiempoEstanciaMin: new FormControl(0, { nonNullable: true, validators: [Validators.required, Validators.min(0)] }),
  });
}

@Component({
  imports: [ReactiveFormsModule],
  templateUrl: './infraestructura.html',
  styleUrl: './infraestructura.css',
})
export class Infraestructura {
  private readonly cambios = inject(ChangeDetectorRef);
  private readonly http = inject(HttpClient);
  private readonly sesion = inject(Sesion);
  private readonly viasUrl = apiPrefix + '/vias';
  readonly tipos = ['calle', 'avenida', 'bulevar', 'camineria', 'sendero', 'puente'];
  readonly estados = ['habilitada', 'cierre total por mantenimiento'];
  readonly modos = ['a pie', 'bicicleta', 'transporte publico', 'vehiculo adaptado'];
  readonly columnasVia: { campo: keyof Via; titulo: string }[] = [
    { campo: 'codigoVia', titulo: 'Código' }, { campo: 'nombreVia', titulo: 'Vía' },
    { campo: 'tipoVia', titulo: 'Tipo' }, { campo: 'condicionTerreno', titulo: 'Terreno' },
    { campo: 'desnivelPendiente3d', titulo: 'Pendiente registrada' }, { campo: 'estadoVia', titulo: 'Estado' },
    { campo: 'modos', titulo: 'Modos' },
  ];
  readonly columnasSegmento = [
    ['desdeOrden', 'Desde'], ['hastaOrden', 'Hasta'], ['codigoVia', 'Vía de llegada'],
    ['distanciaHorizontalM', 'Horizontal (m)'], ['diferenciaAltitudM', 'Desnivel (m)'],
    ['distancia3dM', 'Distancia 3D (m)'], ['minutosMarcha', 'Marcha (min)'],
    ['estadoOrigen', 'Problema de origen'], ['estadoDestino', 'Problema de destino'],
  ] as const;

  actor?: Actor;
  errorSesion = '';
  readonly credenciales = new FormGroup({
    identificador: new FormControl('', { nonNullable: true, validators: Validators.required }),
    contrasena: new FormControl('', { nonNullable: true, validators: Validators.required }),
    codigoLicencia: new FormControl('', { nonNullable: true }),
  });

  vias?: Pagina<Via>;
  cargandoVias = false;
  errorVias = '';
  campoVia: keyof Via = 'codigoVia';
  sentidoVia = 'asc';
  readonly filtros = new FormGroup({
    q: new FormControl('', { nonNullable: true }),
    tipo: new FormControl('', { nonNullable: true }),
    estado: new FormControl('', { nonNullable: true }),
    modo: new FormControl('', { nonNullable: true }),
  });
  readonly formularioVia = new FormGroup({
    codigoVia: new FormControl('', { nonNullable: true, validators: [Validators.required, Validators.pattern('[A-Za-z0-9_.-]{1,50}')] }),
    nombreVia: new FormControl('', { nonNullable: true, validators: [Validators.required, Validators.maxLength(150)] }),
    tipoVia: new FormControl(this.tipos[0], { nonNullable: true }),
    condicionTerreno: new FormControl('', { nonNullable: true, validators: [Validators.required, Validators.maxLength(100)] }),
    desnivelPendiente3d: new FormControl(0, { nonNullable: true, validators: [Validators.required, Validators.min(-9999.99), Validators.max(9999.99)] }),
    estadoVia: new FormControl(this.estados[0], { nonNullable: true }),
    modos: new FormControl<string[]>([], { nonNullable: true }),
  });
  formularioAbierto = false;
  edicion = false;
  guardando = false;
  borrarCodigo?: string;
  avisoVia = '';
  errorFormulario = '';

  readonly pasos = new FormArray([pasoForm(), pasoForm()]);
  readonly trayecto = new FormGroup({
    modo: new FormControl(this.modos[0], { nonNullable: true }),
    pasos: this.pasos,
  });
  seleccion?: ReturnType<typeof pasoForm>;
  puntos?: Pagina<Punto>;
  cargandoPuntos = false;
  errorPuntos = '';
  readonly buscarPunto = new FormControl('', { nonNullable: true });
  estimacion?: Estimacion;
  calculando = false;
  errorEstimacion = '';
  readonly buscarSegmento = new FormControl('', { nonNullable: true });
  campoSegmento: keyof Segmento = 'desdeOrden';
  sentidoSegmento = 1;
  paginaSegmentos = 0;
  readonly tamanoSegmentos = 5;

  constructor() {
    this.sesion.consultar().subscribe({
      next: actor => {
        this.actor = actor;
        this.cambios.markForCheck();
      },
      error: () => undefined,
    });
    void this.cargarVias();
    this.trayecto.valueChanges.subscribe(() => this.estimacion = undefined);
  }

  get operador() { return this.actor?.permisos.includes('OPERADOR_TRANSPORTE'); }

  private mensaje(error: unknown) {
    return error instanceof HttpErrorResponse
      ? error.error?.message ?? 'No se pudo completar la solicitud.'
      : 'No se pudo completar la solicitud.';
  }

  async iniciar() {
    this.errorSesion = '';
    try {
      this.actor = await firstValueFrom(this.sesion.iniciar(this.credenciales.getRawValue()));
    } catch (error) {
      this.errorSesion = this.mensaje(error);
    } finally {
      this.credenciales.controls.contrasena.reset();
      this.cambios.markForCheck();
    }
  }

  async cerrar() {
    try {
      await firstValueFrom(this.sesion.cerrar());
      this.actor = undefined;
      this.formularioAbierto = false;
      this.borrarCodigo = undefined;
    } catch (error) {
      this.errorSesion = this.mensaje(error);
    } finally {
      this.cambios.markForCheck();
    }
  }

  async cargarVias(page = 0) {
    this.cargandoVias = true;
    this.errorVias = '';
    let params = new HttpParams({ fromObject: { page, sort: this.campoVia + ',' + this.sentidoVia } });
    for (const [campo, valor] of Object.entries(this.filtros.getRawValue())) {
      if (valor) params = params.set(campo, valor);
    }
    try {
      this.vias = await firstValueFrom(this.http.get<Pagina<Via>>(this.viasUrl, { params }));
    } catch (error) {
      this.errorVias = this.mensaje(error);
    } finally {
      this.cargandoVias = false;
      this.cambios.markForCheck();
    }
  }

  ordenarVia(campo: keyof Via) {
    this.sentidoVia = this.campoVia === campo && this.sentidoVia === 'asc' ? 'desc' : 'asc';
    this.campoVia = campo;
    void this.cargarVias();
  }

  mostrarValor(valor: Via[keyof Via]) {
    return Array.isArray(valor) ? valor.join(', ') || '—' : valor;
  }

  abrirVia(via?: Via) {
    this.edicion = via !== undefined;
    this.formularioVia.reset(via);
    this.formularioAbierto = true;
    this.errorFormulario = '';
    this.avisoVia = '';
  }

  marcarModo(modo: string, marcado: boolean) {
    const control = this.formularioVia.controls.modos;
    control.setValue(marcado ? [...control.value, modo] : control.value.filter(valor => valor !== modo));
  }

  async guardarVia() {
    if (this.formularioVia.invalid || this.guardando) return;
    this.guardando = true;
    this.errorFormulario = '';
    const via = this.formularioVia.getRawValue();
    try {
      await firstValueFrom(this.edicion
        ? this.http.put<Via>(this.viasUrl + '/' + encodeURIComponent(via.codigoVia), via)
        : this.http.post<Via>(this.viasUrl, via));
      this.formularioAbierto = false;
      this.avisoVia = 'Vía guardada.';
      await this.cargarVias(this.vias?.page ?? 0);
    } catch (error) {
      this.errorFormulario = this.mensaje(error);
    } finally {
      this.guardando = false;
      this.cambios.markForCheck();
    }
  }

  async eliminarVia(codigo: string) {
    this.guardando = true;
    this.errorFormulario = '';
    try {
      await firstValueFrom(this.http.delete<void>(this.viasUrl + '/' + encodeURIComponent(codigo)));
      this.borrarCodigo = undefined;
      this.avisoVia = 'Vía eliminada.';
      await this.cargarVias();
    } catch (error) {
      this.errorFormulario = this.mensaje(error);
    } finally {
      this.guardando = false;
      this.cambios.markForCheck();
    }
  }

  abrirPuntos(paso: ReturnType<typeof pasoForm>) {
    this.seleccion = paso;
    this.buscarPunto.reset();
    this.puntos = undefined;
    void this.cargarPuntos();
  }

  async cargarPuntos(page = 0) {
    this.errorPuntos = '';
    this.cargandoPuntos = true;
    try {
      this.puntos = await firstValueFrom(this.http.get<Pagina<Punto>>(apiPrefix + '/trayectos/puntos', {
        params: { page, size: 6, q: this.buscarPunto.value },
      }));
    } catch (error) {
      this.errorPuntos = this.mensaje(error);
    } finally {
      this.cargandoPuntos = false;
      this.cambios.markForCheck();
    }
  }

  elegirPunto(punto: Punto) {
    this.seleccion?.controls.punto.setValue(punto);
    this.seleccion = undefined;
  }

  agregarPaso() { this.pasos.push(pasoForm()); }

  quitarPaso(indice: number) {
    this.seleccion = undefined;
    this.pasos.removeAt(indice);
  }

  async estimar() {
    if (this.trayecto.invalid || this.calculando) return;
    this.calculando = true;
    this.errorEstimacion = '';
    const solicitud = this.trayecto.getRawValue();
    try {
      this.estimacion = await firstValueFrom(this.http.post<Estimacion>(apiPrefix + '/trayectos/estimacion', {
        modo: solicitud.modo,
        pasos: solicitud.pasos.map(({ codigoVia, tiempoEstanciaMin, punto }, i) => ({
          orden: i + 1, codigoVia, tiempoEstanciaMin, hito: punto?.hito, codigoTerminal: punto?.codigoTerminal,
        })),
      }));
      this.paginaSegmentos = 0;
    } catch (error) {
      this.errorEstimacion = this.mensaje(error);
    } finally {
      this.calculando = false;
      this.cambios.markForCheck();
    }
  }

  ordenarSegmentos(campo: keyof Segmento) {
    this.sentidoSegmento = this.campoSegmento === campo ? -this.sentidoSegmento : 1;
    this.campoSegmento = campo;
    this.paginaSegmentos = 0;
  }

  get segmentosFiltrados() {
    const q = this.buscarSegmento.value.trim().toLowerCase();
    return (this.estimacion?.segmentos ?? [])
      .filter(segmento => Object.values(segmento).some(valor => String(valor ?? '').toLowerCase().includes(q)))
      .sort((a, b) => {
        const x = a[this.campoSegmento];
        const y = b[this.campoSegmento];
        if (x === y) return a.desdeOrden - b.desdeOrden;
        if (x === null) return 1;
        if (y === null) return -1;
        return (x < y ? -1 : 1) * this.sentidoSegmento;
      });
  }

  get segmentosPagina() {
    const offset = this.paginaSegmentos * this.tamanoSegmentos;
    return this.segmentosFiltrados.slice(offset, offset + this.tamanoSegmentos);
  }
}
