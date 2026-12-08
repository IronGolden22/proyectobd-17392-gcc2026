// Christian Villera · HU-28.
import { HttpClient, HttpErrorResponse } from '@angular/common/http';
import { DatePipe } from '@angular/common';
import { Component, effect, DestroyRef, inject, signal, untracked } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { Routes } from '@angular/router';
import { finalize, Observable, Subscription } from 'rxjs';
import { apiPrefix, HitoKey, Pagina } from '../../shared/api';
import { Sesion } from '../../shared/sesion';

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
  reportante?: string | null;
  validador?: string | null;
  prorrogaJustificada?: string | null;
}

@Component({
  selector: 'app-incidencias',
  imports: [DatePipe, ReactiveFormsModule],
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
  readonly actor = this.sesion.actor;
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
  readonly severidadValidacion = this.fb.control<'bajo' | 'medio' | 'critico'>('bajo');
  readonly prorrogaForm = this.fb.group({
    nuevaFechaEst: ['', Validators.required],
    prorrogaJustificada: ['', [Validators.required, Validators.maxLength(1000)]],
  });
  readonly columnas = [
    { campo: 'nroReporte', nombre: 'Folio' }, { campo: 'deteccion', nombre: 'Detección' },
    { campo: 'resolucionEstimada', nombre: 'Resolución estimada' }, { campo: 'ubicacion', nombre: 'Ubicación' },
    { campo: 'descripcion', nombre: 'Descripción' }, { campo: 'severidad', nombre: 'Severidad' },
    { campo: 'estado', nombre: 'Estado' },
  ];

  constructor() {
    effect(() => {
      if (this.permitido()) untracked(() => this.buscar());
    });
  }

  puedeReportar() {
    const tipo = this.actor()?.tipo;
    return tipo === 'VISITANTE' || tipo === 'GUIA_TURISTICO';
  }

  esSupervisor() {
    return this.actor()?.tipo === 'ENTE_PUBLICO';
  }

  permitido() {
    return this.puedeReportar() || this.esSupervisor();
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
    const endpoint = this.esSupervisor() ? this.api : this.api + '/mias';
    this.consulta = this.http.get<Pagina<Incidencia>>(endpoint, {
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
    this.operar(this.http.get<Incidencia>(this.api + '/' + folio), (reporte) => {
      this.detalle.set(reporte);
      this.severidadValidacion.setValue(reporte.severidad);
      this.prorrogaForm.reset({
        nuevaFechaEst: '',
        prorrogaJustificada: reporte.prorrogaJustificada ?? '',
      });
    });
  }

  cambiarEstado(folio: number, accion: 'activar' | 'cerrar' | 'prorrogar', severidad?: string) {
    this.aviso.set('');
    const body: {
      accion: string;
      severidad?: string;
      nuevaFechaEst?: string;
      prorrogaJustificada?: string;
    } = { accion };

    if (accion === 'activar') {
      body.severidad = severidad ?? this.severidadValidacion.value;
    } else if (accion === 'prorrogar') {
      if (this.prorrogaForm.invalid) {
        this.error.set('Indica la nueva fecha estimada y la justificación de la prórroga.');
        return;
      }
      const p = this.prorrogaForm.getRawValue();
      const fecha = new Date(p.nuevaFechaEst);
      if (!Number.isFinite(fecha.getTime()) || !p.prorrogaJustificada.trim()) {
        this.error.set('Indica una fecha válida y la justificación de la prórroga.');
        return;
      }
      body.nuevaFechaEst = p.nuevaFechaEst;
      body.prorrogaJustificada = p.prorrogaJustificada.trim();
    }

    this.operar(
      this.http.patch<Incidencia>(this.api + '/' + folio + '/estado', body),
      (actualizado) => {
        this.detalle.set(actualizado);
        this.severidadValidacion.setValue(actualizado.severidad);
        if (accion === 'activar') {
          this.aviso.set('Reporte #' + folio + ' verificado y activado.');
        } else if (accion === 'prorrogar') {
          this.aviso.set('Prórroga registrada en reporte #' + folio + '.');
        } else {
          this.aviso.set('Reporte #' + folio + ' marcado como resuelto.');
        }
        this.buscar(this.pagina()?.page ?? 0);
      },
    );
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

  private limpiarSesion() {
    this.consulta?.unsubscribe();
    this.limpiarUbicaciones();
    this.sesion.expirar();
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
