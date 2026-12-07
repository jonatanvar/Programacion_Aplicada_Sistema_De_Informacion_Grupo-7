// modulos/bodega_comun.js — piezas compartidas por Salida, Devolución y Liquidación (CU-13, CU-14, CU-15).
// No es un módulo del menú: lo importan bodega_salida.js, bodega_devolucion.js y bodega_liquidacion.js.

import { iniciarCrud } from '../crud.js';
import { crear, insignia, formatearMoneda, formatearFechaHora } from '../ui.js';

export const CONDICIONES = [
  { valor: 'Bueno', texto: 'Bueno' },
  { valor: 'Regular', texto: 'Regular' },
  { valor: 'Danado', texto: 'Dañado' },
];
export const FORMAS_PAGO = ['Efectivo', 'Transferencia', 'Tarjeta'];

export const icono = (nombre, extra = '') => crear('i', { class: `bi ${nombre} ${extra}`.trim(), 'aria-hidden': 'true' });

const TIPO_ESTADO_RESERVA = {
  Confirmada: 'primary', 'En curso': 'warning', Finalizada: 'success', Cancelada: 'secondary',
};
export const insigniaReserva = (estado) => insignia(estado || '—', TIPO_ESTADO_RESERVA[estado] || 'secondary');

export const fechaCorta = (v) => String(v ?? '').slice(0, 10) || '—';

/** "Operaciones S.A. · 2026-12-15 → 2026-12-17" */
export const periodo = (r) => `${fechaCorta(r.fecha_inicio)} → ${fechaCorta(r.fecha_fin)}`;

/** Texto de equipo "OPE-001 · Micrófono" */
export const equipoTexto = (e) => `${e.codigo} · ${e.nombre ?? e.equipo ?? ''}`.trim();

/** Estado del equipo (Disponible, Alquilado, Mantenimiento, Baja) como etiqueta. */
export function insigniaEstadoEquipo(estado) {
  const tipo = { Disponible: 'success', Alquilado: 'primary', Mantenimiento: 'warning', Baja: 'danger' }[estado] || 'secondary';
  return insignia(estado || '—', tipo);
}

/** Pequeña tarjeta con un dato (etiqueta arriba, valor abajo). */
export function dato(etiqueta, valor, clase = '') {
  return crear('div', { class: 'col-6 col-md-3' }, [
    crear('div', { class: 'text-secondary small' }, etiqueta),
    crear('div', { class: `fw-medium ${clase}`.trim() }, valor instanceof Node ? valor : String(valor ?? '—')),
  ]);
}

/** Encabezado del contrato (cliente, fechas, depósito) que comparten las tres pantallas. */
export function encabezadoReserva(r) {
  return crear('div', { class: 'row g-3 mb-3' }, [
    dato('Reserva', `#${r.id_reserva}`),
    dato('Cliente', r.cliente),
    dato('Periodo', periodo(r)),
    dato('Estado', insigniaReserva(r.estado)),
    ...(r.total !== undefined ? [dato('Total', formatearMoneda(r.total))] : []),
    ...(r.anticipo !== undefined ? [dato('Anticipo', formatearMoneda(r.anticipo))] : []),
    dato('Depósito de garantía', formatearMoneda(r.deposito_garantia)),
  ]);
}

/**
 * Lista de reservas por atender, pintada con crud.js (buscador, paginación, "Actualizar").
 * Solo muestra las reservas cuyo estado esté en `estados`.
 * accion: { icono, titulo, ejecutar(fila, {recargar}) }
 */
export function listaReservas(contenedor, sesion, { estados, plural, subtitulo, accion }) {
  return iniciarCrud(contenedor, {
    titulo: 'Reservas',
    singular: 'reserva',
    plural,
    sinTitulo: true,
    subtitulo,
    ruta: 'reserva',
    idCampo: 'id_reserva',
    placeholderBuscar: 'Buscar por cliente o número de reserva…',
    transformar: (filas) => filas
      .filter((f) => estados.includes(f.estado))
      .map((f) => ({ ...f, numero: String(f.id_reserva) })),
    columnas: [
      { campo: 'id_reserva', titulo: 'Reserva', render: (f) => crear('span', { class: 'fw-semibold' }, `#${f.id_reserva}`) },
      { campo: 'cliente', titulo: 'Cliente' },
      { campo: 'fecha_inicio', titulo: 'Periodo', ocultarMovil: true, render: periodo },
      { campo: 'estado', titulo: 'Estado', render: (f) => insigniaReserva(f.estado) },
      { campo: 'deposito_garantia', titulo: 'Depósito', ocultarMovil: true, render: (f) => formatearMoneda(f.deposito_garantia) },
    ],
    buscar: ['cliente', 'numero'],
    acciones: { crear: false, editar: false },
    campos: [],
    accionesFila: [{ icono: accion.icono, titulo: accion.titulo, clase: 'text-primary', ejecutar: accion.ejecutar }],
  }, sesion);
}

/** Historial (lista de solo lectura) de salidas/devoluciones con ver detalle opcional. */
export function listaHistorial(contenedor, sesion, cfg) {
  return iniciarCrud(contenedor, {
    singular: 'registro',
    sinTitulo: true,
    acciones: { crear: false, editar: false },
    campos: [],
    ...cfg,
  }, sesion);
}

export const textoFecha = (f) => formatearFechaHora(f.fecha_hora);

// ---------------------------------------------------------------------
//  Fotos: el backend solo guarda la RUTA (no sube el archivo).
//  El usuario elige archivos con el selector y se envía "uploads/<tipo>/<nombre>".
// ---------------------------------------------------------------------
const EXT_FOTO = /\.(jpe?g|png|webp)$/i;
export const MAX_FOTOS = 10;

/** Deja el nombre del archivo seguro: sin espacios, tildes ni caracteres raros. */
export function nombreSeguro(nombre) {
  const limpio = nombre.normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/[^A-Za-z0-9._-]+/g, '_').replace(/\.{2,}/g, '.');
  return limpio.slice(-120);
}

/**
 * Selector de fotos. carpeta: 'salida' | 'devolucion'.
 * Devuelve { grupo, rutas() , error() }.
 */
export function selectorFotos(carpeta) {
  const entrada = crear('input', { type: 'file', class: 'form-control', accept: '.jpg,.jpeg,.png,.webp', multiple: true, id: `fotos_${carpeta}_${Date.now()}` });
  const feedback = crear('div', { class: 'invalid-feedback' });
  const lista = crear('ul', { class: 'small text-secondary mb-0 mt-2 ps-3' });
  const grupo = crear('div', { class: 'mb-3' }, [
    crear('label', { for: entrada.id, class: 'form-label fw-medium small' }, `Fotos (opcional, hasta ${MAX_FOTOS})`),
    entrada,
    feedback,
    crear('div', { class: 'form-text' }, 'Formatos .jpg, .jpeg, .png o .webp. El sistema registra el nombre de la foto como evidencia.'),
    lista,
  ]);

  const nombres = () => Array.from(entrada.files || []).map((a) => a.name);
  const problema = () => {
    const n = nombres();
    if (n.length > MAX_FOTOS) return `Seleccione máximo ${MAX_FOTOS} fotos.`;
    const mala = n.find((x) => !EXT_FOTO.test(x));
    return mala ? `"${mala}" no es una imagen .jpg, .jpeg, .png o .webp.` : null;
  };
  const rutas = () => nombres().map((x) => `uploads/${carpeta}/${nombreSeguro(x)}`);

  entrada.addEventListener('change', () => {
    const e = problema();
    entrada.classList.toggle('is-invalid', !!e);
    feedback.textContent = e || '';
    lista.replaceChildren(...rutas().map((r) => crear('li', {}, r)));
  });
  return {
    grupo,
    rutas,
    error: () => {
      const e = problema();
      entrada.classList.toggle('is-invalid', !!e);
      feedback.textContent = e || '';
      return e;
    },
  };
}

/** Si quedó otro modal abierto debajo, Bootstrap quita el bloqueo del scroll: lo restituimos. */
export function mantenerBloqueo() {
  if (document.querySelector('.modal.show')) document.body.classList.add('modal-open');
}

// ---------------------------------------------------------------------
//  Formulario de registro de un equipo (lo usan Salida y Devolución)
// ---------------------------------------------------------------------
import { abrirModal, mostrarAlerta, setCargando, avisarAdvertencias } from '../ui.js';

/**
 * Abre el formulario para registrar la salida o la devolución de UN equipo.
 * tipo: 'salida' | 'devolucion'
 * enviar(cuerpo) → respuesta de api (ok, mensaje, data). Devuelve una promesa con la respuesta ok o null.
 */
export function formularioEquipo({ tipo, reserva, equipo, enviar }) {
  const esSalida = tipo === 'salida';
  return new Promise((resolver) => {
    const m = abrirModal(`${esSalida ? 'Salida' : 'Devolución'} de ${equipo.codigo}`);
    let resultado = null;
    const alerta = crear('div', { class: 'mb-3', 'aria-live': 'polite' });

    const condicion = crear('select', { class: 'form-select', id: 'be_condicion' },
      CONDICIONES.map((o) => crear('option', { value: o.valor }, o.texto)));
    const accesorios = crear('textarea', { class: 'form-control', id: 'be_accesorios', rows: 2, maxlength: 5000 });
    const observ = crear('textarea', { class: 'form-control', id: 'be_obs', rows: 2, maxlength: 5000 });
    const fotos = selectorFotos(tipo);

    const campo = (etiqueta, control, id, ayuda) => crear('div', { class: 'mb-3' }, [
      crear('label', { for: id, class: 'form-label fw-medium small' }, etiqueta),
      control,
      ayuda ? crear('div', { class: 'form-text' }, ayuda) : null,
    ].filter(Boolean));

    const resumen = crear('div', { class: 'rounded bg-light border p-2 mb-3 small' }, [
      crear('div', { class: 'fw-semibold' }, equipoTexto(equipo)),
      crear('div', { class: 'text-secondary' }, `Reserva #${reserva.id_reserva} · ${reserva.cliente}`),
    ]);
    if (!esSalida && equipo.condicion_salida) {
      resumen.append(crear('div', { class: 'text-secondary' },
        `Salió en condición: ${equipo.condicion_salida}${equipo.accesorios_salida ? ` · Accesorios: ${equipo.accesorios_salida}` : ''}`));
    }

    const form = crear('form', { novalidate: true, autocomplete: 'off', id: 'form_equipo_bodega' });
    form.append(alerta, resumen,
      campo('Condición del equipo *', condicion, 'be_condicion'),
      campo('Accesorios', accesorios, 'be_accesorios', esSalida ? 'Ej. cable, estuche, baterías.' : 'Accesorios que regresan con el equipo.'));

    let chkDano; let chkFalt; let descripcion; let firma;
    if (esSalida) {
      form.append(campo('Observaciones', observ, 'be_obs'));
    } else {
      chkDano = crear('input', { type: 'checkbox', class: 'form-check-input', id: 'be_dano' });
      chkFalt = crear('input', { type: 'checkbox', class: 'form-check-input', id: 'be_falt' });
      descripcion = crear('textarea', { class: 'form-control', id: 'be_desc', rows: 2, maxlength: 5000 });
      const descGrupo = campo('Descripción del daño o faltante *', descripcion, 'be_desc', 'Obligatoria si marca daño o faltante. Con daño también se exige al menos una foto.');
      descGrupo.append(crear('div', { class: 'invalid-feedback' }));
      descGrupo.hidden = true;
      const alternar = () => { descGrupo.hidden = !(chkDano.checked || chkFalt.checked); };
      descripcion.addEventListener('input', () => descripcion.classList.remove('is-invalid'));
      chkDano.addEventListener('change', alternar);
      chkFalt.addEventListener('change', alternar);
      form.append(
        crear('div', { class: 'mb-3 d-flex flex-wrap gap-4' }, [
          crear('div', { class: 'form-check' }, [chkDano, crear('label', { class: 'form-check-label', for: 'be_dano' }, 'El equipo tiene daño')]),
          crear('div', { class: 'form-check' }, [chkFalt, crear('label', { class: 'form-check-label', for: 'be_falt' }, 'Falta algún accesorio o pieza')]),
        ]),
        descGrupo
      );
    }
    form.append(fotos.grupo);

    if (esSalida) {
      firma = crear('input', { type: 'checkbox', class: 'form-check-input', id: 'be_firma' });
      form.append(crear('div', { class: 'form-check mb-2' }, [
        firma,
        crear('label', { class: 'form-check-label', for: 'be_firma' }, 'El cliente firmó la recepción del equipo *'),
        crear('div', { class: 'invalid-feedback' }),
      ]));
    }

    const btn = crear('button', { type: 'submit', class: 'btn btn-primary', form: 'form_equipo_bodega' }, esSalida ? 'Registrar salida' : 'Registrar devolución');
    m.cuerpo.append(form);
    m.pie.append(crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cancelar'), btn);

    form.addEventListener('submit', async (ev) => {
      ev.preventDefault();
      alerta.replaceChildren();
      const eFoto = fotos.error();
      if (eFoto) return;
      if (!esSalida && chkDano.checked && fotos.rutas().length === 0) {
        mostrarAlerta(alerta, 'danger', 'Con daño debe adjuntar al menos una foto.');
        return;
      }
      if (esSalida && !firma.checked) {
        mostrarAlerta(alerta, 'danger', 'La salida no se registra si el cliente no firma la recepción.');
        return;
      }
      if (!esSalida && (chkDano.checked || chkFalt.checked) && descripcion.value.trim() === '') {
        descripcion.classList.add('is-invalid');
        mostrarAlerta(alerta, 'danger', 'Con daño o faltante debe describirlo.');
        return;
      }
      const cuerpo = {
        id_reserva: reserva.id_reserva,
        codigo: equipo.codigo,
        condicion: condicion.value,
        accesorios: accesorios.value.trim() || null,
      };
      const rutas = fotos.rutas();
      if (rutas.length) cuerpo.fotos = rutas;
      if (esSalida) {
        cuerpo.observaciones = observ.value.trim() || null;
        cuerpo.firma_cliente = true;
      } else {
        cuerpo.hay_dano = chkDano.checked;
        cuerpo.hay_faltante = chkFalt.checked;
        if (chkDano.checked || chkFalt.checked) cuerpo.descripcion = descripcion.value.trim();
      }
      setCargando(btn, true, 'Guardando…');
      const r = await enviar(cuerpo);
      setCargando(btn, false);
      if (!r.ok) {
        mostrarAlerta(alerta, 'danger', r.mensaje);
        return;
      }
      resultado = r;
      avisarAdvertencias(r.data);
      m.cerrar();
    });

    m.alCerrar(() => { mantenerBloqueo(); resolver(resultado); });
  });
}
