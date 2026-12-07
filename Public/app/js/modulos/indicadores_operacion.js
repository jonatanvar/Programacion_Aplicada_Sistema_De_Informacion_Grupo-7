// modulos/indicadores_operacion.js — Indicadores de operación (Dashboard) · Edwin Cruz
// Muestra: estado de la bodega, costo de mantenimiento relativo, tasa de incidentes y, solo para el
// Administrador, utilización, ingreso por equipo y retorno de inversión.
//
// Se puede usar de dos maneras:
//   1) Dentro del Dashboard:   import { montarIndicadoresOperacion } from './indicadores_operacion.js';
//                              montarIndicadoresOperacion(contenedor, sesion, { desde, hasta });
//   2) Como pantalla propia:   export montar(contenedor, sesion)  (línea de menú en docs/NOTAS_BACKEND_indicadores_operacion.md)
//
// API (IndicadorController, solo lectura; el rol se valida en el servidor):
//   GET indicador/bodega                      → conteos de hoy
//   GET indicador/operacion/{desde}/{hasta}   → { periodo, resumen, incidentes, equipos[] }  (fechas AAAA-MM-DD)
// Los números llegan como texto ("198", "20.00"): aquí se convierten con Number().
// Sin librerías: barras con Bootstrap/HTML. Todo dato de la API se escribe con crear()/textContent.

import { api } from '../api.js';
import { crear, insignia, formatearMoneda, mostrarAlerta, setCargando } from '../ui.js';

// Umbrales SOLO de presentación (colores y etiquetas); los cálculos viven en la base de datos.
const UMBRALES = { ocioso: 20, saturado: 80, pocoRentable: 50 };
const FILAS_INICIALES = 25;

const icono = (n, extra = '') => crear('i', { class: `bi ${n} ${extra}`.trim(), 'aria-hidden': 'true' });
const num = (v) => (v === null || v === undefined || v === '' ? null : Number(v));
const pct = (v) => (num(v) === null ? '—' : `${num(v).toLocaleString('es-HN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })} %`);
const entero = (v) => (num(v) === null ? '—' : num(v).toLocaleString('es-HN'));
const isoLocal = (d) => d.toLocaleDateString('en-CA'); // AAAA-MM-DD en hora local

export function rangoPorDefecto() {
  const hasta = new Date();
  const desde = new Date();
  desde.setFullYear(desde.getFullYear() - 1);
  desde.setDate(desde.getDate() + 1);
  return { desde: isoLocal(desde), hasta: isoLocal(hasta) };
}

function validarRango(desde, hasta) {
  if (!desde || !hasta) return 'Indique las fechas Desde y Hasta.';
  if (desde > hasta) return 'La fecha Desde no puede ser posterior a la fecha Hasta.';
  const dias = (new Date(`${hasta}T00:00:00`) - new Date(`${desde}T00:00:00`)) / 86400000 + 1;
  if (dias > 1830) return 'El rango no puede superar 5 años.';
  if (desde < '2000-01-01' || hasta > '2100-12-31') return 'Use fechas entre los años 2000 y 2100.';
  return null;
}

// ---------------------------------------------------------------------
//  Piezas visuales
// ---------------------------------------------------------------------
function tarjeta(titulo, valor, { nota, iconoNombre, tono = 'primary' } = {}) {
  return crear('div', { class: 'col-6 col-lg-3' }, crear('div', { class: 'av-tarjeta p-3 h-100' }, [
    crear('div', { class: 'd-flex justify-content-between align-items-start' }, [
      crear('div', { class: 'text-secondary small' }, titulo),
      iconoNombre ? icono(iconoNombre, `text-${tono}`) : null,
    ].filter(Boolean)),
    crear('div', { class: 'fs-4 fw-semibold' }, valor),
    nota ? crear('div', { class: 'small text-secondary' }, nota) : null,
  ].filter(Boolean)));
}

function barra(valor, max, tono = 'primary', etiqueta = '') {
  const ancho = max > 0 ? Math.max(0, Math.min(100, (valor * 100) / max)) : 0;
  return crear('div', { class: 'progress', style: 'height: 10px', role: 'progressbar', 'aria-label': etiqueta, 'aria-valuenow': String(Math.round(ancho)), 'aria-valuemin': '0', 'aria-valuemax': '100' },
    crear('div', { class: `progress-bar bg-${tono}`, style: `width: ${ancho}%` }));
}

function seccion(titulo, ayuda, ...contenido) {
  return crear('section', { class: 'mb-4' }, [
    crear('div', { class: 'mb-2' }, [
      crear('h2', { class: 'h5 fw-semibold mb-0' }, titulo),
      ayuda ? crear('div', { class: 'small text-secondary' }, ayuda) : null,
    ].filter(Boolean)),
    ...contenido,
  ]);
}

/** Estado de la bodega (foto de hoy). */
function pintarBodega(b) {
  const total = num(b.equipos_total) || 0;
  const partes = [
    ['Disponibles', num(b.equipos_disponibles), 'success'],
    ['Alquilados', num(b.equipos_alquilados), 'primary'],
    ['En mantenimiento', num(b.equipos_en_mantenimiento), 'warning'],
    ['De baja', num(b.equipos_de_baja), 'secondary'],
  ];
  const apilada = crear('div', { class: 'progress mb-2', style: 'height: 18px', role: 'img', 'aria-label': 'Equipos por estado' },
    partes.filter(([, n]) => n > 0).map(([t, n, tono]) => crear('div', { class: `progress-bar bg-${tono}`, style: `width: ${(n * 100) / total}%`, title: `${t}: ${n}` })));
  const leyenda = crear('div', { class: 'd-flex flex-wrap gap-3 small mb-3' }, partes.map(([t, n, tono]) =>
    crear('span', {}, [crear('span', { class: `d-inline-block rounded-1 me-1 bg-${tono}`, style: 'width:10px;height:10px' }), `${t}: `, crear('strong', {}, entero(n))])));
  return seccion('Estado de la bodega', 'Foto de hoy: cuántos equipos hay en cada estado y qué falta mover.',
    crear('div', { class: 'av-tarjeta p-3 mb-3' }, [crear('div', { class: 'small text-secondary mb-1' }, `${entero(total)} equipos en total`), apilada, leyenda]),
    crear('div', { class: 'row g-3' }, [
      tarjeta('Reservas confirmadas', entero(b.reservas_confirmadas), { nota: 'Pendientes de salida', iconoNombre: 'bi-box-arrow-right' }),
      tarjeta('Reservas en curso', entero(b.reservas_en_curso), { nota: 'Equipos fuera de bodega', iconoNombre: 'bi-truck' }),
      tarjeta('En retraso', entero(b.reservas_en_retraso), { nota: 'Reservas vencidas sin devolver', iconoNombre: 'bi-clock-history', tono: num(b.reservas_en_retraso) > 0 ? 'danger' : 'secondary' }),
      tarjeta('Equipos por devolver', entero(b.equipos_por_devolver), { nota: 'Salieron y no han regresado', iconoNombre: 'bi-box-arrow-in-left' }),
      tarjeta('Listas para liquidar', entero(b.reservas_por_liquidar), { nota: 'Todo devuelto, falta liquidar', iconoNombre: 'bi-calculator' }),
      tarjeta('Mantenimiento en proceso', entero(b.mantenimientos_en_proceso), { iconoNombre: 'bi-wrench', tono: 'warning' }),
      tarjeta('Mantenimiento programado', entero(b.mantenimientos_programados), { nota: `${entero(b.mantenimientos_proximos_7_dias)} en los próximos 7 días`, iconoNombre: 'bi-calendar-check' }),
    ]));
}

/** Tarjetas del periodo (las de dinero solo las recibe el Administrador). */
function pintarResumen(d, esAdmin) {
  const r = d.resumen;
  const tarjetas = [];
  if (esAdmin) {
    tarjetas.push(
      tarjeta('Ingreso por alquiler', formatearMoneda(r.ingreso_periodo), { nota: `${entero(r.equipos_con_ingreso)} equipos con ingreso`, iconoNombre: 'bi-cash-coin', tono: 'success' }),
      tarjeta('Utilización', pct(r.utilizacion_pct), { nota: `${entero(r.dias_alquilados)} de ${entero(r.dias_disponibles)} días`, iconoNombre: 'bi-speedometer2' }),
      tarjeta('Retorno de inversión', pct(r.retorno_inversion_pct), { nota: 'Acumulado, no depende del rango', iconoNombre: 'bi-graph-up-arrow', tono: 'success' }),
    );
  }
  tarjetas.push(
    tarjeta('Gasto de mantenimiento', formatearMoneda(r.gasto_mantenimiento), { nota: 'Mantenimientos finalizados', iconoNombre: 'bi-wrench', tono: 'warning' }),
    tarjeta('Costo de mantenimiento relativo', pct(r.costo_relativo_pct), { nota: r.costo_relativo_pct === null ? 'Sin ingresos en el periodo' : 'Gasto ÷ ingreso por alquiler', iconoNombre: 'bi-percent', tono: 'warning' }),
  );
  return seccion('Resumen del periodo', `Del ${d.periodo.desde} al ${d.periodo.hasta_efectivo}${d.periodo.hasta_efectivo !== d.periodo.hasta ? ' (no se cuentan días futuros)' : ''}.`,
    crear('div', { class: 'row g-3' }, tarjetas));
}

/** Tasa de incidentes (sobre alquileres devueltos en el periodo). */
function pintarIncidentes(i) {
  const devueltas = num(i.reservas_devueltas) || 0;
  const tasa = num(i.tasa_incidentes_pct);
  return seccion('Tasa de incidentes', 'Alquileres con daño o faltante ÷ alquileres devueltos en el periodo. El retraso no cuenta.',
    crear('div', { class: 'row g-3' }, [
      tarjeta('Tasa de incidentes', pct(i.tasa_incidentes_pct), {
        nota: devueltas === 0 ? 'No hubo devoluciones en el periodo' : `${entero(i.reservas_con_incidente)} de ${entero(devueltas)} alquileres devueltos`,
        iconoNombre: 'bi-exclamation-octagon', tono: tasa !== null && tasa > 0 ? 'danger' : 'secondary',
      }),
      tarjeta('Daños', entero(i.incidentes_dano), { nota: 'Incidentes registrados', iconoNombre: 'bi-tools', tono: 'danger' }),
      tarjeta('Faltantes', entero(i.incidentes_faltante), { nota: 'Incidentes registrados', iconoNombre: 'bi-box-seam', tono: 'warning' }),
      tarjeta('Retrasos', entero(i.incidentes_retraso), { nota: 'Informativo, no entra en la tasa', iconoNombre: 'bi-clock-history', tono: 'secondary' }),
    ]));
}

/** Barras: los 10 equipos con más ingreso (Admin) o más gasto de mantenimiento (Bodega). */
function pintarTop(equipos, esAdmin) {
  const campo = esAdmin ? 'ingreso_periodo' : 'gasto_mantenimiento';
  const top = [...equipos].filter((e) => num(e[campo]) > 0).sort((a, b) => num(b[campo]) - num(a[campo])).slice(0, 10);
  const titulo = esAdmin ? 'Equipos con más ingreso' : 'Equipos con más gasto de mantenimiento';
  if (top.length === 0) {
    return seccion(titulo, null, crear('p', { class: 'text-secondary mb-0' }, 'No hay datos en este periodo.'));
  }
  const max = num(top[0][campo]);
  return seccion(titulo, 'Los 10 primeros del periodo.', crear('div', { class: 'av-tarjeta p-3' },
    top.map((e) => crear('div', { class: 'row align-items-center g-2 mb-2' }, [
      crear('div', { class: 'col-12 col-md-4 text-truncate' }, [crear('strong', {}, e.codigo), ` · ${e.nombre}`]),
      crear('div', { class: 'col-8 col-md-6' }, barra(num(e[campo]), max, esAdmin ? 'success' : 'warning', `${e.codigo}`)),
      crear('div', { class: 'col-4 col-md-2 text-end small fw-medium' }, formatearMoneda(e[campo])),
    ]))));
}

// ---------------------------------------------------------------------
//  Tabla por equipo (ordenable y con buscador)
// ---------------------------------------------------------------------
function pintarTabla(equipos, esAdmin) {
  const estado = { texto: '', orden: esAdmin ? 'ingreso_periodo' : 'gasto_mantenimiento', dir: -1, limite: FILAS_INICIALES };

  const columnas = esAdmin
    ? [
      { campo: 'codigo', titulo: 'Equipo' },
      { campo: 'categoria', titulo: 'Categoría', movil: false },
      { campo: 'utilizacion_pct', titulo: 'Utilización' },
      { campo: 'ingreso_periodo', titulo: 'Ingreso' },
      { campo: 'retorno_inversion_pct', titulo: 'Retorno de inversión' },
      { campo: 'gasto_mantenimiento', titulo: 'Gasto mant.', movil: false },
      { campo: 'costo_relativo_pct', titulo: 'Costo relativo' },
    ]
    : [
      { campo: 'codigo', titulo: 'Equipo' },
      { campo: 'categoria', titulo: 'Categoría', movil: false },
      { campo: 'estado', titulo: 'Estado', movil: false },
      { campo: 'gasto_mantenimiento', titulo: 'Gasto mant.' },
      { campo: 'costo_relativo_pct', titulo: 'Costo relativo' },
    ];

  const celda = (e, campo) => {
    switch (campo) {
      case 'codigo': return crear('span', {}, [crear('span', { class: 'fw-semibold' }, e.codigo), crear('div', { class: 'small text-secondary' }, e.nombre)]);
      case 'utilizacion_pct': {
        const u = num(e.utilizacion_pct);
        if (u === null) return crear('span', { class: 'text-secondary' }, 'Sin días disponibles');
        const etiqueta = u < UMBRALES.ocioso ? insignia('Ocioso', 'warning') : u >= UMBRALES.saturado ? insignia('Saturado', 'danger') : null;
        return crear('div', { style: 'min-width:120px' }, [crear('div', { class: 'small' }, [pct(u), ' ', etiqueta].filter(Boolean)), barra(u, 100, u >= UMBRALES.saturado ? 'danger' : u < UMBRALES.ocioso ? 'warning' : 'primary', `Utilización de ${e.codigo}`)]);
      }
      case 'ingreso_periodo': return crear('span', { class: 'text-nowrap' }, formatearMoneda(e.ingreso_periodo));
      case 'retorno_inversion_pct': {
        const r = num(e.retorno_inversion_pct);
        return crear('span', { class: 'text-nowrap' }, [pct(r), ' ', r !== null && r >= 100 ? insignia('Recuperado', 'success') : null].filter(Boolean));
      }
      case 'gasto_mantenimiento': return crear('span', { class: 'text-nowrap' }, formatearMoneda(e.gasto_mantenimiento));
      case 'costo_relativo_pct': {
        const c = num(e.costo_relativo_pct);
        if (c === null) return crear('span', { class: 'text-secondary' }, num(e.gasto_mantenimiento) > 0 ? 'Sin ingresos' : '—');
        return crear('span', { class: 'text-nowrap' }, [pct(c), ' ', c >= UMBRALES.pocoRentable ? insignia('Poco rentable', 'danger') : null].filter(Boolean));
      }
      default: return String(e[campo] ?? '—');
    }
  };

  const buscador = crear('input', { type: 'search', class: 'form-control', style: 'max-width: 280px', placeholder: 'Buscar por código, nombre o categoría…', 'aria-label': 'Buscar equipo' });
  const cuerpo = crear('tbody');
  const pie = crear('div', { class: 'd-flex justify-content-between align-items-center small text-secondary mt-2' });
  const encabezado = crear('tr');

  function ordenar(lista) {
    const c = estado.orden;
    return [...lista].sort((a, b) => {
      const va = ['codigo', 'categoria', 'estado'].includes(c) ? String(a[c] ?? '') : num(a[c]);
      const vb = ['codigo', 'categoria', 'estado'].includes(c) ? String(b[c] ?? '') : num(b[c]);
      if (va === null && vb === null) return 0;
      if (va === null) return 1; // los vacíos siempre al final
      if (vb === null) return -1;
      return (va < vb ? -1 : va > vb ? 1 : 0) * estado.dir;
    });
  }

  function pintarEncabezado() {
    encabezado.replaceChildren(...columnas.map((c) => {
      const activa = estado.orden === c.campo;
      const boton = crear('button', { type: 'button', class: 'btn btn-link p-0 text-decoration-none fw-semibold text-body' }, [c.titulo, ' ', icono(activa ? (estado.dir === 1 ? 'bi-sort-up' : 'bi-sort-down') : 'bi-arrow-down-up', activa ? '' : 'text-secondary opacity-50')]);
      boton.addEventListener('click', () => {
        if (estado.orden === c.campo) estado.dir *= -1; else { estado.orden = c.campo; estado.dir = c.campo === 'codigo' ? 1 : -1; }
        pintarEncabezado(); pintar();
      });
      return crear('th', { scope: 'col', class: c.movil === false ? 'd-none d-md-table-cell' : '', 'aria-sort': activa ? (estado.dir === 1 ? 'ascending' : 'descending') : 'none' }, boton);
    }));
  }

  function pintar() {
    const q = estado.texto.trim().toLowerCase();
    const filtrados = ordenar(equipos.filter((e) => !q || `${e.codigo} ${e.nombre} ${e.categoria}`.toLowerCase().includes(q)));
    const visibles = filtrados.slice(0, estado.limite);
    cuerpo.replaceChildren(...(visibles.length === 0
      ? [crear('tr', {}, crear('td', { colspan: String(columnas.length), class: 'text-center text-secondary py-4' }, 'No hay equipos que coincidan.'))]
      : visibles.map((e) => crear('tr', {}, columnas.map((c) => crear('td', { class: c.movil === false ? 'd-none d-md-table-cell' : '' }, celda(e, c.campo)))))));
    const resto = filtrados.length - visibles.length;
    const mas = resto > 0 ? crear('button', { type: 'button', class: 'btn btn-sm btn-outline-secondary' }, `Ver más (${resto})`) : null;
    mas?.addEventListener('click', () => { estado.limite += FILAS_INICIALES; pintar(); });
    pie.replaceChildren(crear('span', {}, `Mostrando ${visibles.length} de ${filtrados.length} equipos`), ...(mas ? [mas] : []));
  }

  buscador.addEventListener('input', () => { estado.texto = buscador.value; estado.limite = FILAS_INICIALES; pintar(); });
  pintarEncabezado();
  pintar();

  return seccion('Indicadores por equipo', 'Haga clic en un título de columna para ordenar.',
    crear('div', { class: 'av-tarjeta p-3' }, [
      crear('div', { class: 'mb-3' }, buscador),
      crear('div', { class: 'table-responsive' }, crear('table', { class: 'table align-middle av-tabla mb-0' }, [crear('thead', {}, encabezado), cuerpo])),
      pie,
    ]));
}

/** Explicación corta de cada cálculo (para quien lee el dashboard). */
function pintarAyuda(esAdmin) {
  const filas = [
    ['Utilización', 'Días alquilados ÷ días disponibles × 100. Los días disponibles descuentan el tiempo en mantenimiento y empiezan en la fecha de adquisición. Menos de 20 % se marca Ocioso y 80 % o más, Saturado.'],
    ['Ingreso por equipo', 'Solo alquiler (no incluye cargos por daño ni retraso), de reservas ya liquidadas, repartido por los días que caen dentro del periodo.'],
    ['Retorno de inversión', 'Ingreso por alquiler de toda la vida del equipo ÷ costo de adquisición × 100. 100 % o más significa que el equipo ya se pagó.'],
    ['Costo de mantenimiento relativo', 'Gasto de mantenimientos finalizados en el periodo ÷ ingreso por alquiler del mismo periodo × 100. 50 % o más se marca Poco rentable.'],
    ['Tasa de incidentes', 'Alquileres con daño o faltante ÷ alquileres con devolución registrada en el periodo × 100. El retraso no cuenta.'],
  ].filter(([t]) => esAdmin || ['Costo de mantenimiento relativo', 'Tasa de incidentes'].includes(t));
  const id = `ayuda_ind_${Math.random().toString(36).slice(2, 8)}`;
  return crear('div', { class: 'mb-4' }, [
    crear('button', { type: 'button', class: 'btn btn-sm btn-outline-secondary', 'data-bs-toggle': 'collapse', 'data-bs-target': `#${id}`, 'aria-expanded': 'false', 'aria-controls': id }, [icono('bi-info-circle', 'me-1'), 'Cómo se calcula cada indicador']),
    crear('div', { class: 'collapse mt-2', id }, crear('div', { class: 'av-tarjeta p-3' }, crear('dl', { class: 'mb-0 small' },
      filas.flatMap(([t, d]) => [crear('dt', {}, t), crear('dd', { class: 'text-secondary' }, d)])))),
  ]);
}

// ---------------------------------------------------------------------
//  Entrada para el Dashboard
// ---------------------------------------------------------------------
/**
 * Pinta los indicadores dentro de `contenedor`.
 * opciones.desde / opciones.hasta (AAAA-MM-DD): rango inicial; por defecto los últimos 12 meses.
 * opciones.conFiltro (por defecto true): muestra los campos Desde/Hasta. Con false el Dashboard
 * controla el rango y vuelve a llamar a esta función cuando cambie.
 */
export function montarIndicadoresOperacion(contenedor, sesion, opciones = {}) {
  const esAdmin = sesion.idRol === 1;
  const porDefecto = rangoPorDefecto();
  const rango = { desde: opciones.desde || porDefecto.desde, hasta: opciones.hasta || porDefecto.hasta };
  const conFiltro = opciones.conFiltro !== false;

  const alerta = crear('div', { class: 'mb-3', 'aria-live': 'polite' });
  const zona = crear('div');
  const entradaDesde = crear('input', { type: 'date', class: 'form-control', id: 'ind_desde', value: rango.desde });
  const entradaHasta = crear('input', { type: 'date', class: 'form-control', id: 'ind_hasta', value: rango.hasta });
  const boton = crear('button', { type: 'submit', class: 'btn btn-primary' }, [icono('bi-arrow-repeat', 'me-1'), 'Calcular']);

  const filtro = crear('form', { class: 'av-tarjeta p-3 mb-3 row g-2 align-items-end', novalidate: true }, [
    crear('div', { class: 'col-6 col-md-3' }, [crear('label', { for: 'ind_desde', class: 'form-label small fw-medium mb-1' }, 'Desde'), entradaDesde]),
    crear('div', { class: 'col-6 col-md-3' }, [crear('label', { for: 'ind_hasta', class: 'form-label small fw-medium mb-1' }, 'Hasta'), entradaHasta]),
    crear('div', { class: 'col-12 col-md-auto' }, boton),
    crear('div', { class: 'col-12 col-md small text-secondary' }, 'Por defecto, los últimos 12 meses. El retorno de inversión no depende del rango.'),
  ]);

  async function cargar() {
    const error = validarRango(rango.desde, rango.hasta);
    if (error) { mostrarAlerta(alerta, 'danger', error); return; }
    alerta.replaceChildren();
    setCargando(boton, true, 'Calculando…');
    zona.replaceChildren(crear('div', { class: 'text-center py-5 text-secondary' }, [crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }), 'Calculando indicadores…']));
    const [rb, ro] = await Promise.all([api.get('indicador/bodega'), api.get(`indicador/operacion/${rango.desde}/${rango.hasta}`)]);
    setCargando(boton, false);

    if (!rb.ok || !ro.ok) {
      const falla = !rb.ok ? rb : ro;
      const caja = crear('div');
      mostrarAlerta(caja, 'danger', falla.mensaje || 'No se pudieron calcular los indicadores.');
      const reintentar = crear('button', { type: 'button', class: 'btn btn-outline-secondary btn-sm mt-2' }, [icono('bi-arrow-repeat', 'me-1'), 'Reintentar']);
      reintentar.addEventListener('click', cargar);
      zona.replaceChildren(caja, reintentar);
      return;
    }
    const d = ro.data;
    zona.replaceChildren(
      pintarBodega(rb.data),
      pintarResumen(d, esAdmin),
      pintarIncidentes(d.incidentes),
      pintarTop(d.equipos, esAdmin),
      pintarTabla(d.equipos, esAdmin),
      pintarAyuda(esAdmin)
    );
  }

  filtro.addEventListener('submit', (ev) => {
    ev.preventDefault();
    rango.desde = entradaDesde.value;
    rango.hasta = entradaHasta.value;
    cargar();
  });

  contenedor.replaceChildren(...(conFiltro ? [filtro] : []), alerta, zona);
  return cargar();
}

/** Pantalla propia (para el menú): Administrador y Bodega. */
export function montar(contenedor, sesion) {
  const encabezado = crear('div', { class: 'mb-3' }, [
    crear('h1', { class: 'h3 fw-semibold mb-1' }, 'Indicadores de operación'),
    crear('p', { class: 'text-secondary mb-0' }, sesion.idRol === 1
      ? 'Estado de la bodega, utilización, ingresos, retorno de inversión, mantenimiento e incidentes.'
      : 'Estado de la bodega, costo de mantenimiento e incidentes.'),
  ]);
  const cuerpo = crear('div');
  contenedor.replaceChildren(encabezado, cuerpo);
  montarIndicadoresOperacion(cuerpo, sesion);
}
