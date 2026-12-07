// modulos/equipos.js — CU-03 Gestionar equipos y kits (Módulo Catálogo y kits).
// Pantalla con dos pestañas: Equipos (este archivo) y Kits (kits.js).
// Escribir (crear / editar / dar de baja): solo Administrador. Ventas y Bodega solo consultan.
//
// Contrato Equipos (EquipoController/EquipoModel):
//   GET equipo · GET equipo/{id} (incluye "kits") · POST equipo · PUT equipo/{id} · DELETE equipo/{id} (baja lógica)
//   Cuerpo: codigo, numero_serie, nombre, id_categoria, id_estado_equipo, costo_adquisicion, tarifa_dia, fecha_adquisicion (opcional AAAA-MM-DD)

import { api } from '../api.js';
import { iniciarCrud } from '../crud.js';
import {
  crear, insignia, confirmar, toast, avisarAdvertencias, abrirModal, mostrarAlerta, formatearMoneda,
} from '../ui.js';
import { fotoEquipo } from '../fotos.js';
import { configKits, insigniaEstado, errorTarifa } from './kits.js';

// Los ID salen del orden de inserción de 01_tablas.sql. No hay endpoint que los devuelva.
// Si la base se crea con otro orden, se cambian aquí (un solo lugar).
const CATEGORIAS = [
  { valor: '1', texto: 'Sonido' },
  { valor: '2', texto: 'Iluminación' },
  { valor: '3', texto: 'Cámaras' },
  { valor: '4', texto: 'Pantallas' },
  { valor: '5', texto: 'Mobiliario' },
];
const ESTADOS = [
  { valor: '1', texto: 'Disponible' },
  { valor: '2', texto: 'Alquilado' },
  { valor: '3', texto: 'Mantenimiento' },
  { valor: '4', texto: 'Baja' },
];

const sinTildes = (t) => String(t ?? '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
const idPorNombre = (lista, nombre) => lista.find((o) => sinTildes(o.texto) === sinTildes(nombre))?.valor ?? '';
const textoPorId = (lista, id) => lista.find((o) => o.valor === String(id))?.texto ?? '';

const PATRON_MONTO = /^\d+(\.\d{1,2})?$/;

/** Rellena id_categoria / id_estado_equipo si la lista de la API solo trae los nombres. */
function normalizarEquipos(filas) {
  return filas.map((f) => ({
    ...f,
    id_categoria: String(f.id_categoria ?? idPorNombre(CATEGORIAS, f.categoria)),
    id_estado_equipo: String(f.id_estado_equipo ?? idPorNombre(ESTADOS, f.estado)),
    estado: f.estado ?? textoPorId(ESTADOS, f.id_estado_equipo),
  }));
}

const textoCategoria = (f) => textoPorId(CATEGORIAS, f.id_categoria) || f.categoria || '—';

// ---------------------------------------------------------------------
//  Detalle de un equipo (solo lectura) con los kits a los que pertenece
// ---------------------------------------------------------------------
async function abrirDetalleEquipo(fila) {
  const m = abrirModal(`Equipo ${fila.codigo}`, { tamano: 'modal-lg' });
  m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));
  m.cuerpo.append(crear('div', { class: 'text-center py-4 text-secondary' }, [
    crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }), 'Cargando…',
  ]));

  const r = await api.get(`equipo/${fila.id_equipo}`);
  if (!r.ok) {
    const caja = crear('div');
    mostrarAlerta(caja, 'danger', r.mensaje);
    m.cuerpo.replaceChildren(caja);
    return;
  }
  const [e] = normalizarEquipos([r.data]);

  const dato = (etiqueta, valor) => crear('div', { class: 'col-sm-6' }, [
    crear('div', { class: 'text-secondary small' }, etiqueta),
    crear('div', { class: 'fw-medium' }, valor instanceof Node ? valor : String(valor || '—')),
  ]);

  const kits = Array.isArray(e.kits) ? e.kits : [];
  m.cuerpo.replaceChildren(
    crear('div', { class: 'mb-3' }, fotoEquipo(e.id_categoria, e.codigo, `Imagen ilustrativa de ${textoCategoria(e)}`, 'av-foto-grande')),
    crear('div', { class: 'row g-3 mb-3' }, [
      dato('Nombre', e.nombre),
      dato('Código', e.codigo),
      dato('Número de serie', e.numero_serie),
      dato('Categoría', textoCategoria(e)),
      dato('Estado', insigniaEstado(e.estado)),
      dato('Tarifa por día', formatearMoneda(e.tarifa_dia)),
      dato('Costo de adquisición', formatearMoneda(e.costo_adquisicion)),
      dato('Fecha de adquisición', String(e.fecha_adquisicion ?? '').slice(0, 10)),
    ]),
    crear('h3', { class: 'h6 fw-semibold' }, 'Kits que incluyen este equipo'),
    kits.length === 0
      ? crear('p', { class: 'text-secondary small mb-0' }, 'No pertenece a ningún kit.')
      : crear('div', { class: 'd-flex flex-wrap gap-2' }, kits.map((k) => insignia(k.nombre ?? `Kit ${k.id_kit}`, 'primary')))
  );
}

// ---------------------------------------------------------------------
//  Configuración de la lista de equipos (la pinta crud.js)
// ---------------------------------------------------------------------
function configEquipos(sesion) {
  const esAdmin = sesion.idRol === 1;
  return {
    titulo: 'Equipos',
    singular: 'equipo',
    plural: 'equipos',
    sinTitulo: true,
    subtitulo: 'Inventario de equipo audiovisual: código, categoría, estado y tarifa.',
    ruta: 'equipo',
    idCampo: 'id_equipo',
    placeholderBuscar: 'Buscar por código, nombre o serie…',
    transformar: normalizarEquipos,

    columnas: [
      { campo: 'foto', titulo: 'Foto', ocultarMovil: true, render: (f) => fotoEquipo(f.id_categoria, f.codigo) },
      { campo: 'codigo', titulo: 'Código', render: (f) => crear('span', { class: 'fw-semibold' }, f.codigo) },
      { campo: 'nombre', titulo: 'Nombre' },
      { campo: 'categoria', titulo: 'Categoría', ocultarMovil: true, render: textoCategoria },
      { campo: 'estado', titulo: 'Estado', render: (f) => insigniaEstado(f.estado) },
      { campo: 'tarifa_dia', titulo: 'Tarifa / día', ocultarMovil: true, render: (f) => formatearMoneda(f.tarifa_dia) },
    ],

    buscar: ['codigo', 'nombre', 'numero_serie'],
    filtros: [
      { campo: 'id_categoria', etiqueta: 'Categoría', opciones: CATEGORIAS },
      { campo: 'estado', etiqueta: 'Estado', opciones: ESTADOS.map((e) => ({ valor: e.texto, texto: e.texto })) },
    ],

    acciones: { crear: esAdmin, editar: esAdmin },

    campos: [
      {
        nombre: 'codigo', etiqueta: 'Código', tipo: 'texto', requerido: true, max: 20,
        patron: /^[A-Za-z0-9-]+$/, mensajePatron: 'Use solo letras, números y guiones (sirve para el lector de código de barras).',
        ayuda: 'Único. Máx. 20 caracteres.',
      },
      { nombre: 'numero_serie', etiqueta: 'Número de serie', tipo: 'texto', requerido: true, max: 50, ayuda: 'Único. Máx. 50 caracteres.' },
      { nombre: 'nombre', etiqueta: 'Nombre', tipo: 'texto', requerido: true, max: 100 },
      { nombre: 'id_categoria', etiqueta: 'Categoría', tipo: 'select', requerido: true, opciones: CATEGORIAS },
      {
        nombre: 'id_estado_equipo', etiqueta: 'Estado', tipo: 'select', requerido: true, opciones: ESTADOS,
        valorInicial: '1',
        ayuda: 'Un equipo en Mantenimiento no vuelve a Disponible hasta cerrar su mantenimiento. No se da de baja con reservas confirmadas.',
      },
      {
        nombre: 'costo_adquisicion', etiqueta: 'Costo de adquisición (L)', tipo: 'numero', requerido: true, max: 11,
        validar: (v) => {
          if (!PATRON_MONTO.test(v)) return 'Escriba un número con hasta 2 decimales (ej. 25000.00).';
          return Number(v) > 99999999.99 ? 'No puede exceder 99,999,999.99.' : null;
        },
        ayuda: 'Puede ser 0.',
      },
      { nombre: 'tarifa_dia', etiqueta: 'Tarifa por día (L)', tipo: 'numero', requerido: true, max: 11, validar: (v) => errorTarifa(v), ayuda: 'Mayor a 0.' },
      {
        nombre: 'fecha_adquisicion', etiqueta: 'Fecha de adquisición', tipo: 'fecha',
        valorDe: (f) => String(f.fecha_adquisicion ?? '').slice(0, 10),
        validar: (v) => {
          const anio = Number(String(v).slice(0, 4));
          return anio < 1900 || anio > 2100 ? 'El año debe estar entre 1900 y 2100.' : null;
        },
        ayuda: 'Opcional.',
      },
    ],

    cuerpoCrear: (d) => cuerpoEquipo(d),
    cuerpoEditar: (d) => cuerpoEquipo(d),

    // A1: código o serie duplicados → 400 con el nombre del campo en el mensaje.
    campoDeError: (mensaje) => {
      if (/serie/i.test(mensaje)) return 'numero_serie';
      if (/c[oó]digo/i.test(mensaje)) return 'codigo';
      if (/categor/i.test(mensaje)) return 'id_categoria';
      if (/estado|baja|mantenimiento/i.test(mensaje)) return 'id_estado_equipo';
      if (/tarifa/i.test(mensaje)) return 'tarifa_dia';
      if (/costo/i.test(mensaje)) return 'costo_adquisicion';
      if (/fecha/i.test(mensaje)) return 'fecha_adquisicion';
      return null;
    },

    accionesFila: [
      { icono: 'bi-eye', titulo: 'Ver detalle', ejecutar: (fila) => abrirDetalleEquipo(fila) },
      {
        // A2: con reservas Confirmadas/En curso la API lo bloquea (400) y mostramos su mensaje.
        // A3: si el equipo está en kits, la API responde 200 con una advertencia → aviso amarillo.
        icono: 'bi-arrow-down-circle', titulo: 'Dar de baja', clase: 'text-danger',
        visible: (f) => esAdmin && f.estado !== 'Baja',
        ejecutar: async (fila, { recargar }) => {
          const si = await confirmar('Dar de baja el equipo', `¿Dar de baja ${fila.codigo} · ${fila.nombre}? Dejará de estar disponible para reservas.`, { textoOk: 'Dar de baja', peligro: true });
          if (!si) return;
          const r = await api.delete(`equipo/${fila.id_equipo}`);
          toast(r.mensaje, r.ok ? 'success' : 'danger');
          if (r.ok) { avisarAdvertencias(r.data); recargar(); }
        },
      },
    ],
  };
}

function cuerpoEquipo(d) {
  return {
    codigo: d.codigo,
    numero_serie: d.numero_serie,
    nombre: d.nombre,
    id_categoria: Number(d.id_categoria),
    id_estado_equipo: Number(d.id_estado_equipo),
    costo_adquisicion: Number(d.costo_adquisicion),
    tarifa_dia: Number(d.tarifa_dia),
    fecha_adquisicion: d.fecha_adquisicion || null,
  };
}

// ---------------------------------------------------------------------
//  Pantalla con pestañas
// ---------------------------------------------------------------------
export function montar(contenedor, sesion) {
  const esAdmin = sesion.idRol === 1;
  const paneEquipos = crear('div', { class: 'tab-pane fade show active', id: 'tabEquipos', role: 'tabpanel', tabindex: '0' });
  const paneKits = crear('div', { class: 'tab-pane fade', id: 'tabKits', role: 'tabpanel', tabindex: '0' });

  const pestana = (id, texto, iconoNombre, activa) => crear('li', { class: 'nav-item', role: 'presentation' },
    crear('button', {
      class: `nav-link${activa ? ' active' : ''}`, id: `${id}-btn`, type: 'button', role: 'tab',
      'data-bs-toggle': 'tab', 'data-bs-target': `#${id}`, 'aria-controls': id, 'aria-selected': activa ? 'true' : 'false',
    }, [crear('i', { class: `bi ${iconoNombre} me-2`, 'aria-hidden': 'true' }), texto]));

  const nota = esAdmin ? null : crear('div', { class: 'mb-3' });
  if (nota) mostrarAlerta(nota, 'info', 'Modo consulta: solo el Administrador puede crear, editar o dar de baja equipos y kits.');

  contenedor.replaceChildren(
    crear('div', { class: 'mb-3' }, [
      crear('h1', { class: 'h3 fw-semibold mb-1' }, 'Equipos y kits'),
      crear('p', { class: 'text-secondary mb-0' }, 'Catálogo de equipo audiovisual y combos (kits) con tarifa propia.'),
    ]),
    ...(nota ? [nota] : []),
    crear('ul', { class: 'nav nav-tabs mb-3', role: 'tablist' }, [
      pestana('tabEquipos', 'Equipos', 'bi-box-seam', true),
      pestana('tabKits', 'Kits', 'bi-boxes', false),
    ]),
    crear('div', { class: 'tab-content' }, [paneEquipos, paneKits])
  );

  iniciarCrud(paneEquipos, configEquipos(sesion), sesion);

  // La lista de kits se carga la primera vez que se abre su pestaña.
  let kitsListos = false;
  contenedor.querySelector('#tabKits-btn').addEventListener('shown.bs.tab', () => {
    if (kitsListos) return;
    kitsListos = true;
    iniciarCrud(paneKits, configKits(sesion), sesion);
  });
}
