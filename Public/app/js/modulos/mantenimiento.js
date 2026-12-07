// modulos/mantenimiento.js — CU-16 Mantenimiento preventivo y CU-17 Mantenimiento correctivo (Módulo Operación y mantenimiento).
// Pantalla con dos pestañas: Mantenimientos (lista + acciones) y Proveedores.
// Roles que ven el módulo: Administrador (1) y Bodega (3).
//   Administrador: programa preventivos, inicia, finaliza, da de baja y cancela.
//   Bodega: registra correctivos, edita y finaliza correctivos (costo mayor al costo del equipo → solo Administrador).
//
// Contrato (MantenimientoController):
//   GET mantenimiento · GET mantenimiento/{id} · GET mantenimiento/equipo/{id_equipo} (historial) · GET mantenimiento/proveedor
//   POST mantenimiento   Preventivo: { tipo, id_equipo, criterio:'Fecha'|'Uso', dias_uso_limite?, fecha_inicio, fecha_fin, observaciones?, id_proveedor? }
//                        Correctivo: { tipo, id_equipo, falla, fecha_inicio? (no futura), id_proveedor? }  (el equipo debe estar en Mantenimiento)
//   PUT mantenimiento/{id}                 cambia proveedor, falla/observaciones, criterio, límite o fechas
//   PATCH mantenimiento/iniciar/{id}       (Admin)  · PATCH mantenimiento/finalizar/{id} { costo, fecha_fin?, id_proveedor? }
//   PATCH mantenimiento/baja/{id} { motivo } (Admin, solo correctivo En proceso) · DELETE mantenimiento/{id} (Admin, cancela Programado)
//   POST mantenimiento/proveedor { nombre, telefono?, correo? }

import { api } from '../api.js';
import { iniciarCrud, abrirFormulario } from '../crud.js';
import {
  crear, insignia, abrirModal, mostrarAlerta, toast, confirmar, avisarAdvertencias, formatearMoneda, esCorreoValido,
} from '../ui.js';

const PATRON_MONTO = /^\d+(\.\d{1,2})?$/;
const hoy = () => new Date().toLocaleDateString('en-CA'); // AAAA-MM-DD en hora local
const fechaCorta = (v) => String(v ?? '').slice(0, 10);
const icono = (n, extra = '') => crear('i', { class: `bi ${n} ${extra}`.trim(), 'aria-hidden': 'true' });

const TIPO_ESTADO = { Programado: 'primary', 'En proceso': 'warning', Finalizado: 'success', Cancelado: 'secondary' };
const insigniaEstado = (e) => insignia(e || '—', TIPO_ESTADO[e] || 'secondary');
const insigniaTipo = (t) => insignia(t || '—', t === 'Preventivo' ? 'primary' : 'danger');

const errorMonto = (v) => {
  if (!PATRON_MONTO.test(v)) return 'Escriba un número con hasta 2 decimales (ej. 350.00).';
  return Number(v) > 99999999.99 ? 'No puede exceder 99,999,999.99.' : null;
};

const CAMPO_ERROR = (m) => {
  if (/costo/i.test(m)) return 'costo';
  if (/proveedor/i.test(m)) return 'id_proveedor';
  if (/falla|observaci/i.test(m)) return 'falla';
  if (/dias_uso|l[ií]mite/i.test(m)) return 'dias_uso_limite';
  if (/criterio/i.test(m)) return 'criterio';
  if (/fecha.*fin|fin|salida/i.test(m)) return 'fecha_fin';
  if (/fecha|inicio|ingreso/i.test(m)) return 'fecha_inicio';
  if (/motivo/i.test(m)) return 'motivo';
  if (/equipo/i.test(m)) return 'id_equipo';
  return null;
};

// ---------------------------------------------------------------------
//  Listas de apoyo para los formularios
// ---------------------------------------------------------------------
async function opcionesProveedor() {
  const r = await api.get('mantenimiento/proveedor');
  if (!r.ok) { toast(r.mensaje, 'danger'); return null; }
  return (Array.isArray(r.data) ? r.data : []).map((p) => ({ valor: String(p.id_proveedor), texto: p.nombre }));
}

async function opcionesEquipo(filtro) {
  const r = await api.get('equipo');
  if (!r.ok) { toast(r.mensaje, 'danger'); return null; }
  return (Array.isArray(r.data) ? r.data : [])
    .filter(filtro)
    .map((e) => ({ valor: String(e.id_equipo), texto: `${e.codigo} · ${e.nombre}` }));
}

const campoProveedor = (opciones) => ({
  nombre: 'id_proveedor', etiqueta: 'Proveedor (opcional)', tipo: 'select', requerido: false, opciones,
  ayuda: opciones.length === 0 ? 'Aún no hay proveedores: créelos en la pestaña Proveedores.' : 'Quien realiza el servicio.',
});

// ---------------------------------------------------------------------
//  Programar preventivo (CU-16) y registrar correctivo (CU-17)
// ---------------------------------------------------------------------
async function programarPreventivo(recargar) {
  const [equipos, proveedores] = await Promise.all([opcionesEquipo((e) => e.estado === 'Disponible'), opcionesProveedor()]);
  if (!equipos || !proveedores) return;
  const ok = await abrirFormulario({
    titulo: 'Programar mantenimiento preventivo',
    aviso: 'El equipo queda bloqueado en esas fechas y no se puede reservar. Si ya tiene reservas en el rango, el sistema avisa.',
    textoGuardar: 'Programar',
    campos: [
      { nombre: 'id_equipo', etiqueta: 'Equipo', tipo: 'select', requerido: true, opciones: equipos, ayuda: 'Solo equipos Disponibles.' },
      { nombre: 'criterio', etiqueta: 'Criterio', tipo: 'select', requerido: true, opciones: [{ valor: 'Fecha', texto: 'Por fecha' }, { valor: 'Uso', texto: 'Por días de uso' }] },
      {
        nombre: 'dias_uso_limite', etiqueta: 'Días de uso límite', tipo: 'numero', max: 5, validarVacio: true,
        validar: (v, d) => {
          if (d.criterio === 'Uso' && v === '') return 'Obligatorio con criterio por días de uso.';
          if (v === '') return null;
          return /^\d+$/.test(v) && Number(v) > 0 && Number(v) <= 99999 ? null : 'Entero entre 1 y 99999.';
        },
        ayuda: 'Solo con criterio "Por días de uso".',
      },
      {
        nombre: 'fecha_inicio', etiqueta: 'Fecha de inicio', tipo: 'fecha', requerido: true,
        validar: (v) => (v < hoy() ? 'No puede ser anterior a hoy.' : null),
      },
      {
        nombre: 'fecha_fin', etiqueta: 'Fecha de fin', tipo: 'fecha', requerido: true,
        validar: (v, d) => (d.fecha_inicio && v < d.fecha_inicio ? 'No puede ser anterior a la fecha de inicio.' : null),
      },
      campoProveedor(proveedores),
      { nombre: 'observaciones', etiqueta: 'Observaciones', tipo: 'texto', max: 500 },
    ],
    campoDeError: CAMPO_ERROR,
    enviar: (d) => {
      const cuerpo = {
        tipo: 'Preventivo', id_equipo: Number(d.id_equipo), criterio: d.criterio,
        fecha_inicio: d.fecha_inicio, fecha_fin: d.fecha_fin,
      };
      if (d.criterio === 'Uso') cuerpo.dias_uso_limite = Number(d.dias_uso_limite);
      if (d.id_proveedor) cuerpo.id_proveedor = Number(d.id_proveedor);
      if (d.observaciones.trim()) cuerpo.observaciones = d.observaciones.trim();
      return api.post('mantenimiento', cuerpo);
    },
  });
  if (ok) { toast('Mantenimiento preventivo programado.'); recargar(); }
}

async function registrarCorrectivo(recargar) {
  const [equipos, proveedores] = await Promise.all([opcionesEquipo((e) => e.estado === 'Mantenimiento'), opcionesProveedor()]);
  if (!equipos || !proveedores) return;
  if (equipos.length === 0) {
    toast('No hay equipos en estado Mantenimiento. Un correctivo se registra para un equipo que ya está en Mantenimiento (por ejemplo, por daño en una devolución).', 'warning');
    return;
  }
  const ok = await abrirFormulario({
    titulo: 'Registrar mantenimiento correctivo',
    aviso: 'Para equipos que ya están en estado Mantenimiento. Si la devolución abrió el correctivo, complete sus datos con "Editar".',
    textoGuardar: 'Registrar',
    campos: [
      { nombre: 'id_equipo', etiqueta: 'Equipo', tipo: 'select', requerido: true, opciones: equipos },
      { nombre: 'falla', etiqueta: 'Falla o daño', tipo: 'texto', requerido: true, max: 500 },
      {
        nombre: 'fecha_inicio', etiqueta: 'Fecha de ingreso', tipo: 'fecha',
        validar: (v) => (v > hoy() ? 'No puede ser una fecha futura.' : null), ayuda: 'Opcional; por defecto, hoy.',
      },
      campoProveedor(proveedores),
    ],
    campoDeError: CAMPO_ERROR,
    enviar: (d) => {
      const cuerpo = { tipo: 'Correctivo', id_equipo: Number(d.id_equipo), falla: d.falla.trim() };
      if (d.fecha_inicio) cuerpo.fecha_inicio = d.fecha_inicio;
      if (d.id_proveedor) cuerpo.id_proveedor = Number(d.id_proveedor);
      return api.post('mantenimiento', cuerpo);
    },
  });
  if (ok) { toast('Mantenimiento correctivo registrado.'); recargar(); }
}

/** Botón "Nuevo": el Administrador elige el tipo; Bodega solo puede registrar correctivos. */
function elegirTipo({ recargar }, esAdmin) {
  if (!esAdmin) return registrarCorrectivo(recargar);
  const m = abrirModal('Nuevo mantenimiento');
  m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cancelar'));
  const opcion = (titulo, texto, iconoNombre, accion) => {
    const b = crear('button', { type: 'button', class: 'btn btn-light border text-start p-3 w-100 mb-2' }, [
      crear('div', { class: 'fw-semibold' }, [icono(iconoNombre, 'me-2'), titulo]),
      crear('div', { class: 'small text-secondary' }, texto),
    ]);
    b.addEventListener('click', () => { m.alCerrar(accion); m.cerrar(); });
    return b;
  };
  m.cuerpo.append(
    opcion('Programar preventivo', 'Revisión planificada por fecha o por días de uso. Bloquea el equipo en esas fechas.', 'bi-calendar-check', () => programarPreventivo(recargar)),
    opcion('Registrar correctivo', 'Reparación de un equipo dañado que ya está en Mantenimiento.', 'bi-tools', () => registrarCorrectivo(recargar))
  );
  return null;
}

// ---------------------------------------------------------------------
//  Acciones por fila
// ---------------------------------------------------------------------
async function editar(filaLista, recargar) {
  // La lista no trae la falla/observaciones: se pide el detalle para no borrarla al guardar.
  const [proveedores, det] = await Promise.all([opcionesProveedor(), api.get(`mantenimiento/${filaLista.id_mantenimiento}`)]);
  if (!proveedores) return;
  if (!det.ok) { toast(det.mensaje, 'danger'); return; }
  const fila = { ...filaLista, ...det.data };
  const prev = fila.tipo === 'Preventivo';
  const campos = [
    campoProveedor(proveedores),
    { nombre: 'falla', etiqueta: prev ? 'Observaciones' : 'Falla o daño', tipo: 'texto', max: 500, requerido: !prev },
  ];
  if (prev) {
    campos.push(
      { nombre: 'criterio', etiqueta: 'Criterio', tipo: 'select', requerido: true, opciones: [{ valor: 'Fecha', texto: 'Por fecha' }, { valor: 'Uso', texto: 'Por días de uso' }] },
      {
        nombre: 'dias_uso_limite', etiqueta: 'Días de uso límite', tipo: 'numero', max: 5, validarVacio: true,
        validar: (v, d) => {
          if (d.criterio === 'Uso' && v === '') return 'Obligatorio con criterio por días de uso.';
          if (v === '') return null;
          return /^\d+$/.test(v) && Number(v) > 0 && Number(v) <= 99999 ? null : 'Entero entre 1 y 99999.';
        },
      },
      { nombre: 'fecha_inicio', etiqueta: 'Fecha de inicio', tipo: 'fecha', requerido: true },
      { nombre: 'fecha_fin', etiqueta: 'Fecha de fin', tipo: 'fecha', requerido: true, validar: (v, d) => (d.fecha_inicio && v < d.fecha_inicio ? 'No puede ser anterior a la fecha de inicio.' : null) },
    );
  }
  const ok = await abrirFormulario({
    titulo: `Editar ${fila.tipo.toLowerCase()} · ${fila.codigo}`,
    textoGuardar: 'Guardar cambios',
    campos,
    valores: {
      id_proveedor: fila.id_proveedor ?? '', falla: fila.falla ?? '', criterio: fila.criterio ?? 'Fecha',
      dias_uso_limite: fila.dias_uso_limite ?? '', fecha_inicio: fechaCorta(fila.fecha_inicio), fecha_fin: fechaCorta(fila.fecha_fin),
    },
    campoDeError: CAMPO_ERROR,
    enviar: (d) => {
      const cuerpo = { id_proveedor: d.id_proveedor ? Number(d.id_proveedor) : null, falla: d.falla.trim() || null };
      if (prev) {
        cuerpo.criterio = d.criterio;
        cuerpo.dias_uso_limite = d.criterio === 'Uso' ? Number(d.dias_uso_limite) : null;
        cuerpo.fecha_inicio = d.fecha_inicio;
        cuerpo.fecha_fin = d.fecha_fin;
      }
      return api.put(`mantenimiento/${fila.id_mantenimiento}`, cuerpo);
    },
  });
  if (ok) { toast('Mantenimiento actualizado.'); recargar(); }
}

async function iniciar(fila, recargar) {
  const si = await confirmar('Iniciar mantenimiento', `El equipo ${fila.codigo} pasará a estado Mantenimiento y no se podrá reservar.`, { textoOk: 'Iniciar' });
  if (!si) return;
  const r = await api.patch(`mantenimiento/iniciar/${fila.id_mantenimiento}`);
  toast(r.mensaje, r.ok ? 'success' : 'danger');
  if (r.ok) { avisarAdvertencias(r.data); recargar(); }
}

async function finalizar(fila, recargar, esAdmin) {
  const proveedores = await opcionesProveedor();
  if (!proveedores) return;
  const ok = await abrirFormulario({
    titulo: `Finalizar mantenimiento · ${fila.codigo}`,
    aviso: esAdmin
      ? 'El equipo vuelve a Disponible. El costo no puede ser mayor al costo de adquisición del equipo (RN-09) salvo autorización del Administrador.'
      : 'El equipo vuelve a Disponible. Si el costo supera el costo de adquisición del equipo, solo el Administrador puede finalizarlo.',
    textoGuardar: 'Finalizar',
    campos: [
      { nombre: 'costo', etiqueta: 'Costo total (L)', tipo: 'numero', requerido: true, max: 11, validar: errorMonto, ayuda: 'Puede ser 0.' },
      { nombre: 'fecha_fin', etiqueta: 'Fecha de salida', tipo: 'fecha', validar: (v) => (v > hoy() ? 'No puede ser futura.' : null), ayuda: 'Opcional; por defecto, hoy.' },
      campoProveedor(proveedores),
    ],
    valores: { id_proveedor: fila.id_proveedor ?? '' },
    campoDeError: CAMPO_ERROR,
    enviar: (d) => {
      const cuerpo = { costo: Number(d.costo) };
      if (d.fecha_fin) cuerpo.fecha_fin = d.fecha_fin;
      if (d.id_proveedor) cuerpo.id_proveedor = Number(d.id_proveedor);
      return api.patch(`mantenimiento/finalizar/${fila.id_mantenimiento}`, cuerpo);
    },
  });
  if (ok) { toast('Mantenimiento finalizado; el equipo quedó Disponible.'); recargar(); }
}

async function darDeBaja(fila, recargar) {
  const ok = await abrirFormulario({
    titulo: `Dar de baja el equipo ${fila.codigo}`,
    aviso: 'El equipo no tiene reparación posible y sale del inventario. No se puede si tiene reservas pendientes.',
    textoGuardar: 'Dar de baja',
    campos: [{ nombre: 'motivo', etiqueta: 'Motivo', tipo: 'texto', requerido: true, max: 200 }],
    campoDeError: CAMPO_ERROR,
    enviar: (d) => api.patch(`mantenimiento/baja/${fila.id_mantenimiento}`, { motivo: d.motivo.trim() }),
  });
  if (ok) { toast('Equipo dado de baja.'); recargar(); }
}

async function cancelar(fila, recargar) {
  const si = await confirmar('Cancelar mantenimiento', `Se cancela el mantenimiento programado de ${fila.codigo} y el equipo se libera para reservas. Queda en el historial como Cancelado.`, { textoOk: 'Cancelar mantenimiento', peligro: true });
  if (!si) return;
  const r = await api.delete(`mantenimiento/${fila.id_mantenimiento}`);
  toast(r.mensaje, r.ok ? 'success' : 'danger');
  if (r.ok) recargar();
}

/** Historial de mantenimientos de un equipo (con costo acumulado). */
async function abrirHistorial(fila) {
  const m = abrirModal(`Historial · ${fila.codigo}`, { tamano: 'modal-xl' });
  m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));
  const r = await api.get(`mantenimiento/equipo/${fila.id_equipo}`);
  if (!r.ok) {
    const caja = crear('div');
    mostrarAlerta(caja, 'danger', r.mensaje);
    m.cuerpo.replaceChildren(caja);
    return;
  }
  const d = r.data;
  const lista = Array.isArray(d.mantenimientos) ? d.mantenimientos : [];
  const celda = (t, v) => crear('div', { class: 'col-6 col-md-3' }, [crear('div', { class: 'text-secondary small' }, t), crear('div', { class: 'fw-medium' }, v instanceof Node ? v : String(v ?? '—'))]);
  const filas = lista.map((x) => crear('tr', {}, [
    crear('td', {}, insigniaTipo(x.tipo)),
    crear('td', {}, `${fechaCorta(x.fecha_inicio)} → ${fechaCorta(x.fecha_fin) || '—'}`),
    crear('td', { class: 'd-none d-md-table-cell' }, x.falla || '—'),
    crear('td', {}, insigniaEstado(x.estado)),
    crear('td', {}, formatearMoneda(x.costo)),
    crear('td', { class: 'd-none d-md-table-cell' }, x.proveedor || '—'),
  ]));
  m.cuerpo.replaceChildren(
    crear('div', { class: 'row g-3 mb-3' }, [
      celda('Equipo', `${d.codigo} · ${d.nombre}`), celda('Estado actual', d.estado),
      celda('Costo de adquisición', formatearMoneda(d.costo_adquisicion)), celda('Costo acumulado en mantenimiento', formatearMoneda(d.costo_acumulado)),
      celda('Días de uso acumulados', d.dias_uso_acumulados), celda('Total de mantenimientos', d.total_mantenimientos),
    ]),
    lista.length === 0
      ? crear('p', { class: 'text-secondary mb-0' }, 'Este equipo no tiene mantenimientos.')
      : crear('div', { class: 'table-responsive' }, crear('table', { class: 'table align-middle av-tabla' }, [
        crear('thead', {}, crear('tr', {}, ['Tipo', 'Fechas', 'Falla / observaciones', 'Estado', 'Costo', 'Proveedor'].map((t, i) => crear('th', { scope: 'col', class: i === 2 || i === 5 ? 'd-none d-md-table-cell' : '' }, t)))),
        crear('tbody', {}, filas),
      ]))
  );
}

// ---------------------------------------------------------------------
//  Configuración de las listas (las pinta crud.js)
// ---------------------------------------------------------------------
function configMantenimientos(sesion) {
  const esAdmin = sesion.idRol === 1;
  const puedeTocar = (f) => esAdmin || f.tipo === 'Correctivo';
  return {
    titulo: 'Mantenimientos',
    singular: 'mantenimiento',
    plural: 'mantenimientos',
    sinTitulo: true,
    subtitulo: 'Preventivos programados y correctivos de los equipos.',
    ruta: 'mantenimiento',
    idCampo: 'id_mantenimiento',
    placeholderBuscar: 'Buscar por código, equipo o proveedor…',
    transformar: (filas) => filas.map((f) => ({ ...f, proveedor_txt: f.proveedor ?? '' })),

    columnas: [
      { campo: 'codigo', titulo: 'Equipo', render: (f) => crear('span', {}, [crear('span', { class: 'fw-semibold' }, f.codigo), crear('div', { class: 'small text-secondary' }, f.equipo)]) },
      { campo: 'tipo', titulo: 'Tipo', render: (f) => insigniaTipo(f.tipo) },
      { campo: 'fecha_inicio', titulo: 'Fechas', ocultarMovil: true, render: (f) => crear('span', { class: 'text-nowrap' }, `${fechaCorta(f.fecha_inicio)} → ${fechaCorta(f.fecha_fin) || '—'}`) },
      { campo: 'criterio', titulo: 'Criterio', ocultarMovil: true, render: (f) => (f.criterio ? (f.criterio === 'Uso' ? `Por uso (${f.dias_uso_limite} días)` : 'Por fecha') : '—') },
      { campo: 'estado', titulo: 'Estado', render: (f) => insigniaEstado(f.estado) },
      { campo: 'costo', titulo: 'Costo', ocultarMovil: true, render: (f) => crear('span', { class: 'text-nowrap' }, formatearMoneda(f.costo)) },
      { campo: 'proveedor', titulo: 'Proveedor', ocultarMovil: true, render: (f) => f.proveedor || '—' },
    ],
    buscar: ['codigo', 'equipo', 'proveedor_txt'],
    filtros: [
      { campo: 'estado', etiqueta: 'Estado', opciones: ['Programado', 'En proceso', 'Finalizado', 'Cancelado'].map((v) => ({ valor: v, texto: v })) },
      { campo: 'tipo', etiqueta: 'Tipo', opciones: [{ valor: 'Preventivo', texto: 'Preventivo' }, { valor: 'Correctivo', texto: 'Correctivo' }] },
    ],

    acciones: { crear: true, editar: false },
    campos: [],
    alCrear: (ctx) => elegirTipo(ctx, esAdmin),

    accionesFila: [
      { icono: 'bi-clock-history', titulo: 'Historial del equipo', ejecutar: (f) => abrirHistorial(f) },
      {
        icono: 'bi-pencil', titulo: 'Editar datos',
        visible: (f) => ['Programado', 'En proceso'].includes(f.estado) && puedeTocar(f),
        ejecutar: (f, { recargar }) => editar(f, recargar),
      },
      {
        icono: 'bi-play-circle', titulo: 'Iniciar mantenimiento', clase: 'text-primary',
        visible: (f) => esAdmin && f.estado === 'Programado',
        deshabilitado: (f) => (fechaCorta(f.fecha_inicio) > hoy() ? `Programado para el ${fechaCorta(f.fecha_inicio)}; aún no se puede iniciar` : null),
        ejecutar: (f, { recargar }) => iniciar(f, recargar),
      },
      {
        icono: 'bi-check2-circle', titulo: 'Finalizar', clase: 'text-success',
        visible: (f) => f.estado === 'En proceso' && puedeTocar(f),
        ejecutar: (f, { recargar }) => finalizar(f, recargar, esAdmin),
      },
      {
        icono: 'bi-arrow-down-circle', titulo: 'Dar de baja el equipo', clase: 'text-danger',
        visible: (f) => esAdmin && f.estado === 'En proceso' && f.tipo === 'Correctivo',
        ejecutar: (f, { recargar }) => darDeBaja(f, recargar),
      },
      {
        icono: 'bi-x-circle', titulo: 'Cancelar programado', clase: 'text-danger',
        visible: (f) => esAdmin && f.estado === 'Programado',
        ejecutar: (f, { recargar }) => cancelar(f, recargar),
      },
    ],
  };
}

function configProveedores() {
  return {
    titulo: 'Proveedores',
    singular: 'proveedor',
    plural: 'proveedores',
    sinTitulo: true,
    subtitulo: 'Talleres y servicios técnicos que atienden los mantenimientos.',
    ruta: 'mantenimiento/proveedor',
    idCampo: 'id_proveedor',
    placeholderBuscar: 'Buscar proveedor…',
    columnas: [
      { campo: 'nombre', titulo: 'Nombre', render: (f) => crear('span', { class: 'fw-semibold' }, f.nombre) },
      { campo: 'telefono', titulo: 'Teléfono', ocultarMovil: true },
      { campo: 'correo', titulo: 'Correo', ocultarMovil: true },
    ],
    buscar: ['nombre', 'telefono', 'correo'],
    acciones: { crear: true, editar: false },
    campos: [
      { nombre: 'nombre', etiqueta: 'Nombre', tipo: 'texto', requerido: true, max: 100, ayuda: 'Único. Máx. 100 caracteres.' },
      { nombre: 'telefono', etiqueta: 'Teléfono', tipo: 'texto', max: 20, patron: /^[0-9+() -]+$/, mensajePatron: 'Solo números, espacios, + , - y paréntesis.' },
      { nombre: 'correo', etiqueta: 'Correo', tipo: 'correo', max: 100, validar: (v) => (v && !esCorreoValido(v) ? 'Ingrese un correo válido.' : null) },
    ],
    cuerpoCrear: (d) => ({
      nombre: d.nombre.trim(),
      ...(d.telefono.trim() ? { telefono: d.telefono.trim() } : {}),
      ...(d.correo.trim() ? { correo: d.correo.trim() } : {}),
    }),
    campoDeError: (m) => (/nombre|existe|duplic/i.test(m) ? 'nombre' : /tel/i.test(m) ? 'telefono' : /correo/i.test(m) ? 'correo' : null),
  };
}

// ---------------------------------------------------------------------
//  Pantalla con pestañas
// ---------------------------------------------------------------------
export function montar(contenedor, sesion) {
  const paneLista = crear('div', { class: 'tab-pane fade show active', id: 'tabMant', role: 'tabpanel', tabindex: '0' });
  const paneProv = crear('div', { class: 'tab-pane fade', id: 'tabProv', role: 'tabpanel', tabindex: '0' });
  const pestana = (id, texto, iconoNombre, activa) => crear('li', { class: 'nav-item', role: 'presentation' },
    crear('button', {
      class: `nav-link${activa ? ' active' : ''}`, id: `${id}-btn`, type: 'button', role: 'tab',
      'data-bs-toggle': 'tab', 'data-bs-target': `#${id}`, 'aria-controls': id, 'aria-selected': activa ? 'true' : 'false',
    }, [icono(iconoNombre, 'me-2'), texto]));

  const nota = crear('div', { class: 'mb-3' });
  if (sesion.idRol !== 1) mostrarAlerta(nota, 'info', 'Bodega registra, edita y finaliza mantenimientos correctivos. Programar preventivos, iniciar, dar de baja y cancelar los hace el Administrador.');

  contenedor.replaceChildren(
    crear('div', { class: 'mb-3' }, [
      crear('h1', { class: 'h3 fw-semibold mb-1' }, 'Mantenimiento'),
      crear('p', { class: 'text-secondary mb-0' }, 'Preventivo y correctivo de equipos, con su historial y proveedores.'),
    ]),
    ...(sesion.idRol !== 1 ? [nota] : []),
    crear('ul', { class: 'nav nav-tabs mb-3', role: 'tablist' }, [
      pestana('tabMant', 'Mantenimientos', 'bi-wrench', true),
      pestana('tabProv', 'Proveedores', 'bi-truck', false),
    ]),
    crear('div', { class: 'tab-content' }, [paneLista, paneProv])
  );

  iniciarCrud(paneLista, configMantenimientos(sesion), sesion);
  let provListos = false;
  contenedor.querySelector('#tabProv-btn').addEventListener('shown.bs.tab', () => {
    if (provListos) return;
    provListos = true;
    iniciarCrud(paneProv, configProveedores(), sesion);
  });
}
