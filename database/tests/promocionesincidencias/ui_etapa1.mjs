// Chromium en modo headless via Chrome DevTools Protocol, sin dependencias npm.
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { mkdtemp, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { setTimeout as pausa } from 'node:timers/promises';

const clave = process.env.RVZ_COMERCIO_CLAVE;
assert(clave, 'Define RVZ_COMERCIO_CLAVE con la clave de la cuenta de prueba.');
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

  const escoger = async (indice, etiqueta) => {
    await evaluar((i) => {
      const selector = document.querySelectorAll('app-selector-promocion')[i];
      selector.querySelector('details').open = true;
      [...selector.querySelectorAll('button')].find((boton) => boton.textContent.trim() === 'Consultar catálogo').click();
    }, indice);
    await esperar('No se cargaron las opciones del selector', (i, nombre) =>
      [...document.querySelectorAll('app-selector-promocion')[i].querySelectorAll('option')]
        .some((item) => item.textContent.includes(nombre)), indice, etiqueta);
    await evaluar((i, nombre) => {
      const selector = document.querySelectorAll('app-selector-promocion')[i];
      const item = [...selector.querySelectorAll('option')].find((opcion) => opcion.textContent.includes(nombre));
      item.closest('select').value = item.value;
      item.closest('select').dispatchEvent(new Event('change', { bubbles: true }));
    }, indice, etiqueta);
  };

  await cdp('Page.navigate', { url: 'http://127.0.0.1:4203/experiencias' });
  await esperar('No apareció Angular', () => !!document.querySelector('[formcontrolname="identificador"]'));
  await llenar('[formcontrolname="identificador"]', 'J-40123456-7');
  await llenar('[formcontrolname="contrasena"]', clave);
  await pulsar('Entrar');
  await esperar('No se cargó el listado', () => document.body.innerText.includes('Cata de Barlovento en San Jacinto'));
  await pulsar('Cata de Barlovento en San Jacinto');
  await esperar('No se cargó el detalle', () => document.body.innerText.includes('Hitos incluidos'));
  await pulsar('Editar');
  const descripcion = await evaluar(() => document.querySelector('[formcontrolname="descripcion"]').value);
  const titulo = 'Promoción de prueba Angular ' + Date.now();
  const formatoFecha = new Intl.DateTimeFormat('sv-SE', { timeZone: 'America/Caracas' });
  const hoy = formatoFecha.format(new Date());
  const fin = formatoFecha.format(new Date(Date.now() + 7 * 86400000));
  await pulsar('Cancelar');
  await pulsar('Nueva experiencia');
  for (const [campo, valor] of Object.entries({
    titulo, fechaActivacion: hoy, fechaVencimiento: fin, descripcion, precioBase: '230.25',
  })) await llenar('[formcontrolname="' + campo + '"]', valor);
  await escoger(0, 'Catedral y cacao en San Jacinto');
  await escoger(1, 'Plaza Bolívar de Caracas');
  await pulsar('Guardar experiencia');
  await esperar('No se guardó el alta', (nombre) => [...document.querySelectorAll('h2')].some((h) => h.textContent === nombre), titulo);
  await evaluar(() => { window.name = 'rvz-a3-prueba'; document.documentElement.dataset.antesDeRecargar = 'si'; });
  await cdp('Page.reload');
  await esperar('No se recuperó la experiencia al recargar', (nombre) =>
    !document.documentElement.dataset.antesDeRecargar && !!document.querySelector('[formcontrolname="q"]')
      && document.body.innerText.includes(nombre), titulo);
  await llenar('[formcontrolname="q"]', titulo);
  await pulsar('Buscar');
  await esperar('No funcionó la búsqueda', () => document.querySelector('caption')?.textContent.includes('(1)'));
  await pulsar('Precio (Bs)');
  await esperar('No se ordenó por precio', () => document.querySelector('th[aria-sort="ascending"]')?.textContent.includes('Precio'));
  await pulsar(titulo);
  await esperar('No abrió el detalle de la prueba', () => document.body.innerText.includes('230.25 Bs'));
  await pulsar('Editar');
  await llenar('[formcontrolname="fechaVencimiento"]', hoy);
  await pulsar('Guardar experiencia');
  await esperar('El formulario no rechazó fechas iguales', () => document.body.innerText.includes('El vencimiento debe ser posterior'));
  await llenar('[formcontrolname="fechaVencimiento"]', fin);
  await llenar('[formcontrolname="precioBase"]', '250.50');
  await pulsar('Guardar experiencia');
  await esperar('No se recuperaron los datos editados', () => document.body.innerText.includes('250.50 Bs'));
  const aceptacion = (evento) => {
    if (JSON.parse(evento.data).method === 'Page.javascriptDialogOpening') {
      void cdp('Page.handleJavaScriptDialog', { accept: true });
    }
  };
  ws.addEventListener('message', aceptacion);
  await cdp('Page.enable');
  await pulsar('Eliminar');
  await esperar('No se eliminó la experiencia', () => document.body.innerText.includes('No hay experiencias para esta búsqueda.'));
  await pulsar('Cerrar sesión');
  await esperar('No se cerró la sesión', () => !!document.querySelector('[formcontrolname="identificador"]'));
  console.log('Chromium: sesión, alta, recarga, búsqueda, ordenamiento, validación, edición y baja correctos.');
  if (process.env.RVZ_VISITANTE_CLAVE) {
    await llenar('[formcontrolname="identificador"]', 'V-28451902');
    await llenar('[formcontrolname="contrasena"]', process.env.RVZ_VISITANTE_CLAVE);
    await pulsar('Entrar');
    await esperar('No se inició la sesión del visitante', () => !!document.querySelector('[formcontrolname="q"]'));
    await llenar('[formcontrolname="q"]', 'Cata de Barlovento');
    await pulsar('Buscar');
    await esperar('No se cargó la oferta de cotización', () =>
      document.body.innerText.includes('Cata de Barlovento en San Jacinto'));
    await pulsar('Cata de Barlovento en San Jacinto');
    await esperar('No apareció el formulario de cotización', () => !!document.querySelector('app-cotizacion'));
    await pulsar('Calcular cotización');
    await esperar('No aparece el precio sin código', () =>
      document.querySelector('app-cotizacion dd strong')?.textContent.includes('640.00 Bs'));
    await llenar('app-cotizacion [formcontrolname="codigo"]', 'errado');
    await pulsar('Calcular cotización');
    await esperar('No se rechazó el código inválido', () =>
      document.querySelector('app-cotizacion [role="alert"]')?.textContent.includes('no es válido'));
    await llenar('app-cotizacion [formcontrolname="codigo"]', ' cacao-san-jacinto ');
    await pulsar('Calcular cotización');
    await esperar('No aparece el precio con descuento', () =>
      document.querySelector('app-cotizacion dd strong')?.textContent.includes('544.00 Bs'));
    await pulsar('Cerrar sesión');
    console.log('Chromium: selectores, cotización sin código, código inválido y cotización normalizada correctos.');
  }
} finally {
  ws?.close();
  if (chrome.exitCode === null && chrome.pid) {
    chrome.kill();
    await new Promise((resolve) => chrome.once('exit', resolve));
  }
  await rm(perfil, { recursive: true, force: true });
}
