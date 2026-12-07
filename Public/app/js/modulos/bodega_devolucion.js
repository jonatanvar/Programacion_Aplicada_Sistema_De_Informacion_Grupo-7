// modulos/bodega_devolucion.js — CU-14 Registrar devolución de equipos (pestaña "Devolución" de Bodega).
//
// Contrato (DevolucionController):
//   GET devolucion/reserva/{id} → equipos con salida_registrada / devolucion_registrada, dias_retraso_hoy
//   POST devolucion → { id_reserva, codigo, condicion, accesorios, hay_dano, hay_faltante, descripcion, fotos[] }
//       con daño/faltante se crea un incidente; el equipo pasa a Mantenimiento si está dañado.
//   GET devolucion / GET devolucion/{id} → historial y detalle

import { api } from '../api.js';
import {
  crear, insignia, abrirModal, mostrarAlerta, toast, formatearMoneda,
} from '../ui.js';
import {
  icono, encabezadoReserva, insigniaEstadoEquipo, listaReservas, listaHistorial, formularioEquipo, textoFecha, equipoTexto,
} from './bodega_comun.js';

/** Muestra lo que generó la devolución: incidentes, retraso, comparación y si ya se puede liquidar. */
function abrirResultado(d) {
  const m = abrirModal(`Devolución de ${d.codigo} registrada`);
  m.pie.append(crear('button', { type: 'button', class: 'btn btn-primary', 'data-bs-dismiss': 'modal' }, 'Entendido'));
  const incidentes = Array.isArray(d.incidentes) ? d.incidentes : [];
  const cmp = d.comparacion || {};
  const partes = [
    crear('div', { class: 'row g-3 mb-3' }, [
      crear('div', { class: 'col-6' }, [crear('div', { class: 'text-secondary small' }, 'Estado del equipo'), insigniaEstadoEquipo(d.estado_equipo)]),
      crear('div', { class: 'col-6' }, [crear('div', { class: 'text-secondary small' }, 'Días de retraso'), crear('div', { class: 'fw-medium' }, String(d.dias_retraso ?? 0))]),
      crear('div', { class: 'col-6' }, [crear('div', { class: 'text-secondary small' }, 'Condición al salir'), crear('div', { class: 'fw-medium' }, cmp.condicion_salida || '—')]),
      crear('div', { class: 'col-6' }, [crear('div', { class: 'text-secondary small' }, 'Condición al volver'), crear('div', { class: 'fw-medium' }, cmp.condicion_devolucion || '—')]),
    ]),
  ];
  if (cmp.cambio_condicion) partes.push(crear('div', { class: 'alert alert-warning py-2 small' }, 'La condición cambió respecto a la salida.'));
  if (incidentes.length > 0) {
    partes.push(crear('h3', { class: 'h6 fw-semibold' }, 'Incidentes generados'));
    partes.push(crear('ul', { class: 'small' }, incidentes.map((i) => crear('li', {}, [
      crear('strong', {}, i.tipo === 'Dano' ? 'Daño' : i.tipo), i.descripcion ? `: ${i.descripcion}` : '',
      i.dias_retraso ? ` (${i.dias_retraso} día(s) de retraso)` : '',
      i.cargo_monto ? ` · cargo ${formatearMoneda(i.cargo_monto)}` : '',
    ]))));
  } else {
    partes.push(crear('p', { class: 'text-secondary small' }, 'Sin incidentes.'));
  }
  if (d.mantenimiento) partes.push(crear('div', { class: 'alert alert-info py-2 small' }, d.mantenimiento));
  partes.push(d.listo_para_liquidar
    ? crear('div', { class: 'alert alert-success py-2 small mb-0' }, 'Todos los equipos regresaron: la reserva ya se puede liquidar (pestaña Liquidación).')
    : crear('div', { class: 'small text-secondary' }, `Equipos pendientes de devolución: ${d.equipos_pendientes_de_devolucion ?? 0}`));
  m.cuerpo.replaceChildren(...partes);
}

async function abrirContrato(reserva, sesion, onCambio) {
  const m = abrirModal(`Devolución · Reserva #${reserva.id_reserva}`, { tamano: 'modal-xl' });
  m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));
  let huboCambios = false;
  m.alCerrar(() => { if (huboCambios) onCambio(); });

  async function pintar() {
    m.cuerpo.replaceChildren(crear('div', { class: 'text-center py-4 text-secondary' }, [
      crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }), 'Cargando contrato…',
    ]));
    const r = await api.get(`devolucion/reserva/${reserva.id_reserva}`);
    if (!r.ok) {
      const caja = crear('div');
      mostrarAlerta(caja, 'danger', r.mensaje);
      m.cuerpo.replaceChildren(caja);
      return;
    }
    const c = r.data;
    const equipos = Array.isArray(c.equipos) ? c.equipos : [];
    const porDevolver = equipos.filter((e) => Number(e.salida_registrada) > 0 && Number(e.devolucion_registrada) === 0);
    const bloques = [encabezadoReserva(c)];

    if (Number(c.dias_retraso_hoy) > 0) {
      bloques.push(crear('div', { class: 'alert alert-warning mb-3' }, [icono('bi-clock-history', 'me-2'),
        `La reserva lleva ${c.dias_retraso_hoy} día(s) de retraso (venció el ${String(c.fecha_fin).slice(0, 10)}). Se generará un cargo por retraso al devolver.`]));
    }
    if (c.estado !== 'En curso') {
      bloques.push(crear('div', { class: 'alert alert-info mb-3' }, `La reserva está ${c.estado}. Solo las reservas En curso registran devolución.`));
    }

    async function registrar(equipo) {
      const resp = await formularioEquipo({
        tipo: 'devolucion', reserva: c, equipo,
        enviar: (cuerpo) => api.post('devolucion', cuerpo),
      });
      if (resp) {
        huboCambios = true;
        toast(resp.mensaje);
        abrirResultado(resp.data);
        pintar();
      }
    }

    // Buscar por código
    if (porDevolver.length > 0 && c.estado === 'En curso') {
      const entrada = crear('input', { type: 'text', class: 'form-control', placeholder: 'Escanee o escriba el código del equipo', maxlength: 20, 'aria-label': 'Código del equipo' });
      const msg = crear('div', { class: 'mb-3' });
      const form = crear('form', { class: 'input-group mb-3', novalidate: true }, [
        entrada, crear('button', { type: 'submit', class: 'btn btn-outline-primary' }, [icono('bi-upc-scan', 'me-1'), 'Registrar']),
      ]);
      form.addEventListener('submit', (ev) => {
        ev.preventDefault();
        const cod = entrada.value.trim().toLowerCase();
        if (!cod) return;
        const e = equipos.find((x) => String(x.codigo).toLowerCase() === cod);
        if (!e) { mostrarAlerta(msg, 'danger', `El código ${entrada.value.trim()} no pertenece a esta reserva.`); return; }
        if (Number(e.salida_registrada) === 0) { mostrarAlerta(msg, 'info', `${e.codigo} nunca salió en esta reserva.`); return; }
        if (Number(e.devolucion_registrada) > 0) { mostrarAlerta(msg, 'info', `${e.codigo} ya fue devuelto.`); return; }
        msg.replaceChildren(); entrada.value = '';
        registrar(e);
      });
      bloques.push(form, msg);
    }

    const tbody = crear('tbody');
    for (const e of equipos) {
      const salio = Number(e.salida_registrada) > 0;
      const volvio = Number(e.devolucion_registrada) > 0;
      const estado = !salio ? insignia('No salió', 'secondary') : volvio ? insignia('Devuelto', 'success') : insignia('Por devolver', 'warning');
      const btn = crear('button', { type: 'button', class: 'btn btn-sm btn-primary', disabled: !salio || volvio || c.estado !== 'En curso' }, [icono('bi-box-arrow-in-left', 'me-1'), 'Devolución']);
      btn.addEventListener('click', () => registrar(e));
      tbody.append(crear('tr', {}, [
        crear('td', {}, crear('span', { class: 'fw-semibold' }, e.codigo)),
        crear('td', {}, e.nombre),
        crear('td', { class: 'd-none d-md-table-cell' }, e.condicion_salida || '—'),
        crear('td', {}, estado),
        crear('td', { class: 'text-end' }, btn),
      ]));
    }
    bloques.push(
      crear('h3', { class: 'h6 fw-semibold' }, `Equipos del contrato (${equipos.length}) · pendientes de devolución: ${c.equipos_pendientes_de_devolucion ?? porDevolver.length}`),
      crear('div', { class: 'table-responsive' }, crear('table', { class: 'table align-middle av-tabla' }, [
        crear('thead', {}, crear('tr', {}, ['Código', 'Equipo', 'Condición al salir', 'Estado', ''].map((t, i) => crear('th', { scope: 'col', class: i === 2 ? 'd-none d-md-table-cell' : '' }, t)))),
        tbody,
      ]))
    );
    m.cuerpo.replaceChildren(...bloques);
  }
  await pintar();
}

async function abrirDetalleDevolucion(fila) {
  const m = abrirModal(`Devolución de ${fila.codigo}`, { tamano: 'modal-lg' });
  m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));
  const r = await api.get(`devolucion/${fila.id_lista}`);
  if (!r.ok) {
    const caja = crear('div');
    mostrarAlerta(caja, 'danger', r.mensaje);
    m.cuerpo.replaceChildren(caja);
    return;
  }
  const d = r.data;
  const celda = (t, v) => crear('div', { class: 'col-sm-6' }, [
    crear('div', { class: 'text-secondary small' }, t), crear('div', { class: 'fw-medium' }, String(v || '—')),
  ]);
  const fotos = Array.isArray(d.fotos) ? d.fotos : [];
  const incs = Array.isArray(d.incidentes) ? d.incidentes : [];
  m.cuerpo.replaceChildren(
    crear('div', { class: 'row g-3 mb-3' }, [
      celda('Reserva', `#${d.id_reserva}`), celda('Equipo', equipoTexto(d)),
      celda('Responsable', d.responsable), celda('Fecha y hora', textoFecha(d)),
      celda('Condición', d.condicion), celda('Accesorios', d.accesorios),
    ]),
    crear('h3', { class: 'h6 fw-semibold' }, `Incidentes (${incs.length})`),
    incs.length === 0
      ? crear('p', { class: 'text-secondary small' }, 'Sin incidentes.')
      : crear('ul', { class: 'small' }, incs.map((i) => crear('li', {}, `${i.tipo === 'Dano' ? 'Daño' : i.tipo}${i.descripcion ? `: ${i.descripcion}` : ''}`))),
    crear('h3', { class: 'h6 fw-semibold' }, `Fotos registradas (${fotos.length})`),
    fotos.length === 0 ? crear('p', { class: 'text-secondary small mb-0' }, 'Sin fotos.') : crear('ul', { class: 'small mb-0' }, fotos.map((f) => crear('li', {}, f.ruta)))
  );
}

export function montarDevolucion(contenedor, sesion) {
  const zonaLista = crear('div');
  const zonaHistorial = crear('div', { hidden: true });
  const btnLista = crear('button', { type: 'button', class: 'nav-link active' }, 'Por devolver');
  const btnHist = crear('button', { type: 'button', class: 'nav-link' }, 'Historial de devoluciones');
  contenedor.replaceChildren(
    crear('p', { class: 'text-secondary' }, 'Reservas En curso. Registre cada equipo que regresa, con su condición, daños o faltantes.'),
    crear('ul', { class: 'nav nav-pills mb-3 gap-1' }, [crear('li', { class: 'nav-item' }, btnLista), crear('li', { class: 'nav-item' }, btnHist)]),
    zonaLista, zonaHistorial
  );
  let ctl = null; let hist = null; let histListo = false;
  ctl = listaReservas(zonaLista, sesion, {
    estados: ['En curso'],
    plural: 'reservas en curso',
    accion: {
      icono: 'bi-box-arrow-in-left',
      titulo: 'Registrar devolución',
      ejecutar: (fila) => abrirContrato(fila, sesion, () => { ctl?.recargar(); hist?.recargar(); }),
    },
  });
  const mostrar = (verHist) => {
    zonaLista.hidden = verHist; zonaHistorial.hidden = !verHist;
    btnLista.classList.toggle('active', !verHist); btnHist.classList.toggle('active', verHist);
    if (verHist && !histListo) {
      histListo = true;
      hist = listaHistorial(zonaHistorial, sesion, {
        plural: 'devoluciones',
        ruta: 'devolucion',
        idCampo: 'id_lista',
        placeholderBuscar: 'Buscar por código, equipo o reserva…',
        transformar: (f) => f.map((x) => ({ ...x, reserva: String(x.id_reserva) })),
        columnas: [
          { campo: 'fecha_hora', titulo: 'Fecha', render: textoFecha },
          { campo: 'id_reserva', titulo: 'Reserva', render: (f) => `#${f.id_reserva}` },
          { campo: 'codigo', titulo: 'Equipo', render: (f) => crear('span', {}, [crear('span', { class: 'fw-semibold' }, f.codigo), ` · ${f.equipo}`]) },
          { campo: 'condicion', titulo: 'Condición', ocultarMovil: true },
          { campo: 'total_incidentes', titulo: 'Incidentes', render: (f) => (Number(f.total_incidentes) > 0 ? insignia(String(f.total_incidentes), 'danger') : insignia('0', 'success')) },
          { campo: 'responsable', titulo: 'Responsable', ocultarMovil: true },
        ],
        buscar: ['codigo', 'equipo', 'reserva'],
        accionesFila: [{ icono: 'bi-eye', titulo: 'Ver detalle', ejecutar: (f) => abrirDetalleDevolucion(f) }],
      });
    } else if (verHist && hist) hist.recargar();
  };
  btnLista.addEventListener('click', () => mostrar(false));
  btnHist.addEventListener('click', () => mostrar(true));
}
