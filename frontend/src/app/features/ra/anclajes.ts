import { HttpClient } from '@angular/common/http';
import { Component, inject, signal } from '@angular/core';
import { FormControl, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { firstValueFrom } from 'rxjs';
import { AnclajeKey, apiPrefix, HitoKey, Pagina } from '../../shared/api';
import { Sesion } from '../../shared/sesion';
import { ModeloObj } from './modelo-obj';

const base = apiPrefix + '/ra';
type Lista = 'anclajes' | 'hitos' | 'recursos';
type Fila = Record<string, string | number>;
interface Detalle extends Fila {
  estado: string;
  municipio: string;
  parroquia: string;
  nombreHito: string;
  codigoRecurso3d: string;
  nombreRecurso: string;
  url: string;
}
const territorio = [
  { id: 'nombreHito', titulo: 'Hito' }, { id: 'estado', titulo: 'Estado' },
  { id: 'municipio', titulo: 'Municipio' }, { id: 'parroquia', titulo: 'Parroquia' },
];
const recurso = [
  { id: 'codigoRecurso3d', titulo: 'Código del recurso' },
  { id: 'nombreRecurso', titulo: 'Recurso 3D' },
];
const parametros = [
  { id: 'latitud', titulo: 'Latitud (°)', paso: '0.000001' },
  { id: 'longitud', titulo: 'Longitud (°)', paso: '0.000001' },
  { id: 'altitudSueloM', titulo: 'Altura sobre suelo (m)', paso: '0.01' },
  { id: 'azimut', titulo: 'Azimut (°)', paso: '0.01' },
  { id: 'inclinacion', titulo: 'Inclinación (°)', paso: '0.01' },
  { id: 'rotacion', titulo: 'Rotación (°)', paso: '0.01' },
  { id: 'radioActivacionM', titulo: 'Radio (m)', paso: '0.01' },
  { id: 'escalaVisual', titulo: 'Escala', paso: '0.001' },
];
const columnas = {
  anclajes: [...territorio, ...recurso, ...parametros],
  hitos: territorio,
  recursos: recurso,
};
const ordenInicial = { anclajes: 'nombreHito', hitos: 'nombreHito', recursos: 'nombreRecurso' };

@Component({
  imports: [ReactiveFormsModule, ModeloObj],
  templateUrl: './anclajes.html',
  styleUrl: './anclajes.css',
})
export class Anclajes {
  private readonly http = inject(HttpClient);
  private readonly sesion = inject(Sesion);
  private turnoListado = 0;
  readonly permiso = signal(false);
  readonly verificando = signal(true);
  readonly cargando = signal(false);
  readonly ocupado = signal(false);
  readonly error = signal('');
  readonly errorLista = signal('');
  readonly aviso = signal('');
  readonly lista = signal<Lista>('anclajes');
  readonly pagina = signal<Pagina<Fila> | null>(null);
  readonly hito = signal<HitoKey | null>(null);
  readonly filtro = signal<HitoKey | null>(null);
  readonly codigo = signal('');
  readonly clave = signal<AnclajeKey | null>(null);
  readonly detalle = signal<Detalle | null>(null);
  readonly editando = signal(false);
  readonly confirmarBaja = signal(false);
  readonly seleccion = signal<'hito' | 'filtro' | 'recurso' | null>(null);
  readonly columnas = columnas;
  readonly parametros = parametros;
  readonly q = new FormControl('', { nonNullable: true });
  readonly orden = signal('nombreHito,asc');
  readonly login = new FormGroup({
    identificador: new FormControl('', { nonNullable: true, validators: Validators.required }),
    contrasena: new FormControl('', { nonNullable: true, validators: Validators.required }),
  });
  readonly datos = new FormGroup(Object.fromEntries(
    parametros.map(c => [c.id, new FormControl<number | null>(null, Validators.required)]),
  ));
  private readonly opciones = {
    anclajes: { q: '', orden: 'nombreHito,asc', pagina: 0 },
    hitos: { q: '', orden: 'nombreHito,asc', pagina: 0 },
    recursos: { q: '', orden: 'nombreRecurso,asc', pagina: 0 },
  };

  constructor() { void this.verificar(); }

  private async verificar() {
    try {
      const actor = await firstValueFrom(this.sesion.consultar());
      this.permiso.set(actor.permisos.includes('ADMIN_PATRIMONIAL'));
      if (this.permiso()) void this.cargar();
    } catch {
      this.permiso.set(false);
    } finally {
      this.verificando.set(false);
    }
  }

  async iniciar() {
    if (this.login.invalid || this.ocupado()) return;
    this.ocupado.set(true);
    this.error.set('');
    try {
      const actor = await firstValueFrom(this.sesion.iniciar(this.login.getRawValue()));
      this.permiso.set(actor.permisos.includes('ADMIN_PATRIMONIAL'));
      if (this.permiso()) void this.cargar();
      else this.error.set('Tu cuenta requiere el permiso de administración patrimonial.');
    } catch (error) {
      this.error.set(this.mensaje(error));
    } finally {
      this.login.controls.contrasena.reset();
      this.ocupado.set(false);
    }
  }

  async cargar(page = this.opciones[this.lista()].pagina) {
    const turno = ++this.turnoListado;
    const lista = this.lista();
    this.opciones[lista] = { q: this.q.value, orden: this.orden(), pagina: page };
    const params = { page, size: 10, q: this.q.value, sort: this.orden(),
      ...(lista === 'anclajes' ? this.filtro() : null) };
    this.cargando.set(true);
    this.errorLista.set('');
    try {
      const respuesta = await firstValueFrom(this.http.get<Pagina<Fila>>(base + '/' + lista, { params }));
      if (turno === this.turnoListado) this.pagina.set(respuesta);
    } catch (error) {
      if (turno === this.turnoListado) {
        this.pagina.set(null);
        this.errorLista.set(this.mensaje(error));
      }
    } finally {
      if (turno === this.turnoListado) this.cargando.set(false);
    }
  }

  ordenar(campo: string) {
    const sentido = this.orden() === campo + ',asc' ? 'desc' : 'asc';
    this.orden.set(campo + ',' + sentido);
    void this.cargar(0);
  }

  ariaOrden(campo: string) {
    if (this.orden() === campo + ',asc') return 'ascending';
    if (this.orden() === campo + ',desc') return 'descending';
    return 'none';
  }

  elegir(tipo: 'hito' | 'filtro' | 'recurso') {
    this.seleccion.set(tipo);
    this.cambiarLista(tipo === 'recurso' ? 'recursos' : 'hitos');
  }

  volver() {
    this.seleccion.set(null);
    this.cambiarLista('anclajes');
  }

  private cambiarLista(lista: Lista) {
    this.lista.set(lista);
    this.q.setValue(this.opciones[lista].q);
    this.orden.set(this.opciones[lista].orden || ordenInicial[lista] + ',asc');
    this.pagina.set(null);
    void this.cargar();
  }

  limpiarFiltro() {
    this.filtro.set(null);
    void this.cargar(0);
  }

  async elegirFila(fila: Fila) {
    switch (this.seleccion()) {
      case 'hito': this.hito.set(this.hitoFila(fila)); this.volver(); return;
      case 'filtro':
        this.filtro.set(this.hitoFila(fila));
        this.opciones.anclajes.pagina = 0;
        this.volver();
        return;
      case 'recurso': this.codigo.set(String(fila['codigoRecurso3d'])); this.volver(); return;
    }
    await this.comando(async () => {
      const clave = { hito: this.hitoFila(fila), codigoRecurso3d: String(fila['codigoRecurso3d']) };
      this.abrir(await firstValueFrom(this.http.get<Detalle>(this.ruta(clave))));
    });
  }

  nuevo() {
    this.error.set('');
    this.aviso.set('');
    this.detalle.set(null);
    this.clave.set(null);
    this.confirmarBaja.set(false);
    this.hito.set(this.filtro());
    this.codigo.set('');
    this.datos.reset({ escalaVisual: 1, azimut: 0, inclinacion: 0, rotacion: 0, radioActivacionM: 25 });
    this.editando.set(true);
  }

  cerrarFicha() {
    this.editando.set(false);
    this.confirmarBaja.set(false);
    this.detalle.set(null);
    this.error.set('');
  }

  async guardar() {
    const hito = this.hito();
    if (!hito || !this.codigo() || this.datos.invalid) {
      this.error.set('Selecciona un hito y un recurso y completa los parámetros numéricos.');
      return;
    }
    await this.comando(async () => {
      const previa = this.clave();
      const codigo = this.codigo();
      const datos = this.datos.getRawValue();
      const resultado = previa
        ? await firstValueFrom(this.http.put<Detalle>(this.ruta(previa), {
            ...datos, nuevoCodigoRecurso3d: previa.codigoRecurso3d === codigo ? null : codigo,
          }))
        : await firstValueFrom(this.http.post<Detalle>(base + '/anclajes', {
            clave: { hito, codigoRecurso3d: codigo }, datos,
          }));
      this.abrir(resultado);
      this.aviso.set('Anclaje guardado.');
      void this.cargar();
    });
  }

  async eliminar() {
    const clave = this.clave();
    if (!clave) return;
    await this.comando(async () => {
      await firstValueFrom(this.http.delete(this.ruta(clave)));
      this.cerrarFicha();
      this.aviso.set('Anclaje eliminado.');
      const actual = this.pagina();
      void this.cargar(actual?.items.length === 1 ? Math.max(0, actual.page - 1) : actual?.page);
    });
  }

  private abrir(fila: Detalle) {
    const hito = this.hitoFila(fila);
    this.hito.set(hito);
    this.codigo.set(fila.codigoRecurso3d);
    this.clave.set({ hito, codigoRecurso3d: fila.codigoRecurso3d });
    this.detalle.set(fila);
    for (const campo of parametros) this.datos.controls[campo.id].setValue(Number(fila[campo.id]));
    this.confirmarBaja.set(false);
    this.editando.set(true);
  }

  private hitoFila(fila: Fila): HitoKey {
    return { estado: String(fila['estado']), municipio: String(fila['municipio']),
      parroquia: String(fila['parroquia']), nombreHito: String(fila['nombreHito']) };
  }

  private ruta(clave: AnclajeKey) {
    const h = clave.hito;
    return base + '/anclajes/' + [h.estado, h.municipio, h.parroquia, h.nombreHito, clave.codigoRecurso3d]
      .map(valor => encodeURIComponent(valor)).join('/');
  }

  private async comando(accion: () => Promise<void>) {
    if (this.ocupado()) return;
    this.ocupado.set(true);
    this.error.set('');
    this.aviso.set('');
    try {
      await accion();
    } catch (error) {
      this.error.set(this.mensaje(error));
    } finally {
      this.ocupado.set(false);
    }
  }

  private mensaje(error: unknown): string {
    const respuesta = error as { status?: number; error?: { message?: string } };
    if (respuesta.status === 401) this.permiso.set(false);
    return respuesta.error?.message ?? 'No se pudo completar la solicitud.';
  }
}
