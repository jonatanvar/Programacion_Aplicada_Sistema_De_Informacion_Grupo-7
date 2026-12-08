// js/modulos/dashboard.js — CU-21 Dashboard (solo Administrador).
// Datos: dashboard/indicadores, dashboard/ingresos, dashboard/calendario, dashboard/bodega.
// Reglas del proyecto: nada de innerHTML con datos de la API (solo crear()/textContent),
// sin CDN (Chart.js viene de ./lib/chart.js) y la API valida el rol en cada petición.

import { api } from '../api.js';
import { crear as crearBase, formatearMoneda, toast, cargarCss, abrirModal } from '../ui.js';

// crear() de ui.js + dos comodidades: ignora hijos null/false y acepta onclick (función) como evento.
function crear(etiqueta, atributos = {}, hijos = []) {
  const { onclick, ...resto } = atributos;
  const lista = (Array.isArray(hijos) ? hijos : [hijos]).filter((h) => h !== null && h !== undefined && h !== false);
  const el = crearBase(etiqueta, resto, lista);
  if (typeof onclick === 'function') el.addEventListener('click', onclick);
  return el;
}

const MESES = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
const MES_CORTO = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
const DIAS_SEMANA = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
const MAX_CARRILES = 3; // barras visibles por semana en el calendario

const COLORES = {
  alta: '#0d6efd',
  baja: '#6ea8fe',
  categoria: '#0d6efd',
  texto: '#495057',
  rejilla: '#e9ecef',
};

const TIPOS = {
  evento: { clase: 'evento', etiqueta: 'Evento' },
  reserva: { clase: 'reserva', etiqueta: 'Reserva' },
  mantenimiento: { clase: 'mant', etiqueta: 'Mantenimiento' },
  otro: { clase: 'otro', etiqueta: 'Otro' },
};

const ESTADOS_BODEGA = {
  Disponible: { fondo: 'bg-success', texto: 'text-success' },
  Alquilado: { fondo: 'bg-primary', texto: 'text-primary' },
  Mantenimiento: { fondo: 'bg-warning', texto: 'text-warning' },
  Baja: { fondo: 'bg-danger', texto: 'text-danger' },
};

// ---------- utilidades ----------

const dosDigitos = (n) => String(n).padStart(2, '0');
const isoLocal = (d) => `${d.getFullYear()}-${dosDigitos(d.getMonth() + 1)}-${dosDigitos(d.getDate())}`;
const aFecha = (iso) => new Date(Number(iso.slice(0, 4)), Number(iso.slice(5, 7)) - 1, Number(iso.slice(8, 10)));
const esIso = (v) => typeof v === 'string' && /^\d{4}-\d{2}-\d{2}/.test(v);
const num = (v) => (Number.isFinite(Number(v)) ? Number(v) : 0);
const pct = (v) => `${num(v).toLocaleString('es-HN', { maximumFractionDigits: 2 })}%`;
const fechaCorta = (iso) => `${Number(iso.slice(8, 10))} ${MES_CORTO[Number(iso.slice(5, 7)) - 1]}`;
const compacto = (v) => (Math.abs(v) >= 1000 ? `L ${(v / 1000).toLocaleString('es-HN', { maximumFractionDigits: 1 })}k` : `L ${v.toLocaleString('es-HN', { maximumFractionDigits: 0 })}`);

function etiquetaMes(valor) {
  const m = /^(\d{4})-(\d{2})/.exec(String(valor));
  return m ? `${MES_CORTO[Number(m[2]) - 1]} ${m[1]}` : String(valor);
}

function cargarScript(ruta) {
  return new Promise((resolve, reject) => {
    const s = document.createElement('script');
    s.src = ruta;
    s.onload = resolve;
    s.onerror = () => reject(new Error('No se pudo cargar Chart.js'));
    document.head.appendChild(s);
  });
}

// Normaliza lo que devuelva dashboard/calendario: cualquier lista (eventos, reservas,
// mantenimientos, ocupacion...) con fechas de inicio y fin se dibuja como barras.
function normalizarCalendario(data) {
  const items = [];
  if (!data || typeof data !== 'object') return items;
  for (const [clave, lista] of Object.entries(data)) {
    if (!Array.isArray(lista)) continue;
    const k = clave.toLowerCase();
    let tipoBase = 'otro';
    if (k.includes('event')) tipoBase = 'evento';
    else if (k.includes('reserv')) tipoBase = 'reserva';
    else if (k.includes('mant')) tipoBase = 'mantenimiento';
    for (const it of lista) {
      if (!it || typeof it !== 'object') continue;
      const ini = it.fecha_inicio ?? it.inicio ?? it.desde ?? it.fecha;
      if (!esIso(ini)) continue;
      const finRaw = it.fecha_fin ?? it.fin ?? it.hasta ?? ini;
      const fin = esIso(finRaw) ? finRaw.slice(0, 10) : ini.slice(0, 10);
      const motivo = String(it.tipo ?? it.motivo ?? '').toLowerCase();
      let tipo = tipoBase;
      if (tipo === 'otro') {
        if (motivo.includes('mant')) tipo = 'mantenimiento';
        else if (motivo.includes('reserv')) tipo = 'reserva';
        else if (motivo.includes('event')) tipo = 'evento';
      }
      const titulo = it.nombre ?? it.titulo ?? it.evento ?? it.equipo ?? it.codigo ?? it.cliente
        ?? (it.id_evento ? `Evento #${it.id_evento}` : it.id_reserva ? `Reserva #${it.id_reserva}` : TIPOS[tipo].etiqueta);
      items.push({ tipo, titulo: String(titulo), inicio: ini.slice(0, 10), fin: fin < ini.slice(0, 10) ? ini.slice(0, 10) : fin });
    }
  }
  return items.sort((a, b) => (a.inicio < b.inicio ? -1 : a.inicio > b.inicio ? 1 : (b.fin > a.fin ? 1 : -1)));
}

// ---------- módulo ----------

export async function montar(contenedor) {
  cargarCss('css/modulos/dashboard.css');

  const hoy = new Date();
  let graficos = [];
  let solicitud = 0; // evita que una respuesta vieja pise a una más reciente

  const destruirGraficos = () => { graficos.forEach((g) => g.destroy()); graficos = []; };

  const inpDesde = crear('input', { type: 'date', class: 'form-control form-control-sm', 'aria-label': 'Fecha inicial del periodo', value: `${hoy.getFullYear()}-01-01` });
  const inpHasta = crear('input', { type: 'date', class: 'form-control form-control-sm', 'aria-label': 'Fecha final del periodo', value: `${hoy.getFullYear()}-12-31` });
  const btnActualizar = crear('button', { type: 'button', class: 'btn btn-primary btn-sm' }, 'Actualizar');

  const preset = (texto, fn) => crear('button', {
    type: 'button', class: 'btn btn-outline-secondary btn-sm',
    onclick: () => { const [d, h] = fn(); inpDesde.value = isoLocal(d); inpHasta.value = isoLocal(h); cargar(); },
  }, texto);

  const grid = crear('div', { class: 'av-dash-grid', 'aria-live': 'polite' });

  contenedor.replaceChildren(
    crear('div', { class: 'd-flex flex-wrap justify-content-between align-items-end gap-3 mb-4' }, [
      crear('div', {}, [
        crear('h1', { class: 'h3 fw-semibold mb-1' }, 'Dashboard'),
        crear('p', { class: 'text-secondary mb-0' }, 'Tu operación en perspectiva. Todo listo para el próximo evento.'),
      ]),
      crear('div', { class: 'av-dash-filtros' }, [
        crear('div', { class: 'btn-group', role: 'group', 'aria-label': 'Periodos rápidos' }, [
          preset('Este mes', () => [new Date(hoy.getFullYear(), hoy.getMonth(), 1), new Date(hoy.getFullYear(), hoy.getMonth() + 1, 0)]),
          preset('90 días', () => [new Date(hoy.getFullYear(), hoy.getMonth(), hoy.getDate() - 89), hoy]),
          preset('Este año', () => [new Date(hoy.getFullYear(), 0, 1), new Date(hoy.getFullYear(), 11, 31)]),
        ]),
        crear('div', { class: 'd-flex flex-wrap align-items-center gap-2' }, [inpDesde, crear('span', { class: 'text-secondary small' }, 'al'), inpHasta, btnActualizar]),
      ]),
    ]),
    grid,
  );

  btnActualizar.addEventListener('click', cargar);
  [inpDesde, inpHasta].forEach((i) => i.addEventListener('keydown', (e) => { if (e.key === 'Enter') cargar(); }));

  try {
    if (!window.Chart) await cargarScript('./lib/chart.js');
  } catch (err) {
    grid.replaceChildren(crear('div', { class: 'alert alert-danger', role: 'alert' }, err.message));
    return;
  }
  // la carga inicial se lanza al final de montar() (las constantes auxiliares deben existir antes)

  // ---------- carga ----------

  async function cargar() {
    const desde = inpDesde.value;
    const hasta = inpHasta.value;
    if (!desde || !hasta) { toast('Complete ambas fechas.', 'warning'); return; }
    if (desde > hasta) { toast('La fecha inicial no puede ser posterior a la final.', 'warning'); return; }

    const mia = ++solicitud;
    btnActualizar.disabled = true;
    destruirGraficos();
    grid.replaceChildren(crear('div', { class: 'text-center py-5 text-secondary' }, [
      crear('span', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }),
      'Cargando indicadores...',
    ]));

    let r;
    try {
      r = await Promise.all([
        api.get(`dashboard/indicadores/${desde}/${hasta}`),
        api.get(`dashboard/ingresos/${desde}/${hasta}`),
        api.get(`dashboard/calendario/${desde}/${hasta}`),
        api.get('dashboard/bodega'),
      ]);
    } catch (err) {
      if (mia !== solicitud) return;
      btnActualizar.disabled = false;
      grid.replaceChildren(crear('div', { class: 'alert alert-danger', role: 'alert' }, 'No se pudo conectar con el servidor. Revise su conexión e intente de nuevo.'));
      return;
    }
    if (mia !== solicitud || !contenedor.isConnected) return;
    btnActualizar.disabled = false;
    dibujar(desde, hasta, ...r);
  }

  // ---------- dibujo ----------

  function tarjeta(titulo, cuerpo, { derecha = null, clase = '' } = {}) {
    return crear('div', { class: `card av-dash-card h-100 ${clase}` }, [
      crear('div', { class: 'card-body' }, [
        crear('div', { class: 'd-flex justify-content-between align-items-start gap-2 mb-3' }, [
          crear('h2', { class: 'h6 fw-semibold mb-0' }, titulo),
          derecha,
        ]),
        cuerpo,
      ]),
    ]);
  }

  const col = (clases, hijo) => crear('div', { class: clases }, [hijo]);
  const vacio = (texto) => crear('p', { class: 'text-secondary small mb-0 py-3 text-center' }, texto);
  const errorSeccion = (nombre, rta) => crear('div', { class: 'alert alert-warning mb-0', role: 'alert' }, `${nombre}: ${rta.mensaje || 'no se pudo cargar.'}`);

  function dibujar(desde, hasta, rInd, rIng, rCal, rBod) {
    grid.replaceChildren();

    if (!rInd.ok) {
      grid.append(crear('div', { class: 'alert alert-danger', role: 'alert' }, rInd.mensaje || 'No se pudieron cargar los indicadores.'));
      return;
    }
    const gen = rInd.data?.generales ?? {};
    const equipos = Array.isArray(rInd.data?.equipos) ? rInd.data.equipos : [];
    const criterios = rInd.data?.criterios ?? {};
    const dias = rInd.data?.periodo?.dias;

    // --- KPIs ---
    const kpi = (titulo, valor, detalle, { alerta = false, ayuda = '' } = {}) => crear('div', { class: 'col-6 col-lg av-dash-kpi-col' }, [
      crear('div', { class: 'card av-dash-card av-dash-kpi h-100' }, [
        crear('div', { class: 'card-body' }, [
          crear('div', { class: 'd-flex justify-content-between align-items-start text-secondary small mb-2 gap-1' }, [
            crear('span', {}, titulo),
            ayuda ? crear('i', { class: 'bi bi-info-circle', title: ayuda, tabindex: '0', role: 'img', 'aria-label': `Cómo se calcula: ${ayuda}` }) : null,
          ]),
          crear('div', { class: 'av-dash-kpi-valor' }, valor),
          crear('div', { class: `small fw-semibold ${alerta ? 'text-danger' : 'text-secondary'}` }, detalle),
        ]),
      ]),
    ]);
    const conv = gen.conversion_cotizaciones ?? {};
    const inc = gen.tasa_incidentes ?? {};
    const rec = gen.clientes_recurrentes ?? {};
    grid.append(crear('div', { class: 'row g-3 mb-4' }, [
      kpi('Utilización de equipos', pct(gen.utilizacion_global_pct), dias ? `Global · ${dias} días` : 'Global', { ayuda: criterios.utilizacion }),
      kpi('Ingresos del periodo', formatearMoneda(num(gen.ingreso_total)), `${fechaCorta(desde)} – ${fechaCorta(hasta)}`, { ayuda: criterios.ingreso }),
      kpi('Conversión de cotizaciones', pct(conv.porcentaje), `${num(conv.convertidas)} de ${num(conv.emitidas)} convertidas`, { ayuda: criterios.conversion }),
      kpi('Tasa de incidentes', pct(inc.porcentaje), `${num(inc.alquileres_con_incidente)} de ${num(inc.alquileres_totales)} alquileres`, { alerta: num(inc.porcentaje) > 0, ayuda: criterios.tasa_incidentes }),
      kpi('Clientes recurrentes', pct(rec.porcentaje), `${num(rec.recurrentes)} de ${num(rec.clientes_periodo)} clientes`, { ayuda: criterios.clientes_recurrentes }),
    ]));

    // --- Gráficos ---
    const lienzo = (id, descripcion) => crear('div', { class: 'av-dash-lienzo' }, [
      crear('canvas', { id, role: 'img', 'aria-label': descripcion }),
    ]);
    const filaGraf = crear('div', { class: 'row g-3 mb-4' });
    grid.append(filaGraf);

    if (!rIng.ok) {
      filaGraf.append(col('col-12', tarjeta('Ingresos', errorSeccion('Ingresos', rIng))));
    } else {
      const porCat = (Array.isArray(rIng.data?.por_categoria) ? rIng.data.por_categoria : [])
        .map((c) => ({ nombre: String(c.categoria ?? 'Sin categoría'), valor: num(c.ingreso) }))
        .sort((a, b) => b.valor - a.valor);
      const porMes = (Array.isArray(rIng.data?.por_mes) ? rIng.data.por_mes : [])
        .map((m) => ({ nombre: etiquetaMes(m.mes), valor: num(m.ingreso), alta: m.temporada === 'Alta' }));

      // Categorías (barras horizontales, ordenadas)
      const bodyCat = porCat.length
        ? lienzo('chartCategorias', `Ingresos por categoría: ${porCat.map((c) => `${c.nombre} ${formatearMoneda(c.valor)}`).join('; ')}`)
        : vacio('Sin ingresos por categoría en este periodo.');
      filaGraf.append(col('col-12 col-lg-6', tarjeta('Ingresos por categoría', bodyCat)));

      // Meses (barras coloreadas por temporada)
      const leyenda = crear('div', { class: 'av-dash-leyenda small' }, [
        crear('span', {}, [crear('i', { class: 'av-dash-punto', style: `background:${COLORES.alta}` }), 'Temporada alta']),
        crear('span', {}, [crear('i', { class: 'av-dash-punto', style: `background:${COLORES.baja}` }), 'Temporada baja']),
      ]);
      const bodyMes = crear('div', {}, [
        porMes.length
          ? lienzo('chartMeses', `Ingresos por mes: ${porMes.map((m) => `${m.nombre} ${formatearMoneda(m.valor)} (${m.alta ? 'alta' : 'baja'})`).join('; ')}`)
          : vacio('Sin ingresos mensuales en este periodo.'),
        porMes.length === 1 ? crear('p', { class: 'text-secondary small mb-0 mt-2' }, 'El periodo abarca un solo mes; amplíe las fechas para ver la tendencia.') : null,
      ]);
      filaGraf.append(col('col-12 col-lg-6', tarjeta('Ingresos por mes', bodyMes, { derecha: leyenda })));

      if (porCat.length) crearBarras('chartCategorias', porCat, () => COLORES.categoria, true);
      if (porMes.length) crearBarras('chartMeses', porMes, (m) => (m.alta ? COLORES.alta : COLORES.baja), false);
    }

    // --- Calendario + bodega ---
    const filaCal = crear('div', { class: 'row g-3 mb-4' });
    grid.append(filaCal);
    filaCal.append(
      col('col-12 col-xl-8', rCal.ok
        ? tarjeta('Calendario de ocupación', calendario(normalizarCalendario(rCal.data), desde, hasta))
        : tarjeta('Calendario de ocupación', errorSeccion('Calendario', rCal))),
      col('col-12 col-xl-4', rBod.ok
        ? tarjeta('Estado de la bodega', bodega(rBod.data), { derecha: crear('span', { class: 'small text-secondary' }, `${num(rBod.data?.total_equipos)} equipos`) })
        : tarjeta('Estado de la bodega', errorSeccion('Bodega', rBod))),
    );

    // --- Equipos ---
    grid.append(crear('div', { class: 'row g-3 mb-3' }, [col('col-12', tarjeta('Rendimiento por equipo', tablaEquipos(equipos)))]));

    // --- Criterios ---
    const lista = Object.entries(criterios).filter(([, v]) => typeof v === 'string');
    if (lista.length) {
      grid.append(crear('details', { class: 'av-dash-criterios mb-4' }, [
        crear('summary', {}, 'Cómo se calculan los indicadores'),
        crear('dl', { class: 'mb-0 mt-2' }, lista.flatMap(([k, v]) => [
          crear('dt', { class: 'small text-capitalize' }, k.replace(/_/g, ' ')),
          crear('dd', { class: 'small text-secondary mb-2' }, v),
        ])),
      ]));
    }
  }

  // ---------- Chart.js ----------

  function crearBarras(id, datos, colorDe, horizontal) {
    const canvas = document.getElementById(id);
    if (!canvas || !window.Chart) return;
    const etiquetas = {
      id: 'valoresEnBarra',
      afterDatasetsDraw(chart) {
        const { ctx } = chart;
        const meta = chart.getDatasetMeta(0);
        ctx.save();
        ctx.fillStyle = COLORES.texto;
        ctx.font = '600 11px system-ui, sans-serif';
        meta.data.forEach((barra, i) => {
          const v = datos[i].valor;
          if (!v) return;
          const t = compacto(v);
          if (horizontal) { ctx.textAlign = 'left'; ctx.textBaseline = 'middle'; ctx.fillText(t, barra.x + 6, barra.y); }
          else { ctx.textAlign = 'center'; ctx.textBaseline = 'bottom'; ctx.fillText(t, barra.x, barra.y - 4); }
        });
        ctx.restore();
      },
    };
    graficos.push(new window.Chart(canvas, {
      type: 'bar',
      data: {
        labels: datos.map((d) => d.nombre),
        datasets: [{ data: datos.map((d) => d.valor), backgroundColor: datos.map(colorDe), borderRadius: 4, maxBarThickness: 38 }],
      },
      options: {
        indexAxis: horizontal ? 'y' : 'x',
        responsive: true,
        maintainAspectRatio: false,
        layout: { padding: horizontal ? { right: 52 } : { top: 18 } },
        plugins: {
          legend: { display: false },
          tooltip: { callbacks: { label: (c) => ` ${formatearMoneda(c.parsed[horizontal ? 'x' : 'y'])}` } },
        },
        scales: {
          x: { beginAtZero: true, display: !horizontal, grid: { display: false }, ticks: { color: COLORES.texto } },
          y: { beginAtZero: true, display: horizontal, grid: { display: false }, ticks: { color: COLORES.texto } },
        },
      },
      plugins: [etiquetas],
    }));
  }

  // ---------- bodega ----------

  function bodega(d) {
    const estados = Array.isArray(d?.estados) ? d.estados : [];
    if (!estados.length) return vacio('Sin información de bodega.');
    const estilo = (e) => ESTADOS_BODEGA[e] ?? { fondo: 'bg-secondary', texto: 'text-secondary' };
    const barra = crear('div', { class: 'progress mb-4 av-dash-progreso', role: 'img', 'aria-label': estados.map((e) => `${e.estado}: ${num(e.cantidad)}`).join(', ') },
      estados.map((e) => {
        const seg = crear('div', { class: `progress-bar ${estilo(e.estado).fondo}`, title: `${e.estado}: ${pct(e.porcentaje)}` });
        seg.style.width = `${Math.max(0, Math.min(100, num(e.porcentaje)))}%`;
        return seg;
      }));
    const items = estados.map((e) => crear('li', { class: 'd-flex justify-content-between align-items-center mb-2' }, [
      crear('span', { class: 'text-secondary' }, [crear('i', { class: `bi bi-circle-fill me-2 av-dash-icono-estado ${estilo(e.estado).texto}`, 'aria-hidden': 'true' }), String(e.estado)]),
      crear('span', {}, [crear('strong', {}, String(num(e.cantidad))), crear('span', { class: 'text-secondary small ms-2' }, pct(e.porcentaje))]),
    ]));
    return crear('div', {}, [barra, crear('ul', { class: 'list-unstyled mb-0' }, items)]);
  }

  // ---------- equipos ----------

  function tablaEquipos(equipos) {
    if (!equipos.length) return vacio('Sin equipos con actividad en este periodo.');
    let orden = 'utilizacion_pct';
    let todos = false;

    const sel = crear('select', { class: 'form-select form-select-sm av-dash-orden', 'aria-label': 'Ordenar equipos por' }, [
      crear('option', { value: 'utilizacion_pct' }, 'Mayor utilización'),
      crear('option', { value: 'ingreso_periodo' }, 'Mayor ingreso'),
      crear('option', { value: 'roi_pct' }, 'Mayor ROI'),
    ]);
    const cuerpo = crear('tbody');
    const pie = crear('div', { class: 'd-flex justify-content-between align-items-center mt-2' });

    function pintar() {
      const ordenados = [...equipos].sort((a, b) => num(b[orden]) - num(a[orden]));
      const visibles = todos ? ordenados : ordenados.slice(0, 5);
      cuerpo.replaceChildren(...visibles.map((eq) => {
        const rel = eq.costo_mantenimiento_relativo;
        return crear('tr', {}, [
          crear('td', {}, [crear('div', { class: 'fw-semibold' }, String(eq.codigo ?? '')), crear('div', { class: 'small text-secondary' }, String(eq.nombre ?? ''))]),
          crear('td', { class: 'text-secondary d-none d-md-table-cell' }, String(eq.categoria ?? '')),
          crear('td', { class: 'av-dash-util' }, [
            crear('div', { class: 'small fw-semibold text-primary' }, pct(eq.utilizacion_pct)),
            crear('div', { class: 'progress av-dash-mini' }, [(() => { const b = crear('div', { class: 'progress-bar' }); b.style.width = `${Math.max(0, Math.min(100, num(eq.utilizacion_pct)))}%`; return b; })()]),
          ]),
          crear('td', { class: 'text-end' }, formatearMoneda(num(eq.ingreso_periodo))),
          crear('td', { class: 'text-end' }, pct(eq.roi_pct)),
          crear('td', { class: 'text-end text-secondary d-none d-md-table-cell' }, rel === 'N/A' || rel == null ? 'N/A' : pct(num(rel) * 100)),
        ]);
      }));
      const btn = equipos.length > 5
        ? crear('button', { type: 'button', class: 'btn btn-link btn-sm p-0', onclick: () => { todos = !todos; pintar(); } }, todos ? 'Ver solo los 5 primeros' : `Ver todos (${equipos.length})`)
        : crear('span');
      pie.replaceChildren(crear('span', { class: 'small text-secondary' }, `Mostrando ${visibles.length} de ${equipos.length} equipos`), btn);
    }
    sel.addEventListener('change', () => { orden = sel.value; pintar(); });
    pintar();

    const tabla = crear('div', { class: 'table-responsive' }, [
      crear('table', { class: 'table table-sm align-middle mb-0' }, [
        crear('thead', { class: 'text-secondary small' }, [crear('tr', {}, [
          crear('th', {}, 'Equipo'),
          crear('th', { class: 'd-none d-md-table-cell' }, 'Categoría'),
          crear('th', {}, 'Utilización'),
          crear('th', { class: 'text-end' }, 'Ingreso'),
          crear('th', { class: 'text-end' }, 'ROI'),
          crear('th', { class: 'text-end d-none d-md-table-cell' }, 'Mant. relativo'),
        ])]),
        cuerpo,
      ]),
    ]);
    return crear('div', {}, [crear('div', { class: 'd-flex justify-content-end mb-2' }, [sel]), tabla, pie]);
  }

  // ---------- calendario mensual ----------

  function calendario(items, desde, hasta) {
    const primero = aFecha(desde);
    const ultimo = aFecha(hasta);
    const minMes = primero.getFullYear() * 12 + primero.getMonth();
    const maxMes = ultimo.getFullYear() * 12 + ultimo.getMonth();
    const hoyMes = hoy.getFullYear() * 12 + hoy.getMonth();
    let mes = Math.min(Math.max(hoyMes, minMes), maxMes); // abre en el mes actual si cae en el periodo

    const titulo = crear('div', { class: 'fw-semibold text-capitalize', 'aria-live': 'polite' });
    const btnPrev = crear('button', { type: 'button', class: 'btn btn-outline-secondary btn-sm', 'aria-label': 'Mes anterior' }, [crear('i', { class: 'bi bi-chevron-left', 'aria-hidden': 'true' })]);
    const btnSig = crear('button', { type: 'button', class: 'btn btn-outline-secondary btn-sm', 'aria-label': 'Mes siguiente' }, [crear('i', { class: 'bi bi-chevron-right', 'aria-hidden': 'true' })]);
    const cuerpo = crear('div', { class: 'av-dash-cal' });
    const resumen = crear('div', { class: 'small text-secondary mt-2' });

    const leyenda = crear('div', { class: 'av-dash-leyenda small' }, Object.values(TIPOS).filter((t) => t.clase !== 'otro' || items.some((i) => i.tipo === 'otro')).map((t) => crear('span', {}, [
      crear('i', { class: `av-dash-punto av-barra-${t.clase}` }), t.etiqueta,
    ])));

    btnPrev.addEventListener('click', () => { if (mes > minMes) { mes -= 1; pintar(); } });
    btnSig.addEventListener('click', () => { if (mes < maxMes) { mes += 1; pintar(); } });

    function itemsDelDia(iso) { return items.filter((i) => i.inicio <= iso && i.fin >= iso); }

    function abrirDia(iso) {
      const lista = itemsDelDia(iso);
      const d = aFecha(iso);
      const { cuerpo: cm } = abrirModal(`${d.getDate()} de ${MESES[d.getMonth()]} de ${d.getFullYear()}`, {});
      cm.append(lista.length
        ? crear('ul', { class: 'list-group' }, lista.map((i) => crear('li', { class: 'list-group-item d-flex justify-content-between align-items-start gap-2' }, [
          crear('div', {}, [crear('div', { class: 'fw-semibold' }, i.titulo), crear('div', { class: 'small text-secondary' }, i.inicio === i.fin ? fechaCorta(i.inicio) : `${fechaCorta(i.inicio)} – ${fechaCorta(i.fin)}`)]),
          crear('span', { class: `badge av-insignia-${TIPOS[i.tipo].clase}` }, TIPOS[i.tipo].etiqueta),
        ])))
        : crear('p', { class: 'text-secondary mb-0' }, 'No hay eventos, reservas ni mantenimientos este día.'));
    }

    function pintar() {
      const anio = Math.floor(mes / 12);
      const m = mes % 12;
      titulo.textContent = `${MESES[m]} ${anio}`;
      btnPrev.disabled = mes <= minMes;
      btnSig.disabled = mes >= maxMes;

      const desfase = (new Date(anio, m, 1).getDay() + 6) % 7; // semana empieza en lunes
      const diasMes = new Date(anio, m + 1, 0).getDate();
      const semanas = Math.ceil((desfase + diasMes) / 7);
      const hoyIso = isoLocal(hoy);
      const filas = [crear('div', { class: 'av-dash-cal-cab' }, DIAS_SEMANA.map((d) => crear('div', {}, d)))];

      for (let s = 0; s < semanas; s++) {
        const dias = [];
        for (let c = 0; c < 7; c++) {
          const n = s * 7 + c - desfase + 1;
          dias.push(n >= 1 && n <= diasMes ? isoLocal(new Date(anio, m, n)) : null);
        }
        // fondo: celdas de día
        const fondo = crear('div', { class: 'av-dash-dias' }, dias.map((iso) => {
          if (!iso) return crear('div', { class: 'av-dash-dia vacio', 'aria-hidden': 'true' });
          const cant = itemsDelDia(iso).length;
          const b = crear('button', {
            type: 'button',
            class: `av-dash-dia${iso === hoyIso ? ' hoy' : ''}${cant ? ' con-items' : ''}`,
            'aria-label': `${Number(iso.slice(8, 10))} de ${MESES[m]}: ${cant} ${cant === 1 ? 'elemento' : 'elementos'}`,
            onclick: () => abrirDia(iso),
          }, [crear('span', { class: 'av-dash-dia-n' }, String(Number(iso.slice(8, 10))))]);
          return b;
        }));

        // barras: asignar carriles dentro de la semana
        const fechas = dias.filter(Boolean);
        const inicioSem = fechas[0];
        const finSem = fechas[fechas.length - 1];
        const idx = (iso) => dias.indexOf(iso);
        const deSemana = items.filter((i) => i.inicio <= finSem && i.fin >= inicioSem);
        const carriles = [];
        const ocultos = new Array(7).fill(0);
        const barras = [];
        for (const it of deSemana) {
          const a = it.inicio < inicioSem ? idx(inicioSem) : idx(it.inicio);
          const b = it.fin > finSem ? idx(finSem) : idx(it.fin);
          let k = carriles.findIndex((fin) => fin < a);
          if (k === -1) { k = carriles.length; carriles.push(b); } else carriles[k] = b;
          if (k >= MAX_CARRILES) { for (let x = a; x <= b; x++) ocultos[x] += 1; continue; }
          const el = crear('div', {
            class: `av-dash-barra av-barra-${TIPOS[it.tipo].clase}${it.inicio < inicioSem ? ' continua-izq' : ''}${it.fin > finSem ? ' continua-der' : ''}`,
            title: `${TIPOS[it.tipo].etiqueta}: ${it.titulo} (${fechaCorta(it.inicio)} – ${fechaCorta(it.fin)})`,
          }, it.titulo);
          el.style.gridColumn = `${a + 1} / ${b + 2}`;
          el.style.gridRow = String(k + 1);
          barras.push(el);
        }
        ocultos.forEach((n, x) => {
          if (!n) return;
          const el = crear('div', { class: 'av-dash-mas' }, `+${n}`);
          el.style.gridColumn = String(x + 1);
          el.style.gridRow = String(MAX_CARRILES + 1);
          barras.push(el);
        });
        filas.push(crear('div', { class: 'av-dash-semana' }, [fondo, crear('div', { class: 'av-dash-barras' }, barras)]));
      }

      const mesIni = `${anio}-${dosDigitos(m + 1)}-01`;
      const mesFin = `${anio}-${dosDigitos(m + 1)}-${dosDigitos(diasMes)}`;
      const enMes = items.filter((i) => i.inicio <= mesFin && i.fin >= mesIni);
      cuerpo.replaceChildren(...filas);
      resumen.textContent = enMes.length
        ? `${enMes.length} ${enMes.length === 1 ? 'registro' : 'registros'} este mes. Toque un día para ver el detalle.`
        : 'No hay eventos, reservas ni mantenimientos este mes.';
    }
    pintar();

    return crear('div', {}, [
      crear('div', { class: 'd-flex flex-wrap justify-content-between align-items-center gap-2 mb-3' }, [
        crear('div', { class: 'd-flex align-items-center gap-2' }, [btnPrev, titulo, btnSig]),
        leyenda,
      ]),
      cuerpo,
      resumen,
    ]);
  }

  await cargar();
}
