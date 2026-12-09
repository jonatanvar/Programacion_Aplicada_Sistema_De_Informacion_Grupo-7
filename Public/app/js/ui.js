// ui.js — piezas de interfaz reutilizables.
// (nunca innerHTML) para evitar XSS.

/** Crea un elemento: crear('div', {class:'x', 'data-id': 5}, 'texto' | [hijos]) */
export function crear(etiqueta, atributos = {}, hijos = []) {
  const el = document.createElement(etiqueta);
  for (const [k, v] of Object.entries(atributos)) {
    if (v === false || v === null || v === undefined) continue;
    if (k === 'class') el.className = v;
    else if (k.startsWith('on') && typeof v === 'function') {
      el.addEventListener(k.slice(2).toLowerCase(), v); // onClick → "click"
    }
    else el.setAttribute(k, v === true ? '' : String(v));
  }
  const lista = Array.isArray(hijos) ? hijos : [hijos];
  for (const h of lista) {
    el.append(h instanceof Node ? h : document.createTextNode(String(h)));
  }
  return el;
}

const ICONOS_ALERTA = {
  danger: 'bi-exclamation-triangle',
  warning: 'bi-exclamation-triangle',
  info: 'bi-info-circle',
  success: 'bi-check-circle',
};

/** Muestra (o reemplaza) una alerta dentro de un contenedor. tipo: danger|warning|info|success */
export function mostrarAlerta(contenedor, tipo, texto) {
  const alerta = crear('div', { class: `alert alert-${tipo} av-alerta d-flex align-items-start gap-2 mb-0`, role: 'alert' }, [
    crear('i', { class: `bi ${ICONOS_ALERTA[tipo] || 'bi-info-circle'} flex-shrink-0`, 'aria-hidden': 'true' }),
    crear('span', {}, texto),
  ]);
  contenedor.replaceChildren(alerta);
}

export function limpiarAlerta(contenedor) {
  contenedor.replaceChildren();
}

/** Botón con estado "cargando". Guarda el contenido original para restaurarlo. */
export function setCargando(boton, cargando, textoCargando = 'Cargando…') {
  if (cargando) {
    boton.dataset.original = boton.innerHTML; // contenido propio del HTML, no de la API
    boton.disabled = true;
    boton.replaceChildren(
      crear('span', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }),
      document.createTextNode(textoCargando)
    );
  } else {
    if (boton.dataset.original !== undefined) boton.innerHTML = boton.dataset.original;
    boton.disabled = false;
    delete boton.dataset.original;
  }
}

/** Marca/desmarca un campo con error de validación (Bootstrap). */
export function marcarInvalido(input, invalido) {
  input.classList.toggle('is-invalid', invalido);
}

/** Notificación breve (toast) en la esquina. tipo: success|danger|warning|info */
export function toast(texto, tipo = 'success', duracionMs = tipo === 'warning' ? 9000 : 4000) {
  let zona = document.getElementById('av-toasts');
  if (!zona) {
    zona = crear('div', { id: 'av-toasts', class: 'toast-container position-fixed top-0 end-0 p-3' });
    document.body.append(zona);
  }
  const t = crear('div', { class: `toast align-items-center text-bg-${tipo} border-0`, role: 'status', 'aria-live': 'polite' }, [
    crear('div', { class: 'd-flex' }, [
      crear('div', { class: 'toast-body' }, texto),
      crear('button', { type: 'button', class: `btn-close ${tipo === 'warning' ? '' : 'btn-close-white'} me-2 m-auto`.replace('  ', ' '), 'data-bs-dismiss': 'toast', 'aria-label': 'Cerrar' }),
    ]),
  ]);
  zona.append(t);
  t.addEventListener('hidden.bs.toast', () => t.remove());
  new window.bootstrap.Toast(t, { delay: duracionMs }).show();
}

/**
 * La API devuelve advertencias (no errores) dentro de data: { advertencia: '…' } o
 * { advertencias: ['…', '…'] }. Devuelve la lista de textos (vacía si no hay).
 */
export function extraerAvisos(data) {
  if (!data || typeof data !== 'object') return [];
  if (Array.isArray(data.advertencias)) return data.advertencias.map(String);
  if (typeof data.advertencia === 'string' && data.advertencia) return [data.advertencia];
  return [];
}

/** Muestra cada advertencia de la API como aviso amarillo. */
export function avisarAdvertencias(data) {
  for (const texto of extraerAvisos(data)) toast(texto, 'warning');
}

/** Modal de confirmación. Devuelve una promesa: true si confirma, false si cancela. */
export function confirmar(titulo, texto, { textoOk = 'Confirmar', peligro = false } = {}) {
  return new Promise((resolver) => {
    let decision = false;
    const btnOk = crear('button', { type: 'button', class: `btn ${peligro ? 'btn-danger' : 'btn-primary'}` }, textoOk);
    const modal = crear('div', { class: 'modal fade', tabindex: '-1', 'aria-hidden': 'true' }, [
      crear('div', { class: 'modal-dialog modal-dialog-centered' }, [
        crear('div', { class: 'modal-content' }, [
          crear('div', { class: 'modal-header' }, [
            crear('h5', { class: 'modal-title' }, titulo),
            crear('button', { type: 'button', class: 'btn-close', 'data-bs-dismiss': 'modal', 'aria-label': 'Cerrar' }),
          ]),
          crear('div', { class: 'modal-body' }, texto),
          crear('div', { class: 'modal-footer' }, [
            crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cancelar'),
            btnOk,
          ]),
        ]),
      ]),
    ]);
    document.body.append(modal);
    const instancia = new window.bootstrap.Modal(modal);
    btnOk.addEventListener('click', () => {
      decision = true;
      instancia.hide();
    });
    modal.addEventListener('hidden.bs.modal', () => {
      modal.remove();
      resolver(decision);
    });
    instancia.show();
  });
}

// ---------- Validadores simples (repiten las reglas del backend) ----------

const PATRON_CORREO = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

export function esCorreoValido(valor, max = 100) {
  return typeof valor === 'string' && valor.length > 0 && valor.length <= max && PATRON_CORREO.test(valor);
}

// ---------- Utilidades de presentación ----------

/** Minúsculas y sin tildes: para buscar "jose" y encontrar "José". */
export function normalizar(texto) {
  return String(texto ?? '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
}

/** Etiqueta de color (estado, rol...). tipo: success|secondary|primary|danger|warning */
export function insignia(texto, tipo = 'secondary') {
  return crear('span', { class: `av-insignia av-insignia-${tipo}` }, texto);
}

/** "2026-12-03 10:15:00" → fecha legible. Vacío si no hay valor. */
export function formatearFechaHora(valor) {
  if (!valor) return '';
  const fecha = new Date(String(valor).replace(' ', 'T'));
  return Number.isNaN(fecha.getTime())
    ? String(valor)
    : fecha.toLocaleString('es-HN', { dateStyle: 'medium', timeStyle: 'short' });
}

/**
 * Carga una hoja de estilos PROPIA de un módulo (solo una vez).
 * ruta: relativa a Public/app/, p. ej. 'css/modulos/cotizaciones.css'.
 * medio: 'all' (normal) o 'print' (estilos de impresión, p. ej. contrato).
 */
export function cargarCss(ruta, medio = 'all') {
  if (document.querySelector(`link[data-modulo-css="${ruta}"]`)) return;
  document.head.append(crear('link', { rel: 'stylesheet', href: ruta, media: medio, 'data-modulo-css': ruta }));
}

/**
 * Modal propio (para pantallas que no son un formulario simple: detalles, listas...).
 * Devuelve { cuerpo, pie, cerrar, alCerrar(fn) }. Llene `cuerpo` con crear(...).
 * tamano: '' | 'modal-lg' | 'modal-xl'.
 */
export function abrirModal(titulo, { tamano = '' } = {}) {
  const cuerpo = crear('div', { class: 'modal-body' });
  const pie = crear('div', { class: 'modal-footer' });
  const modal = crear('div', { class: 'modal fade', tabindex: '-1', 'aria-hidden': 'true' }, [
    crear('div', { class: `modal-dialog modal-dialog-centered modal-dialog-scrollable ${tamano}`.trim() }, [
      crear('div', { class: 'modal-content' }, [
        crear('div', { class: 'modal-header' }, [
          crear('h2', { class: 'modal-title h5' }, titulo),
          crear('button', { type: 'button', class: 'btn-close', 'data-bs-dismiss': 'modal', 'aria-label': 'Cerrar' }),
        ]),
        cuerpo,
        pie,
      ]),
    ]),
  ]);
  document.body.append(modal);
  const instancia = new window.bootstrap.Modal(modal);
  const alCerrarFns = [];
  modal.addEventListener('hidden.bs.modal', () => {
    modal.remove();
    alCerrarFns.forEach((fn) => fn());
  });
  instancia.show();
  return { cuerpo, pie, cerrar: () => instancia.hide(), alCerrar: (fn) => alCerrarFns.push(fn) };
}

/** 1250 → "L 1,250.00" (lempiras). Vacío si no hay valor numérico. */
export function formatearMoneda(valor) {
  const n = Number(valor);
  if (valor === null || valor === undefined || valor === '' || Number.isNaN(n)) return '—';
  return `L ${n.toLocaleString('es-HN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;
}
