import { RouterLink } from '@angular/router';
import { HttpClient, HttpErrorResponse } from '@angular/common/http';
import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { Routes } from '@angular/router';
import { finalize, map, Observable, Subscription } from 'rxjs';
import { toSignal } from '@angular/core/rxjs-interop';
import { CotizacionExperiencia } from './cotizacion';
import { OpcionPromocion, SelectorPromocion } from './selector-promocion';
import { apiPrefix, ExperienciaKey, GuiaKey, HitoKey, Pagina, RutaKey } from '../../shared/api';
import { Actor, Sesion } from '../../shared/sesion';

interface Experiencia {
  clave: ExperienciaKey;
  fechaVencimiento: string;
  descripcion: string;
  precioBase: string;
  porcentaje: string;
  cupo: number;
  codigo: string | null;
  rifComercio: string;
  guia: GuiaKey;
  ruta: RutaKey;
  ofertable: boolean;
  gestionable: boolean;
}

interface Detalle extends Experiencia {
  hitos: HitoKey[];
}

@Component({
  selector: 'app-experiencias',
  imports: [ReactiveFormsModule, CotizacionExperiencia, SelectorPromocion, RouterLink],
  templateUrl: './experiencias.html',
  styleUrl: './experiencias.css',
})
export class Experiencias {
  private readonly fb = inject(FormBuilder).nonNullable;
  private readonly http = inject(HttpClient);
  private readonly sesion = inject(Sesion);
  private readonly url = apiPrefix + '/experiencias';
  private consulta?: Subscription;

  readonly actor = signal<Actor | null>(null);
  readonly pagina = signal<Pagina<Experiencia> | null>(null);
  readonly detalle = signal<Detalle | null>(null);
  readonly error = signal('');
  readonly aviso = signal('');
  readonly cargando = signal(false);
  readonly enviando = signal(false);
  readonly formularioVisible = signal(false);
  readonly claveEdicion = signal<ExperienciaKey | null>(null);
  readonly login = this.fb.group({
    identificador: ['', Validators.required], contrasena: ['', Validators.required], codigoLicencia: '',
  });
  readonly filtros = this.fb.group({ q: ['', Validators.maxLength(200)], mias: false, size: 20 });
  readonly campos = [
    { campo: 'titulo', etiqueta: 'Experiencia' },
    { campo: 'ruta', etiqueta: 'Ruta' },
    { campo: 'fechaActivacion', etiqueta: 'Activación' },
    { campo: 'fechaVencimiento', etiqueta: 'Vencimiento' },
    { campo: 'precioBase', etiqueta: 'Precio (Bs)' },
    { campo: 'porcentaje', etiqueta: 'Descuento' },
    { campo: 'cupo', etiqueta: 'Cupo' },
  ];
  readonly orden = signal({ campo: 'titulo', sentido: 'asc' });
  readonly formulario = this.fb.group({
    clave: this.fb.group({ titulo: this.texto('', 150), fechaActivacion: ['', Validators.required] }),
    fechaVencimiento: ['', Validators.required],
    descripcion: this.texto('', 10000),
    precioBase: ['', [Validators.required, Validators.pattern(/^[0-9]{1,10}(\.[0-9]{1,2})?$/)]],
    porcentaje: ['0', [Validators.required, Validators.pattern(/^[0-9]{1,3}(\.[0-9]{1,2})?$/)]],
    cupo: [1, [Validators.required, Validators.min(1)]],
    codigo: ['', Validators.maxLength(40)],
    rifComercio: this.texto('', 20),
    guia: this.fb.group({ nroRtn: this.texto('', 30), codLicencia: this.texto('', 30) }),
    ruta: this.fb.group({
      estadoOrigen: this.texto('', 100), municipioOrigen: this.texto('', 100), nombreRuta: this.texto('', 150),
    }),
    hitos: this.fb.array([this.grupoHito()]),
  });

  readonly rutaSeleccionada = toSignal(this.formulario.controls.ruta.valueChanges.pipe(
    map(() => this.formulario.controls.ruta.getRawValue())
  ), { initialValue: this.formulario.controls.ruta.getRawValue() });

  elegirRuta(opcion: OpcionPromocion) {
    if (!opcion.ruta || !opcion.guia) return;
    const anterior = this.rutaSeleccionada();
    if (anterior.estadoOrigen !== opcion.ruta.estadoOrigen || anterior.municipioOrigen !== opcion.ruta.municipioOrigen
        || anterior.nombreRuta !== opcion.ruta.nombreRuta) {
      const hitos = this.formulario.controls.hitos;
      hitos.clear();
      this.agregarHito();
    }
    this.formulario.controls.ruta.setValue(opcion.ruta);
    this.formulario.controls.guia.setValue(opcion.guia);
  }

  elegirHito(indice: number, opcion: OpcionPromocion) {
    if (opcion.hito) this.formulario.controls.hitos.at(indice).setValue(opcion.hito);
  }

  constructor() {
    this.sesion.consultar().subscribe({
      next: (actor) => { this.actor.set(actor); this.buscar(); },
      error: (error: HttpErrorResponse) => {
        if (error.status !== 401) this.fallo(error);
      },
    });
  }

  entrar() {
    if (this.login.invalid) return;
    const datos = this.login.getRawValue();
    this.operar(this.sesion.iniciar({ ...datos, codigoLicencia: datos.codigoLicencia || undefined }), (actor) => {
      this.actor.set(actor);
      this.login.controls.contrasena.reset();
      this.buscar();
    });
  }

  salir() {
    this.operar(this.sesion.cerrar(), () => {
      this.consulta?.unsubscribe();
      this.actor.set(null);
      this.pagina.set(null);
      this.detalle.set(null);
      this.aviso.set('');
      this.cerrarFormulario();
    });
  }

  buscar(page = 0) {
    if (this.filtros.invalid) return;
    this.consulta?.unsubscribe();
    this.cargando.set(true);
    this.error.set('');
    const { campo, sentido } = this.orden();
    this.consulta = this.http.get<Pagina<Experiencia>>(this.url, {
      params: { ...this.filtros.getRawValue(), page, sort: campo + ',' + sentido },
    }).pipe(finalize(() => this.cargando.set(false))).subscribe({
      next: (pagina) => this.pagina.set(pagina),
      error: (error) => { this.pagina.set(null); this.fallo(error); },
    });
  }

  ordenar(campo: string) {
    const actual = this.orden();
    this.orden.set({ campo, sentido: actual.campo === campo && actual.sentido === 'asc' ? 'desc' : 'asc' });
    this.buscar();
  }

  abrir(clave: ExperienciaKey) {
    this.operar(this.http.get<Detalle>(this.recurso(clave)), (datos) => this.detalle.set(datos));
  }

  nuevo() {
    this.preparar();
  }

  editar(datos: Detalle) {
    this.preparar(datos);
  }

  cerrarFormulario() {
    this.formularioVisible.set(false);
    this.claveEdicion.set(null);
  }

  puedeCrear() {
    const tipo = this.actor()?.tipo;
    return tipo === 'COMERCIO_ALIADO' || tipo === 'GUIA_TURISTICO';
  }

  agregarHito() {
    this.formulario.controls.hitos.push(this.grupoHito());
  }

  quitarHito(indice: number) {
    this.formulario.controls.hitos.removeAt(indice);
  }

  guardar() {
    if (this.formulario.invalid) {
      this.formulario.markAllAsTouched();
      this.error.set('Completa los campos obligatorios y revisa los formatos del formulario.');
      return;
    }
    const datos = this.formulario.getRawValue();
    if (datos.fechaVencimiento <= datos.clave.fechaActivacion) {
      this.error.set('El vencimiento debe ser posterior a la activación.');
      return;
    }
    if (Number(datos.porcentaje) > 100) {
      this.error.set('El descuento debe estar entre 0 y 100 %.'); return;
    }
    const clave = this.claveEdicion();
    const entrada = { ...datos, codigo: datos.codigo === '' ? null : datos.codigo };
    const peticion = clave ? this.http.put<ExperienciaKey>(this.recurso(clave), entrada)
      : this.http.post<ExperienciaKey>(this.url, entrada);
    this.operar(peticion, (guardada) => {
      this.cerrarFormulario();
      this.aviso.set('Experiencia guardada.');
      this.buscar(this.pagina()?.page ?? 0);
      this.abrir(guardada);
    });
  }

  eliminar(datos: Detalle) {
    if (!window.confirm('¿Eliminar «' + datos.clave.titulo + '»?')) return;
    this.operar(this.http.delete<void>(this.recurso(datos.clave)), () => {
      this.detalle.set(null);
      this.cerrarFormulario();
      this.aviso.set('Experiencia eliminada.');
      this.buscar();
    });
  }

  private preparar(datos?: Detalle) {
    this.error.set('');
    this.formulario.reset();
    this.claveEdicion.set(datos?.clave ?? null);
    const identidad = this.actor();
    if (identidad?.tipo === 'COMERCIO_ALIADO') this.formulario.controls.rifComercio.setValue(identidad.identificador);
    if (identidad?.tipo === 'GUIA_TURISTICO') {
      this.formulario.controls.guia.setValue({ nroRtn: identidad.identificador, codLicencia: identidad.codigoLicencia ?? '' });
    }
    const hitos = this.formulario.controls.hitos;
    hitos.clear();
    for (const hito of datos?.hitos ?? [undefined]) hitos.push(this.grupoHito(hito));
    if (datos) this.formulario.patchValue({ ...datos, codigo: datos.codigo ?? '' });
    this.formularioVisible.set(true);
  }

  private grupoHito(hito?: HitoKey) {
    return this.fb.group({
      estado: this.texto(hito?.estado ?? '', 100), municipio: this.texto(hito?.municipio ?? '', 100),
      parroquia: this.texto(hito?.parroquia ?? '', 100), nombreHito: this.texto(hito?.nombreHito ?? '', 150),
    });
  }

  private texto(valor: string, maximo: number) {
    return this.fb.control(valor, [Validators.required, Validators.maxLength(maximo)]);
  }

  private recurso(clave: ExperienciaKey) {
    return this.url + '/' + encodeURIComponent(clave.titulo) + '/' + encodeURIComponent(clave.fechaActivacion);
  }

  private operar<T>(peticion: Observable<T>, exito: (valor: T) => void) {
    this.error.set('');
    this.enviando.set(true);
    peticion.pipe(finalize(() => this.enviando.set(false))).subscribe({
      next: exito, error: (error) => this.fallo(error),
    });
  }

  private fallo(error: HttpErrorResponse) {
    this.error.set(error.error?.message ?? 'No se pudo completar la solicitud.');
    if (error.status === 401 && this.actor()) {
      this.actor.set(null);
      this.pagina.set(null);
      this.detalle.set(null);
      this.cerrarFormulario();
    }
  }
}

export const promocionesRoutes: Routes = [{ path: 'experiencias', component: Experiencias }];
