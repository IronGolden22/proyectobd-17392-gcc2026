import assert from 'node:assert/strict';
import { conChromium } from './chromium_pruebas.mjs';

const clave = process.env.RVZ_COMERCIO_CLAVE;
assert(clave, 'Define RVZ_COMERCIO_CLAVE con la clave de la cuenta de prueba.');
await conChromium(async ({ cdp, evaluar, esperar, pulsar, llenar, ws }) => {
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
});
