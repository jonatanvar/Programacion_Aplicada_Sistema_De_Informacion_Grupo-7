// modulos/clientes.js — CU-04 Gestionar clientes y su historial (Módulo Clientes).
// Crear / editar: Ventas (2) y Administrador (1). Bodega (3) solo consulta.
//
// Contrato (ClienteController/ClienteModel):
//   GET cliente → [{id_cliente, nombre, tipo, identificacion, telefono, correo, direccion, calificacion, saldo, alerta}]
//   GET cliente/{id} → mismo objeto + "historial" (arreglo; sus campos NO están confirmados)
//   POST cliente · PUT cliente/{id}: nombre*, tipo* (Persona|Empresa), identificacion, telefono, correo, direccion, calificacion (1-5)
//   Regla: al menos teléfono o correo. El saldo nunca se envía (solo lectura).
//   A1 duplicado → 400 "Cliente duplicado: … (ID n) ya tiene …"
//   A2 saldo pendiente → "alerta" (aquí se muestra; en Cotizaciones se reutiliza `insigniaSaldo`).

import { crear, insignia, abrirModal, mostrarAlerta, formatearMoneda } from '../ui.js';
import { api } from '../api.js';
import { iniciarCrud } from '../crud.js';

const TIPOS = [{ valor: 'Persona', texto: 'Persona' }, { valor: 'Empresa', texto: 'Empresa' }];
const CALIFICACIONES = [5, 4, 3, 2, 1].map((n) => ({ valor: String(n), texto: `${n} · ${'★'.repeat(n)}` }));
const PATRON_TEL = /^[0-9+() -]{8,20}$/;

const tieneSaldo = (f) => Number(f.saldo) > 0;

/** Badge de saldo pendiente (reutilizable en Cotizaciones, A2). */
export const insigniaSaldo = (f) => (tieneSaldo(f)
  ? insignia(`Debe ${formatearMoneda(f.saldo)}`, 'warning')
  : insignia('Al día', 'success'));

const estrellas = (n) => {
  const c = Math.min(5, Math.max(0, Number(n) || 0));
  return crear('span', { class: 'text-warning', title: `${c} de 5`, 'aria-label': `Calificación ${c} de 5` }, '★'.repeat(c) + '☆'.repeat(5 - c));
};

// ---------------------------------------------------------------------
//  Historial: la forma exacta de cada fila no está confirmada, así que
//  se arma la tabla con las columnas que traiga la API (solo textContent).
// ---------------------------------------------------------------------
const esDinero = (k) => /total|monto|saldo|deposito|cargo|importe/i.test(k);
const esFecha = (k) => /fecha|inicio|fin/i.test(k);
const titulo = (k) => k.replace(/^id_/, 'ID ').replace(/_/g, ' ').replace(/^./, (c) => c.toUpperCase());
function celda(k, v) {
  if (v === null || v === undefined || v === '') return '—';
  if (esDinero(k) && !Number.isNaN(Number(v))) return formatearMoneda(v);
  if (esFecha(k)) return String(v).slice(0, 10);
  return String(v);
}

function tablaHistorial(historial) {
  if (!Array.isArray(historial) || historial.length === 0) {
    return crear('p', { class: 'text-secondary small mb-0' }, 'Este cliente aún no tiene alquileres registrados.');
  }
  const claves = Object.keys(historial[0]);
  return crear('div', { class: 'table-responsive' }, crear('table', { class: 'table table-sm align-middle av-tabla mb-0' }, [
    crear('thead', {}, crear('tr', {}, claves.map((k) => crear('th', { scope: 'col' }, titulo(k))))),
    crear('tbody', {}, historial.map((fila) => crear('tr', {}, claves.map((k) => crear('td', {}, celda(k, fila[k])))))),
  ]));
}

async function abrirDetalle(fila) {
  const m = abrirModal(`Cliente: ${fila.nombre}`, { tamano: 'modal-lg' });
  m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));
  m.cuerpo.append(crear('div', { class: 'text-center py-4 text-secondary' }, [
    crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }), 'Cargando…',
  ]));

  const r = await api.get(`cliente/${fila.id_cliente}`);
  if (!r.ok) {
    const caja = crear('div');
    mostrarAlerta(caja, 'danger', r.mensaje);
    m.cuerpo.replaceChildren(caja);
    return;
  }
  const c = r.data;
  const dato = (etiqueta, valor) => crear('div', { class: 'col-sm-6' }, [
    crear('div', { class: 'text-secondary small' }, etiqueta),
    crear('div', { class: 'fw-medium' }, valor instanceof Node ? valor : String(valor || '—')),
  ]);

  const zonaAlerta = crear('div', { class: c.alerta ? 'mb-3' : '' });
  if (c.alerta) mostrarAlerta(zonaAlerta, 'warning', c.alerta);

  m.cuerpo.replaceChildren(
    zonaAlerta,
    crear('div', { class: 'row g-3 mb-3' }, [
      dato('Tipo', c.tipo), dato('Identificación', c.identificacion),
      dato('Teléfono', c.telefono), dato('Correo', c.correo),
      dato('Dirección', c.direccion), dato('Calificación', estrellas(c.calificacion)),
      dato('Saldo pendiente', insigniaSaldo(c)),
    ]),
    crear('h3', { class: 'h6 fw-semibold' }, 'Historial de alquileres'),
    tablaHistorial(c.historial)
  );
}

// ---------------------------------------------------------------------
function configClientes(sesion) {
  const puedeEscribir = [1, 2].includes(sesion.idRol); // Administrador y Ventas
  return {
  titulo: 'Clientes',
  singular: 'cliente',
  plural: 'clientes',
  subtitulo: 'Registre clientes y consulte su historial, calificación y saldo.',
  ruta: 'cliente',
  idCampo: 'id_cliente',
  placeholderBuscar: 'Buscar por nombre, identificación, teléfono o correo…',

  columnas: [
    { campo: 'nombre', titulo: 'Cliente', render: (f) => crear('span', { class: 'fw-semibold' }, f.nombre) },
    { campo: 'tipo', titulo: 'Tipo', ocultarMovil: true, render: (f) => insignia(f.tipo, f.tipo === 'Empresa' ? 'primary' : 'secondary') },
    { campo: 'telefono', titulo: 'Contacto', ocultarMovil: true, render: (f) => f.telefono || f.correo || '—' },
    { campo: 'calificacion', titulo: 'Calificación', ocultarMovil: true, render: (f) => estrellas(f.calificacion) },
    { campo: 'saldo', titulo: 'Saldo', render: insigniaSaldo },
  ],

  transformar: (filas) => filas.map((f) => ({ ...f, con_saldo: tieneSaldo(f) ? 'si' : 'no' })),
  buscar: ['nombre', 'identificacion', 'telefono', 'correo'],
  filtros: [
    { campo: 'tipo', etiqueta: 'Tipo', opciones: TIPOS },
    { campo: 'con_saldo', etiqueta: 'Saldo', opciones: [{ valor: 'si', texto: 'Con saldo pendiente' }, { valor: 'no', texto: 'Al día' }] },
  ],

  acciones: { crear: puedeEscribir, editar: puedeEscribir },

  campos: [
    { nombre: 'nombre', etiqueta: 'Nombre o razón social', tipo: 'texto', requerido: true, max: 100 },
    { nombre: 'tipo', etiqueta: 'Tipo', tipo: 'select', requerido: true, opciones: TIPOS, valorInicial: 'Persona' },
    { nombre: 'identificacion', etiqueta: 'Identificación (DNI / RTN)', tipo: 'texto', max: 30, ayuda: 'Opcional. Se usa para detectar clientes duplicados.' },
    {
      nombre: 'telefono', etiqueta: 'Teléfono', tipo: 'texto', max: 20, validarVacio: true,
      validar: (v, d) => {
        if (v === '') return String(d.correo || '').trim() === '' ? 'Escriba un teléfono o un correo.' : null;
        return PATRON_TEL.test(v) ? null : 'De 8 a 20 caracteres: números, espacios, +, - y paréntesis.';
      },
      ayuda: 'Teléfono o correo: al menos uno es obligatorio.',
    },
    { nombre: 'correo', etiqueta: 'Correo electrónico', tipo: 'correo', max: 100 },
    { nombre: 'direccion', etiqueta: 'Dirección', tipo: 'texto', max: 200 },
    { nombre: 'calificacion', etiqueta: 'Calificación', tipo: 'select', requerido: true, opciones: CALIFICACIONES, valorInicial: '5', valorDe: (f) => String(f.calificacion ?? 5) },
  ],

  // El saldo nunca se envía: lo calcula el sistema (cargos y pagos).
  cuerpoCrear: (d) => cuerpo(d),
  cuerpoEditar: (d) => cuerpo(d),

  // A1: "Cliente duplicado: … ya tiene esa identificación / ese correo o teléfono."
  campoDeError: (mensaje) => {
    if (/identificaci/i.test(mensaje)) return 'identificacion';
    if (/tel[eé]fono|correo/i.test(mensaje)) return /correo/i.test(mensaje) && !/tel[eé]fono/i.test(mensaje) ? 'correo' : 'telefono';
    return null;
  },

  accionesFila: [
    { icono: 'bi-clock-history', titulo: 'Ver historial', ejecutar: (fila) => abrirDetalle(fila) },
  ],
  };
}

export function montar(contenedor, sesion) {
  iniciarCrud(contenedor, configClientes(sesion), sesion);
}

function cuerpo(d) {
  return {
    nombre: d.nombre,
    tipo: d.tipo,
    identificacion: d.identificacion || null,
    telefono: d.telefono || null,
    correo: d.correo || null,
    direccion: d.direccion || null,
    calificacion: Number(d.calificacion),
  };
}
