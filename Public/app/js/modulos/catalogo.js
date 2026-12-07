// modulos/catalogo.js — CU-22 Consultar catálogo por API (Módulo API y seguridad).
// Visor de SOLO LECTURA del catálogo que consume el sitio web de la empresa. Roles: 1, 2, 3.
//
// Rutas (CatalogoController/Model):
//   GET catalogo → {equipos:[{id_equipo,codigo,nombre,categoria,estado,tarifa_dia}], kits:[{id_kit,codigo,nombre,tarifa_dia}]}
//   GET catalogo/equipo/{id} · GET catalogo/kit/{id} (con "equipos") → 404 si no existe (A3)
//   GET catalogo/disponibilidad/{equipo|kit}/{id}/{AAAA-MM-DD}/{AAAA-MM-DD} → {disponible, conflictos:[{codigo,motivo,fecha_inicio,fecha_fin}]}
//   401 token inválido/vencido (A1, lo maneja api.js) · 403 rol sin permiso (A2)

import { api } from '../api.js';
import { crear, insignia, abrirModal, mostrarAlerta, setCargando, normalizar, formatearMoneda } from '../ui.js';
import { fotoPorNombre, fotoKit } from '../fotos.js';
import { insigniaEstado } from './kits.js';

function verFotoGrande(src, titulo) {
  const modal = abrirModal(titulo, { tamano: 'modal-lg' });
  const img = crear('img', { src: src, class: 'img-fluid rounded w-100' });
  modal.cuerpo.append(img);
  modal.pie.append(crear('button', { class: 'btn btn-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));
}
const icono = (n, extra = '') => crear('i', { class: `bi ${n} ${extra}`.trim(), 'aria-hidden': 'true' });
const sinNulos = (lista) => lista.filter(Boolean);
const spinner = (texto = 'Cargando…') => crear('div', { class: 'text-center py-5 text-secondary' }, [
  crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }), texto,
]);
const fechaCorta = (v) => String(v ?? '').slice(0, 10);

const RUTAS_API = [
  ['GET catalogo', 'Equipos y kits publicados'],
  ['GET catalogo/equipo/{id}', 'Detalle de un equipo'],
  ['GET catalogo/kit/{id}', 'Detalle de un kit con sus equipos'],
  ['GET catalogo/disponibilidad/{equipo|kit}/{id}/{inicio}/{fin}', 'Disponibilidad en un rango (AAAA-MM-DD)'],
  ['GET catalogo/disponibles/{inicio}/{fin}', 'Equipos libres en un rango'],
];

export function montar(contenedor, sesion) {
  const estado = { equipos: [], kits: [], tipo: 'equipos', texto: '', categoria: '', estadoEquipo: '' };

  // ---- Estructura fija ----
  const zonaRango = crear('div', { class: 'small mt-2', 'aria-live': 'polite' });
  const inIni = crear('input', { type: 'date', class: 'form-control', 'aria-label': 'Fecha inicial' });
  const inFin = crear('input', { type: 'date', class: 'form-control', 'aria-label': 'Fecha final' });
  const filtros = crear('div', { class: 'd-flex flex-wrap gap-2 mb-3' });
  const grid = crear('div', { class: 'row g-3' });
  const zona = crear('div');

  const pestana = (id, texto, ic) => {
    const b = crear('button', { type: 'button', class: 'nav-link', 'data-tipo': id }, [icono(ic, 'me-2'), texto]);
    b.addEventListener('click', () => { estado.tipo = id; estado.texto = ''; estado.categoria = ''; estado.estadoEquipo = ''; pintarTodo(); });
    return crear('li', { class: 'nav-item' }, b);
  };
  const tabs = crear('ul', { class: 'nav nav-tabs mb-3' }, [pestana('equipos', 'Equipos', 'bi-box-seam'), pestana('kits', 'Kits', 'bi-boxes')]);

  const info = crear('details', { class: 'mb-3' }, [
    crear('summary', { class: 'small text-secondary' }, 'Rutas que consume el sitio web (requieren token Bearer)'),
    crear('ul', { class: 'small mt-2 mb-0' }, RUTAS_API.map(([ruta, texto]) => crear('li', {}, [crear('code', {}, ruta), ` — ${texto}`]))),
  ]);

  contenedor.replaceChildren(
    crear('div', { class: 'mb-3' }, [
      crear('h1', { class: 'h3 fw-semibold mb-1' }, 'Catálogo y disponibilidad'),
      crear('p', { class: 'text-secondary mb-0' }, 'Lo mismo que ve el sitio web de la empresa por la API. Solo lectura.'),
    ]),
    info,
    crear('div', { class: 'av-tarjeta p-3 mb-3' }, [
      crear('div', { class: 'fw-medium small mb-2' }, 'Consultar disponibilidad por fechas'),
      crear('div', { class: 'row g-2' }, [
        crear('div', { class: 'col-6 col-md-3' }, [crear('label', { class: 'form-label small mb-0' }, 'Desde'), inIni]),
        crear('div', { class: 'col-6 col-md-3' }, [crear('label', { class: 'form-label small mb-0' }, 'Hasta'), inFin]),
      ]),
      zonaRango,
      crear('div', { class: 'form-text' }, 'Elija el rango y pulse "Disponibilidad" en cada tarjeta.'),
    ]),
    tabs, filtros, zona
  );

  const limpiarResultados = () => grid.querySelectorAll('[data-res]').forEach((n) => n.replaceChildren());
  inIni.addEventListener('change', () => { zonaRango.replaceChildren(); limpiarResultados(); });
  inFin.addEventListener('change', () => { zonaRango.replaceChildren(); limpiarResultados(); });

  /** Devuelve {ini, fin} o null (y explica por qué). */
  function rango() {
    const ini = inIni.value; const fin = inFin.value;
    let msg = null;
    if (!ini || !fin) msg = 'Elija la fecha inicial y la final.';
    else if (ini > fin) msg = 'La fecha inicial no puede ser mayor a la final.';
    zonaRango.replaceChildren(msg ? crear('span', { class: 'text-danger' }, msg) : '');
    return msg ? null : { ini, fin };
  }

  const caja = (tipo, hijos) => crear('div', { class: `alert alert-${tipo} py-2 px-2 small mb-0` }, hijos);

  async function comprobar(tipo, id, resultado, boton) {
    const r = rango();
    if (!r) return;
    setCargando(boton, true, 'Consultando…');
    const resp = await api.get(`catalogo/disponibilidad/${tipo}/${id}/${r.ini}/${r.fin}`);
    setCargando(boton, false);
    if (!resp.ok) { resultado.replaceChildren(caja('danger', resp.mensaje)); return; }
    if (resp.data?.disponible) {
      resultado.replaceChildren(caja('success', [icono('bi-check-circle', 'me-1'), `Disponible del ${r.ini} al ${r.fin}.`]));
      return;
    }
    const conflictos = Array.isArray(resp.data?.conflictos) ? resp.data.conflictos : [];
    resultado.replaceChildren(caja('warning', [
      crear('div', { class: 'fw-medium' }, [icono('bi-exclamation-triangle', 'me-1'), 'No disponible en ese rango']),
      ...conflictos.map((c) => crear('div', {}, `${c.motivo ?? 'Conflicto'}${c.codigo ? ` · ${c.codigo}` : ''}: ${fechaCorta(c.fecha_inicio)} a ${c.fecha_fin ? fechaCorta(c.fecha_fin) : 'sin fecha de fin'}`)),
    ]));
  }

  // ---- Tarjetas ----
  function tarjeta({ foto, codigo, badge, nombre, detalle, nota, id, tipo, extra }) {
    const resultado = crear('div', { class: 'mt-2', 'data-res': '', 'aria-live': 'polite' });
    const btn = crear('button', { type: 'button', class: 'btn btn-sm btn-outline-primary' }, [icono('bi-calendar-check', 'me-1'), 'Disponibilidad']);
    btn.addEventListener('click', () => comprobar(tipo, id, resultado, btn));
    return crear('div', { class: 'col-sm-6 col-lg-4 col-xl-3' }, crear('div', { class: 'card h-100' }, [
      foto,
      crear('div', { class: 'card-body d-flex flex-column' }, sinNulos([
        crear('div', { class: 'd-flex justify-content-between align-items-start gap-2 mb-1' }, sinNulos([crear('span', { class: 'fw-semibold' }, codigo), badge])),
        crear('div', { class: 'mb-1' }, nombre),
        crear('div', { class: 'text-secondary small mb-2' }, detalle),
        nota ? crear('div', { class: 'small text-warning-emphasis mb-2' }, nota) : null,
        crear('div', { class: 'mt-auto d-flex flex-wrap gap-2' }, sinNulos([btn, extra])),
        resultado,
      ])),
    ]));
  }

 const tarjetaEquipo = (e) => {
  const img = fotoPorNombre(e.categoria, e.codigo, '', 'av-foto-card');
  img.style.cursor = 'pointer';
  img.style.objectFit = 'contain'; 
  img.style.maxHeight = '200px';
  img.style.backgroundColor = '#f8f9fa';
  img.addEventListener('click', () => verFotoGrande(img.src, e.nombre));

  return tarjeta({
    foto: img,
    codigo: e.codigo,
    badge: insigniaEstado(e.estado),
    nombre: e.nombre,
    detalle: `${e.categoria ?? '—'} · ${formatearMoneda(e.tarifa_dia)} / día`,
    nota: e.estado === 'Mantenimiento' ? 'En mantenimiento: no se puede reservar ni sacar.' : null,
    id: e.id_equipo, 
    tipo: 'equipo',
  });
};
  const tarjetaKit = (k) => {
  const img = fotoKit(k.codigo, '', 'av-foto-card'); // Aquí usamos fotoKit
  img.style.cursor = 'pointer';
  img.style.objectFit = 'contain';
  img.style.maxHeight = '200px';
  img.style.backgroundColor = '#f8f9fa';
  
  img.addEventListener('click', () => verFotoGrande(img.src, k.nombre));

  return tarjeta({
    foto: img,
    codigo: k.codigo,
    badge: insigniaEstado('Disponible'), // O como lo tengas tú
    nombre: k.nombre,
    detalle: `Kit · ${formatearMoneda(k.tarifa_dia)} / día`,
    id: k.id_kit, 
    tipo: 'kit',
  });
};

  async function abrirKit(k) {
    const m = abrirModal(`Kit ${k.codigo}`, { tamano: 'modal-lg' });
    m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));
    m.cuerpo.append(spinner());
    const r = await api.get(`catalogo/kit/${k.id_kit}`);
    if (!r.ok) { const c = crear('div'); mostrarAlerta(c, 'danger', r.mensaje); m.cuerpo.replaceChildren(c); return; }
    const equipos = Array.isArray(r.data?.equipos) ? r.data.equipos : [];
    m.cuerpo.replaceChildren(
      crear('div', { class: 'mb-3' }, [
        crear('div', { class: 'fw-semibold' }, r.data.nombre),
        crear('div', { class: 'text-secondary small' }, `Tarifa: ${formatearMoneda(r.data.tarifa_dia)} por día`),
      ]),
      equipos.length === 0
        ? crear('p', { class: 'text-secondary small mb-0' }, 'Este kit no tiene equipos.')
        : crear('ul', { class: 'list-group' }, equipos.map((e) => crear('li', { class: 'list-group-item d-flex align-items-center gap-2' }, [
          crear('span', { class: 'flex-grow-1' }, [crear('span', { class: 'fw-semibold' }, e.codigo), ` · ${e.nombre ?? ''}`]),
          insigniaEstado(e.estado),
        ])))
    );
  }

  // ---- Filtros y pintado ----
  function pintarFiltros() {
    const buscador = crear('input', { type: 'search', class: 'form-control', style: 'max-width: 280px', placeholder: 'Buscar por código o nombre…', 'aria-label': 'Buscar', value: estado.texto });
    buscador.addEventListener('input', () => { estado.texto = buscador.value; pintarGrid(); });
    const lista = [buscador];
    if (estado.tipo === 'equipos') {
      const sel = (etiqueta, opciones, actual, alCambiar) => {
        const s = crear('select', { class: 'form-select w-auto', 'aria-label': etiqueta }, [
          crear('option', { value: '' }, `${etiqueta}: todos`),
          ...opciones.map((o) => crear('option', { value: o }, o)),
        ]);
        s.value = actual;
        s.addEventListener('change', () => alCambiar(s.value));
        return s;
      };
      const unicos = (campo) => [...new Set(estado.equipos.map((e) => e[campo]).filter(Boolean))].sort();
      lista.push(
        sel('Categoría', unicos('categoria'), estado.categoria, (v) => { estado.categoria = v; pintarGrid(); }),
        sel('Estado', unicos('estado'), estado.estadoEquipo, (v) => { estado.estadoEquipo = v; pintarGrid(); })
      );
    }
    filtros.replaceChildren(...lista);
  }

  function pintarGrid() {
    const q = normalizar(estado.texto.trim());
    const base = estado.tipo === 'equipos' ? estado.equipos : estado.kits;
    const visibles = base.filter((x) => {
      if (estado.tipo === 'equipos') {
        if (estado.categoria && x.categoria !== estado.categoria) return false;
        if (estado.estadoEquipo && x.estado !== estado.estadoEquipo) return false;
      }
      return !q || normalizar(`${x.codigo} ${x.nombre}`).includes(q);
    });
    grid.replaceChildren(...visibles.map(estado.tipo === 'equipos' ? tarjetaEquipo : tarjetaKit));
    zona.replaceChildren(
      crear('div', { class: 'text-secondary small mb-2' }, `${visibles.length} de ${base.length} ${estado.tipo === 'equipos' ? 'equipos' : 'kits'}`),
      visibles.length === 0 ? crear('p', { class: 'text-secondary' }, 'No hay resultados con esos filtros.') : grid
    );
  }

  function pintarTodo() {
    tabs.querySelectorAll('.nav-link').forEach((b) => b.classList.toggle('active', b.dataset.tipo === estado.tipo));
    pintarFiltros();
    pintarGrid();
  }

  async function cargar() {
    zona.replaceChildren(spinner());
    const r = await api.get('catalogo');
    if (!r.ok) {
      const c = crear('div', { class: 'mb-2' });
      mostrarAlerta(c, 'danger', r.mensaje);
      const reintentar = crear('button', { type: 'button', class: 'btn btn-outline-secondary btn-sm' }, 'Reintentar');
      reintentar.addEventListener('click', cargar);
      zona.replaceChildren(c, reintentar);
      return;
    }
    estado.equipos = Array.isArray(r.data?.equipos) ? r.data.equipos : [];
    estado.kits = Array.isArray(r.data?.kits) ? r.data.kits : [];
    pintarTodo();
  }

  cargar();
}
