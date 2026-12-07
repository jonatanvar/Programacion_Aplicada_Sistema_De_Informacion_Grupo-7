// modulos/reservas.js — CU-09 Confirmar reserva con anticipo y CU-11 Cambiar fechas / Cancelar.
// Integra también en pestañas CU-10 (Contratos) y CU-12 (Política de cancelación).
// Consultar (GET reserva, GET reserva/{id}): Administrador (1), Ventas (2) y Bodega (3).
// Confirmar / Cambiar fechas / Cancelar: Administrador (1) y Ventas (2).
// Excepción a la política (exonerar_penalizacion): solo Administrador (1).

import { api } from '../api.js';
import { iniciarCrud } from '../crud.js';
import {
  crear, insignia, abrirModal, mostrarAlerta, limpiarAlerta, setCargando,
  marcarInvalido, toast, formatearMoneda, formatearFechaHora, cargarCss, normalizar,
} from '../ui.js';
import { montarContratos, abrirVisorContrato } from './contratos.js';
import { montarPolitica } from './politica.js';

const TONO_ESTADO = {
  Pendiente: 'warning',
  Confirmada: 'primary',
  'En curso': 'success',
  Finalizada: 'secondary',
  Cancelada: 'danger',
};

const FORMAS_PAGO = ['Efectivo', 'Transferencia', 'Tarjeta', 'Cheque'];
const PATRON_MONTO = /^\d+(?:\.\d{1,2})?$/;
const MAX_MONTO = 99999999.99;

const hoyIso = () => {
  const d = new Date();
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
};

const soloFecha = (v) => String(v || '').slice(0, 10);

function cajaResumen(items) {
  return crear('div', { class: 'av-res-resumen row g-2 mb-3' }, items.map(([etiqueta, valor]) =>
    crear('div', { class: 'col-6 col-md-4' }, [
      crear('div', { class: 'text-secondary small' }, etiqueta),
      crear('div', { class: 'av-res-dato-valor' }, valor instanceof Node ? valor : String(valor || '—')),
    ])
  ));
}

function listaConflictos(conflictos) {
  if (!Array.isArray(conflictos) || conflictos.length === 0) return null;
  return crear('div', { class: 'alert alert-warning small mt-2 mb-0', role: 'alert' }, [
    crear('div', { class: 'fw-semibold mb-1' }, 'Equipos sin disponibilidad en ese rango:'),
    crear('ul', { class: 'mb-0 ps-3' }, conflictos.map((c) => {
      const nombre = c.equipo || c.nombre || c.codigo || `Equipo #${c.id_equipo ?? ''}`;
      const motivo = c.motivo || c.estado || c.tipo || 'Ocupado';
      const rango = c.fecha_inicio && c.fecha_fin ? ` (${soloFecha(c.fecha_inicio)} al ${soloFecha(c.fecha_fin)})` : '';
      return crear('li', {}, `${nombre}: ${motivo}${rango}`);
    })),
  ]);
}

/* ---------- Modal Detalle de Reserva ---------- */
async function verDetalleReserva(idReserva, { puedeOperar, recargar }) {
  const m = abrirModal(`Detalle de reserva #${idReserva}`, { tamano: 'modal-lg' });
  m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));
  m.cuerpo.append(crear('div', { class: 'text-center py-4 text-secondary' }, [
    crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }),
    'Cargando detalle…',
  ]));

  const r = await api.get(`reserva/${idReserva}`);
  if (!r.ok) {
    const caja = crear('div');
    mostrarAlerta(caja, 'danger', r.mensaje);
    m.cuerpo.replaceChildren(caja);
    return;
  }

  const d = r.data || {};
  const detalle = Array.isArray(d.detalle) ? d.detalle : [];
  const pagos = Array.isArray(d.pagos) ? d.pagos : [];
  const contrato = d.contrato || null;
  const saldo = Math.max(0, Number(d.total || 0) - Number(d.anticipo || 0));

  const tablaDetalle = detalle.length === 0
    ? crear('p', { class: 'text-secondary small' }, 'Sin equipos registrados.')
    : crear('div', { class: 'table-responsive mb-3' }, crear('table', { class: 'table table-sm align-middle av-tabla mb-0' }, [
        crear('thead', {}, crear('tr', {}, [
          crear('th', { scope: 'col' }, 'Código'),
          crear('th', { scope: 'col' }, 'Equipo'),
          crear('th', { scope: 'col', class: 'text-end' }, 'Tarifa/día'),
          crear('th', { scope: 'col', class: 'text-end' }, 'Días'),
          crear('th', { scope: 'col', class: 'text-end' }, 'Subtotal'),
        ])),
        crear('tbody', {}, detalle.map((item) => crear('tr', {}, [
          crear('td', { class: 'fw-medium' }, item.codigo || '—'),
          crear('td', {}, item.equipo || '—'),
          crear('td', { class: 'text-end' }, formatearMoneda(item.tarifa_dia)),
          crear('td', { class: 'text-end' }, String(item.dias ?? '—')),
          crear('td', { class: 'text-end fw-semibold' }, formatearMoneda(item.subtotal)),
        ]))),
      ]));

  const tablaPagos = pagos.length === 0
    ? crear('p', { class: 'text-secondary small' }, 'Aún no hay pagos registrados.')
    : crear('div', { class: 'table-responsive mb-3' }, crear('table', { class: 'table table-sm align-middle av-tabla mb-0' }, [
        crear('thead', {}, crear('tr', {}, [
          crear('th', { scope: 'col' }, 'Tipo'),
          crear('th', { scope: 'col' }, 'Forma de pago'),
          crear('th', { scope: 'col' }, 'Fecha'),
          crear('th', { scope: 'col', class: 'text-end' }, 'Monto'),
        ])),
        crear('tbody', {}, pagos.map((p) => crear('tr', {}, [
          crear('td', {}, p.tipo || '—'),
          crear('td', {}, p.forma_pago || '—'),
          crear('td', {}, formatearFechaHora(p.fecha_hora)),
          crear('td', { class: 'text-end fw-medium' }, formatearMoneda(p.monto)),
        ]))),
      ]));

  const bloqueContrato = contrato
    ? crear('div', { class: 'd-flex flex-wrap justify-content-between align-items-center gap-2 p-2 px-3 bg-light rounded border' }, [
        crear('div', {}, [
          crear('span', { class: 'fw-semibold me-2' }, contrato.numero || `Contrato #${contrato.id_contrato}`),
          insignia(`Versión ${contrato.version ?? 1}`, 'primary'),
        ]),
        crear('button', {
          type: 'button',
          class: 'btn btn-outline-primary btn-sm',
          onClick: () => abrirVisorContrato(contrato.id_contrato, { imprimirAlAbrir: false, puedeImprimir: puedeOperar }),
        }, [crear('i', { class: 'bi bi-file-earmark-text me-1', 'aria-hidden': 'true' }), 'Ver contrato']),
      ])
    : crear('p', { class: 'text-secondary small mb-0' }, 'Sin contrato emitido (se genera al confirmar con anticipo).');

  m.cuerpo.replaceChildren(
    cajaResumen([
      ['Cliente', d.cliente || '—'],
      ['Estado', insignia(d.estado || '—', TONO_ESTADO[d.estado] || 'secondary')],
      ['Fechas', `${soloFecha(d.fecha_inicio)} al ${soloFecha(d.fecha_fin)}`],
      ['Total alquiler', formatearMoneda(d.total)],
      ['Anticipo pagado', formatearMoneda(d.anticipo)],
      ['Saldo pendiente', formatearMoneda(saldo)],
      ['Depósito garantía', formatearMoneda(d.deposito_garantia)],
      ['Anticipo mín. (30 %)', formatearMoneda(d.anticipo_minimo)],
    ]),
    crear('h3', { class: 'h6 fw-semibold mb-2' }, 'Equipos reservados'),
    tablaDetalle,
    crear('h3', { class: 'h6 fw-semibold mb-2' }, 'Pagos registrados'),
    tablaPagos,
    crear('h3', { class: 'h6 fw-semibold mb-2' }, 'Contrato asociado'),
    bloqueContrato
  );
}

/* ---------- Modal CU-09: Confirmar Reserva con Anticipo ---------- */
async function abrirModalConfirmar(fila, { alCompletar }) {
  const m = abrirModal(`Confirmar reserva #${fila.id_reserva}`);
  const alerta = crear('div');
  const zonaConflicto = crear('div');
  m.cuerpo.append(alerta, zonaConflicto);

  const cargando = crear('div', { class: 'text-center py-3 text-secondary' }, [
    crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }),
    'Calculando anticipo mínimo y depósito…',
  ]);
  m.cuerpo.append(cargando);

  const r = await api.get(`reserva/${fila.id_reserva}`);
  cargando.remove();

  if (!r.ok) {
    mostrarAlerta(alerta, 'danger', r.mensaje);
    m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));
    return;
  }

  const d = r.data || {};
  const total = Number(d.total || 0);
  const minimo = Number(d.anticipo_minimo || Math.round(total * 30) / 100);
  const deposito = Number(d.deposito_calculado || Math.round(total * 20) / 100);

  const inpMonto = crear('input', {
    type: 'number', class: 'form-control', step: '0.01', min: String(minimo), max: String(total),
    value: minimo.toFixed(2), required: true,
  });
  const selForma = crear('select', { class: 'form-select', required: true },
    FORMAS_PAGO.map((fp) => crear('option', { value: fp }, fp))
  );

  const form = crear('form', { novalidate: true }, [
    cajaResumen([
      ['Cliente', d.cliente || fila.cliente],
      ['Fechas', `${soloFecha(d.fecha_inicio)} al ${soloFecha(d.fecha_fin)}`],
      ['Total reserva', formatearMoneda(total)],
      ['Anticipo mínimo (30 %)', formatearMoneda(minimo)],
      ['Depósito garantía (20 %)', formatearMoneda(deposito)],
    ]),
    crear('div', { class: 'row g-3' }, [
      crear('div', { class: 'col-md-6' }, [
        crear('label', { class: 'form-label' }, 'Monto de anticipo recibido *'),
        inpMonto,
        crear('div', { class: 'form-text' }, `Mínimo ${formatearMoneda(minimo)} · Máximo ${formatearMoneda(total)}.`),
      ]),
      crear('div', { class: 'col-md-6' }, [
        crear('label', { class: 'form-label' }, 'Forma de pago *'),
        selForma,
      ]),
    ]),
  ]);

  const btnCancelar = crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cancelar');
  const btnEnviar = crear('button', { type: 'submit', class: 'btn btn-primary' }, 'Confirmar y generar contrato');

  form.addEventListener('submit', async (e) => {
    e.preventDefault();
    limpiarAlerta(alerta);
    zonaConflicto.replaceChildren();
    marcarInvalido(inpMonto, false);

    const txt = String(inpMonto.value || '').trim();
    const monto = Number(txt);
    if (!PATRON_MONTO.test(txt) || monto <= 0 || monto > MAX_MONTO) {
      marcarInvalido(inpMonto, true);
            mostrarAlerta(alerta, 'danger', 'Ingrese un monto válido con hasta 2 decimales.');
      return;
    }
    if (monto + 0.0001 < minimo) {
      marcarInvalido(inpMonto, true);
      mostrarAlerta(alerta, 'danger', `El anticipo mínimo requerido (30 %) es ${formatearMoneda(minimo)}.`);
      return;
    }
    if (monto - 0.0001 > total) {
      marcarInvalido(inpMonto, true);
      mostrarAlerta(alerta, 'danger', `El anticipo no puede superar el total de la reserva (${formatearMoneda(total)}).`);
      return;
    }

    setCargando(btnEnviar, true, 'Confirmando…');
    const resp = await api.post(`reserva/${fila.id_reserva}/confirmar`, {
      monto_anticipo: Math.round(monto * 100) / 100,
      forma_pago: selForma.value,
    });
    setCargando(btnEnviar, false);

    if (!resp.ok) {
      mostrarAlerta(alerta, 'danger', resp.mensaje);
      const lista = listaConflictos(resp.data?.conflictos);
      if (lista) zonaConflicto.replaceChildren(lista);
      return;
    }

    toast(resp.mensaje, 'success');
    const idContrato = resp.data?.contrato?.id_contrato;
    m.cerrar();
    if (typeof alCompletar === 'function') alCompletar();
    if (idContrato) {
      abrirVisorContrato(idContrato, { imprimirAlAbrir: false, puedeImprimir: true });
    }
  });

  form.append(crear('div', { class: 'd-flex justify-content-end gap-2 mt-4' }, [btnCancelar, btnEnviar]));
  m.cuerpo.append(form);
}


/* ---------- Modal CU-11: Cambiar Fechas de Reserva ---------- */
function abrirModalFechas(fila, { esAdmin, alCompletar }) {
  const m = abrirModal(`Cambiar fechas · Reserva #${fila.id_reserva}`);
  const alerta = crear('div');
  const zonaConflicto = crear('div');
  const zonaPrevia = crear('div');

  const iniActual = soloFecha(fila.fecha_inicio);
  const finActual = soloFecha(fila.fecha_fin);

  const inpIni = crear('input', {
    type: 'date', class: 'form-control', value: iniActual, min: hoyIso(), required: true,
  });
  const inpFin = crear('input', {
    type: 'date', class: 'form-control', value: finActual, min: hoyIso(), required: true,
  });

  const chkExonerar = crear('input', {
    type: 'checkbox', class: 'form-check-input', id: `exoFechas-${fila.id_reserva}`,
  });

  const bloqueExonerar = esAdmin
    ? crear('div', { class: 'form-check mt-3' }, [
        chkExonerar,
        crear('label', { class: 'form-check-label', for: `exoFechas-${fila.id_reserva}` },
          'Exonerar cargo según política (excepción de Administrador)'),
      ])
    : null;

  let vistaPreviaOk = false;

  const btnCancelar = crear('button', {
    type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal',
  }, 'Cerrar');

  const btnPrevia = crear('button', {
    type: 'button', class: 'btn btn-outline-primary',
  }, [crear('i', { class: 'bi bi-calculator me-1', 'aria-hidden': 'true' }), 'Calcular vista previa']);

  const btnAplicar = crear('button', {
    type: 'button', class: 'btn btn-primary', disabled: true,
  }, 'Aplicar cambio y generar contrato');

  const invalidarPrevia = () => {
    vistaPreviaOk = false;
    btnAplicar.disabled = true;
    zonaPrevia.replaceChildren();
    zonaConflicto.replaceChildren();
  };

  inpIni.addEventListener('change', () => {
    if (inpFin.value && inpFin.value < inpIni.value) inpFin.value = inpIni.value;
    inpFin.min = inpIni.value || hoyIso();
    invalidarPrevia();
  });
  inpFin.addEventListener('change', invalidarPrevia);
  chkExonerar.addEventListener('change', invalidarPrevia);

  function validarFechas() {
    limpiarAlerta(alerta);
    zonaConflicto.replaceChildren();
    marcarInvalido(inpIni, false);
    marcarInvalido(inpFin, false);

    const ini = inpIni.value;
    const fin = inpFin.value;
    if (!ini || !fin) {
      marcarInvalido(inpIni, !ini);
      marcarInvalido(inpFin, !fin);
      mostrarAlerta(alerta, 'danger', 'Seleccione ambas fechas.');
      return null;
    }
    if (ini < hoyIso()) {
      marcarInvalido(inpIni, true);
      mostrarAlerta(alerta, 'danger', 'La fecha de inicio no puede ser anterior a hoy.');
      return null;
    }
    if (fin < ini) {
      marcarInvalido(inpFin, true);
      mostrarAlerta(alerta, 'danger', 'La fecha de fin no puede ser anterior a la fecha de inicio.');
      return null;
    }
    if (ini === iniActual && fin === finActual) {
      mostrarAlerta(alerta, 'warning', 'Las fechas nuevas son iguales a las actuales.');
      return null;
    }
    return { fecha_inicio: ini, fecha_fin: fin };
  }

  btnPrevia.addEventListener('click', async () => {
    const fechas = validarFechas();
    if (!fechas) return;

    setCargando(btnPrevia, true, 'Calculando…');
    const r = await api.post(`reserva/${fila.id_reserva}/fechas`, {
      ...fechas,
      confirmar: false,
      exonerar_penalizacion: esAdmin && chkExonerar.checked,
    });
    setCargando(btnPrevia, false);

    if (!r.ok) {
      mostrarAlerta(alerta, 'danger', r.mensaje);
      const lista = listaConflictos(r.data?.conflictos);
      if (lista) zonaConflicto.replaceChildren(lista);
      return;
    }

    const p = r.data || {};
    vistaPreviaOk = true;
    btnAplicar.disabled = false;

    zonaPrevia.replaceChildren(
      crear('div', { class: 'mt-3' }, [
        crear('div', { class: 'small fw-semibold text-primary mb-2' }, 'Resultado de vista previa (aún sin guardar):'),
        cajaResumen([
          ['Días de anticipación', `${p.dias_anticipacion ?? 0} días`],
          ['Política aplicable', `${p.porcentaje_politica ?? 0} %`],
          ['Cargo aplicado', formatearMoneda(p.cargo_aplicado)],
          ['Total anterior', formatearMoneda(fila.total)],
          ['Nuevo total', formatearMoneda(p.nuevo_total)],
          ['Nuevo depósito (20 %)', formatearMoneda(p.nuevo_deposito)],
        ]),
      ])
    );
  });

  btnAplicar.addEventListener('click', async () => {
    if (!vistaPreviaOk) return;
    const fechas = validarFechas();
    if (!fechas) return;

    setCargando(btnAplicar, true, 'Aplicando…');
    const r = await api.post(`reserva/${fila.id_reserva}/fechas`, {
      ...fechas,
      confirmar: true,
      exonerar_penalizacion: esAdmin && chkExonerar.checked,
    });
    setCargando(btnAplicar, false);

    if (!r.ok) {
      mostrarAlerta(alerta, 'danger', r.mensaje);
      return;
    }

    toast(r.mensaje, 'success');
    m.cerrar();
    if (typeof alCompletar === 'function') alCompletar();
  });

  m.cuerpo.append(
    alerta,
    cajaResumen([
      ['Cliente', fila.cliente || '—'],
      ['Fechas actuales', `${iniActual} al ${finActual}`],
      ['Total actual', formatearMoneda(fila.total)],
    ]),
    crear('div', { class: 'row g-3' }, [
      crear('div', { class: 'col-md-6' }, [
        crear('label', { class: 'form-label' }, 'Nueva fecha de inicio *'),
        inpIni,
      ]),
      crear('div', { class: 'col-md-6' }, [
        crear('label', { class: 'form-label' }, 'Nueva fecha de fin *'),
        inpFin,
      ]),
    ]),
    ...(bloqueExonerar ? [bloqueExonerar] : []),
    zonaConflicto,
    zonaPrevia,
    crear('div', { class: 'd-flex flex-wrap justify-content-end gap-2 mt-4' }, [btnCancelar, btnPrevia, btnAplicar])
  );
}

/* ---------- Modal CU-11: Cancelar Reserva ---------- */
function abrirModalCancelar(fila, { esAdmin, alCompletar }) {
  const m = abrirModal(`Cancelar reserva #${fila.id_reserva}`);
  const alerta = crear('div');
  const zonaPrevia = crear('div');

  const inpMotivo = crear('textarea', {
    class: 'form-control', rows: '2', maxlength: '200', required: true,
    placeholder: 'Ej. El cliente reprogramó o canceló el evento',
  });

  const chkExonerar = crear('input', {
    type: 'checkbox', class: 'form-check-input', id: `exoCanc-${fila.id_reserva}`,
  });

  const bloqueExonerar = esAdmin
    ? crear('div', { class: 'form-check mt-3' }, [
        chkExonerar,
        crear('label', { class: 'form-check-label', for: `exoCanc-${fila.id_reserva}` },
          'Exonerar penalización (excepción de Administrador)'),
      ])
    : null;

  let vistaPreviaOk = false;

  const btnCerrar = crear('button', {
    type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal',
  }, 'Cerrar');

  const btnCalcular = crear('button', {
    type: 'button', class: 'btn btn-outline-primary',
  }, [crear('i', { class: 'bi bi-calculator me-1', 'aria-hidden': 'true' }), 'Calcular penalización']);

  const btnConfirmar = crear('button', {
    type: 'button', class: 'btn btn-danger', disabled: true,
  }, 'Confirmar cancelación');

  const invalidar = () => {
    vistaPreviaOk = false;
    btnConfirmar.disabled = true;
    zonaPrevia.replaceChildren();
  };

  inpMotivo.addEventListener('input', invalidar);
  chkExonerar.addEventListener('change', invalidar);

  function validarMotivo() {
    limpiarAlerta(alerta);
    marcarInvalido(inpMotivo, false);
    const motivo = String(inpMotivo.value || '').trim();
    if (!motivo || motivo.length > 200) {
      marcarInvalido(inpMotivo, true);
      mostrarAlerta(alerta, 'danger', 'Indique un motivo de cancelación (máximo 200 caracteres).');
      return null;
    }
    return motivo;
  }

  btnCalcular.addEventListener('click', async () => {
    const motivo = validarMotivo();
    if (!motivo) return;

    setCargando(btnCalcular, true, 'Calculando…');
    const r = await api.post(`reserva/${fila.id_reserva}/cancelar`, {
      motivo,
      confirmar: false,
      exonerar_penalizacion: esAdmin && chkExonerar.checked,
    });
    setCargando(btnCalcular, false);

    if (!r.ok) {
      mostrarAlerta(alerta, 'danger', r.mensaje);
      return;
    }

    const p = r.data || {};
    vistaPreviaOk = true;
    btnConfirmar.disabled = false;

    zonaPrevia.replaceChildren(
      crear('div', { class: 'mt-3' }, [
        crear('div', { class: 'small fw-semibold text-danger mb-2' }, 'Liquidación previa de cancelación:'),
        cajaResumen([
          ['Días de anticipación', `${p.dias_anticipacion ?? 0} días`],
          ['Política aplicable', `${p.porcentaje_politica ?? 0} %`],
          ['Anticipo recibido', formatearMoneda(p.anticipo)],
          ['Penalización retenida', formatearMoneda(p.penalizacion_aplicada)],
          ['Monto a reembolsar', formatearMoneda(p.reembolso)],
        ]),
      ])
    );
  });

  btnConfirmar.addEventListener('click', async () => {
    if (!vistaPreviaOk) return;
    const motivo = validarMotivo();
    if (!motivo) return;

    setCargando(btnConfirmar, true, 'Cancelando…');
    const r = await api.post(`reserva/${fila.id_reserva}/cancelar`, {
      motivo,
      confirmar: true,
      exonerar_penalizacion: esAdmin && chkExonerar.checked,
    });
    setCargando(btnConfirmar, false);

    if (!r.ok) {
      mostrarAlerta(alerta, 'danger', r.mensaje);
      return;
    }

    toast(r.mensaje, 'success');
    m.cerrar();
    if (typeof alCompletar === 'function') alCompletar();
  });

  m.cuerpo.append(
    alerta,
    cajaResumen([
      ['Cliente', fila.cliente || '—'],
      ['Fechas', `${soloFecha(fila.fecha_inicio)} al ${soloFecha(fila.fecha_fin)}`],
      ['Anticipo pagado', formatearMoneda(fila.anticipo)],
    ]),
    crear('div', {}, [
      crear('label', { class: 'form-label' }, 'Motivo de cancelación *'),
      inpMotivo,
    ]),
    ...(bloqueExonerar ? [bloqueExonerar] : []),
    zonaPrevia,
    crear('div', { class: 'd-flex flex-wrap justify-content-end gap-2 mt-4' }, [btnCerrar, btnCalcular, btnConfirmar])
  );
}

/* ---------- Consulta de disponibilidad según el prototipo ---------- */
function montarDisponibilidad(contenedor, sesion, alCrearReserva) {
  const puedeCrear = [1, 2].includes(sesion.idRol);
  const estado = { equipos: [], kits: [], tipo: 'equipo', categoria: '', texto: '', rangoConsultado: false, pagina: 1 };
  const POR_PAGINA = 6;
  const MESES = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
  const MES_CORTO = MESES.map((m) => m.slice(0, 3));
  const fechaCorta = (iso) => { const t = String(iso || '').slice(0, 10).split('-'); return t.length === 3 ? `${Number(t[2])} ${MES_CORTO[Number(t[1]) - 1]}` : '—'; };
  const esLibreEstado = (x) => !x.estado || ['Disponible', 'Activo'].includes(x.estado);
  const esNoDisponible = (x) => ['Baja', 'Fuera de servicio', 'Inactivo'].includes(x.estado);
  const disponibilidad = new Map();
  const seleccionados = new Set();
  const icono = (nombre, extra = '') => crear('i', { class: `bi ${nombre} ${extra}`.trim(), 'aria-hidden': 'true' });
  const fechaIso = (fecha) => {
    const d = new Date(fecha);
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
  };
  const sumarDias = (fecha, dias) => { const d = new Date(`${fecha}T12:00:00`); d.setDate(d.getDate() + dias); return fechaIso(d); };
  const hoy = fechaIso(new Date());
  const inicio = crear('input', { type: 'date', class: 'form-control', value: hoy, min: hoy, 'aria-label': 'Inicio de la reserva' });
  const fin = crear('input', { type: 'date', class: 'form-control', value: sumarDias(hoy, 1), min: hoy, 'aria-label': 'Fin de la reserva' });
  const busqueda = crear('input', { type: 'search', class: 'form-control', placeholder: 'Buscar equipo…', 'aria-label': 'Buscar equipo por código o nombre' });
  const zonaAlerta = crear('div', { class: 'av-disponibilidad-alerta', 'aria-live': 'polite' });
  const zonaCategorias = crear('div', { class: 'av-filtros-categoria', role: 'group', 'aria-label': 'Filtrar por categoría' });
  const zonaStats = crear('div', { class: 'av-disponibilidad-stats' });
  const zonaTabla = crear('div', { class: 'av-tabla-disponibilidad-wrap' });
  const zonaCalendario = crear('div', { class: 'av-calendario-seleccionado' });
  const pieSeleccion = crear('div', { class: 'av-seleccion-pie' });
  const btnConsultar = crear('button', { type: 'button', class: 'btn btn-primary av-btn-consultar' }, [icono('bi-search', 'me-2'), 'Consultar']);
  const btnEquipo = crear('button', { type: 'button', class: 'btn btn-sm active', 'data-tipo': 'equipo' }, 'Equipo individual');
  const btnKit = crear('button', { type: 'button', class: 'btn btn-sm', 'data-tipo': 'kit' }, 'Kit');

  const controles = crear('section', { class: 'av-panel-consulta' }, [
    crear('div', { class: 'av-controles-fecha' }, [
      crear('label', {}, [crear('span', {}, 'Inicio'), inicio]),
      crear('label', {}, [crear('span', {}, 'Fin'), fin]),
      crear('label', { class: 'av-busqueda-label' }, [crear('span', {}, 'Nombre o código'), busqueda]),
      btnConsultar,
    ]),
    crear('div', { class: 'av-filtros-linea' }, [zonaCategorias, crear('div', { class: 'btn-group av-tipo-inventario', role: 'group', 'aria-label': 'Tipo de inventario' }, [btnEquipo, btnKit])]),
  ]);

  const seleccionFooter = crear('div', { class: 'av-seleccion-contenido' }, [
    crear('div', { class: 'av-seleccion-cantidad' }, [
      crear('span', { class: 'av-seleccion-numero', 'data-cantidad': '' }, '0'),
      crear('span', {}, [crear('strong', {}, 'equipos seleccionados'), crear('small', { 'data-resumen-fechas': '' }, 'Selecciona un rango de fechas')]),
    ]),
  ]);

  function mensaje(texto, tipo = 'info') {
    zonaAlerta.replaceChildren(crear('div', { class: `alert alert-${tipo} py-2 mb-0`, role: 'status' }, texto));
  }

  function itemTipo(item) { return item.id_equipo != null ? 'equipo' : 'kit'; }
  function idItem(item) { return String(item.id_equipo ?? item.id_kit); }
  function claveItem(item) { return `${itemTipo(item)}:${idItem(item)}`; }
  function disponible(item) {
    if (item.estado && !['Disponible', 'Activo'].includes(item.estado)) return false;
    return disponibilidad.get(claveItem(item)) === true;
  }
  function categoriaItem(item) { return item.categoria || (estado.tipo === 'kit' ? 'Kits' : 'Otros'); }
  function conflictosDe(item) { const info = disponibilidad.get(`${claveItem(item)}:detalle`); return Array.isArray(info?.conflictos) ? info.conflictos : []; }
  // Estado que se pinta en la tabla: Disponible / Reservado / Mantenimiento / No disponible.
  function estadoVisual(item) {
    if (item.estado === 'Mantenimiento') return { texto: 'Mantenimiento', clase: 'mantenimiento' };
    if (esNoDisponible(item)) return { texto: 'No disponible', clase: 'nodisponible' };
    if (estado.rangoConsultado) return disponible(item) ? { texto: 'Disponible', clase: 'disponible' } : { texto: 'Reservado', clase: 'reservado' };
    if (esLibreEstado(item)) return { texto: item.estado || 'Sin consultar', clase: item.estado ? 'disponible' : 'neutro' };
    return { texto: item.estado, clase: 'reservado' };
  }
  function motivoItem(item) {
    if (item.estado === 'Mantenimiento') return 'En mantenimiento: no se puede reservar';
    if (esNoDisponible(item)) return `Equipo en estado ${item.estado}`;
    if (!estado.rangoConsultado || disponible(item)) return '—';
    const c = conflictosDe(item)[0];
    if (!c) return 'Ocupado en ese rango';
    const rango = c.fecha_inicio ? ` del ${fechaCorta(c.fecha_inicio)}${c.fecha_fin ? ` al ${fechaCorta(c.fecha_fin)}` : ''}` : '';
    return `${c.motivo || 'Ocupado'}${rango}`;
  }

  function dibujarStats() {
    const lista = estado.tipo === 'equipo' ? estado.equipos : estado.kits;
    const libres = estado.rangoConsultado ? lista.filter(disponible).length : lista.filter((x) => !x.estado || ['Disponible', 'Activo'].includes(x.estado)).length;
    const mant = lista.filter((x) => x.estado === 'Mantenimiento').length;
    const reservados = estado.rangoConsultado ? lista.filter((x) => !disponible(x) && !['Mantenimiento', 'Fuera de servicio', 'Baja'].includes(x.estado)).length : lista.filter((x) => x.estado === 'Reservado').length;
    const baja = Math.max(0, lista.length - libres - mant - reservados);
    const datos = [
      ['Disponibles', libres, 'success', 'bi-check-circle'],
      ['Reservados', reservados, 'primary', 'bi-calendar-event'],
      ['En mantenimiento', mant, 'warning', 'bi-tools'],
      ['No disponibles', baja, 'danger', 'bi-x-circle'],
    ];
    zonaStats.replaceChildren(...datos.map(([titulo, valor, color, ico]) => crear('div', { class: 'av-stat-card' }, [
      crear('span', { class: `av-stat-icon av-stat-${color}` }, icono(ico)),
      crear('span', { class: 'av-stat-label' }, titulo),
      crear('strong', { class: `av-stat-value text-${color}` }, String(valor)),
    ])));
  }

  function dibujarCategorias() {
    const lista = estado.tipo === 'equipo' ? estado.equipos : estado.kits;
    const categorias = ['Todas', ...new Set(lista.map(categoriaItem).filter(Boolean))];
    zonaCategorias.replaceChildren(crear('span', { class: 'av-chips-etiqueta' }, 'Categoría'), ...categorias.map((cat) => {
      const valor = cat === 'Todas' ? '' : cat;
      const b = crear('button', { type: 'button', class: `av-chip ${estado.categoria === valor ? 'active' : ''}`, 'aria-pressed': String(estado.categoria === valor) }, cat);
      b.addEventListener('click', () => { estado.categoria = valor; estado.pagina = 1; dibujarCategorias(); dibujarTabla(); });
      return b;
    }));
  }

  function dibujarTabla() {
    const lista = estado.tipo === 'equipo' ? estado.equipos : estado.kits;
    const q = normalizar(busqueda.value.trim());
    const visibles = lista.filter((item) => {
      if (estado.categoria && categoriaItem(item) !== estado.categoria) return false;
      return !q || normalizar(`${item.codigo || ''} ${item.nombre || ''} ${item.categoria || ''}`).includes(q);
    });
    const paginas = Math.max(1, Math.ceil(visibles.length / POR_PAGINA));
    estado.pagina = Math.min(Math.max(1, estado.pagina), paginas);
    const desde = (estado.pagina - 1) * POR_PAGINA;
    const pagina = visibles.slice(desde, desde + POR_PAGINA);
    const nombreTipo = estado.tipo === 'equipo' ? 'equipos' : 'kits';

    const tbody = crear('tbody');
    pagina.forEach((item) => {
      const clave = claveItem(item);
      const ev = estadoVisual(item);
      const bloqueado = estado.rangoConsultado ? !disponible(item) : !esLibreEstado(item);
      const check = crear('input', { type: 'checkbox', class: 'form-check-input', checked: seleccionados.has(clave), disabled: bloqueado, 'aria-label': `Seleccionar ${item.nombre || item.codigo}` });
      check.addEventListener('change', () => {
        if (check.checked) seleccionados.add(clave); else seleccionados.delete(clave);
        dibujarPieSeleccion(); dibujarTabla(); dibujarCalendario(item);
      });
      const estadoBadge = crear('span', { class: `av-estado-pill av-pill-${ev.clase}` }, [crear('span', { class: 'av-estado-punto' }), ev.texto]);
      const verCalendario = crear('button', { type: 'button', class: 'btn btn-link btn-sm av-link-calendario' }, 'Ver calendario');
      verCalendario.addEventListener('click', () => dibujarCalendario(item));
      const motivo = motivoItem(item);
      tbody.append(crear('tr', { class: seleccionados.has(clave) ? 'av-fila-seleccionada' : '' }, [
        crear('td', {}, check), crear('td', { class: 'av-codigo' }, item.codigo || `#${idItem(item)}`),
        crear('td', {}, crear('strong', {}, item.nombre || 'Equipo')),
        crear('td', {}, categoriaItem(item)),
        crear('td', {}, formatearMoneda(item.tarifa_dia)),
        crear('td', {}, estadoBadge), crear('td', { class: 'av-motivo' }, motivo), crear('td', {}, verCalendario),
      ]));
    });
    const tabla = crear('table', { class: 'table align-middle av-tabla-disponibilidad mb-0' }, [
      crear('thead', {}, crear('tr', {}, ['', 'Código', 'Nombre', 'Categoría', 'Tarifa diaria', 'Estado', 'Motivo conflicto', 'Acción'].map((x) => crear('th', { scope: 'col' }, x)))),
      tbody,
    ]);

    // Paginación (6 por página, como en el prototipo)
    const pager = crear('nav', { class: 'av-paginacion', 'aria-label': 'Paginación del inventario' });
    if (paginas > 1) {
      const boton = (texto, destino, { activo = false, desactivado = false, etiqueta } = {}) => {
        const b = crear('button', { type: 'button', class: `av-pag-btn ${activo ? 'active' : ''}`, disabled: desactivado, 'aria-label': etiqueta, 'aria-current': activo ? 'page' : null }, texto);
        b.addEventListener('click', () => { estado.pagina = destino; dibujarTabla(); });
        return b;
      };
      const numeros = new Set([1, paginas, estado.pagina - 1, estado.pagina, estado.pagina + 1]);
      const orden = [...numeros].filter((n) => n >= 1 && n <= paginas).sort((a, b) => a - b);
      pager.append(boton('‹', estado.pagina - 1, { desactivado: estado.pagina === 1, etiqueta: 'Página anterior' }));
      orden.forEach((n, i) => {
        if (i > 0 && n - orden[i - 1] > 1) pager.append(crear('span', { class: 'av-pag-puntos', 'aria-hidden': 'true' }, '…'));
        pager.append(boton(String(n), n, { activo: n === estado.pagina, etiqueta: `Página ${n}` }));
      });
      pager.append(boton('›', estado.pagina + 1, { desactivado: estado.pagina === paginas, etiqueta: 'Página siguiente' }));
    }
    const hasta = desde + pagina.length;
    zonaTabla.replaceChildren(
      crear('div', { class: 'av-tabla-titulo' }, [crear('strong', {}, `Inventario de ${nombreTipo}`), crear('span', {}, `${lista.length} ${nombreTipo} · Tarifas en L`)]),
      visibles.length ? crear('div', { class: 'table-responsive' }, tabla) : crear('p', { class: 'text-secondary p-3 mb-0' }, 'No hay elementos que coincidan con esos filtros.'),
      crear('div', { class: 'av-tabla-pie' }, [
        crear('span', {}, visibles.length ? `Mostrando ${desde + 1}–${hasta} de ${visibles.length} ${nombreTipo}` : 'Sin resultados'),
        pager,
      ])
    );
  }

  async function dibujarCalendario(item) {
    const titulo = (extra) => crear('div', { class: 'av-cal-titulo' }, [
      icono('bi-calendar3', 'me-2'), crear('strong', {}, 'Calendario del equipo seleccionado'),
      crear('span', {}, extra || `${item.codigo || ''} · ${item.nombre || ''}`),
    ]);
    zonaCalendario.replaceChildren(titulo());
    if (!inicio.value || !fin.value || inicio.value > fin.value) {
      zonaCalendario.append(crear('p', { class: 'small text-secondary mb-0' }, 'Selecciona un rango válido para consultar el calendario.'));
      return;
    }
    let info = disponibilidad.get(`${claveItem(item)}:detalle`);
    if (!info) {
      const r = await api.get(`catalogo/disponibilidad/${itemTipo(item)}/${idItem(item)}/${inicio.value}/${fin.value}`);
      if (!r.ok) { zonaCalendario.append(crear('p', { class: 'small text-danger mb-0' }, r.mensaje)); return; }
      info = r.data || {};
      disponibilidad.set(`${claveItem(item)}:detalle`, info);
    }
    const conflictos = (Array.isArray(info.conflictos) ? info.conflictos : [])
      .map((c) => ({ ini: soloFecha(c.fecha_inicio), fin: soloFecha(c.fecha_fin || c.fecha_inicio), motivo: String(c.motivo || 'Ocupado') }))
      .filter((c) => c.ini);

    // Un bloque por cada mes que toca el rango consultado (máximo 3 para no alargar la pantalla).
    const [a0, m0] = [Number(inicio.value.slice(0, 4)), Number(inicio.value.slice(5, 7))];
    const [a1, m1] = [Number(fin.value.slice(0, 4)), Number(fin.value.slice(5, 7))];
    const meses = [];
    for (let a = a0, m = m0; (a < a1 || (a === a1 && m <= m1)) && meses.length < 3; m += 1) {
      if (m > 12) { m = 1; a += 1; }
      meses.push([a, m]);
    }
    const bloques = meses.map(([anio, mes]) => {
      const diasMes = new Date(anio, mes, 0).getDate();
      const pref = `${anio}-${String(mes).padStart(2, '0')}`;
      const diaDe = (iso) => (iso < `${pref}-01` ? 1 : (iso > `${pref}-${String(diasMes).padStart(2, '0')}` ? diasMes : Number(iso.slice(8, 10))));
      const toca = (ini, f) => f >= `${pref}-01` && ini <= `${pref}-${String(diasMes).padStart(2, '0')}`;
      const enRango = (d) => { const iso = `${pref}-${String(d).padStart(2, '0')}`; return iso >= inicio.value && iso <= fin.value; };
      const grid = crear('div', { class: 'av-cal-mes' });
      grid.style.gridTemplateColumns = `repeat(${diasMes}, minmax(1.5rem, 1fr))`;
      for (let d = 1; d <= diasMes; d += 1) {
        const n = crear('span', { class: `av-cal-num ${enRango(d) ? 'en-rango' : ''}` }, String(d));
        n.style.gridColumn = String(d); n.style.gridRow = '1';
        grid.append(n);
      }
      const barra = (clase, ini, f, texto, fila) => {
        const el = crear('div', { class: `av-cal-barra ${clase}`, title: texto }, texto);
        el.style.gridColumn = `${diaDe(ini)} / ${diaDe(f) + 1}`; el.style.gridRow = String(fila);
        grid.append(el);
      };
      conflictos.filter((c) => toca(c.ini, c.fin)).forEach((c) => {
        const mant = /mantenimiento/i.test(c.motivo);
        barra(mant ? 'mant' : 'reserva', c.ini, c.fin, `${diaDe(c.ini)}–${diaDe(c.fin)} · ${c.motivo}`, 2);
      });
      if (toca(inicio.value, fin.value)) {
        const libre = disponible(item);
        barra(libre ? 'libre' : 'consulta', inicio.value, fin.value, `${fechaCorta(inicio.value)}–${fechaCorta(fin.value)} · ${libre ? 'Disponible' : 'Rango consultado'}`, 3);
      }
      return crear('div', { class: 'av-cal-bloque' }, [
        crear('div', { class: 'av-cal-mes-nombre' }, `${MESES[mes - 1][0].toUpperCase()}${MESES[mes - 1].slice(1)} ${anio}`),
        crear('div', { class: 'av-cal-scroll' }, grid),
      ]);
    });
    zonaCalendario.replaceChildren(
      titulo(`${item.codigo || ''} · ${item.nombre || ''}`),
      ...bloques,
      crear('div', { class: 'av-cal-leyenda' }, [
        crear('span', {}, [crear('i', { class: 'av-leyenda-reserva' }), 'Reserva']),
        crear('span', {}, [crear('i', { class: 'av-leyenda-disponible' }), 'Rango consultado: disponible']),
        crear('span', {}, [crear('i', { class: 'av-leyenda-ocupado' }), 'Mantenimiento']),
      ])
    );
  }

  function dibujarPieSeleccion() {
    const numero = seleccionados.size;
    const cantidad = seleccionFooter.querySelector('[data-cantidad]');
    cantidad.textContent = String(numero);
    const fechas = seleccionFooter.querySelector('[data-resumen-fechas]');
    fechas.textContent = inicio.value && fin.value ? `${inicio.value} – ${fin.value} · ${Math.floor((new Date(`${fin.value}T12:00:00`) - new Date(`${inicio.value}T12:00:00`)) / 86400000) + 1} días de alquiler` : 'Selecciona un rango de fechas';
    pieSeleccion.classList.toggle('visible', numero > 0 && puedeCrear);
    pieSeleccion.replaceChildren(seleccionFooter);
    if (!puedeCrear) return;
    const btnCotizar = crear('button', { type: 'button', class: 'btn btn-outline-primary', disabled: numero === 0 }, [icono('bi-file-earmark-text', 'me-2'), 'Crear cotización']);
    const btnReservar = crear('button', { type: 'button', class: 'btn btn-primary', disabled: numero === 0 }, [icono('bi-calendar-plus', 'me-2'), 'Crear reserva']);
    btnCotizar.addEventListener('click', () => abrirModalCrear('cotizacion'));
    btnReservar.addEventListener('click', () => abrirModalCrear('reserva'));
    pieSeleccion.append(crear('div', { class: 'av-seleccion-acciones' }, [btnCotizar, btnReservar]));
  }

  async function abrirModalCrear(accion) {
    if (!inicio.value || !fin.value || inicio.value > fin.value) { mensaje('Elige un rango de fechas válido antes de continuar.', 'warning'); return; }
    const claves = [...seleccionados];
    const items = claves.map((clave) => [...estado.equipos, ...estado.kits].find((x) => `${x.id_equipo ? 'equipo' : 'kit'}:${x.id_equipo ?? x.id_kit}` === clave)).filter(Boolean);
    if (!items.length || items.some((x) => !disponible(x))) { mensaje('Consulta de nuevo la disponibilidad y selecciona solo elementos disponibles.', 'warning'); return; }
    const rClientes = await api.get('cliente');
    if (!rClientes.ok) { toast(rClientes.mensaje, 'danger'); return; }
    const clientes = Array.isArray(rClientes.data) ? rClientes.data : [];
    const modal = abrirModal(accion === 'reserva' ? 'Crear reserva' : 'Crear cotización', { tamano: 'modal-lg' });
    const alerta = crear('div');
    const selector = crear('select', { class: 'form-select', required: true }, [crear('option', { value: '' }, 'Seleccione un cliente…'), ...clientes.map((c) => crear('option', { value: c.id_cliente }, c.nombre))]);
    const lineas = items.map((x) => ({ tipo: x.id_equipo ? 'equipo' : 'kit', id: Number(x.id_equipo ?? x.id_kit) }));
    modal.cuerpo.append(alerta, crear('div', { class: 'alert alert-light border' }, [
      crear('div', { class: 'fw-semibold mb-1' }, `${inicio.value} al ${fin.value}`),
      crear('div', { class: 'small text-secondary' }, items.map((x) => x.nombre).join(' · ')),
    ]), crear('label', { class: 'form-label' }, ['Cliente *', selector]));
    const btnCerrar = crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cancelar');
    const btnGuardar = crear('button', { type: 'button', class: 'btn btn-primary' }, accion === 'reserva' ? 'Crear reserva' : 'Guardar cotización');
    modal.pie.append(btnCerrar, btnGuardar);
    btnGuardar.addEventListener('click', async () => {
      limpiarAlerta(alerta);
      if (!selector.value) { mostrarAlerta(alerta, 'warning', 'Selecciona un cliente para continuar.'); return; }
      const idsPrevios = new Set();
      if (accion === 'reserva') {
        const antes = await api.get('cotizacion');
        if (!antes.ok) { mostrarAlerta(alerta, 'danger', antes.mensaje); return; }
        (Array.isArray(antes.data) ? antes.data : []).forEach((x) => idsPrevios.add(String(x.id_cotizacion)));
      }
      setCargando(btnGuardar, true, accion === 'reserva' ? 'Creando reserva…' : 'Guardando…');
      const creado = await api.post('cotizacion', { id_cliente: Number(selector.value), fecha_inicio: inicio.value, fecha_fin: fin.value, lineas, costo_transporte: 0, costo_personal: 0 });
      setCargando(btnGuardar, false);
      if (!creado.ok) { mostrarAlerta(alerta, 'danger', creado.mensaje); return; }
      if (accion === 'cotizacion') {
        modal.cerrar(); toast(creado.mensaje, 'success'); seleccionados.clear(); dibujarPieSeleccion(); dibujarTabla(); return;
      }
      const despues = await api.get('cotizacion');
      const nuevas = despues.ok && Array.isArray(despues.data) ? despues.data.filter((x) => !idsPrevios.has(String(x.id_cotizacion))) : [];
      if (nuevas.length !== 1) {
        modal.cerrar(); toast('La cotización se creó, pero no pude identificarla de forma segura para convertirla en reserva. Ve a Cotizaciones y usa “Convertir a Reserva”.', 'warning'); return;
      }
      const conversion = await api.post(`cotizacion/convertir/${nuevas[0].id_cotizacion}`, {});
      if (!conversion.ok) { btnGuardar.disabled = true; btnGuardar.textContent = 'Cotización creada'; mostrarAlerta(alerta, 'danger', `${conversion.mensaje} La cotización se conservó para que puedas revisarla.`); return; }
      modal.cerrar(); toast(conversion.mensaje, 'success'); seleccionados.clear(); dibujarPieSeleccion(); dibujarTabla();
      if (typeof alCrearReserva === 'function') alCrearReserva();
    });
  }

  async function consultar() {
    if (!inicio.value || !fin.value || inicio.value > fin.value) { mensaje('Indica un rango de fechas válido.', 'warning'); return; }
    const catalogo = await api.get('catalogo');
    if (!catalogo.ok) { mensaje(catalogo.mensaje, 'danger'); return; }
    estado.equipos = Array.isArray(catalogo.data?.equipos) ? catalogo.data.equipos : [];
    estado.kits = Array.isArray(catalogo.data?.kits) ? catalogo.data.kits : [];
    estado.rangoConsultado = false;
    disponibilidad.clear(); seleccionados.clear(); dibujarPieSeleccion();
    setCargando(btnConsultar, true, 'Consultando…');
    const todos = [...estado.equipos.map((x) => ({ item: x, tipo: 'equipo', id: x.id_equipo })), ...estado.kits.map((x) => ({ item: x, tipo: 'kit', id: x.id_kit }))];
    const equiposResp = await api.get(`catalogo/disponibles/${inicio.value}/${fin.value}`);
    if (equiposResp.ok && Array.isArray(equiposResp.data)) {
      const libres = new Set(equiposResp.data.map((x) => String(x.id_equipo ?? x.id ?? '')));
      estado.equipos.forEach((x) => disponibilidad.set(`equipo:${x.id_equipo}`, libres.has(String(x.id_equipo)) && ['Disponible', 'Activo'].includes(x.estado)));
    } else {
      for (let i = 0; i < todos.filter((x) => x.tipo === 'equipo').length; i += 6) {
        await Promise.all(todos.filter((x) => x.tipo === 'equipo').slice(i, i + 6).map(async ({ item, tipo, id }) => {
          const r = await api.get(`catalogo/disponibilidad/${tipo}/${id}/${inicio.value}/${fin.value}`);
          if (r.ok) disponibilidad.set(`${tipo}:${id}:detalle`, r.data || {});
          disponibilidad.set(`${tipo}:${id}`, Boolean(r.ok && r.data?.disponible && ['Disponible', 'Activo'].includes(item.estado)));
        }));
      }
    }
    const kits = todos.filter((x) => x.tipo === 'kit');
    for (let i = 0; i < kits.length; i += 6) {
      await Promise.all(kits.slice(i, i + 6).map(async ({ item, tipo, id }) => {
        const r = await api.get(`catalogo/disponibilidad/${tipo}/${id}/${inicio.value}/${fin.value}`);
        if (r.ok) disponibilidad.set(`${tipo}:${id}:detalle`, r.data || {});
        disponibilidad.set(`${tipo}:${id}`, Boolean(r.ok && r.data?.disponible && (!item.estado || ['Disponible', 'Activo'].includes(item.estado))));
      }));
    }
    // Detalle (motivo y fechas del conflicto) solo de los equipos que NO quedaron libres en el rango.
    const sinDetalle = estado.equipos.filter((x) => !disponible(x) && x.estado !== 'Mantenimiento' && !esNoDisponible(x) && !disponibilidad.has(`equipo:${x.id_equipo}:detalle`));
    for (let i = 0; i < sinDetalle.length; i += 6) {
      await Promise.all(sinDetalle.slice(i, i + 6).map(async (x) => {
        const r = await api.get(`catalogo/disponibilidad/equipo/${x.id_equipo}/${inicio.value}/${fin.value}`);
        if (r.ok) disponibilidad.set(`equipo:${x.id_equipo}:detalle`, r.data || {});
      }));
    }
    estado.rangoConsultado = true; estado.pagina = 1;
    setCargando(btnConsultar, false);
    mensaje(`Disponibilidad actualizada para ${inicio.value} al ${fin.value}.`, 'success');
    dibujarCategorias(); dibujarStats(); dibujarTabla(); zonaCalendario.replaceChildren();
    const primerDisponible = (estado.tipo === 'equipo' ? estado.equipos : estado.kits).find(disponible);
    if (primerDisponible) dibujarCalendario(primerDisponible);
  }

  [btnEquipo, btnKit].forEach((b) => b.addEventListener('click', () => {
    estado.tipo = b.dataset.tipo; estado.categoria = ''; estado.pagina = 1; busqueda.value = '';
    btnEquipo.classList.toggle('active', estado.tipo === 'equipo'); btnKit.classList.toggle('active', estado.tipo === 'kit');
    dibujarCategorias(); dibujarStats(); dibujarTabla();
  }));
  busqueda.addEventListener('input', () => { estado.pagina = 1; dibujarTabla(); });
  btnConsultar.addEventListener('click', consultar);
  [inicio, fin].forEach((input) => input.addEventListener('change', () => { estado.rangoConsultado = false; disponibilidad.clear(); seleccionados.clear(); dibujarPieSeleccion(); dibujarStats(); dibujarTabla(); zonaCalendario.replaceChildren(); }));

  contenedor.replaceChildren(
    crear('div', { class: 'av-disponibilidad-cabecera' }, [
      crear('div', {}, [crear('h2', { class: 'h4 fw-semibold mb-1' }, 'Consultar disponibilidad'), crear('p', { class: 'text-secondary mb-0' }, 'Encuentra el equipo ideal y evita conflictos en tus próximas reservas.')]),
      crear('span', { class: 'av-inventario-actualizado' }, [icono('bi-circle-fill'), 'Inventario actualizado']),
    ]),
    controles, zonaAlerta, zonaStats,
    crear('div', { class: 'av-disponibilidad-layout' }, [zonaTabla, zonaCalendario]),
    pieSeleccion,
  );
  dibujarCategorias(); dibujarStats(); dibujarTabla(); dibujarPieSeleccion();
  consultar();
}

/* ---------- Pestaña 1: Lista y Acciones de Reservas ---------- */
function montarListaReservas(contenedor, sesion) {
  const esAdmin = sesion.idRol === 1;
  const puedeOperar = [1, 2].includes(sesion.idRol);
  let apiCrud = null;

  const esPendiente = (f) => f.estado === 'Pendiente' && Number(f.anticipo || 0) === 0;
  const esConfirmada = (f) => f.estado === 'Confirmada';

  apiCrud = iniciarCrud(contenedor, {
    sinTitulo: true,
    singular: 'reserva',
    plural: 'reservas',
    ruta: 'reserva',
    idCampo: 'id_reserva',
    placeholderBuscar: 'Buscar por cliente, estado o # de reserva…',

    columnas: [
      {
        campo: 'id_reserva',
        titulo: 'Reserva',
        render: (f) => crear('div', {}, [
          crear('div', { class: 'fw-semibold' }, `#${f.id_reserva}`),
          crear('div', { class: 'text-secondary small' }, `${soloFecha(f.fecha_inicio)} → ${soloFecha(f.fecha_fin)}`),
        ]),
      },
      { campo: 'cliente', titulo: 'Cliente', render: (f) => f.cliente || '—' },
      {
        campo: 'total',
        titulo: 'Total / Anticipo',
        render: (f) => crear('div', {}, [
          crear('div', { class: 'fw-semibold' }, formatearMoneda(f.total)),
          crear('div', { class: 'text-secondary small' }, `Ant.: ${formatearMoneda(f.anticipo)}`),
        ]),
      },
      {
        campo: 'estado',
        titulo: 'Estado',
        render: (f) => insignia(f.estado || '—', TONO_ESTADO[f.estado] || 'secondary'),
      },
    ],

    buscar: ['id_reserva', 'cliente', 'estado', 'fecha_inicio', 'fecha_fin'],
    filtros: [
      {
        campo: 'estado',
        etiqueta: 'Estado',
        opciones: ['Pendiente', 'Confirmada', 'En curso', 'Finalizada', 'Cancelada'].map((e) => ({ valor: e, texto: e })),
      },
    ],

    acciones: { crear: false, editar: false },

    accionesFila: [
      {
        icono: 'bi-eye',
        titulo: 'Ver detalle de reserva',
        ejecutar: (f) => verDetalleReserva(f.id_reserva, {
          puedeOperar,
          recargar: () => apiCrud?.recargar(),
        }),
      },
      {
        icono: 'bi-check2-circle',
        titulo: 'Confirmar reserva con anticipo (CU-09)',
        tono: 'primary',
        visible: (f) => puedeOperar && esPendiente(f),
        ejecutar: (f) => abrirModalConfirmar(f, {
          alCompletar: () => apiCrud?.recargar(),
        }),
      },
      {
        icono: 'bi-calendar-range',
        titulo: 'Cambiar fechas (CU-11)',
        visible: (f) => puedeOperar && esConfirmada(f),
        ejecutar: (f) => abrirModalFechas(f, {
          esAdmin,
          alCompletar: () => apiCrud?.recargar(),
        }),
      },
      {
        icono: 'bi-x-circle',
        titulo: 'Cancelar reserva (CU-11)',
        tono: 'danger',
        visible: (f) => puedeOperar && esConfirmada(f),
        ejecutar: (f) => abrirModalCancelar(f, {
          esAdmin,
          alCompletar: () => apiCrud?.recargar(),
        }),
      },
    ],
  }, sesion);
  return apiCrud;
}

/* ---------- Montaje Principal con 3 Pestañas ---------- */
export function montar(contenedor, sesion) {
  cargarCss('css/modulos/reservas.css');

  const subtitulo = sesion.idRol === 3
    ? 'Consulta de reservas confirmadas, contratos vigentes y política de cancelación.'
    : 'Confirma reservas con anticipo, gestiona cambios o cancelaciones, imprime contratos y consulta la política vigente.';

  const panReservas = crear('div', { class: 'tab-pane fade show active', id: 'pan-reservas', role: 'tabpanel' });
  const panContratos = crear('div', { class: 'tab-pane fade', id: 'pan-contratos', role: 'tabpanel' });
  const panPolitica = crear('div', { class: 'tab-pane fade', id: 'pan-politica', role: 'tabpanel' });

  let contratosCargados = false;
  let politicaCargada = false;
  let gestionCargada = false;
  let apiCrudReservas = null;

  const panConsulta = crear('div', { class: 'tab-pane fade show active', id: 'pan-consulta-disponibilidad', role: 'tabpanel' });
  const panGestion = crear('div', { class: 'tab-pane fade', id: 'pan-gestion-reservas', role: 'tabpanel' });
  const btnSubConsulta = crear('button', { class: 'nav-link active', type: 'button', 'data-bs-toggle': 'tab', 'data-bs-target': '#pan-consulta-disponibilidad', role: 'tab', 'aria-selected': 'true' }, [crear('i', { class: 'bi bi-search me-2', 'aria-hidden': 'true' }), 'Consultar disponibilidad']);
  const btnSubGestion = crear('button', { class: 'nav-link', type: 'button', 'data-bs-toggle': 'tab', 'data-bs-target': '#pan-gestion-reservas', role: 'tab', 'aria-selected': 'false' }, [crear('i', { class: 'bi bi-list-check me-2', 'aria-hidden': 'true' }), 'Reservas registradas']);

  btnSubGestion.addEventListener('shown.bs.tab', () => {
    if (gestionCargada) return;
    gestionCargada = true;
    apiCrudReservas = montarListaReservas(panGestion, sesion);
  });
  panReservas.replaceChildren(
    crear('ul', { class: 'nav nav-pills av-subtabs mb-3', role: 'tablist' }, [
      crear('li', { class: 'nav-item', role: 'presentation' }, btnSubConsulta),
      crear('li', { class: 'nav-item', role: 'presentation' }, btnSubGestion),
    ]),
    crear('div', { class: 'tab-content' }, [panConsulta, panGestion])
  );
  montarDisponibilidad(panConsulta, sesion, () => {
    if (gestionCargada) apiCrudReservas?.recargar();
    window.bootstrap.Tab.getOrCreateInstance(btnSubGestion).show();
  });

  const btnTabReservas = crear('button', {
    class: 'nav-link active', type: 'button', 'data-bs-toggle': 'tab',
    'data-bs-target': '#pan-reservas', role: 'tab', 'aria-selected': 'true',
  }, [crear('i', { class: 'bi bi-calendar-check me-2', 'aria-hidden': 'true' }), 'Reservas']);

  const btnTabContratos = crear('button', {
    class: 'nav-link', type: 'button', 'data-bs-toggle': 'tab',
    'data-bs-target': '#pan-contratos', role: 'tab', 'aria-selected': 'false',
  }, [crear('i', { class: 'bi bi-file-earmark-text me-2', 'aria-hidden': 'true' }), 'Contratos']);

  const btnTabPolitica = crear('button', {
    class: 'nav-link', type: 'button', 'data-bs-toggle': 'tab',
    'data-bs-target': '#pan-politica', role: 'tab', 'aria-selected': 'false',
  }, [crear('i', { class: 'bi bi-sliders me-2', 'aria-hidden': 'true' }), 'Política de cancelación']);

  btnTabContratos.addEventListener('shown.bs.tab', () => {
    if (contratosCargados) return;
    contratosCargados = true;
    montarContratos(panContratos, sesion);
  });

  btnTabPolitica.addEventListener('shown.bs.tab', () => {
    if (politicaCargada) return;
    politicaCargada = true;
    montarPolitica(panPolitica, sesion);
  });

  contenedor.replaceChildren(
    crear('div', { class: 'mb-4' }, [
      crear('h1', { class: 'h3 fw-semibold mb-1' }, 'Reservas y contratos'),
      crear('p', { class: 'text-secondary mb-0' }, subtitulo),
    ]),
    crear('ul', { class: 'nav nav-tabs mb-3', role: 'tablist' }, [
      crear('li', { class: 'nav-item', role: 'presentation' }, btnTabReservas),
      crear('li', { class: 'nav-item', role: 'presentation' }, btnTabContratos),
      crear('li', { class: 'nav-item', role: 'presentation' }, btnTabPolitica),
    ]),
    crear('div', { class: 'tab-content' }, [panReservas, panContratos, panPolitica])
  );

}

