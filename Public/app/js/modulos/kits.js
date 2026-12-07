// modulos/kits.js — parte "Kits" del CU-03 (Gestionar equipos y kits).
// Lo usa equipos.js (pestaña Kits). Contrato: backend KitController/KitModel.
//   GET kit · GET kit/{id} (incluye "equipos") · POST kit {codigo,nombre,tarifa_dia,equipos:[ids]}
//   PUT kit/{id} {codigo,nombre,tarifa_dia,activo} · DELETE kit/{id} (baja lógica)
//   POST kit/{id}/equipo {id_equipo} · DELETE kit/{id}/equipo/{id_equipo}
// Escribir: solo Administrador (rol 1). Ventas y Bodega solo consultan.

import { api } from '../api.js';
import {
  crear, insignia, confirmar, toast, avisarAdvertencias, abrirModal,
  mostrarAlerta, limpiarAlerta, setCargando, normalizar, formatearMoneda,
} from '../ui.js';

import { fotoKit } from '../fotos.js';

const icono = (n, extra = '') => crear('i', { class: `bi ${n} ${extra}`.trim(), 'aria-hidden': 'true' });

export const TIPO_ESTADO = { Disponible: 'success', Alquilado: 'primary', Mantenimiento: 'warning', Baja: 'secondary' };
export const insigniaEstado = (estado) => insignia(estado || '—', TIPO_ESTADO[estado] || 'secondary');

const kitActivo = (fila) => Number(fila.activo) === 1;
const PATRON_MONTO = /^\d+(\.\d{1,2})?$/;
const MAX_MONTO = 99999999.99;

/** Mismas reglas del backend para la tarifa (> 0, hasta 2 decimales, máx. 99,999,999.99). */
export function errorTarifa(valor) {
  if (!PATRON_MONTO.test(valor)) return 'Escriba un número con hasta 2 decimales (ej. 1500.50).';
  const n = Number(valor);
  if (n <= 0) return 'La tarifa debe ser mayor a 0.';
  if (n > MAX_MONTO) return 'La tarifa no puede exceder 99,999,999.99.';
  return null;
}

// =====================================================================
//  Nuevo kit (formulario + selección de equipos)
// =====================================================================
async function abrirNuevoKit({ recargar }) {
  const rEquipos = await api.get('equipo');
  if (!rEquipos.ok) {
    toast(`No se pudo cargar la lista de equipos: ${rEquipos.mensaje}`, 'danger');
    return;
  }
  // Un equipo dado de baja no puede estar en un kit (lo rechaza la API).
  const equipos = (Array.isArray(rEquipos.data) ? rEquipos.data : []).filter((e) => e.estado !== 'Baja');

  const m = abrirModal('Nuevo kit', { tamano: 'modal-lg' });
  const zonaAlerta = crear('div', { class: 'mb-3', 'aria-live': 'polite' });

  const inCodigo = crear('input', { class: 'form-control', maxlength: 20, autocomplete: 'off' });
  const inNombre = crear('input', { class: 'form-control', maxlength: 100, autocomplete: 'off' });
  const inTarifa = crear('input', { class: 'form-control', maxlength: 11, inputmode: 'decimal', autocomplete: 'off' });
  const fbCodigo = crear('div', { class: 'invalid-feedback' });
  const fbNombre = crear('div', { class: 'invalid-feedback' });
  const fbTarifa = crear('div', { class: 'invalid-feedback' });

  const grupo = (etiqueta, input, fb, ayuda) => crear('div', { class: 'col-md-4' }, [
    crear('label', { class: 'form-label fw-medium small' }, `${etiqueta} *`),
    input, fb,
    ayuda ? crear('div', { class: 'form-text' }, ayuda) : null,
  ].filter(Boolean));

  // ---- Selección de equipos ----
  const seleccion = new Set();
  const contador = crear('small', { class: 'text-secondary' });
  const fbEquipos = crear('div', { class: 'text-danger small mt-1', hidden: true });
  const inBuscar = crear('input', { type: 'search', class: 'form-control form-control-sm', placeholder: 'Filtrar equipos por código o nombre…', 'aria-label': 'Filtrar equipos' });
  const lista = crear('div', { class: 'list-group av-lista-scroll' });
  const filas = [];

  const actualizarContador = () => {
    contador.textContent = `${seleccion.size} seleccionado(s) · mínimo 2`;
    contador.className = seleccion.size >= 2 ? 'text-success small' : 'text-secondary small';
  };

  if (equipos.length === 0) {
    lista.append(crear('div', { class: 'list-group-item text-secondary small' }, 'No hay equipos disponibles para armar un kit. Registre equipos primero.'));
  }
  for (const e of equipos) {
    const caja = crear('input', { class: 'form-check-input mt-0 me-2', type: 'checkbox' });
    caja.addEventListener('change', () => {
      if (caja.checked) seleccion.add(Number(e.id_equipo)); else seleccion.delete(Number(e.id_equipo));
      fbEquipos.hidden = true;
      actualizarContador();
    });
    const fila = crear('label', { class: 'list-group-item d-flex align-items-center gap-2' }, [
      caja,
      crear('span', { class: 'flex-grow-1' }, [crear('span', { class: 'fw-semibold' }, e.codigo), ` · ${e.nombre ?? ''}`]),
      insigniaEstado(e.estado),
    ]);
    filas.push({ fila, texto: normalizar(`${e.codigo} ${e.nombre ?? ''}`) });
    lista.append(fila);
  }
  inBuscar.addEventListener('input', () => {
    const q = normalizar(inBuscar.value.trim());
    for (const f of filas) f.fila.classList.toggle('d-none', q !== '' && !f.texto.includes(q)); // d-none, porque d-flex anula el atributo hidden
  });
  actualizarContador();

  m.cuerpo.append(
    zonaAlerta,
    crear('div', { class: 'row g-3 mb-3' }, [
      grupo('Código', inCodigo, fbCodigo, 'Máx. 20 caracteres.'),
      grupo('Nombre', inNombre, fbNombre),
      grupo('Tarifa por día (L)', inTarifa, fbTarifa, 'Tarifa propia del kit.'),
    ]),
    crear('div', { class: 'd-flex flex-wrap align-items-center justify-content-between gap-2 mb-2' }, [
      crear('span', { class: 'fw-medium small' }, 'Equipos del kit *'), contador,
    ]),
    crear('div', { class: 'mb-2' }, inBuscar),
    lista,
    fbEquipos,
    crear('p', { class: 'form-text mt-2 mb-0' }, 'Si un equipo ya pertenece a otro kit o está en mantenimiento, se guarda igual pero verá un aviso amarillo.')
  );

  const btnGuardar = crear('button', { type: 'button', class: 'btn btn-primary' }, 'Guardar kit');
  m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cancelar'), btnGuardar);

  const marcar = (input, fb, mensaje) => { input.classList.toggle('is-invalid', !!mensaje); fb.textContent = mensaje || ''; };
  for (const [i, fb] of [[inCodigo, fbCodigo], [inNombre, fbNombre], [inTarifa, fbTarifa]]) {
    i.addEventListener('input', () => marcar(i, fb, null));
  }

  let enviando = false;
  btnGuardar.addEventListener('click', async () => {
    if (enviando) return;
    limpiarAlerta(zonaAlerta);
    const codigo = inCodigo.value.trim();
    const nombre = inNombre.value.trim();
    const tarifa = inTarifa.value.trim();

    const eCodigo = codigo === '' ? 'Este campo es obligatorio.' : null;
    const eNombre = nombre === '' ? 'Este campo es obligatorio.' : null;
    const eTarifa = tarifa === '' ? 'Este campo es obligatorio.' : errorTarifa(tarifa);
    const eEquipos = seleccion.size < 2 ? 'Seleccione al menos 2 equipos.' : null;
    marcar(inCodigo, fbCodigo, eCodigo); marcar(inNombre, fbNombre, eNombre); marcar(inTarifa, fbTarifa, eTarifa);
    fbEquipos.hidden = !eEquipos; fbEquipos.textContent = eEquipos || '';
    if (eCodigo || eNombre || eTarifa || eEquipos) {
      mostrarAlerta(zonaAlerta, 'danger', 'Revise los campos marcados.');
      return;
    }

    enviando = true;
    setCargando(btnGuardar, true, 'Guardando…');
    const r = await api.post('kit', { codigo, nombre, tarifa_dia: Number(tarifa), equipos: [...seleccion] });
    enviando = false;
    setCargando(btnGuardar, false);

    if (r.ok) {
      toast(r.mensaje || 'Kit registrado.', 'success');
      avisarAdvertencias(r.data); // A3: equipo ya en otro kit / en mantenimiento
      m.cerrar();
      recargar();
      return;
    }
    if (/c[oó]digo/i.test(r.mensaje)) marcar(inCodigo, fbCodigo, r.mensaje);
    mostrarAlerta(zonaAlerta, 'danger', r.mensaje);
  });

  m.cuerpo.closest('.modal').addEventListener('shown.bs.modal', () => inCodigo.focus());
}

// =====================================================================
//  Ver / administrar los equipos de un kit
// =====================================================================
async function abrirEquiposDeKit(fila, { sesion, recargar }) {
  const esAdmin = sesion.idRol === 1;
  const idKit = fila.id_kit;
  const m = abrirModal(`Equipos del kit ${fila.codigo}`, { tamano: 'modal-lg' });
  let huboCambios = false;
  let kit = null;
  let todos = [];

  const zonaAlerta = crear('div', { class: 'mb-3', 'aria-live': 'polite' });
  const resumen = crear('div', { class: 'mb-3' });
  const contLista = crear('div');
  const zonaAgregar = crear('div', { class: 'mt-3' });
  m.cuerpo.append(zonaAlerta, resumen, contLista, zonaAgregar);
  m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));
  m.alCerrar(() => { if (huboCambios) recargar(); });

  async function cargarKit() {
    contLista.replaceChildren(crear('div', { class: 'text-center py-4 text-secondary' }, [
      crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }), 'Cargando…',
    ]));
    const r = await api.get(`kit/${idKit}`);
    if (!r.ok) {
      contLista.replaceChildren();
      mostrarAlerta(zonaAlerta, 'danger', r.mensaje);
      return;
    }
    limpiarAlerta(zonaAlerta);
    kit = r.data;
    pintar();
  }

  function pintar() {
    const equipos = Array.isArray(kit.equipos) ? kit.equipos : [];
    resumen.replaceChildren(crear('div', { class: 'd-flex flex-wrap align-items-center gap-3' }, [
      crear('span', { class: 'fw-semibold' }, kit.nombre ?? fila.nombre),
      crear('span', { class: 'text-secondary small' }, `Tarifa: ${formatearMoneda(kit.tarifa_dia ?? fila.tarifa_dia)} por día`),
      kitActivo(kit) ? insignia('Activo', 'success') : insignia('Inactivo', 'secondary'),
    ]));

    if (equipos.length < 2) {
      const aviso = crear('div', { class: 'mb-3' });
      mostrarAlerta(aviso, 'warning', 'Este kit tiene menos de 2 equipos. Un kit activo necesita al menos 2.');
      resumen.append(aviso);
    }

    if (equipos.length === 0) {
      contLista.replaceChildren(crear('p', { class: 'text-secondary small mb-0' }, 'Este kit aún no tiene equipos.'));
    } else {
      const ul = crear('ul', { class: 'list-group' });
      for (const e of equipos) {
        const quitar = esAdmin
          ? crear('button', { type: 'button', class: 'btn btn-sm btn-light border text-danger', title: 'Quitar del kit', 'aria-label': `Quitar ${e.codigo} del kit` }, icono('bi-x-lg'))
          : null;
        if (quitar) quitar.addEventListener('click', () => quitarEquipo(e));
        ul.append(crear('li', { class: 'list-group-item d-flex align-items-center gap-2' }, [
          crear('span', { class: 'flex-grow-1' }, [crear('span', { class: 'fw-semibold' }, e.codigo), e.nombre ? ` · ${e.nombre}` : '']),
          insigniaEstado(e.estado),
          quitar,
        ].filter(Boolean)));
      }
      contLista.replaceChildren(ul);
    }
    if (esAdmin) pintarAgregar(equipos);
  }

  function pintarAgregar(equipos) {
    const yaEstan = new Set(equipos.map((e) => Number(e.id_equipo)));
    const candidatos = todos.filter((e) => e.estado !== 'Baja' && !yaEstan.has(Number(e.id_equipo)));
    const select = crear('select', { class: 'form-select', 'aria-label': 'Equipo a agregar' }, [crear('option', { value: '' }, 'Agregar un equipo…')]);
    for (const e of candidatos) select.append(crear('option', { value: String(e.id_equipo) }, `${e.codigo} · ${e.nombre ?? ''} (${e.estado})`));
    const btn = crear('button', { type: 'button', class: 'btn btn-primary text-nowrap' }, [icono('bi-plus-lg', 'me-1'), 'Agregar']);
    btn.addEventListener('click', async () => {
      if (select.value === '') { select.classList.add('is-invalid'); return; }
      setCargando(btn, true, 'Agregando…');
      const r = await api.post(`kit/${idKit}/equipo`, { id_equipo: Number(select.value) });
      setCargando(btn, false);
      if (!r.ok) { mostrarAlerta(zonaAlerta, 'danger', r.mensaje); return; }
      toast(r.mensaje || 'Equipo agregado al kit.', 'success');
      avisarAdvertencias(r.data);
      huboCambios = true;
      await cargarKit();
    });
    select.addEventListener('change', () => select.classList.remove('is-invalid'));
    zonaAgregar.replaceChildren(crear('div', { class: 'input-group' }, [select, btn]));
  }

  async function quitarEquipo(e) {
    const si = await confirmar('Quitar equipo del kit', `¿Quitar ${e.codigo} del kit ${fila.codigo}?`, { textoOk: 'Quitar', peligro: true });
    if (!si) return;
    const r = await api.delete(`kit/${idKit}/equipo/${e.id_equipo}`);
    if (!r.ok) { mostrarAlerta(zonaAlerta, 'danger', r.mensaje); return; }
    limpiarAlerta(zonaAlerta);
    toast(r.mensaje || 'Equipo quitado del kit.', 'success');
    huboCambios = true;
    await cargarKit();
  }

  if (esAdmin) {
    const rt = await api.get('equipo');
    if (rt.ok && Array.isArray(rt.data)) todos = rt.data;
    else mostrarAlerta(zonaAlerta, 'warning', 'No se pudo cargar la lista de equipos para agregar.');
  }
  await cargarKit();
}

// =====================================================================
//  Configuración de la lista de kits (la pinta crud.js)
// =====================================================================
export function configKits(sesion) {
  const esAdmin = sesion.idRol === 1;
  return {
    titulo: 'Kits',
    singular: 'kit',
    plural: 'kits',
    sinTitulo: true,
    subtitulo: 'Combos de equipos con tarifa propia. Un kit activo necesita al menos 2 equipos.',
    ruta: 'kit',
    idCampo: 'id_kit',
    placeholderBuscar: 'Buscar por código o nombre…',

    columnas: [
      { campo: 'foto', titulo: 'Foto', ocultarMovil: true, render: (f) => fotoKit(f.codigo) },
      { campo: 'codigo', titulo: 'Código', render: (f) => crear('span', { class: 'fw-semibold' }, f.codigo) },
      { campo: 'nombre', titulo: 'Nombre' },
      { campo: 'total_equipos', titulo: 'Equipos', ocultarMovil: true, render: (f) => String(f.total_equipos ?? '—') },
      { campo: 'tarifa_dia', titulo: 'Tarifa / día', ocultarMovil: true, render: (f) => formatearMoneda(f.tarifa_dia) },
      { campo: 'activo', titulo: 'Estado', render: (f) => (kitActivo(f) ? insignia('Activo', 'success') : insignia('Inactivo', 'secondary')) },
    ],

    buscar: ['codigo', 'nombre'],
    filtros: [{ campo: 'activo', etiqueta: 'Estado', opciones: [{ valor: '1', texto: 'Activos' }, { valor: '0', texto: 'Inactivos' }] }],

    acciones: { crear: esAdmin, editar: esAdmin },
    alCrear: abrirNuevoKit, // el kit se crea junto con sus equipos

    // Editar = solo los datos del kit. Los equipos se manejan con el botón "Equipos del kit".
    campos: [
      { nombre: 'codigo', etiqueta: 'Código', tipo: 'texto', requerido: true, max: 20 },
      { nombre: 'nombre', etiqueta: 'Nombre', tipo: 'texto', requerido: true, max: 100 },
      {
        nombre: 'tarifa_dia', etiqueta: 'Tarifa por día (L)', tipo: 'numero', requerido: true, max: 11,
        validar: (v) => errorTarifa(v), ayuda: 'Hasta 2 decimales.',
      },
      {
        nombre: 'activo', etiqueta: 'Estado', tipo: 'select', requerido: true, soloEditar: true,
        opciones: [{ valor: '1', texto: 'Activo' }, { valor: '0', texto: 'Inactivo' }],
        valorDe: (f) => (kitActivo(f) ? '1' : '0'),
        ayuda: 'Para activarlo necesita 2 equipos o más; para desactivarlo no debe tener reservas confirmadas.',
      },
    ],
    cuerpoEditar: (d) => ({ codigo: d.codigo, nombre: d.nombre, tarifa_dia: Number(d.tarifa_dia), activo: Number(d.activo) }),
    campoDeError: (mensaje) => {
      if (/c[oó]digo/i.test(mensaje)) return 'codigo';
      if (/tarifa/i.test(mensaje)) return 'tarifa_dia';
      return null;
    },

    accionesFila: [
      {
        icono: 'bi-boxes', titulo: 'Equipos del kit',
        ejecutar: (fila, ctx) => abrirEquiposDeKit(fila, ctx),
      },
      {
        icono: 'bi-arrow-down-circle', titulo: 'Dar de baja el kit', clase: 'text-danger',
        visible: (f) => esAdmin && kitActivo(f),
        ejecutar: async (fila, { recargar }) => {
          const si = await confirmar('Dar de baja el kit', `¿Dar de baja el kit ${fila.codigo}? Quedará inactivo y no se podrá reservar.`, { textoOk: 'Dar de baja', peligro: true });
          if (!si) return;
          const r = await api.delete(`kit/${fila.id_kit}`);
          toast(r.mensaje, r.ok ? 'success' : 'danger');
          if (r.ok) recargar();
        },
      },
    ],
  };
}
