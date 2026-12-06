import { HttpClient } from '@angular/common/http';
import { Component, effect, ElementRef, inject, input, signal, viewChild } from '@angular/core';

type Vertice = [number, number, number];

@Component({
  selector: 'rvz-modelo-obj',
  template: `
    <figure>
      <figcaption>{{ nombre() }} · modelo demostrativo</figcaption>
      @if (estado()) { <p role="status">{{ estado() }}</p> }
      <canvas #lienzo width="460" height="260" role="img" [attr.aria-label]="nombre()" [hidden]="!!estado()"></canvas>
    </figure>
  `,
  styles: 'figure { margin: 1rem 0 0 } canvas { max-width: 100%; height: auto; background: #edf4ef }',
})
export class ModeloObj {
  readonly url = input.required<string>();
  readonly nombre = input.required<string>();
  readonly estado = signal('Cargando archivo 3D…');
  private readonly http = inject(HttpClient);
  private readonly lienzo = viewChild<ElementRef<HTMLCanvasElement>>('lienzo');

  constructor() {
    effect(limpiar => {
      const canvas = this.lienzo()?.nativeElement;
      const url = this.url();
      if (!canvas) return;
      this.estado.set('Cargando archivo 3D…');
      const solicitud = this.http.get(url, { responseType: 'text' }).subscribe({
        next: contenido => {
          try {
            this.dibujar(canvas, contenido);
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

  private dibujar(canvas: HTMLCanvasElement, obj: string) {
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
    const puntos = vertices.map(([x, y, z]) => [0.86 * x - 0.5 * z, 0.28 * x - 0.93 * y + 0.43 * z]);
    const xs = puntos.map(([x]) => x);
    const ys = puntos.map(([, y]) => y);
    const limites = [Math.min(...xs), Math.max(...xs), Math.min(...ys), Math.max(...ys)];
    const [izq, der, arriba, abajo] = limites;
    const escala = Math.min((canvas.width - 36) / (der - izq), (canvas.height - 36) / (abajo - arriba));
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
        const px = canvas.width / 2 + escala * (x - (izq + der) / 2);
        const py = canvas.height / 2 + escala * (y - (arriba + abajo) / 2);
        if (posicion === 0) ctx.moveTo(px, py);
        else ctx.lineTo(px, py);
      });
      ctx.closePath();
      ctx.stroke();
    }
  }
}
