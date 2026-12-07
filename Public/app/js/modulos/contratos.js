// modulos/contratos.js — CU-10 Consultar e imprimir contratos (pestaña dentro de Reservas).
// Consultar (GET contrato, GET contrato/{id}): Administrador (1), Ventas (2) y Bodega (3).
// Imprimir (POST contrato/{id}/imprimir): Administrador (1) y Ventas (2).

import { api } from '../api.js';
import { iniciarCrud } from '../crud.js';
import {
  crear, insignia, abrirModal, mostrarAlerta, formatearMoneda, formatearFechaHora, toast, setCargando,
} from '../ui.js';

const TONO_ESTADO = {
  Confirmada: 'primary',
  'En curso': 'success',
  Finalizada: 'secondary',
  Cancelada: 'danger',
  Pendiente: 'warning',
};

const esVigente = (f) => Number(f.vigente) === 1 || f.vigente === true;
const puedeImprimirse = (f) => esVigente(f) && ['Confirmada', 'En curso'].includes(f.estado_reserva);

function datoCampo(etiqueta, valor) {
  return crear('div', { class: 'col-sm-6 col-md-4' }, [
    crear('div', { class: 'text-secondary small' }, etiqueta),
    crear('div', { class: 'fw-medium' }, valor instanceof Node ? valor : String(valor || '—')),
  ]);
}

function construirHojaContrato(datos, selloImpresion = null) {
  const c = datos.contrato || {};
  const cli = datos.cliente || {};
  const res = datos.reserva || {};
  const equipos = Array.isArray(datos.equipos) ? datos.equipos : [];
  const pagos = Array.isArray(datos.pagos) ? datos.pagos : [];
  const condiciones = Array.isArray(datos.condiciones) ? datos.condiciones : [];

  const selloTexto = selloImpresion
    ? `${selloImpresion.leyenda} · Impresión #${selloImpresion.numero_impresion}`
    : (c.vigente ? 'VISTA PREVIA (SIN IMPRIMIR)' : `VERSIÓN REEMPLAZADA (V${c.version})`);

  const selloClase = selloImpresion
    ? (selloImpresion.es_copia ? 'av-contrato-sello-copia' : 'av-contrato-sello-original')
    : 'av-contrato-sello-consulta';

  const tablaEquipos = equipos.length === 0
    ? crear('p', { class: 'text-secondary small' }, 'Sin equipos detallados.')
    : crear('div', { class: 'table-responsive mb-3' }, crear('table', { class: 'table table-sm align-middle av-tabla mb-0' }, [
        crear('thead', {}, crear('tr', {}, [
          crear('th', { scope: 'col' }, 'Código'),
          crear('th', { scope: 'col' }, 'Equipo'),
          crear('th', { scope: 'col', class: 'text-end' }, 'Tarifa/día'),
          crear('th', { scope: 'col', class: 'text-end' }, 'Días'),
          crear('th', { scope: 'col', class: 'text-end' }, 'Subtotal'),
        ])),
        crear('tbody', {}, equipos.map((e) => crear('tr', {}, [
          crear('td', { class: 'fw-medium' }, e.codigo || '—'),
          crear('td', {}, e.equipo || e.nombre || '—'),
          crear('td', { class: 'text-end' }, formatearMoneda(e.tarifa_dia)),
          crear('td', { class: 'text-end' }, String(e.dias ?? res.dias ?? '—')),
          crear('td', { class: 'text-end fw-semibold' }, formatearMoneda(e.subtotal)),
        ]))),
      ]));

  const tablaPagos = pagos.length === 0
    ? crear('p', { class: 'text-secondary small' }, 'Sin pagos registrados.')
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

  return crear('div', { class: 'av-contrato-hoja av-zona-imprimible' }, [
    crear('div', { class: 'd-flex flex-wrap justify-content-between align-items-start gap-2 border-bottom pb-3 mb-3' }, [
      crear('div', {}, [
        crear('div', { class: 'text-secondary small text-uppercase fw-semibold' }, 'AudioVisual Pro · Contrato de Alquiler'),
        crear('h3', { class: 'h4 fw-bold mb-1' }, `${c.numero || 'Contrato'} (Versión ${c.version ?? 1})`),
        crear('div', { class: 'text-secondary small' }, `Emitido: ${formatearFechaHora(c.fecha_emision)} · Reserva #${res.id_reserva ?? '—'}`),
      ]),
      crear('span', { class: `av-contrato-sello ${selloClase}` }, selloTexto),
    ]),

    crear('h4', { class: 'h6 fw-semibold mb-2' }, 'Datos del arrendatario (Cliente)'),
    crear('div', { class: 'row g-2 mb-3' }, [
      datoCampo('Nombre / Razón social', cli.nombre),
      datoCampo('Tipo', cli.tipo),
      datoCampo('Identificación', cli.identificacion),
      datoCampo('Teléfono', cli.telefono),
      datoCampo('Correo', cli.correo),
      datoCampo('Dirección', cli.direccion),
    ]),

    crear('h4', { class: 'h6 fw-semibold mb-2' }, 'Resumen del alquiler'),
    crear('div', { class: 'av-res-resumen row g-2 mb-3' }, [
      datoCampo('Estado reserva', res.estado),
      datoCampo('Fecha inicio', String(res.fecha_inicio || '—').slice(0, 10)),
      datoCampo('Fecha fin', String(res.fecha_fin || '—').slice(0, 10)),
      datoCampo('Total alquiler', formatearMoneda(res.total)),
      datoCampo('Anticipo pagado', formatearMoneda(res.anticipo)),
      datoCampo('Saldo por pagar', formatearMoneda(res.saldo_por_pagar)),
      datoCampo('Depósito de garantía', formatearMoneda(res.deposito_garantia)),
    ]),

    crear('h4', { class: 'h6 fw-semibold mb-2' }, 'Equipos incluidos'),
    tablaEquipos,

    crear('h4', { class: 'h6 fw-semibold mb-2' }, 'Pagos registrados'),
    tablaPagos,

    crear('h4', { class: 'h6 fw-semibold mb-2' }, 'Cláusulas y condiciones'),
    condiciones.length === 0
      ? crear('p', { class: 'text-secondary small mb-0' }, 'Sin cláusulas registradas.')
      : crear('ol', { class: 'small ps-3 mb-0 av-contrato-condiciones' }, condiciones.map((txt) => crear('li', {}, txt))),
  ]);
}

export async function abrirVisorContrato(idContrato, { imprimirAlAbrir = false, puedeImprimir = false, alImprimir = null } = {}) {
  const m = abrirModal('Documento de contrato', { tamano: 'modal-xl' });
  const btnCerrar = crear('button', { type: 'button', class: 'btn btn-outline-secondary av-no-imprimir', 'data-bs-dismiss': 'modal' }, 'Cerrar');
  m.pie.append(btnCerrar);

  m.cuerpo.append(crear('div', { class: 'text-center py-4 text-secondary' }, [
    crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }),
    imprimirAlAbrir ? 'Registrando impresión oficial…' : 'Cargando contrato…',
  ]));

  const r = imprimirAlAbrir
    ? await api.post(`contrato/${idContrato}/imprimir`, {})
    : await api.get(`contrato/${idContrato}`);

  if (!r.ok) {
    const caja = crear('div');
    mostrarAlerta(caja, 'danger', r.mensaje);
    m.cuerpo.replaceChildren(caja);
    return;
  }

  const datos = r.data || {};
  const sello = datos.impresion || null;
  if (imprimirAlAbrir) {
    toast(r.mensaje, 'success');
    if (typeof alImprimir === 'function') alImprimir();
  }

  m.cuerpo.replaceChildren(construirHojaContrato(datos, sello));

  if (sello) {
    const btnNavegador = crear('button', {
      type: 'button',
      class: 'btn btn-primary av-no-imprimir',
      onClick: () => window.print(),
    }, [crear('i', { class: 'bi bi-printer me-1', 'aria-hidden': 'true' }), 'Imprimir ahora']);
    m.pie.prepend(btnNavegador);
  } else if (puedeImprimir && datos.contrato?.vigente && ['Confirmada', 'En curso'].includes(datos.reserva?.estado)) {
    const btnEmitir = crear('button', {
      type: 'button',
      class: 'btn btn-primary av-no-imprimir',
      onClick: async () => {
        setCargando(btnEmitir, true, 'Generando…');
        const imp = await api.post(`contrato/${idContrato}/imprimir`, {});
        setCargando(btnEmitir, false);
        if (!imp.ok) {
          toast(imp.mensaje, 'danger');
          return;
        }
        toast(imp.mensaje, 'success');
        if (typeof alImprimir === 'function') alImprimir();
        m.cuerpo.replaceChildren(construirHojaContrato(imp.data, imp.data?.impresion));
        btnEmitir.replaceWith(crear('button', {
          type: 'button',
          class: 'btn btn-primary av-no-imprimir',
          onClick: () => window.print(),
        }, [crear('i', { class: 'bi bi-printer me-1', 'aria-hidden': 'true' }), 'Imprimir ahora']));
      },
    }, [crear('i', { class: 'bi bi-printer me-1', 'aria-hidden': 'true' }), 'Emitir ORIGINAL / COPIA']);
    m.pie.prepend(btnEmitir);
  }
}

export function montarContratos(contenedor, sesion) {
  const puedeImprimir = [1, 2].includes(sesion.idRol);
  let apiCrud = null;

  apiCrud = iniciarCrud(contenedor, {
    sinTitulo: true,
    singular: 'contrato',
    plural: 'contratos',
    ruta: 'contrato',
    idCampo: 'id_contrato',
    placeholderBuscar: 'Buscar por número de contrato, cliente o estado…',

    transformar: (filas) => filas.map((f) => ({
      ...f,
      vigencia_filtro: esVigente(f) ? 'vigente' : 'reemplazada',
    })),

    columnas: [
      {
        campo: 'numero',
        titulo: 'Contrato',
        render: (f) => crear('div', {}, [
          crear('div', { class: 'fw-semibold' }, f.numero || `Contrato #${f.id_contrato}`),
          crear('div', { class: 'text-secondary small' }, `Reserva #${f.id_reserva} · v${f.version ?? 1}`),
        ]),
      },
      { campo: 'cliente', titulo: 'Cliente', render: (f) => f.cliente || '—' },
      {
        campo: 'estado_reserva',
        titulo: 'Reserva',
        ocultarMovil: true,
        render: (f) => insignia(f.estado_reserva || '—', TONO_ESTADO[f.estado_reserva] || 'secondary'),
      },
      {
        campo: 'vigente',
        titulo: 'Versión',
        render: (f) => (esVigente(f)
          ? insignia('Vigente', 'success')
          : insignia(`Reemplazada (v${f.version_vigente ?? '?'})`, 'secondary')),
      },
           {
        campo: 'impresiones',
        titulo: 'Impresiones',
        ocultarMovil: true,
        render: (f) => {
          const n = Number(f.impresiones ?? f.total_impresiones ?? 0);
          return n > 0 ? `${n} (${n === 1 ? 'ORIGINAL' : 'ORIGINAL + COPIAS'})` : 'Sin imprimir';
        },
      },
    ],

    buscar: ['numero', 'cliente', 'estado_reserva', 'id_reserva'],
    filtros: [
      {
        campo: 'vigencia_filtro',
        etiqueta: 'Versión',
        opciones: [
          { valor: 'vigente', texto: 'Solo vigentes' },
          { valor: 'reemplazada', texto: 'Reemplazadas' },
        ],
      },
      {
        campo: 'estado_reserva',
        etiqueta: 'Estado reserva',
        opciones: ['Confirmada', 'En curso', 'Finalizada', 'Cancelada'].map((e) => ({ valor: e, texto: e })),
      },
    ],

    acciones: { crear: false, editar: false },

    accionesFila: [
      {
        icono: 'bi-eye',
        titulo: 'Ver contrato (sin marcar impresión)',
        ejecutar: (f) => abrirVisorContrato(f.id_contrato, {
          imprimirAlAbrir: false,
          puedeImprimir,
          alImprimir: () => apiCrud?.recargar(),
        }),
      },
      {
        icono: 'bi-printer',
        titulo: 'Imprimir contrato (ORIGINAL / COPIA)',
        tono: 'primary',
        visible: () => puedeImprimir,
        deshabilitado: (f) => !puedeImprimirse(f),
        ejecutar: (f) => abrirVisorContrato(f.id_contrato, {
          imprimirAlAbrir: true,
          puedeImprimir,
          alImprimir: () => apiCrud?.recargar(),
        }),
      },
    ],
  }, sesion);
}

