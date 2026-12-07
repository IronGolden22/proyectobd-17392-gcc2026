// Christian Villera · HU-22 a HU-24.
import { HttpClient } from '@angular/common/http';
import { Component, DestroyRef, ElementRef, inject, signal, viewChild } from '@angular/core';
import { NonNullableFormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { firstValueFrom } from 'rxjs';
import { AnclajeKey, apiPrefix } from '../../shared/api';
import { ModeloObj } from './modelo-obj';
import { TransformacionModelo } from './transformacion';

interface Cercano extends TransformacionModelo {
  clave: AnclajeKey;
  nombreRecurso: string;
  tipoMedio: string;
  url: string;
  latitud: number;
  longitud: number;
  altitudSueloM: number;
  altitudMsnm: number;
  radioActivacionM: number;
  distancia3dM: number;
}

const casaNatal = { latitud: 10.506082, longitud: -66.912688, altitudMsnm: 909.8, radioMaxM: 25 };

@Component({
  imports: [ReactiveFormsModule, ModeloObj],
  templateUrl: './visor.html',
  styleUrl: './visor.css',
})
export class Visor {
  private readonly http = inject(HttpClient);
  private readonly fb = inject(NonNullableFormBuilder);
  private readonly video = viewChild.required<ElementRef<HTMLVideoElement>>('video');
  private flujo: MediaStream | null = null;
  private turnoCamara = 0;
  private destruido = false;

  readonly posicion = this.fb.group({
    latitud: [casaNatal.latitud, [Validators.required, Validators.min(-90), Validators.max(90)]],
    longitud: [casaNatal.longitud, [Validators.required, Validators.min(-180), Validators.max(180)]],
    altitudMsnm: [casaNatal.altitudMsnm, [Validators.required, Validators.min(-1010000), Validators.max(1010000)]],
    radioMaxM: [casaNatal.radioMaxM, [Validators.required, Validators.min(Number.MIN_VALUE)]],
  });
  readonly buscando = signal(false);
  readonly consultado = signal(false);
  readonly error = signal('');
  readonly resultados = signal<Cercano[]>([]);
  readonly elegido = signal<Cercano | null>(null);
  readonly camara = signal<'apagada' | 'iniciando' | 'activa'>('apagada');
  readonly avisoCamara = signal('');

  constructor() {
    inject(DestroyRef).onDestroy(() => {
      this.destruido = true;
      this.detenerCamara();
    });
  }

  identidadAnclaje({ hito, codigoRecurso3d }: AnclajeKey) {
    return JSON.stringify([hito.estado, hito.municipio, hito.parroquia, hito.nombreHito, codigoRecurso3d]);
  }

  usarEjemplo() {
    this.posicion.setValue(casaNatal);
    void this.buscar();
  }

  async buscar() {
    if (this.posicion.invalid || this.buscando()) return;
    this.buscando.set(true);
    this.consultado.set(false);
    this.error.set('');
    this.resultados.set([]);
    this.elegido.set(null);
    try {
      const resultados = await firstValueFrom(this.http.get<Cercano[]>(apiPrefix + '/ra/cercanos', {
        params: this.posicion.getRawValue(),
      }));
      this.resultados.set(resultados);
      this.elegido.set(resultados[0] ?? null);
      this.consultado.set(true);
    } catch (error) {
      const respuesta = error as { error?: { message?: string } };
      this.error.set(respuesta.error?.message ?? 'No se pudo consultar la proximidad.');
    } finally {
      this.buscando.set(false);
    }
  }

  async iniciarCamara() {
    if (this.camara() !== 'apagada') return;
    this.avisoCamara.set('');
    if (!globalThis.isSecureContext || !navigator.mediaDevices?.getUserMedia) {
      this.avisoCamara.set('La cámara requiere un navegador compatible y una conexión HTTPS o localhost.');
      return;
    }
    this.camara.set('iniciando');
    const turno = ++this.turnoCamara;
    try {
      const flujo = await navigator.mediaDevices.getUserMedia({ audio: false, video: { facingMode: { ideal: 'environment' } } });
      if (turno !== this.turnoCamara) {
        flujo.getTracks().forEach(pista => pista.stop());
        return;
      }

      this.flujo = flujo;
      for (const pista of flujo.getVideoTracks()) {
        pista.addEventListener('ended', () => {
          if (this.flujo === flujo) {
            this.detenerCamara();
            this.avisoCamara.set('La cámara se desconectó. Puedes seguir viendo la maqueta.');
          }
        }, { once: true });
      }
      const video = this.video().nativeElement;
      video.srcObject = flujo;
      await video.play();
      if (turno === this.turnoCamara) this.camara.set('activa');
    } catch (error) {
      if (turno !== this.turnoCamara) return;
      this.detenerCamara();
      const nombre = (error as DOMException).name;
      if (nombre === 'NotAllowedError') {
        this.avisoCamara.set('El navegador no concedió acceso a la cámara. Puedes seguir viendo la maqueta.');
      } else if (nombre === 'NotFoundError') {
        this.avisoCamara.set('No se encontró una cámara. Puedes seguir viendo la maqueta.');
      } else {
        this.avisoCamara.set('No se pudo iniciar la cámara. Puedes seguir viendo la maqueta.');
      }
    }
  }

  detenerCamara() {
    ++this.turnoCamara;
    this.flujo?.getTracks().forEach(pista => pista.stop());
    this.flujo = null;
    if (!this.destruido) this.video().nativeElement.srcObject = null;
    this.camara.set('apagada');
  }
}
