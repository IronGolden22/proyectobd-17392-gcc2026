import { HttpClient, HttpErrorResponse } from '@angular/common/http';
import { DatePipe } from '@angular/common';
import { Component, DestroyRef, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { RouterLink, Routes } from '@angular/router';
import { finalize, Observable, Subscription } from 'rxjs';
import { apiPrefix, HitoKey, Pagina } from '../../shared/api';
import { Actor, Sesion } from '../../shared/sesion';

type TipoUbicacion = 'via' | 'hito' | 'ambos';

interface Ubicacion {
  etiqueta: string;
  codigoVia?: string;
  hito?: HitoKey;
}

interface Alta {
  nroReporte: number;
  estado: string;
}

interface Incidencia extends Alta {
  descripcion: string;
  deteccion: string;
  resolucionEstimada: string;
  severidad: 'bajo' | 'medio' | 'critico';
  codigoVia: string | null;
  hito: HitoKey | null;
}

@Component({
  selector: 'app-incidencias',
  imports: [DatePipe, ReactiveFormsModule, RouterLink],
  styleUrls: ['./experiencias.css', './incidencias.css'],
  templateUrl: './incidencias.html',
})
export class Incidencias {
  private readonly sesion = inject(Sesion);
  private readonly http = inject(HttpClient);
  private readonly destruir = inject(DestroyRef);
  private readonly fb = inject(FormBuilder).nonNullable;
  private readonly api = apiPrefix + '/incidencias';
  private consulta?: Subscription;
  private consultaUbicaciones?: Subscription;
  readonly actor = signal<Actor | null>(null);
  readonly error = signal('');
  readonly errorUbicacion = signal('');
  readonly aviso = signal('');
  readonly enviando = signal(false);
  readonly cargando = signal(false);
  readonly cargandoUbicaciones = signal(false);
  readonly pagina = signal<Pagina<Incidencia> | null>(null);
  readonly opciones = signal<Pagina<Ubicacion> | null>(null);
  readonly seleccionVia = signal<Ubicacion | null>(null);
  readonly seleccionHito = signal<Ubicacion | null>(null);
  readonly detalle = signal<Incidencia | null>(null);
  readonly orden = signal({ campo: 'deteccion', sentido: 'desc' });
  readonly login = this.fb.group({
    identificador: ['', Validators.required], contrasena: ['', Validators.required], codigoLicencia: '',
  });
  readonly filtros = this.fb.group({ q: ['', Validators.maxLength(200)], size: 20 });
  readonly busquedaUbicacion = this.fb.group({
    q: ['', Validators.maxLength(200)], tipo: this.fb.control<'via' | 'hito'>('via'), orden: 'asc',
  });
  readonly formulario = this.fb.group({
    tipo: this.fb.control<TipoUbicacion>('via'),
    deteccion: ['', Validators.required],
    resolucionEstimada: ['', Validators.required],
    severidad: ['bajo', Validators.required],
    descripcion: ['', [Validators.required, Validators.maxLength(4000)]],
  });
  readonly columnas = [
    { campo: 'nroReporte', nombre: 'Folio' }, { campo: 'deteccion', nombre: 'Detección' },
    { campo: 'resolucionEstimada', nombre: 'Resolución estimada' }, { campo: 'ubicacion', nombre: 'Ubicación' },
    { campo: 'descripcion', nombre: 'Descripción' }, { campo: 'severidad', nombre: 'Severidad' },
    { campo: 'estado', nombre: 'Estado' },
  ];

  constructor() {
    this.sesion.consultar().pipe(takeUntilDestroyed(this.destruir)).subscribe({
      next: (actor) => this.iniciar(actor),
      error: (error: HttpErrorResponse) => { if (error.status !== 401) this.fallo(error); },
    });
  }

  permitido() {
    const tipo = this.actor()?.tipo;
    return tipo === 'VISITANTE' || tipo === 'GUIA_TURISTICO';
  }

  entrar() {
    if (this.login.invalid) return;
    const datos = this.login.getRawValue();
    this.operar(this.sesion.iniciar({ ...datos, codigoLicencia: datos.codigoLicencia || undefined }),
      (actor) => this.iniciar(actor));
  }

  salir() {
    this.operar(this.sesion.cerrar(), () => this.limpiarSesion());
  }

  cambiarTipo() {
    const tipo = this.formulario.controls.tipo.value;
    if (tipo !== 'ambos') this.busquedaUbicacion.controls.tipo.setValue(tipo);
    if (tipo === 'via') this.seleccionHito.set(null);
    if (tipo === 'hito') this.seleccionVia.set(null);
    this.limpiarUbicaciones();
  }

  limpiarUbicaciones() {
    this.consultaUbicaciones?.unsubscribe();
    this.opciones.set(null);
    this.errorUbicacion.set('');
  }

  buscarUbicaciones(page = 0) {
    if (this.busquedaUbicacion.invalid) return;
    this.limpiarUbicaciones();
    this.cargandoUbicaciones.set(true);
    const { tipo, q, orden } = this.busquedaUbicacion.getRawValue();
    this.consultaUbicaciones = this.http.get<Pagina<Ubicacion>>(this.api + '/ubicaciones', {
      params: { tipo, q, page, size: 10, sort: 'etiqueta,' + orden },
    }).pipe(takeUntilDestroyed(this.destruir), finalize(() => this.cargandoUbicaciones.set(false))).subscribe({
      next: (datos) => this.opciones.set(datos),
      error: (error: HttpErrorResponse) => {
        if (error.status === 401) this.fallo(error);
        this.errorUbicacion.set(error.error?.message ?? 'No se pudieron consultar las ubicaciones.');
      },
    });
  }

  seleccionar(evento: Event) {
    const select = evento.target as HTMLSelectElement;
    if (select.value === '') return;
    const opcion = this.opciones()?.items[Number(select.value)];
    if (opcion?.codigoVia) this.seleccionVia.set(opcion);
    if (opcion?.hito) this.seleccionHito.set(opcion);
    select.value = '';
  }

  reportar() {
    this.aviso.set('');
    const datos = this.formulario.getRawValue();
    if (this.formulario.invalid || !datos.descripcion.trim()) {
      this.error.set('Completa la descripción, las fechas y la severidad.');
      return;
    }
    const codigoVia = this.seleccionVia()?.codigoVia ?? null;
    const hito = this.seleccionHito()?.hito ?? null;
    if ((datos.tipo !== 'hito' && !codigoVia) || (datos.tipo !== 'via' && !hito)) {
      this.error.set('Selecciona la ubicación del tipo indicado.');
      return;
    }
    const deteccion = new Date(datos.deteccion);
    const resolucion = new Date(datos.resolucionEstimada);
    if (!Number.isFinite(deteccion.getTime()) || !Number.isFinite(resolucion.getTime()) || resolucion < deteccion) {
      this.error.set('La resolución estimada debe ser igual o posterior a la detección.');
      return;
    }
    this.operar(this.http.post<Alta>(this.api, {
      descripcion: datos.descripcion, severidad: datos.severidad,
      deteccion: deteccion.toISOString(), resolucionEstimada: resolucion.toISOString(), codigoVia, hito,
    }), (alta) => {
      this.aviso.set('Reporte #' + alta.nroReporte + ' registrado. Por verificar.');
      this.formulario.reset();
      this.cambiarTipo();
      this.seleccionVia.set(null);
      this.busquedaUbicacion.reset();
      this.filtros.reset();
      this.buscar();
    });
  }

  buscar(page = 0) {
    if (this.filtros.invalid) return;
    this.consulta?.unsubscribe();
    this.cargando.set(true);
    const { campo, sentido } = this.orden();
    this.consulta = this.http.get<Pagina<Incidencia>>(this.api + '/mias', {
      params: { ...this.filtros.getRawValue(), page, sort: campo + ',' + sentido },
    }).pipe(takeUntilDestroyed(this.destruir), finalize(() => this.cargando.set(false))).subscribe({
      next: (pagina) => this.pagina.set(pagina),
      error: (error) => { this.pagina.set(null); this.fallo(error); },
    });
  }

  ordenar(campo: string) {
    const actual = this.orden();
    this.orden.set({ campo, sentido: actual.campo === campo && actual.sentido === 'asc' ? 'desc' : 'asc' });
    this.buscar();
  }

  abrir(folio: number) {
    this.operar(this.http.get<Incidencia>(this.api + '/' + folio), (reporte) => this.detalle.set(reporte));
  }

  etiquetaEstado(estado: string) {
    if (estado === 'preliminar') return 'Por verificar';
    return estado === 'activo' ? 'Activo' : 'Resuelto';
  }

  etiquetaUbicacion(reporte: Incidencia) {
    const { hito, codigoVia } = reporte;
    return [codigoVia, hito && [hito.nombreHito, hito.parroquia, hito.municipio, hito.estado].join(', ')]
      .filter(Boolean).join(' · ');
  }

  private iniciar(actor: Actor) {
    this.actor.set(actor);
    this.login.controls.contrasena.reset();
    if (this.permitido()) this.buscar();
  }

  private limpiarSesion() {
    this.consulta?.unsubscribe();
    this.limpiarUbicaciones();
    this.actor.set(null);
    this.aviso.set('');
    this.pagina.set(null);
    this.detalle.set(null);
    this.seleccionVia.set(null);
    this.seleccionHito.set(null);
    this.formulario.reset();
    this.busquedaUbicacion.reset();
    this.filtros.reset();
  }

  private operar<T>(peticion: Observable<T>, exito: (valor: T) => void) {
    this.error.set('');
    this.enviando.set(true);
    peticion.pipe(takeUntilDestroyed(this.destruir), finalize(() => this.enviando.set(false)))
      .subscribe({ next: exito, error: (error) => this.fallo(error) });
  }

  private fallo(error: HttpErrorResponse) {
    if (error.status === 401 && this.actor()) this.limpiarSesion();
    this.error.set(error.error?.message ?? 'No se pudo completar la solicitud.');
  }
}

export const incidenciasRoutes: Routes = [{ path: 'incidencias', component: Incidencias }];
