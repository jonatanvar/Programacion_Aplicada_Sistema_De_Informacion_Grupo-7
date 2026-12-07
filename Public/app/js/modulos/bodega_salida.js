// modulos/bodega_salida.js — CU-13 Registrar salida de equipos (pestaña "Salida" de Bodega).
//
// Contrato (SalidaController):
//   GET salida/reserva/{id}  → contrato con equipos, equipos_no_disponibles, salida_incompleta_autorizada
//   POST salida              → { id_reserva, codigo, condicion, accesorios, observaciones, fotos[], firma_cliente:true }
//   POST salida/autorizar/{id} (solo Administrador) → { motivo }  (RN-06: salida incompleta)
//   GET salida / GET salida/{id} → historial y detalle (con fotos)

import { api } from '../api.js';
import { abrirFormulario } from '../crud.js';
import {
  crear, insignia, abrirModal, mostrarAlerta, toast,
} from '../ui.js';
import {
  icono, encabezadoReserva, insigniaEstadoEquipo, listaReservas, listaHistorial, formularioEquipo, textoFecha, equipoTexto,
} from './bodega_comun.js';

/** Contrato de salida de una reserva (modal grande). onCambio() refresca la lista de atrás. */
async function abrirContrato(reserva, sesion, onCambio) {
  const esAdmin = sesion.idRol === 1;
  const m = abrirModal(`Salida · Reserva #${reserva.id_reserva}`, { tamano: 'modal-xl' });
  m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));
  let huboCambios = false;
  m.alCerrar(() => { if (huboCambios) onCambio(); });

  async function pintar() {
    m.cuerpo.replaceChildren(crear('div', { class: 'text-center py-4 text-secondary' }, [
      crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }), 'Cargando contrato…',
    ]));
    const r = await api.get(`salida/reserva/${reserva.id_reserva}`);
    if (!r.ok) {
      const caja = crear('div');
      mostrarAlerta(caja, 'danger', r.mensaje);
      m.cuerpo.replaceChildren(caja);
      return;
    }
    const c = r.data;
    const equipos = Array.isArray(c.equipos) ? c.equipos : [];
    const noDisp = Array.isArray(c.equipos_no_disponibles) ? c.equipos_no_disponibles : [];
    const pendientes = equipos.filter((e) => Number(e.salida_registrada) === 0);

    const puedeSalir = c.estado === 'Confirmada' || c.estado === 'En curso';
    const bloques = [encabezadoReserva(c)];

    // --- RN-06: equipos no disponibles ---
    if (noDisp.length > 0) {
      const aviso = crear('div', { class: 'alert alert-warning mb-3' }, [
        crear('div', { class: 'fw-semibold mb-1' }, [icono('bi-exclamation-triangle', 'me-2'), 'Hay equipos que no pueden salir']),
        crear('div', { class: 'small mb-2' }, `No disponibles: ${noDisp.join(', ')}. La reserva solo puede salir incompleta con autorización del Administrador.`),
      ]);
      if (c.salida_incompleta_autorizada) {
        aviso.append(crear('div', {}, insignia('Salida incompleta autorizada', 'success')));
      } else if (esAdmin) {
        const btn = crear('button', { type: 'button', class: 'btn btn-sm btn-warning' }, [icono('bi-shield-check', 'me-1'), 'Autorizar salida incompleta']);
        btn.addEventListener('click', async () => {
          const ok = await abrirFormulario({
            titulo: 'Autorizar salida incompleta',
            aviso: 'Queda registrado en la bitácora con su usuario y el motivo.',
            textoGuardar: 'Autorizar',
            campos: [{ nombre: 'motivo', etiqueta: 'Motivo', tipo: 'texto', requerido: true, max: 200, ayuda: 'Máx. 200 caracteres.' }],
            enviar: (d) => api.post(`salida/autorizar/${reserva.id_reserva}`, { motivo: d.motivo.trim() }),
          });
          if (ok) { huboCambios = true; toast('Salida incompleta autorizada.'); pintar(); }
        });
        aviso.append(btn);
      } else {
        aviso.append(crear('div', { class: 'small fw-medium' }, 'Pida al Administrador que autorice la salida incompleta.'));
      }
      bloques.push(aviso);
    }

    // --- Buscar equipo por código (lector de barras o escrito) ---
    const entrada = crear('input', { type: 'text', class: 'form-control', placeholder: 'Escanee o escriba el código del equipo', maxlength: 20, 'aria-label': 'Código del equipo' });
    const btnBuscar = crear('button', { type: 'submit', class: 'btn btn-outline-primary' }, [icono('bi-upc-scan', 'me-1'), 'Registrar']);
    const formBuscar = crear('form', { class: 'input-group mb-3', novalidate: true }, [entrada, btnBuscar]);
    const msgBuscar = crear('div', { class: 'mb-3' });

    async function registrar(equipo) {
      const resp = await formularioEquipo({
        tipo: 'salida', reserva: c, equipo,
        enviar: (cuerpo) => api.post('salida', cuerpo),
      });
      if (resp) {
        huboCambios = true;
        toast(resp.mensaje);
        pintar();
      }
    }

    formBuscar.addEventListener('submit', (ev) => {
      ev.preventDefault();
      const cod = entrada.value.trim().toLowerCase();
      if (!cod) return;
      const e = equipos.find((x) => String(x.codigo).toLowerCase() === cod);
      if (!e) { mostrarAlerta(msgBuscar, 'danger', `El código ${entrada.value.trim()} no pertenece a esta reserva.`); return; }
      if (Number(e.salida_registrada) > 0) { mostrarAlerta(msgBuscar, 'info', `${e.codigo} ya tiene su salida registrada.`); return; }
      msgBuscar.replaceChildren();
      entrada.value = '';
      registrar(e);
    });

    if (pendientes.length > 0 && puedeSalir) bloques.push(formBuscar, msgBuscar);
    else if (!puedeSalir) bloques.push(crear('div', { class: 'alert alert-info mb-3' }, `La reserva está ${c.estado}. Solo las reservas Confirmadas o En curso (con equipos pendientes) registran salida.`));

    // --- Tabla de equipos ---
    const tbody = crear('tbody');
    for (const e of equipos) {
      const salio = Number(e.salida_registrada) > 0;
      const bloqueo = e.estado_equipo !== 'Disponible' && !salio;
      const btn = crear('button', { type: 'button', class: 'btn btn-sm btn-primary', disabled: salio || !puedeSalir || bloqueo, title: bloqueo ? `Equipo ${e.estado_equipo}: no puede salir` : 'Registrar salida' }, [icono('bi-box-arrow-right', 'me-1'), 'Salida']);
      btn.addEventListener('click', () => registrar(e));
      tbody.append(crear('tr', {}, [
        crear('td', {}, crear('span', { class: 'fw-semibold' }, e.codigo)),
        crear('td', {}, e.nombre),
        crear('td', { class: 'd-none d-md-table-cell' }, insigniaEstadoEquipo(e.estado_equipo)),
        crear('td', {}, salio ? insignia('Salió', 'success') : insignia('Pendiente', 'secondary')),
        crear('td', { class: 'text-end' }, btn),
      ]));
    }
    bloques.push(
      crear('h3', { class: 'h6 fw-semibold' }, `Equipos del contrato (${equipos.length}) · pendientes de salida: ${pendientes.length}`),
      crear('div', { class: 'table-responsive' }, crear('table', { class: 'table align-middle av-tabla' }, [
        crear('thead', {}, crear('tr', {}, ['Código', 'Equipo', 'Estado', 'Salida', ''].map((t, i) => crear('th', { scope: 'col', class: i === 2 ? 'd-none d-md-table-cell' : '' }, t)))),
        tbody,
      ]))
    );
    m.cuerpo.replaceChildren(...bloques);
  }

  await pintar();
}

/** Detalle de una salida registrada (con las fotos guardadas). */
async function abrirDetalleSalida(fila) {
  const m = abrirModal(`Salida de ${fila.codigo}`, { tamano: 'modal-lg' });
  m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));
  const r = await api.get(`salida/${fila.id_lista}`);
  if (!r.ok) {
    const caja = crear('div');
    mostrarAlerta(caja, 'danger', r.mensaje);
    m.cuerpo.replaceChildren(caja);
    return;
  }
  const d = r.data;
  const fila2 = (t, v) => crear('div', { class: 'col-sm-6' }, [
    crear('div', { class: 'text-secondary small' }, t),
    crear('div', { class: 'fw-medium' }, String(v || '—')),
  ]);
  const fotos = Array.isArray(d.fotos) ? d.fotos : [];
  m.cuerpo.replaceChildren(
    crear('div', { class: 'row g-3 mb-3' }, [
      fila2('Reserva', `#${d.id_reserva}`), fila2('Equipo', equipoTexto(d)),
      fila2('Responsable', d.responsable), fila2('Fecha y hora', textoFecha(d)),
      fila2('Condición', d.condicion), fila2('Accesorios', d.accesorios),
      fila2('Observaciones', d.observaciones),
    ]),
    crear('h3', { class: 'h6 fw-semibold' }, `Fotos registradas (${fotos.length})`),
    fotos.length === 0
      ? crear('p', { class: 'text-secondary small mb-0' }, 'Sin fotos.')
      : crear('ul', { class: 'small mb-0' }, fotos.map((f) => crear('li', {}, f.ruta)))
  );
}

export function montarSalida(contenedor, sesion) {
  const zonaLista = crear('div');
  const zonaHistorial = crear('div', { hidden: true });
  const btnLista = crear('button', { type: 'button', class: 'nav-link active' }, 'Por registrar');
  const btnHist = crear('button', { type: 'button', class: 'nav-link' }, 'Historial de salidas');
  contenedor.replaceChildren(
    crear('p', { class: 'text-secondary' }, 'Reservas Confirmadas (o En curso con equipos pendientes). Elija una, revise el contrato y registre cada equipo.'),
    crear('ul', { class: 'nav nav-pills mb-3 gap-1' }, [crear('li', { class: 'nav-item' }, btnLista), crear('li', { class: 'nav-item' }, btnHist)]),
    zonaLista, zonaHistorial
  );

  let ctl = null;
  ctl = listaReservas(zonaLista, sesion, {
    estados: ['Confirmada', 'En curso'],
    plural: 'reservas por entregar',
    accion: {
      icono: 'bi-box-arrow-right',
      titulo: 'Registrar salida',
      ejecutar: (fila) => abrirContrato(fila, sesion, () => { ctl?.recargar(); hist?.recargar(); }),
    },
  });
  let hist = null;
  let histListo = false;
  const mostrar = (verHist) => {
    zonaLista.hidden = verHist; zonaHistorial.hidden = !verHist;
    btnLista.classList.toggle('active', !verHist); btnHist.classList.toggle('active', verHist);
    if (verHist && !histListo) {
      histListo = true;
      hist = listaHistorial(zonaHistorial, sesion, {
        plural: 'salidas',
        ruta: 'salida',
        idCampo: 'id_lista',
        placeholderBuscar: 'Buscar por código, equipo o reserva…',
        transformar: (f) => f.map((x) => ({ ...x, reserva: String(x.id_reserva) })),
        columnas: [
          { campo: 'fecha_hora', titulo: 'Fecha', render: textoFecha },
          { campo: 'id_reserva', titulo: 'Reserva', render: (f) => `#${f.id_reserva}` },
          { campo: 'codigo', titulo: 'Equipo', render: (f) => crear('span', {}, [crear('span', { class: 'fw-semibold' }, f.codigo), ` · ${f.equipo}`]) },
          { campo: 'condicion', titulo: 'Condición', ocultarMovil: true },
          { campo: 'responsable', titulo: 'Responsable', ocultarMovil: true },
          { campo: 'total_fotos', titulo: 'Fotos', ocultarMovil: true },
        ],
        buscar: ['codigo', 'equipo', 'reserva'],
        accionesFila: [{ icono: 'bi-eye', titulo: 'Ver detalle', ejecutar: (f) => abrirDetalleSalida(f) }],
      });
    } else if (verHist && hist) hist.recargar();
  };
  btnLista.addEventListener('click', () => mostrar(false));
  btnHist.addEventListener('click', () => mostrar(true));
}
