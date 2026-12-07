import assert from 'node:assert/strict';
import { conChromium } from './chromium_pruebas.mjs';

const visitante = process.env.RVZ_VISITANTE_CLAVE;
const guia = process.env.RVZ_GUIA_CLAVE;
assert(visitante && guia, 'Define las claves demostrativas de visitante y guía.');

await conChromium(async ({ cdp, evaluar, esperar, pulsar, llenar }) => {
  const id = 'HU28 UI ' + Date.now();
  const escoger = (selector, valor) => evaluar((campo, texto) => {
    const select = document.querySelector(campo);
    select.value = texto;
    select.dispatchEvent(new Event('change', { bubbles: true }));
  }, selector, valor);
  const elegirUbicacion = async (texto) => {
    await llenar('[formcontrolname="q"][type="search"]', texto);
    await pulsar('Buscar ubicación');
    await esperar('No se encontró la ubicación', (nombre) =>
      [...document.querySelectorAll('.resultado option')].some((e) => e.textContent.includes(nombre)), texto);
    await escoger('.resultado select', '0');
  };
  const entrar = async (identificador, password, licencia = '') => {
    await esperar('No apareció el formulario de sesión', () => !!document.querySelector('[formcontrolname="identificador"]'));
    await llenar('[formcontrolname="identificador"]', identificador);
    await llenar('[formcontrolname="contrasena"]', password);
    if (licencia) await llenar('[formcontrolname="codigoLicencia"]', licencia);
    await pulsar('Entrar');
    await esperar('No se abrió el formulario de reporte', () => !!document.querySelector('[formcontrolname="deteccion"]'));
  };

  await cdp('Emulation.setDeviceMetricsOverride', { width: 390, height: 844, deviceScaleFactor: 1, mobile: true });
  await cdp('Page.navigate', { url: 'http://127.0.0.1:4203/incidencias' });
  await entrar('V-28451902', visitante);
  await esperar('No se mostró el aviso del mockup', () => document.body.innerText.includes('quedará por verificar'));
  await escoger('form[aria-label="Nuevo reporte"] select[formcontrolname="tipo"]', 'ambos');
  await elegirUbicacion('VIA-CCS-01');
  await escoger('fieldset select[formcontrolname="tipo"]', 'hito');
  await elegirUbicacion('Casa Natal');
  await esperar('Faltan vías o hitos seleccionados', () =>
    document.body.innerText.includes('Vía seleccionada') && document.body.innerText.includes('Hito seleccionado'));
  assert(await evaluar(() => document.documentElement.scrollWidth <= window.innerWidth));
  await llenar('[formcontrolname="deteccion"]', '2026-12-01T10:00');
  await llenar('[formcontrolname="resolucionEstimada"]', '2026-12-01T09:00');
  await llenar('[formcontrolname="descripcion"]', id + ' Baldosas desprendidas en el acceso lateral.');
  await pulsar('Enviar reporte');
  await esperar('No se rechazaron fechas incoherentes', () =>
    document.querySelector('[role="alert"]')?.textContent.includes('igual o posterior'));
  await llenar('[formcontrolname="resolucionEstimada"]', '2026-12-01T14:00');
  await pulsar('Enviar reporte');
  await esperar('No se confirmó el reporte', () => document.querySelector('.confirmacion')?.textContent.includes('Por verificar'));
  const folio = await evaluar(() => document.querySelector('.confirmacion').textContent.match(/#\d+/)[0]);
  await llenar('#mis-reportes [formcontrolname="q"]', id);
  await pulsar('Buscar reportes');
  await esperar('No apareció el folio en la búsqueda', () => document.querySelector('caption')?.textContent.includes('(1)'));
  await pulsar('Severidad');
  await esperar('No se ordenó el listado', () =>
    document.querySelector('th[aria-sort="ascending"]')?.textContent.includes('Severidad'));
  await pulsar(folio);
  await esperar('No se cargó el detalle', (numero) =>
    document.querySelector('[aria-label="Detalle del reporte"]')?.textContent.includes(numero), folio);
  await pulsar('Cerrar sesión');
  await entrar('RTN-CCS-1042', guia, 'LIC-MINTUR-881');
  await llenar('#mis-reportes [formcontrolname="q"]', id);
  await pulsar('Buscar reportes');
  await esperar('El guía vio el reporte del visitante', () => document.body.innerText.includes('No hay reportes para esta búsqueda.'));
  await pulsar('Cerrar sesión');
  console.log('Chromium HU-28: formulario móvil, selección doble, fechas inválidas, alta, búsqueda, orden, detalle y privacidad correctos.');
});
