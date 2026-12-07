// modulos/tecnicos.js — CU-18 Gestionar técnicos y CU-19 Asignar técnicos a eventos (solo Administrador).
// Pantalla con dos pestañas:
//   1) Técnicos: lista, crear, editar y dar de baja (baja lógica).
//   2) Asignaciones: ver asignaciones, asignar un técnico a un evento y reasignar.
//
// Contrato de la API (TecnicoController / AsignacionController):
//   GET tecnico · GET tecnico/especialidades · POST tecnico · PUT tecnico/{id} · DELETE tecnico/{id}
//     POST: nombre, id_especialidad, tarifa_dia, telefono (opcional), id_usuario (opcional)
//     PUT : lo mismo + activo (0 o 1); id_usuario es obligatorio (número o null)
//   GET asignacion · GET asignacion/eventos · GET asignacion/disponibles/{id_evento}[/{id_especialidad}]
//   POST asignacion {id_evento, id_tecnico} · PUT asignacion/{id} {id_tecnico}
//   RN-13: el pago es tarifa por día × días del evento. RN-14: un técnico no puede tener eventos con fechas cruzadas.

import { api } from '../api.js';
import { iniciarCrud } from '../crud.js';
import {
  crear, insignia, confirmar, toast, abrirModal, mostrarAlerta, setCargando, formatearMoneda,
} from '../ui.js';

// ---------------------------------------------------------------------
//  Utilidades
// ---------------------------------------------------------------------
const PATRON_TARIFA = /^\d+(\.\d{1,2})?$/;
const TARIFA_MAXIMA = 99999999;

/** Valida la tarifa diaria con las mismas reglas del backend (mayor a 0, máx. 99,999,999, 2 decimales). */
function errorTarifa(valor) {
  if (!PATRON_TARIFA.test(valor)) return 'Escriba un número con hasta 2 decimales (ej. 450.00).';
  const n = Number(valor);
  if (n <= 0) return 'La tarifa debe ser mayor a 0.';
  if (n > TARIFA_MAXIMA) return 'La tarifa no puede superar 99,999,999.';
  return null;
}

/** "2026-12-10" → "10 dic 2026" (sin desfase de zona horaria). */
function fechaCorta(valor) {
  if (!valor) return '—';
  const f = new Date(`${String(valor).slice(0, 10)}T00:00:00`);
  return Number.isNaN(f.getTime())
    ? String(valor)
    : f.toLocaleDateString('es-HN', { day: 'numeric', month: 'short', year: 'numeric' });
}

const rangoFechas = (f) => `${fechaCorta(f.fecha_inicio)} al ${fechaCorta(f.fecha_fin)}`;

function insigniaAsignacion(estado) {
  const tipos = { Pendiente: 'warning', Confirmada: 'success', Rechazada: 'danger' };
  return insignia(estado || '—', tipos[estado] || 'secondary');
}

const estaActivo = (fila) => Number(fila.activo) === 1;

// ---------------------------------------------------------------------
//  Pestaña 1: Técnicos (CU-18)
// ---------------------------------------------------------------------
function configTecnicos(especialidades, cuentas) {
  const opcionesEsp = especialidades.map((e) => ({ valor: String(e.id_especialidad), texto: e.nombre }));
  const opcionesCuenta = cuentas.map((u) => ({ valor: String(u.id_usuario), texto: `${u.nombre} (${u.correo})` }));

  const cuerpo = (d, esEdicion) => {
    const base = {
      nombre: d.nombre,
      id_especialidad: Number(d.id_especialidad),
      tarifa_dia: Number(d.tarifa_dia),
      telefono: d.telefono || null,
      id_usuario: d.id_usuario ? Number(d.id_usuario) : null,
    };
    return esEdicion ? { ...base, activo: Number(d.activo) } : base;
  };

  return {
    titulo: 'Técnicos',
    singular: 'técnico',
    plural: 'técnicos',
    sinTitulo: true,
    subtitulo: 'Personal técnico: especialidad, tarifa por día y si está disponible para asignar.',
    ruta: 'tecnico',
    idCampo: 'id_tecnico',
    placeholderBuscar: 'Buscar por nombre, especialidad o teléfono…',

    columnas: [
      { campo: 'nombre', titulo: 'Nombre', render: (f) => crear('span', { class: 'fw-semibold' }, f.nombre) },
      { campo: 'especialidad', titulo: 'Especialidad', render: (f) => insignia(f.especialidad || '—', 'primary') },
      { campo: 'telefono', titulo: 'Teléfono', ocultarMovil: true, render: (f) => f.telefono || '—' },
      { campo: 'tarifa_dia', titulo: 'Tarifa / día', render: (f) => formatearMoneda(f.tarifa_dia) },
      { campo: 'activo', titulo: 'Estado', render: (f) => (estaActivo(f) ? insignia('Activo', 'success') : insignia('Inactivo', 'secondary')) },
    ],

    buscar: ['nombre', 'especialidad', 'telefono'],
    filtros: [
      { campo: 'especialidad', etiqueta: 'Especialidad', opciones: especialidades.map((e) => ({ valor: e.nombre, texto: e.nombre })) },
      { campo: 'activo', etiqueta: 'Estado', opciones: [{ valor: '1', texto: 'Activos' }, { valor: '0', texto: 'Inactivos' }] },
    ],

    acciones: { crear: true, editar: true },

    campos: [
      {
        nombre: 'nombre', etiqueta: 'Nombre completo', tipo: 'texto', requerido: true, max: 100,
        ayuda: 'Máximo 100 caracteres.',
      },
      { nombre: 'id_especialidad', etiqueta: 'Especialidad', tipo: 'select', requerido: true, opciones: opcionesEsp },
      {
        nombre: 'tarifa_dia', etiqueta: 'Tarifa por día (L)', tipo: 'numero', requerido: true, max: 11,
        validar: (v) => errorTarifa(v),
        ayuda: 'Es lo que se le paga por cada día de evento. Mayor a 0, con hasta 2 decimales.',
      },
      { nombre: 'telefono', etiqueta: 'Teléfono', tipo: 'texto', max: 20, ayuda: 'Opcional. Máximo 20 caracteres.' },
      {
        nombre: 'id_usuario', etiqueta: 'Cuenta de acceso', tipo: 'select', opciones: opcionesCuenta,
        ayuda: 'Opcional. Solo si el técnico va a iniciar sesión para ver sus asignaciones. Debe tener rol Técnico y no estar enlazada a otro técnico.',
      },
      {
        nombre: 'activo', etiqueta: 'Estado', tipo: 'select', requerido: true, soloEditar: true,
        opciones: [{ valor: '1', texto: 'Activo' }, { valor: '0', texto: 'Inactivo' }],
        valorDe: (f) => (estaActivo(f) ? '1' : '0'),
        ayuda: 'No se puede desactivar si tiene asignaciones futuras (Pendientes o Confirmadas).',
      },
    ],

    cuerpoCrear: (d) => cuerpo(d, false),
    cuerpoEditar: (d) => cuerpo(d, true),

    campoDeError: (mensaje) => {
      if (/cuenta|usuario/i.test(mensaje)) return 'id_usuario';
      if (/especialidad/i.test(mensaje)) return 'id_especialidad';
      if (/tarifa/i.test(mensaje)) return 'tarifa_dia';
      if (/tel[eé]fono/i.test(mensaje)) return 'telefono';
      if (/nombre/i.test(mensaje)) return 'nombre';
      if (/asignaci/i.test(mensaje)) return 'activo';
      return null;
    },

    accionesFila: [
      {
        // A1: con asignaciones futuras la API responde 400 y mostramos su mensaje tal cual.
        icono: 'bi-person-dash', titulo: 'Dar de baja', clase: 'text-danger',
        visible: (f) => estaActivo(f),
        ejecutar: async (fila, { recargar }) => {
          const si = await confirmar(
            'Dar de baja al técnico',
            `¿Dar de baja a ${fila.nombre}? Dejará de aparecer como disponible para nuevas asignaciones.`,
            { textoOk: 'Dar de baja', peligro: true },
          );
          if (!si) return;
          const r = await api.delete(`tecnico/${fila.id_tecnico}`);
          toast(r.mensaje, r.ok ? 'success' : 'danger');
          if (r.ok) recargar();
        },
      },
    ],
  };
}

// ---------------------------------------------------------------------
//  Pestaña 2: Asignaciones (CU-19)
// ---------------------------------------------------------------------

/**
 * Modal para asignar (fila = null) o reasignar (fila = asignación existente).
 * Muestra solo técnicos disponibles (activos y sin fechas cruzadas, RN-14) con su pago estimado (RN-13).
 */
async function abrirAsignador({ fila, especialidades, recargar }) {
  const esNueva = !fila;
  const m = abrirModal(esNueva ? 'Asignar técnico a un evento' : `Reasignar: ${fila.evento}`, { tamano: 'modal-lg' });
  m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));

  const zonaAlerta = crear('div', { class: 'mb-3', 'aria-live': 'polite' });
  const zonaResultados = crear('div');
  let eventoActual = esNueva ? null : fila.id_evento;
  let hayCambio = false;
  m.alCerrar(() => { if (hayCambio) recargar(); });

  // ---------- Filtros (solo al crear) ----------
  const selEvento = crear('select', { class: 'form-select', id: 'asg_evento', 'aria-label': 'Evento' });
  const selEsp = crear('select', { class: 'form-select', id: 'asg_esp', 'aria-label': 'Especialidad' }, [
    crear('option', { value: '' }, 'Todas las especialidades'),
    ...especialidades.map((e) => crear('option', { value: String(e.id_especialidad) }, e.nombre)),
  ]);

  async function cargarDisponibles() {
    if (!eventoActual) {
      zonaResultados.replaceChildren(crear('p', { class: 'text-secondary small mb-0' }, 'Elija un evento para ver los técnicos disponibles.'));
      return;
    }
    zonaAlerta.replaceChildren();
    zonaResultados.replaceChildren(crear('div', { class: 'text-center py-4 text-secondary' }, [
      crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }), 'Buscando técnicos disponibles…',
    ]));
    const esp = selEsp.value ? `/${selEsp.value}` : '';
    const r = await api.get(`asignacion/disponibles/${eventoActual}${esp}`);
    if (!r.ok) {
      const caja = crear('div');
      mostrarAlerta(caja, 'danger', r.mensaje);
      zonaResultados.replaceChildren(caja);
      return;
    }
    const lista = Array.isArray(r.data) ? r.data : [];
    if (lista.length === 0) {
      // A1: la API manda el mensaje "No hay técnicos disponibles…"
      const caja = crear('div');
      mostrarAlerta(caja, 'warning', r.mensaje);
      zonaResultados.replaceChildren(caja);
      return;
    }
    const cuerpoTabla = crear('tbody');
    for (const t of lista) {
      const boton = crear('button', { type: 'button', class: 'btn btn-sm btn-primary' }, esNueva ? 'Asignar' : 'Elegir');
      boton.addEventListener('click', () => elegir(t, boton));
      cuerpoTabla.append(crear('tr', {}, [
        crear('td', { class: 'fw-semibold' }, t.nombre),
        crear('td', {}, insignia(t.especialidad || '—', 'primary')),
        crear('td', {}, formatearMoneda(t.tarifa_dia)),
        crear('td', {}, formatearMoneda(t.pago_estimado)),
        crear('td', { class: 'text-end' }, boton),
      ]));
    }
    zonaResultados.replaceChildren(crear('div', { class: 'table-responsive' }, crear('table', { class: 'table table-hover align-middle mb-0 av-tabla' }, [
      crear('thead', {}, crear('tr', {}, [
        crear('th', { scope: 'col' }, 'Técnico'),
        crear('th', { scope: 'col' }, 'Especialidad'),
        crear('th', { scope: 'col' }, 'Tarifa / día'),
        crear('th', { scope: 'col' }, 'Pago estimado'),
        crear('th', { scope: 'col' }, ''),
      ])),
      cuerpoTabla,
    ])));
  }

  async function elegir(tecnico, boton) {
    const texto = esNueva
      ? `¿Asignar a ${tecnico.nombre} a este evento? Quedará Pendiente hasta que el técnico lo confirme.`
      : `¿Reasignar a ${tecnico.nombre}? La asignación volverá a quedar Pendiente de confirmación.`;
    const si = await confirmar(esNueva ? 'Confirmar asignación' : 'Confirmar reasignación', texto, { textoOk: esNueva ? 'Asignar' : 'Reasignar' });
    if (!si) return;
    setCargando(boton, true, 'Guardando…');
    const r = esNueva
      ? await api.post('asignacion', { id_evento: Number(eventoActual), id_tecnico: Number(tecnico.id_tecnico) })
      : await api.put(`asignacion/${fila.id_asignacion}`, { id_tecnico: Number(tecnico.id_tecnico) });
    setCargando(boton, false);
    if (r.ok) {
      toast(r.mensaje || 'Asignación guardada.', 'success');
      hayCambio = true;
      m.cerrar();
    } else {
      // A2: conflicto de fechas, técnico inactivo, evento cerrado… se muestra el mensaje de la API.
      mostrarAlerta(zonaAlerta, 'danger', r.mensaje);
      cargarDisponibles();
    }
  }

  // ---------- Armado del modal ----------
  if (esNueva) {
    m.cuerpo.append(
      zonaAlerta,
      crear('div', { class: 'row g-3 mb-3' }, [
        crear('div', { class: 'col-md-7' }, [crear('label', { for: 'asg_evento', class: 'form-label fw-medium small' }, 'Evento *'), selEvento]),
        crear('div', { class: 'col-md-5' }, [crear('label', { for: 'asg_esp', class: 'form-label fw-medium small' }, 'Especialidad'), selEsp]),
      ]),
      zonaResultados,
    );
    selEvento.replaceChildren(crear('option', { value: '' }, 'Cargando eventos…'));
    selEvento.disabled = true;
    const re = await api.get('asignacion/eventos');
    if (!re.ok) {
      selEvento.replaceChildren(crear('option', { value: '' }, 'No se pudieron cargar los eventos'));
      mostrarAlerta(zonaAlerta, 'danger', re.mensaje);
      return;
    }
    // Un evento de una reserva Cancelada o Finalizada no admite asignaciones: no se ofrece.
    const eventos = (Array.isArray(re.data) ? re.data : []).filter((e) => !['Cancelada', 'Finalizada'].includes(e.estado_reserva));
    selEvento.replaceChildren(crear('option', { value: '' }, eventos.length ? 'Seleccione un evento…' : 'No hay eventos disponibles'));
    for (const e of eventos) {
      selEvento.append(crear('option', { value: String(e.id_evento) }, `${e.nombre} · ${rangoFechas(e)}`));
    }
    selEvento.disabled = eventos.length === 0;
    selEvento.addEventListener('change', () => { eventoActual = selEvento.value || null; cargarDisponibles(); });
    selEsp.addEventListener('change', () => { if (eventoActual) cargarDisponibles(); });
    cargarDisponibles();
  } else {
    m.cuerpo.append(
      zonaAlerta,
      crear('p', { class: 'small text-secondary' }, `Técnico actual: ${fila.tecnico} · ${rangoFechas(fila)}`),
      zonaResultados,
    );
    cargarDisponibles();
  }
}

function configAsignaciones(especialidades) {
  return {
    titulo: 'Asignaciones',
    singular: 'asignación',
    plural: 'asignaciones',
    sinTitulo: true,
    subtitulo: 'Técnicos asignados a cada evento, con su estado y pago calculado.',
    ruta: 'asignacion',
    idCampo: 'id_asignacion',
    placeholderBuscar: 'Buscar por evento o técnico…',

    columnas: [
      { campo: 'evento', titulo: 'Evento', render: (f) => crear('span', { class: 'fw-semibold' }, f.evento) },
      { campo: 'tecnico', titulo: 'Técnico' },
      { campo: 'fecha_inicio', titulo: 'Fechas', ocultarMovil: true, render: (f) => rangoFechas(f) },
      { campo: 'estado', titulo: 'Estado', render: (f) => insigniaAsignacion(f.estado) },
      { campo: 'pago_calculado', titulo: 'Pago', render: (f) => formatearMoneda(f.pago_calculado) },
    ],

    buscar: ['evento', 'tecnico'],
    filtros: [
      {
        campo: 'estado', etiqueta: 'Estado',
        opciones: ['Pendiente', 'Confirmada', 'Rechazada'].map((e) => ({ valor: e, texto: e })),
      },
    ],

    // "Nueva asignación" no es un formulario simple: su botón propio abre el selector de evento y técnico
    // (se dibuja en montar, porque el botón del molde diría "Nuevo asignación").
    acciones: { crear: false, editar: false },

    accionesFila: [
      {
        icono: 'bi-arrow-left-right', titulo: 'Reasignar a otro técnico',
        ejecutar: (fila, { recargar }) => abrirAsignador({ fila, especialidades, recargar }),
      },
    ],
  };
}

// ---------------------------------------------------------------------
//  Pantalla con pestañas
// ---------------------------------------------------------------------
export async function montar(contenedor, sesion) {
  const paneTecnicos = crear('div', { class: 'tab-pane fade show active', id: 'tabTecnicos', role: 'tabpanel', tabindex: '0' });
  const paneAsignaciones = crear('div', { class: 'tab-pane fade', id: 'tabAsignaciones', role: 'tabpanel', tabindex: '0' });
  const btnNuevaAsignacion = crear('button', { type: 'button', class: 'btn btn-primary' }, [
    crear('i', { class: 'bi bi-plus-lg me-2', 'aria-hidden': 'true' }), 'Nueva asignación',
  ]);
  const hostAsignaciones = crear('div');
  paneAsignaciones.append(
    crear('div', { class: 'd-flex justify-content-end mb-2' }, btnNuevaAsignacion),
    hostAsignaciones,
  );

  const pestana = (id, texto, icono, activa) => crear('li', { class: 'nav-item', role: 'presentation' },
    crear('button', {
      class: `nav-link${activa ? ' active' : ''}`, id: `${id}-btn`, type: 'button', role: 'tab',
      'data-bs-toggle': 'tab', 'data-bs-target': `#${id}`, 'aria-controls': id, 'aria-selected': activa ? 'true' : 'false',
    }, [crear('i', { class: `bi ${icono} me-2`, 'aria-hidden': 'true' }), texto]));

  contenedor.replaceChildren(
    crear('div', { class: 'mb-3' }, [
      crear('h1', { class: 'h3 fw-semibold mb-1' }, 'Técnicos'),
      crear('p', { class: 'text-secondary mb-0' }, 'Administre el personal técnico y asígnelo a los eventos.'),
    ]),
    crear('ul', { class: 'nav nav-tabs mb-3', role: 'tablist' }, [
      pestana('tabTecnicos', 'Técnicos', 'bi-headset', true),
      pestana('tabAsignaciones', 'Asignaciones', 'bi-calendar-check', false),
    ]),
    crear('div', { class: 'tab-content' }, [paneTecnicos, paneAsignaciones]),
  );

  // Catálogos que necesita el formulario. Si fallan, el módulo sigue funcionando con listas vacías.
  const [rEsp, rUsu] = await Promise.all([api.get('tecnico/especialidades'), api.get('user')]);
  const especialidades = rEsp.ok && Array.isArray(rEsp.data) ? rEsp.data : [];
  const cuentas = rUsu.ok && Array.isArray(rUsu.data)
    ? rUsu.data.filter((u) => Number(u.id_rol) === 4 && Number(u.activo) === 1)
    : [];

  if (!rEsp.ok) {
    const aviso = crear('div', { class: 'mb-3' });
    mostrarAlerta(aviso, 'warning', `No se pudieron cargar las especialidades: ${rEsp.mensaje}`);
    contenedor.insertBefore(aviso, contenedor.children[1]);
  }

  iniciarCrud(paneTecnicos, configTecnicos(especialidades, cuentas), sesion);

  // La lista de asignaciones se carga la primera vez que se abre su pestaña.
  let asignacionesListas = false;
  contenedor.querySelector('#tabAsignaciones-btn').addEventListener('shown.bs.tab', () => {
    if (asignacionesListas) return;
    asignacionesListas = true;
    const lista = iniciarCrud(hostAsignaciones, configAsignaciones(especialidades), sesion);
    btnNuevaAsignacion.addEventListener('click', () => abrirAsignador({ fila: null, especialidades, recargar: lista.recargar }));
  });
}
