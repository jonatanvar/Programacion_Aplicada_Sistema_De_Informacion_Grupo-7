// modulos/bodega_liquidacion.js — CU-15 Liquidar depósito y cargos (pestaña "Liquidación" de Bodega).
//
// Contrato (LiquidacionController):
//   GET liquidacion/reserva/{id}  → resumen antes de liquidar (cargos, incidentes, saldo_proyectado, puede_liquidar)
//   POST liquidacion/cargo        → { id_reserva, id_incidente, concepto (≤100), monto (>0, 2 decimales) }
//   PATCH liquidacion/cargo/{id}  → solo Administrador: { monto (≥0), motivo (≤200) }
//   POST liquidacion              → { id_reserva }  (Admin/Bodega)
//   POST liquidacion/{id_reserva}/pago → { forma_pago }  (devuelve el saldo o cobra lo pendiente)
//   GET liquidacion / GET liquidacion/{id_liquidacion} → historial y detalle con pagos
// Ventas puede consultar la API, pero este módulo es de Bodega y Administrador.

import { api } from '../api.js';
import { abrirFormulario } from '../crud.js';
import {
  crear, insignia, abrirModal, mostrarAlerta, toast, confirmar, formatearMoneda, setCargando,
} from '../ui.js';
import {
  icono, dato, encabezadoReserva, listaReservas, listaHistorial, textoFecha, FORMAS_PAGO, mantenerBloqueo,
} from './bodega_comun.js';

const PATRON_MONTO = /^\d+(\.\d{1,2})?$/;
const MAX_MONTO = 99999999.99;

const errorMonto = (permiteCero) => (v) => {
  if (!PATRON_MONTO.test(v)) return 'Escriba un número con hasta 2 decimales (ej. 450.00).';
  const n = Number(v);
  if (!permiteCero && n <= 0) return 'El monto debe ser mayor a 0.';
  return n > MAX_MONTO ? 'No puede exceder 99,999,999.99.' : null;
};

const CAMPO_ERROR = (m) => {
  if (/monto/i.test(m)) return 'monto';
  if (/concepto/i.test(m)) return 'concepto';
  if (/motivo/i.test(m)) return 'motivo';
  return null;
};

const textoTipo = (t) => (t === 'Dano' ? 'Daño' : t === 'Faltante' ? 'Faltante' : t === 'Retraso' ? 'Retraso' : t || '—');

/** Texto claro para el saldo (positivo = se devuelve al cliente, negativo = el cliente debe). */
function textoSaldo(saldo) {
  const n = Number(saldo);
  if (n > 0) return `Devolver al cliente ${formatearMoneda(n)}`;
  if (n < 0) return `El cliente debe pagar ${formatearMoneda(Math.abs(n))}`;
  return 'Sin saldo: el depósito cubre justo los cargos';
}

/** Registrar el pago (devolución del saldo o cobro) de una reserva ya liquidada. */
async function registrarPago(idReserva, saldo) {
  return abrirFormulario({
    titulo: Number(saldo) > 0 ? 'Devolver saldo al cliente' : 'Cobrar saldo pendiente',
    aviso: textoSaldo(saldo),
    textoGuardar: 'Registrar pago',
    campos: [{ nombre: 'forma_pago', etiqueta: 'Forma de pago', tipo: 'select', requerido: true, opciones: FORMAS_PAGO.map((f) => ({ valor: f, texto: f })), valorInicial: 'Efectivo' }],
    valores: { forma_pago: 'Efectivo' },
    enviar: (d) => api.post(`liquidacion/${idReserva}/pago`, { forma_pago: d.forma_pago }),
  });
}

/** Resumen y acciones de liquidación de una reserva En curso. */
async function abrirResumen(reserva, sesion, onCambio) {
  const esAdmin = sesion.idRol === 1;
  const m = abrirModal(`Liquidación · Reserva #${reserva.id_reserva}`, { tamano: 'modal-xl' });
  const btnCerrar = crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar');
  const btnLiquidar = crear('button', { type: 'button', class: 'btn btn-success' }, [icono('bi-check2-circle', 'me-1'), 'Liquidar reserva']);
  m.pie.append(btnCerrar, btnLiquidar);
  let huboCambios = false;
  m.alCerrar(() => { if (huboCambios) onCambio(); });

  async function pintar() {
    m.cuerpo.replaceChildren(crear('div', { class: 'text-center py-4 text-secondary' }, [
      crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }), 'Cargando resumen…',
    ]));
    btnLiquidar.disabled = true;
    const r = await api.get(`liquidacion/reserva/${reserva.id_reserva}`);
    if (!r.ok) {
      const caja = crear('div');
      mostrarAlerta(caja, 'danger', r.mensaje);
      m.cuerpo.replaceChildren(caja);
      return;
    }
    const c = r.data;
    const incidentes = Array.isArray(c.incidentes) ? c.incidentes : [];
    const cargos = Array.isArray(c.cargos) ? c.cargos : [];
    const editable = !Number(c.liquidada) && c.estado === 'En curso';

    // --- Por qué no se puede liquidar ---
    let motivoBloqueo = null;
    if (Number(c.liquidada)) motivoBloqueo = 'La reserva ya está liquidada.';
    else if (c.estado !== 'En curso') motivoBloqueo = `La reserva está ${c.estado}; solo se liquidan las En curso.`;
    else if (Number(c.equipos_salidos) === 0) motivoBloqueo = 'Ningún equipo ha salido todavía.';
    else if (Number(c.equipos_pendientes_de_devolucion) > 0) motivoBloqueo = `Faltan ${c.equipos_pendientes_de_devolucion} equipo(s) por devolver.`;
    else if (Number(c.equipos_sin_salir) > 0 && !c.salida_incompleta_autorizada) motivoBloqueo = 'Hay equipos que nunca salieron y no hay autorización del Administrador.';
    else if (!c.puede_liquidar) motivoBloqueo = 'La reserva todavía no se puede liquidar.';

    const bloques = [encabezadoReserva(c)];

    bloques.push(crear('div', { class: 'row g-3 mb-3' }, [
      crear('div', { class: 'col-6 col-md-3' }, crear('div', { class: 'border rounded p-2 h-100' }, [crear('div', { class: 'text-secondary small' }, 'Depósito'), crear('div', { class: 'fs-5 fw-semibold' }, formatearMoneda(c.deposito_garantia))])),
      crear('div', { class: 'col-6 col-md-3' }, crear('div', { class: 'border rounded p-2 h-100' }, [crear('div', { class: 'text-secondary small' }, 'Total de cargos'), crear('div', { class: 'fs-5 fw-semibold' }, formatearMoneda(c.total_cargos))])),
      crear('div', { class: 'col-6 col-md-3' }, crear('div', { class: 'border rounded p-2 h-100' }, [crear('div', { class: 'text-secondary small' }, 'Saldo proyectado'), crear('div', { class: `fs-5 fw-semibold ${Number(c.saldo_proyectado) < 0 ? 'text-danger' : 'text-success'}` }, formatearMoneda(c.saldo_proyectado))])),
      crear('div', { class: 'col-6 col-md-3' }, crear('div', { class: 'border rounded p-2 h-100' }, [crear('div', { class: 'text-secondary small' }, 'Equipos devueltos'), crear('div', { class: 'fs-5 fw-semibold' }, `${c.equipos_devueltos} de ${c.equipos_salidos}`)])),
    ]));
    if (c.resultado_proyectado) bloques.push(crear('div', { class: 'alert alert-info py-2 small' }, c.resultado_proyectado));
    if (Number(c.saldo_cliente) > 0) bloques.push(crear('div', { class: 'alert alert-warning py-2 small' }, `El cliente ya tiene un saldo pendiente de ${formatearMoneda(c.saldo_cliente)}.`));
    if (motivoBloqueo) bloques.push(crear('div', { class: 'alert alert-warning py-2 small' }, [icono('bi-info-circle', 'me-2'), motivoBloqueo]));

    // --- Incidentes (daños, faltantes, retraso) ---
    const filasInc = incidentes.map((i) => {
      const sinCargo = i.id_cargo === null || i.id_cargo === undefined;
      const btn = crear('button', { type: 'button', class: 'btn btn-sm btn-outline-primary', disabled: !editable || !sinCargo, title: sinCargo ? 'Registrar cargo' : 'Ya tiene cargo' }, [icono('bi-cash-coin', 'me-1'), 'Registrar cargo']);
      btn.addEventListener('click', async () => {
        const tope = Number(i.costo_adquisicion);
        const ok = await abrirFormulario({
          titulo: `Cargo por ${textoTipo(i.tipo).toLowerCase()} · ${i.codigo}`,
          aviso: `El cargo no puede superar el costo de adquisición del equipo (${formatearMoneda(tope)}).`,
          textoGuardar: 'Registrar cargo',
          campos: [
            { nombre: 'concepto', etiqueta: 'Concepto', tipo: 'texto', requerido: true, max: 100, valorInicial: `${textoTipo(i.tipo)} ${i.codigo}` },
            {
              nombre: 'monto', etiqueta: 'Monto (L)', tipo: 'numero', requerido: true, max: 11,
              validar: (v) => errorMonto(false)(v) || (Number(v) > tope ? `No puede superar ${formatearMoneda(tope)} (costo del equipo).` : null),
            },
          ],
          valores: { concepto: `${textoTipo(i.tipo)} ${i.codigo}` },
          campoDeError: CAMPO_ERROR,
          enviar: (d) => api.post('liquidacion/cargo', { id_reserva: c.id_reserva, id_incidente: i.id_incidente, concepto: d.concepto.trim(), monto: Number(d.monto) }),
        });
        if (ok) { huboCambios = true; toast('Cargo registrado.'); pintar(); }
      });
      return crear('tr', {}, [
        crear('td', {}, insignia(textoTipo(i.tipo), i.tipo === 'Dano' ? 'danger' : 'warning')),
        crear('td', {}, crear('span', {}, [crear('span', { class: 'fw-semibold' }, i.codigo), ` · ${i.equipo}`])),
        crear('td', { class: 'd-none d-md-table-cell' }, i.descripcion || (Number(i.dias_retraso) ? `${i.dias_retraso} día(s) de retraso` : '—')),
        crear('td', {}, sinCargo ? insignia('Sin cargo', 'secondary') : formatearMoneda(i.monto_cargo)),
        crear('td', { class: 'text-end' }, btn),
      ]);
    });
    bloques.push(crear('h3', { class: 'h6 fw-semibold mt-3' }, `Incidentes (${incidentes.length})`));
    bloques.push(incidentes.length === 0
      ? crear('p', { class: 'text-secondary small' }, 'No hay incidentes: no hay cargos por registrar.')
      : crear('div', { class: 'table-responsive' }, crear('table', { class: 'table align-middle av-tabla' }, [
        crear('thead', {}, crear('tr', {}, ['Tipo', 'Equipo', 'Detalle', 'Cargo', ''].map((t, i) => crear('th', { scope: 'col', class: i === 2 ? 'd-none d-md-table-cell' : '' }, t)))),
        crear('tbody', {}, filasInc),
      ])));

    // --- Cargos registrados (el Administrador puede ajustarlos) ---
    const filasCargos = cargos.map((g) => {
      const btn = crear('button', { type: 'button', class: 'btn btn-sm btn-outline-secondary', disabled: !editable }, [icono('bi-pencil', 'me-1'), 'Ajustar']);
      btn.addEventListener('click', async () => {
        const ok = await abrirFormulario({
          titulo: `Ajustar cargo · ${g.concepto}`,
          aviso: `Monto actual: ${formatearMoneda(g.monto)}. El ajuste queda en la bitácora con su motivo.`,
          textoGuardar: 'Ajustar cargo',
          campos: [
            { nombre: 'monto', etiqueta: 'Nuevo monto (L)', tipo: 'numero', requerido: true, max: 11, validar: errorMonto(true), ayuda: 'Puede ser 0 para anular el cargo.' },
            { nombre: 'motivo', etiqueta: 'Motivo del ajuste', tipo: 'texto', requerido: true, max: 200 },
          ],
          valores: { monto: String(g.monto ?? '') },
          campoDeError: CAMPO_ERROR,
          enviar: (d) => api.patch(`liquidacion/cargo/${g.id_cargo}`, { monto: Number(d.monto), motivo: d.motivo.trim() }),
        });
        if (ok) { huboCambios = true; toast('Cargo ajustado.'); pintar(); }
      });
      return crear('tr', {}, [
        crear('td', {}, g.concepto),
        crear('td', { class: 'd-none d-md-table-cell' }, textoTipo(g.tipo_incidente)),
        crear('td', {}, formatearMoneda(g.monto)),
        crear('td', { class: 'text-end' }, esAdmin ? btn : crear('span', { class: 'small text-secondary' }, 'Solo Admin')),
      ]);
    });
    bloques.push(crear('h3', { class: 'h6 fw-semibold mt-3' }, `Cargos registrados (${cargos.length})`));
    bloques.push(cargos.length === 0
      ? crear('p', { class: 'text-secondary small' }, 'Aún no hay cargos.')
      : crear('div', { class: 'table-responsive' }, crear('table', { class: 'table align-middle av-tabla' }, [
        crear('thead', {}, crear('tr', {}, ['Concepto', 'Tipo', 'Monto', ''].map((t, i) => crear('th', { scope: 'col', class: i === 1 ? 'd-none d-md-table-cell' : '' }, t)))),
        crear('tbody', {}, filasCargos),
      ])));

    m.cuerpo.replaceChildren(...bloques);
    btnLiquidar.disabled = !!motivoBloqueo;
    btnLiquidar.title = motivoBloqueo || 'Liquidar y finalizar la reserva';
  }

  btnLiquidar.addEventListener('click', async () => {
    const si = await confirmar('Liquidar la reserva', 'Se calcula el saldo con el depósito y la reserva pasa a Finalizada. No se puede deshacer.', { textoOk: 'Liquidar' });
    mantenerBloqueo();
    if (!si) return;
    setCargando(btnLiquidar, true, 'Liquidando…');
    const r = await api.post('liquidacion', { id_reserva: reserva.id_reserva });
    setCargando(btnLiquidar, false);
    if (!r.ok) { toast(r.mensaje, 'danger'); return; }
    huboCambios = true;
    toast(r.mensaje);
    await mostrarResultado(r.data);
  });

  /** Resultado de la liquidación + botón para registrar el pago si hay saldo. */
  async function mostrarResultado(d) {
    btnLiquidar.hidden = true;
    const saldo = Number(d.saldo);
    const zonaPago = crear('div', { class: 'mt-3' });
    const partes = [
      crear('div', { class: 'alert alert-success' }, [crear('div', { class: 'fw-semibold' }, 'Reserva liquidada y finalizada.'), crear('div', { class: 'small' }, d.resultado || '')]),
      crear('div', { class: 'row g-3 mb-3' }, [dato('Depósito', formatearMoneda(d.deposito)), dato('Total de cargos', formatearMoneda(d.total_cargos)), dato('Saldo', formatearMoneda(d.saldo), saldo < 0 ? 'text-danger' : 'text-success'), dato('Liquidó', d.liquidado_por)]),
      zonaPago,
    ];
    m.cuerpo.replaceChildren(...partes);
    if (saldo === 0) { zonaPago.append(crear('p', { class: 'small text-secondary mb-0' }, 'No hay saldo por devolver ni por cobrar.')); return; }
    const btn = crear('button', { type: 'button', class: 'btn btn-primary' }, [icono('bi-cash-stack', 'me-1'), saldo > 0 ? `Devolver ${formatearMoneda(saldo)} al cliente` : `Cobrar ${formatearMoneda(Math.abs(saldo))} al cliente`]);
    btn.addEventListener('click', async () => {
      const ok = await registrarPago(d.id_reserva, d.saldo);
      mantenerBloqueo();
      if (ok) { toast('Pago registrado.'); btn.disabled = true; zonaPago.append(crear('p', { class: 'small text-success mt-2 mb-0' }, 'Pago registrado.')); }
    });
    zonaPago.append(btn);
  }

  await pintar();
}

/** Detalle de una liquidación ya hecha (con cargos y pagos) y opción de registrar el pago pendiente. */
async function abrirDetalleLiquidacion(fila, onCambio) {
  const m = abrirModal(`Liquidación de la reserva #${fila.id_reserva}`, { tamano: 'modal-lg' });
  m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));
  let huboCambios = false;
  m.alCerrar(() => { if (huboCambios) onCambio(); });

  async function pintar() {
    const r = await api.get(`liquidacion/${fila.id_liquidacion}`);
    if (!r.ok) {
      const caja = crear('div');
      mostrarAlerta(caja, 'danger', r.mensaje);
      m.cuerpo.replaceChildren(caja);
      return;
    }
    const d = r.data;
    const cargos = Array.isArray(d.cargos) ? d.cargos : [];
    const pagos = Array.isArray(d.pagos) ? d.pagos : [];
    const saldo = Number(d.saldo);
    const pagado = pagos.some((p) => p.tipo === 'Cargo' || p.tipo === 'Liquidacion');
    const bloques = [
      crear('div', { class: 'row g-3 mb-3' }, [dato('Cliente', d.cliente), dato('Fecha', textoFecha(d)), dato('Depósito', formatearMoneda(d.deposito)), dato('Total de cargos', formatearMoneda(d.total_cargos)), dato('Saldo', formatearMoneda(d.saldo), saldo < 0 ? 'text-danger' : 'text-success'), dato('Liquidó', d.liquidado_por)]),
      crear('div', { class: 'small mb-3' }, textoSaldo(saldo)),
      crear('h3', { class: 'h6 fw-semibold' }, `Cargos (${cargos.length})`),
      cargos.length === 0 ? crear('p', { class: 'text-secondary small' }, 'Sin cargos.') : crear('ul', { class: 'small' }, cargos.map((g) => crear('li', {}, `${g.concepto}: ${formatearMoneda(g.monto)}`))),
      crear('h3', { class: 'h6 fw-semibold' }, `Pagos (${pagos.length})`),
      pagos.length === 0 ? crear('p', { class: 'text-secondary small' }, 'Sin pagos registrados.') : crear('ul', { class: 'small' }, pagos.map((p) => crear('li', {}, `${p.tipo === 'Cargo' ? 'Cobro al cliente' : p.tipo === 'Liquidacion' ? 'Devolución al cliente' : p.tipo}: ${formatearMoneda(p.monto)} · ${p.forma_pago}`))),
    ];
    if (saldo !== 0 && !pagado) {
      const btn = crear('button', { type: 'button', class: 'btn btn-primary' }, [icono('bi-cash-stack', 'me-1'), saldo > 0 ? 'Registrar devolución del saldo' : 'Registrar cobro del saldo']);
      btn.addEventListener('click', async () => {
        const ok = await registrarPago(d.id_reserva, d.saldo);
        mantenerBloqueo();
        if (ok) { huboCambios = true; toast('Pago registrado.'); pintar(); }
      });
      bloques.push(btn);
    }
    m.cuerpo.replaceChildren(...bloques);
  }
  await pintar();
}

export function montarLiquidacion(contenedor, sesion) {
  const zonaLista = crear('div');
  const zonaHistorial = crear('div', { hidden: true });
  const btnLista = crear('button', { type: 'button', class: 'nav-link active' }, 'Por liquidar');
  const btnHist = crear('button', { type: 'button', class: 'nav-link' }, 'Liquidaciones hechas');
  contenedor.replaceChildren(
    crear('p', { class: 'text-secondary' }, 'Reservas En curso. Cuando todo regresó, registre los cargos por daños o retraso y liquide el depósito.'),
    crear('ul', { class: 'nav nav-pills mb-3 gap-1' }, [crear('li', { class: 'nav-item' }, btnLista), crear('li', { class: 'nav-item' }, btnHist)]),
    zonaLista, zonaHistorial
  );
  let ctl = null; let hist = null; let histListo = false;
  ctl = listaReservas(zonaLista, sesion, {
    estados: ['En curso'],
    plural: 'reservas por liquidar',
    accion: {
      icono: 'bi-calculator',
      titulo: 'Ver y liquidar',
      ejecutar: (fila) => abrirResumen(fila, sesion, () => { ctl?.recargar(); hist?.recargar(); }),
    },
  });
  const mostrar = (verHist) => {
    zonaLista.hidden = verHist; zonaHistorial.hidden = !verHist;
    btnLista.classList.toggle('active', !verHist); btnHist.classList.toggle('active', verHist);
    if (verHist && !histListo) {
      histListo = true;
      hist = listaHistorial(zonaHistorial, sesion, {
        plural: 'liquidaciones',
        ruta: 'liquidacion',
        idCampo: 'id_liquidacion',
        placeholderBuscar: 'Buscar por cliente o reserva…',
        transformar: (f) => f.map((x) => ({ ...x, reserva: String(x.id_reserva) })),
        columnas: [
          { campo: 'fecha_hora', titulo: 'Fecha', render: textoFecha },
          { campo: 'id_reserva', titulo: 'Reserva', render: (f) => `#${f.id_reserva}` },
          { campo: 'cliente', titulo: 'Cliente' },
          { campo: 'total_cargos', titulo: 'Cargos', ocultarMovil: true, render: (f) => formatearMoneda(f.total_cargos) },
          { campo: 'saldo', titulo: 'Saldo', render: (f) => crear('span', { class: Number(f.saldo) < 0 ? 'text-danger fw-semibold' : 'fw-semibold' }, formatearMoneda(f.saldo)) },
        ],
        buscar: ['cliente', 'reserva'],
        accionesFila: [{ icono: 'bi-eye', titulo: 'Ver detalle y pagos', ejecutar: (f) => abrirDetalleLiquidacion(f, () => hist?.recargar()) }],
      });
    } else if (verHist && hist) hist.recargar();
  };
  btnLista.addEventListener('click', () => mostrar(false));
  btnHist.addEventListener('click', () => mostrar(true));
}
