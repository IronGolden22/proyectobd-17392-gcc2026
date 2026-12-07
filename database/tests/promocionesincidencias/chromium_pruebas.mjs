// Chromium en modo headless via Chrome DevTools Protocol, sin dependencias npm.
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { mkdtemp, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { setTimeout as pausa } from 'node:timers/promises';

export async function conChromium(prueba) {
  const perfil = await mkdtemp(join(tmpdir(), 'rvz-a3-chromium-'));
  const chrome = spawn(process.env.CHROMIUM ?? 'chromium', [
    '--headless', '--disable-dev-shm-usage', '--remote-debugging-port=0',
    '--user-data-dir=' + perfil, 'about:blank',
  ], { stdio: ['ignore', 'ignore', 'pipe'] });
  let ws;
  try {
    const endpoint = await new Promise((resolve, reject) => {
      chrome.once('error', reject);
      chrome.once('exit', (codigo) => reject(Error('Chromium salió con código ' + codigo)));
      chrome.stderr.on('data', (datos) => {
        const coincidencia = String(datos).match(/DevTools listening on (ws:\/\/[^/]+)/);
        if (coincidencia) resolve(coincidencia[1].replace('ws:', 'http:'));
      });
    });
    const targets = await (await fetch(endpoint + '/json/list')).json();
    ws = new WebSocket(targets.find((target) => target.type === 'page').webSocketDebuggerUrl);
    await new Promise((resolve, reject) => {
      ws.addEventListener('open', resolve, { once: true });
      ws.addEventListener('error', reject, { once: true });
    });
    const pendientes = new Map();
    let id = 0;
    ws.addEventListener('message', (evento) => {
      const mensaje = JSON.parse(evento.data);
      const peticion = pendientes.get(mensaje.id);
      if (!peticion) return;
      pendientes.delete(mensaje.id);
      if (mensaje.error) peticion.reject(Error(mensaje.error.message));
      else peticion.resolve(mensaje.result);
    });
    const cdp = (method, params = {}) => new Promise((resolve, reject) => {
      pendientes.set(++id, { resolve, reject });
      ws.send(JSON.stringify({ id, method, params }));
    });
    const evaluar = async (funcion, ...args) => {
      const res = await cdp('Runtime.evaluate', {
        expression: '(' + funcion.toString() + ')(...' + JSON.stringify(args) + ')',
        returnByValue: true, awaitPromise: true,
      });
      if (res.exceptionDetails) throw Error(res.exceptionDetails.exception?.description ?? res.exceptionDetails.text);
      return res.result.value;
    };
    const esperar = async (mensaje, condicion, ...args) => {
      for (let intento = 0; intento < 100; intento++) {
        if (await evaluar(condicion, ...args)) return;
        await pausa(100);
      }
      throw Error(mensaje + '\n' + await evaluar(() => document.body.innerText));
    };
    const pulsar = (texto) => evaluar((etiqueta) => {
      const boton = [...document.querySelectorAll('button')].find((b) => b.textContent.trim() === etiqueta && !b.disabled);
      if (!boton) throw Error('Botón no disponible: ' + etiqueta);
      boton.click();
    }, texto);
    const llenar = (selector, valor) => evaluar((css, texto) => {
      const input = document.querySelector(css);
      if (!input) throw Error('Campo ausente: ' + css);
      input.value = texto;
      input.dispatchEvent(new Event('input', { bubbles: true }));
    }, selector, valor);

    const abrir = (ruta) => cdp('Page.navigate', {
      url: (process.env.RVZ_WEB_URL ?? 'http://127.0.0.1:4200') + ruta,
    });
    const iniciar = async (identificador, clave, licencia = '') => {
      await esperar('No apareció el acceso central', () =>
        [...document.querySelectorAll('.cabecera button')].some(b => b.textContent.trim() === 'Iniciar sesión'));
      await pulsar('Iniciar sesión');
      await llenar('#acceso [formcontrolname="identificador"]', identificador);
      await llenar('#acceso [formcontrolname="contrasena"]', clave);
      if (licencia) await llenar('#acceso [formcontrolname="codigoLicencia"]', licencia);
      await pulsar('Entrar');
      await esperar('No se inició la sesión', () => !!document.querySelector('.cuenta'));
    };
    const salir = async () => {
      await pulsar('Cerrar sesión');
      await esperar('No se cerró la sesión', () => !document.querySelector('.cuenta'));
    };
    await prueba({ cdp, evaluar, esperar, pulsar, llenar, ws, abrir, iniciar, salir });
  } finally {
    ws?.close();
    if (chrome.exitCode === null && chrome.pid) {
      chrome.kill();
      await new Promise((resolve) => chrome.once('exit', resolve));
    }
    await rm(perfil, { recursive: true, force: true });
  }
}
