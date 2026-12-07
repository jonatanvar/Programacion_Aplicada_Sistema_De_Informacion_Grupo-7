// modulos/mis_asignaciones.js — CU-20 Consultar mis asignaciones y pagos (solo rol Técnico).
// Muestra al técnico sus eventos asignados, el pago de cada uno y el total confirmado y pendiente.
// Puede confirmar o rechazar sus asignaciones Pendientes.
//
// Contrato de la API (MisAsignacionesController / MisAsignacionesModel):
//   GET   mis_asignaciones            → lista: id_asignacion, evento, tipo, lugar, fecha_inicio, fecha_fin, estado, pago_calculado
//   GET   mis_asignaciones/pagos      → { total_confirmado, total_pendiente, detalle[] } (las Rechazadas no suman)
//   PATCH mis_asignaciones/confirmar/{id}
//   PATCH mis_asignaciones/rechazar/{id}
//   Un 400 "Su cuenta no está enlazada a ningún técnico." aparece si el usuario no tiene ficha de técnico.

import { api } from '../api.js';
import {
  crear, insignia, confirmar, toast, mostrarAlerta, formatearMoneda, setCargando,
} from '../ui.js';

const hoy = () => {
  const d = new Date();
  const p = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`;
};

/** "2026-12-10" → "10 dic 2026" (sin desfase de zona horaria). */
function fechaCorta(valor) {
  if (!valor) return '—';
  const f = new Date(`${String(valor).slice(0, 10)}T00:00:00`);
  return Number.isNaN(f.getTime())
    ? String(valor)
    : f.toLocaleDateString('es-HN', { day: 'numeric', month: 'short', year: 'numeric' });
}

function insigniaEstado(estado) {
  const tipos = { Pendiente: 'warning', Confirmada: 'success', Rechazada: 'danger' };
  return insignia(estado || '—', tipos[estado] || 'secondary');
}

function tarjetaTotal(titulo, valor, iconoNombre, colorClase, nota) {
  return crear('div', { class: 'col-sm-6 col-lg-4' },
    crear('div', { class: 'av-tarjeta p-3 h-100' }, [
      crear('div', { class: 'd-flex align-items-center gap-2 text-secondary small mb-2' }, [
        crear('i', { class: `bi ${iconoNombre} ${colorClase}`, 'aria-hidden': 'true' }), titulo,
      ]),
      crear('div', { class: 'fs-3 fw-semibold' }, valor),
      nota ? crear('div', { class: 'small text-secondary mt-1' }, nota) : null,
    ].filter(Boolean)));
}

export function montar(contenedor, sesion) {
  const zonaTotales = crear('div', { class: 'row g-3 mb-4' });
  const zonaLista = crear('div', { class: 'av-tarjeta' });
  const zonaAlerta = crear('div', { class: 'mb-3', 'aria-live': 'polite' });
  const btnActualizar = crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'aria-label': 'Actualizar', title: 'Actualizar' },
    crear('i', { class: 'bi bi-arrow-clockwise', 'aria-hidden': 'true' }));

  contenedor.replaceChildren(
    crear('div', { class: 'd-flex flex-wrap align-items-start justify-content-between gap-3 mb-4' }, [
      crear('div', {}, [
        crear('h1', { class: 'h3 fw-semibold mb-1' }, 'Mis asignaciones'),
        crear('p', { class: 'text-secondary mb-0' }, 'Eventos en los que fue asignado, su pago y el estado de cada uno.'),
      ]),
      btnActualizar,
    ]),
    zonaAlerta,
    zonaTotales,
    zonaLista,
  );

  function pintarCargando() {
    zonaLista.replaceChildren(crear('div', { class: 'text-center py-5 text-secondary' }, [
      crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }), 'Cargando…',
    ]));
  }

  function pintarError(mensaje) {
    const reintentar = crear('button', { type: 'button', class: 'btn btn-outline-primary btn-sm' }, 'Reintentar');
    reintentar.addEventListener('click', cargar);
    zonaTotales.replaceChildren();
    zonaLista.replaceChildren(crear('div', { class: 'text-center py-5 px-3' }, [
      crear('div', { class: 'av-estado-icono mb-3' }, crear('i', { class: 'bi bi-exclamation-triangle', 'aria-hidden': 'true' })),
      crear('h2', { class: 'h6 fw-semibold' }, 'No se pudieron cargar sus asignaciones'),
      crear('p', { class: 'text-secondary small mb-3' }, mensaje),
      reintentar,
    ]));
  }

  async function responder(fila, accion, boton) {
    const confirma = accion === 'confirmar';
    const si = await confirmar(
      confirma ? 'Confirmar asignación' : 'Rechazar asignación',
      confirma
        ? `¿Confirma que trabajará en "${fila.evento}" del ${fechaCorta(fila.fecha_inicio)} al ${fechaCorta(fila.fecha_fin)}?`
        : `¿Rechazar la asignación a "${fila.evento}"? El Administrador deberá asignar a otro técnico.`,
      { textoOk: confirma ? 'Confirmar' : 'Rechazar', peligro: !confirma },
    );
    if (!si) return;
    setCargando(boton, true, '…');
    const r = await api.patch(`mis_asignaciones/${accion}/${fila.id_asignacion}`);
    setCargando(boton, false);
    toast(r.mensaje, r.ok ? 'success' : 'danger');
    cargar(); // se recarga siempre: si ya había sido respondida, la lista muestra el estado real
  }

  function pintar(lista, pagos) {
    zonaTotales.replaceChildren(
      tarjetaTotal('Pago confirmado', formatearMoneda(pagos?.total_confirmado), 'bi-check-circle', 'text-success', 'Asignaciones que ya confirmó'),
      tarjetaTotal('Pago pendiente', formatearMoneda(pagos?.total_pendiente), 'bi-hourglass-split', 'text-warning', 'Esperando su confirmación'),
      tarjetaTotal('Asignaciones', String(lista.length), 'bi-clipboard-check', 'text-primary', 'Las rechazadas no suman al pago'),
    );

    if (lista.length === 0) {
      zonaLista.replaceChildren(crear('div', { class: 'text-center py-5 px-3' }, [
        crear('div', { class: 'av-estado-icono mb-3' }, crear('i', { class: 'bi bi-inbox', 'aria-hidden': 'true' })),
        crear('h2', { class: 'h6 fw-semibold' }, 'Aún no tiene asignaciones'),
        crear('p', { class: 'text-secondary small mb-0' }, 'Cuando el Administrador le asigne un evento, aparecerá aquí.'),
      ]));
      return;
    }

    const cuerpo = crear('tbody');
    for (const f of lista) {
      const venció = String(f.fecha_fin).slice(0, 10) < hoy();
      const celdaAcciones = crear('td', { class: 'text-end text-nowrap' });
      if (f.estado === 'Pendiente' && !venció) {
        const bOk = crear('button', { type: 'button', class: 'btn btn-sm btn-success me-1' }, [crear('i', { class: 'bi bi-check-lg me-1', 'aria-hidden': 'true' }), 'Confirmar']);
        const bNo = crear('button', { type: 'button', class: 'btn btn-sm btn-outline-danger' }, [crear('i', { class: 'bi bi-x-lg me-1', 'aria-hidden': 'true' }), 'Rechazar']);
        bOk.addEventListener('click', () => responder(f, 'confirmar', bOk));
        bNo.addEventListener('click', () => responder(f, 'rechazar', bNo));
        celdaAcciones.append(bOk, bNo);
      } else if (f.estado === 'Pendiente' && venció) {
        celdaAcciones.append(crear('small', { class: 'text-secondary' }, 'El evento ya terminó'));
      }
      cuerpo.append(crear('tr', {}, [
        crear('td', {}, [
          crear('div', { class: 'fw-semibold' }, f.evento),
          crear('div', { class: 'small text-secondary' }, [f.tipo, f.lugar].filter(Boolean).join(' · ')),
        ]),
        crear('td', {}, `${fechaCorta(f.fecha_inicio)} al ${fechaCorta(f.fecha_fin)}`),
        crear('td', {}, insigniaEstado(f.estado)),
        crear('td', {}, formatearMoneda(f.pago_calculado)),
        celdaAcciones,
      ]));
    }
    zonaLista.replaceChildren(crear('div', { class: 'table-responsive' }, crear('table', { class: 'table table-hover align-middle mb-0 av-tabla' }, [
      crear('thead', {}, crear('tr', {}, [
        crear('th', { scope: 'col' }, 'Evento'),
        crear('th', { scope: 'col' }, 'Fechas'),
        crear('th', { scope: 'col' }, 'Estado'),
        crear('th', { scope: 'col' }, 'Pago'),
        crear('th', { scope: 'col', class: 'text-end' }, 'Acciones'),
      ])),
      cuerpo,
    ])));
  }

  async function cargar() {
    zonaAlerta.replaceChildren();
    pintarCargando();
    const [rLista, rPagos] = await Promise.all([api.get('mis_asignaciones'), api.get('mis_asignaciones/pagos')]);
    if (!rLista.ok) { pintarError(rLista.mensaje); return; }
    if (!rPagos.ok) mostrarAlerta(zonaAlerta, 'warning', `No se pudieron calcular los totales: ${rPagos.mensaje}`);
    pintar(Array.isArray(rLista.data) ? rLista.data : [], rPagos.ok ? rPagos.data : null);
  }

  btnActualizar.addEventListener('click', cargar);
  cargar();
}
