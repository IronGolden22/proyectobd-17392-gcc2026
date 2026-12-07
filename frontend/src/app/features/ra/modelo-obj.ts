// Christian Villera · HU-22 a HU-24.
import { HttpClient } from '@angular/common/http';
import { Component, effect, ElementRef, inject, input, signal, viewChild } from '@angular/core';

import { orientar, TransformacionModelo, Vertice } from './transformacion';

@Component({
  selector: 'rvz-modelo-obj',
  template: `
    <figure>
      <figcaption>{{ nombre() }} · modelo demostrativo</figcaption>
      @if (estado()) { <p role="status">{{ estado() }}</p> }
      <canvas #lienzo width="460" height="260" role="img" [attr.aria-label]="nombre()"
        [class.superpuesto]="superpuesto()" [hidden]="!!estado()"></canvas>
    </figure>
  `,
  styles: `
    figure { margin: 1rem 0 0; max-width: 100%; }
    canvas { max-width: 100%; height: auto; background: #edf4ef; }
    canvas.superpuesto { background: transparent; filter: brightness(0) invert(1) drop-shadow(0 1px 2px #123); }
    figure:has(.superpuesto) { color: white; text-shadow: 0 1px 4px black; }
  `,
})
export class ModeloObj {
  readonly url = input.required<string>();
  readonly nombre = input.required<string>();
  readonly transformacion = input<TransformacionModelo>();
  readonly superpuesto = input(false);
  readonly estado = signal('Cargando archivo 3D…');
  private readonly http = inject(HttpClient);
  private readonly lienzo = viewChild<ElementRef<HTMLCanvasElement>>('lienzo');

  constructor() {
    effect(limpiar => {
      const canvas = this.lienzo()?.nativeElement;
      const url = this.url();
      const transformacion = this.transformacion();
      if (!canvas) return;
      this.estado.set('Cargando archivo 3D…');
      const solicitud = this.http.get(url, { responseType: 'text' }).subscribe({
        next: contenido => {
          try {
            this.dibujar(canvas, contenido, transformacion);
            this.estado.set('');
          } catch {
            this.estado.set('El archivo 3D tiene un formato inválido.');
          }
        },
        error: () => this.estado.set('No se pudo cargar el archivo 3D asociado.'),
      });
      limpiar(() => solicitud.unsubscribe());
    });
  }

  private dibujar(canvas: HTMLCanvasElement, obj: string, transformacion?: TransformacionModelo) {
    const vertices: Vertice[] = [];
    const caras: number[][] = [];
    for (const linea of obj.split('\n')) {
      const [tipo, ...valores] = linea.trim().split(/\s+/);
      if (tipo === 'v') {
        const [x, y, z] = valores.map(Number);
        if (![x, y, z].every(Number.isFinite)) throw new Error('Vértice inválido');
        vertices.push([x, y, z]);
      }
      if (tipo === 'f') caras.push(valores.map(valor => Number(valor.split('/')[0]) - 1));
    }
    if (!vertices.length || !caras.length || caras.some(cara =>
      cara.length < 3 || cara.some(i => !Number.isInteger(i) || !vertices[i]))) {
      throw new Error('Malla inválida');
    }
    const proyectar = ([x, y, z]: Vertice) => [0.86 * x - 0.5 * z, 0.28 * x - 0.93 * y + 0.43 * z];
    let puntos = vertices.map(proyectar);
    const xs = puntos.map(([x]) => x);
    const ys = puntos.map(([, y]) => y);
    const [izq, der, arriba, abajo] = [Math.min(...xs), Math.max(...xs), Math.min(...ys), Math.max(...ys)];
    let centroX = (izq + der) / 2;
    let centroY = (arriba + abajo) / 2;
    let escala = Math.min((canvas.width - 36) / (der - izq), (canvas.height - 36) / (abajo - arriba));

    if (transformacion) {
      const eje = (indice: number) => {
        const valores = vertices.map(v => v[indice]);
        return (Math.min(...valores) + Math.max(...valores)) / 2;
      };
      const [cx, cy, cz] = [0, 1, 2].map(eje);
      const centrados: Vertice[] = vertices.map(([x, y, z]) => [x - cx, y - cy, z - cz]);
      const radio = Math.max(...centrados.map(v => Math.hypot(...v)));
      // El encuadre depende de la malla base, para que la escala almacenada sea visible.
      escala = (Math.min(canvas.width, canvas.height) - 48) / (2 * radio);
      puntos = orientar(centrados, transformacion).map(proyectar);
      centroX = 0;
      centroY = 0;
    }
    if (!Number.isFinite(escala)) throw new Error('Malla degenerada');
    const ctx = canvas.getContext('2d');
    if (!ctx) throw new Error('Lienzo no disponible');
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    ctx.strokeStyle = '#235f4f';
    ctx.lineWidth = 1.4;
    for (const cara of caras) {
      ctx.beginPath();
      cara.forEach((indice, posicion) => {
        const [x, y] = puntos[indice];
        const px = canvas.width / 2 + escala * (x - centroX);
        const py = canvas.height / 2 + escala * (y - centroY);
        if (posicion === 0) ctx.moveTo(px, py);
        else ctx.lineTo(px, py);
      });
      ctx.closePath();
      ctx.stroke();
    }
  }
}
