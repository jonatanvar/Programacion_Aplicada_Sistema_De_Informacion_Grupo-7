// crud.js — molde reutilizable: lista + buscar + filtros + paginar + crear + editar + acciones.
//
// Un módulo NO escribe HTML ni fetch: solo exporta una configuración (ver
// js/modulos/user.js y docs/PLANTILLA_MODULO.md). Este archivo hace el resto.
// Regla de oro: todo texto que venga de la API se pinta con textContent.

import { api } from './api.js';
import {
  crear, mostrarAlerta, limpiarAlerta, setCargando, toast, normalizar, esCorreoValido, avisarAdvertencias,
} from './ui.js';

const POR_PAGINA = 10;
let contador = 0;

// tipo de campo del módulo → type del <input>. 'numero' es texto con teclado numérico
// (así validamos nosotros el formato con 2 decimales); 'fecha' usa el selector de fecha.
const TIPOS_INPUT = { correo: 'email', clave: 'password', fecha: 'date', numero: 'text' };

const icono = (nombre, extra = '') =>
  crear('i', { class: `bi ${nombre} ${extra}`.trim(), 'aria-hidden': 'true' });

// =====================================================================
//  Formulario en modal (también lo usan las acciones personalizadas)
// =====================================================================

function validarCampo(campo, valor, datos) {
  if (campo.requerido && valor === '') return 'Este campo es obligatorio.';
  // validarVacio: true → también se ejecuta validar() con el campo vacío (reglas entre campos).
  if (valor === '') return campo.validarVacio && campo.validar ? campo.validar(valor, datos) || null : null;
  if (campo.min && valor.length < campo.min) return `Debe tener al menos ${campo.min} caracteres.`;
  if (campo.max && valor.length > campo.max) return `No puede superar ${campo.max} caracteres.`;
  if (campo.tipo === 'correo' && !esCorreoValido(valor, campo.max || 100)) return 'Ingrese un correo electrónico válido.';
  if (campo.patron && !campo.patron.test(valor)) return campo.mensajePatron || 'El formato no es válido.';
  if (campo.validar) return campo.validar(valor, datos) || null;
  return null;
}

function construirCampo(campo, valor, uid) {
  const id = `f_${uid}_${campo.nombre}`;
  const feedback = crear('div', { class: 'invalid-feedback' });
  let control;

  if (campo.tipo === 'select') {
    control = crear('select', { class: 'form-select', id, name: campo.nombre });
    if (!campo.requerido || valor === '') control.append(crear('option', { value: '' }, 'Seleccione…'));
    for (const o of campo.opciones) control.append(crear('option', { value: o.valor }, o.texto));
  } else {
    control = crear('input', {
      class: 'form-control',
      id,
      name: campo.nombre,
      type: TIPOS_INPUT[campo.tipo] || 'text',
      maxlength: campo.max,
      autocomplete: campo.tipo === 'clave' ? 'new-password' : 'off',
      inputmode: campo.tipo === 'correo' ? 'email' : campo.tipo === 'numero' ? 'decimal' : null,
    });
  }
  control.value = valor;
  control.disabled = !!campo.deshabilitado;

  const grupo = crear('div', { class: 'mb-3' }, [
    crear('label', { for: id, class: 'form-label fw-medium small' }, campo.etiqueta + (campo.requerido ? ' *' : '')),
  ]);

  if (campo.tipo === 'clave') {
    const ojo = crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'aria-label': 'Mostrar contraseña' }, icono('bi-eye-slash'));
    ojo.addEventListener('click', () => {
      const visible = control.type === 'text';
      control.type = visible ? 'password' : 'text';
      ojo.firstChild.className = `bi ${visible ? 'bi-eye-slash' : 'bi-eye'}`;
    });
    grupo.append(crear('div', { class: 'input-group has-validation' }, [control, ojo, feedback]));
  } else {
    grupo.append(control, feedback);
  }

  const ayuda = campo.deshabilitado && campo.motivoBloqueo ? campo.motivoBloqueo : campo.ayuda;
  if (ayuda) grupo.append(crear('div', { class: 'form-text' }, ayuda));

  return { grupo, control, feedback };
}

/**
 * Abre un modal con un formulario. Devuelve una promesa: true si se guardó.
 * opciones: { titulo, textoGuardar, campos, valores, enviar(datos)→respuesta de api,
 *             campoDeError(mensaje)→nombre de campo|null, aviso }
 */
export function abrirFormulario({
  titulo, textoGuardar = 'Guardar', campos, valores = {}, enviar, campoDeError = null, aviso = null,
}) {
  return new Promise((resolver) => {
    const uid = ++contador;
    const formId = `form_${uid}`;
    const entradas = new Map();
    const zonaAlerta = crear('div', { class: 'mb-3', 'aria-live': 'polite' });
    const form = crear('form', { id: formId, novalidate: true, autocomplete: 'off' }, [zonaAlerta]);

    if (aviso) form.append(crear('p', { class: 'text-secondary small' }, aviso));

    for (const campo of campos) {
      const e = construirCampo(campo, String(valores[campo.nombre] ?? ''), uid);
      entradas.set(campo.nombre, { campo, ...e });
      form.append(e.grupo);
      e.control.addEventListener('input', () => e.control.classList.remove('is-invalid'));
    }

    const btnGuardar = crear('button', { type: 'submit', class: 'btn btn-primary', form: formId }, textoGuardar);
    const modal = crear('div', { class: 'modal fade', tabindex: '-1', 'aria-hidden': 'true' }, [
      crear('div', { class: 'modal-dialog modal-dialog-centered modal-dialog-scrollable' }, [
        crear('div', { class: 'modal-content' }, [
          crear('div', { class: 'modal-header' }, [
            crear('h2', { class: 'modal-title h5' }, titulo),
            crear('button', { type: 'button', class: 'btn-close', 'data-bs-dismiss': 'modal', 'aria-label': 'Cerrar' }),
          ]),
          crear('div', { class: 'modal-body' }, form),
          crear('div', { class: 'modal-footer' }, [
            crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'data-bs-dismiss': 'modal' }, 'Cancelar'),
            btnGuardar,
          ]),
        ]),
      ]),
    ]);
    document.body.append(modal);

    const instancia = new window.bootstrap.Modal(modal);
    let guardado = false;
    let enviando = false;

    const leer = () => {
      const datos = {};
      for (const [nombre, { campo, control }] of entradas) {
        datos[nombre] = campo.tipo === 'clave' ? control.value : control.value.trim();
      }
      return datos;
    };

    const marcar = (e, mensaje) => {
      e.control.classList.toggle('is-invalid', !!mensaje);
      e.feedback.textContent = mensaje || '';
    };

    form.addEventListener('submit', async (ev) => {
      ev.preventDefault();
      if (enviando) return;
      limpiarAlerta(zonaAlerta);

      const datos = leer();
      let primero = null;
      for (const [nombre, e] of entradas) {
        const mensaje = e.control.disabled ? null : validarCampo(e.campo, datos[nombre], datos);
        marcar(e, mensaje);
        if (mensaje && !primero) primero = e;
      }
      if (primero) {
        mostrarAlerta(zonaAlerta, 'danger', 'Revise los campos marcados.');
        primero.control.focus();
        return;
      }

      enviando = true;
      setCargando(btnGuardar, true, 'Guardando…');
      const r = await enviar(datos);
      enviando = false;
      setCargando(btnGuardar, false);

      if (r.ok) {
        guardado = true;
        toast(r.mensaje || 'Cambios guardados.', 'success');
        avisarAdvertencias(r.data); // advertencias de la API (no son errores): aviso amarillo
        instancia.hide();
        return;
      }
      const nombreCampo = campoDeError ? campoDeError(r.mensaje) : null;
      if (nombreCampo && entradas.has(nombreCampo)) marcar(entradas.get(nombreCampo), r.mensaje);
      mostrarAlerta(zonaAlerta, 'danger', r.mensaje);
    });

    modal.addEventListener('shown.bs.modal', () => {
      const primero = [...entradas.values()].find((e) => !e.control.disabled);
      if (primero) primero.control.focus();
    });
    modal.addEventListener('hidden.bs.modal', () => {
      modal.remove();
      resolver(guardado);
    });
    instancia.show();
  });
}

// =====================================================================
//  Componente de lista
// =====================================================================

export function iniciarCrud(contenedor, cfg, sesion) {
  const acciones = cfg.acciones || {};
  const estado = { filas: [], texto: '', filtros: {}, pagina: 1, cargando: false, error: null };
  const idDe = (fila) => fila[cfg.idCampo];

  // ---------- Esqueleto ----------
  const btnNuevo = acciones.crear
    ? crear('button', { type: 'button', class: 'btn btn-primary' }, [icono('bi-plus-lg', 'me-2'), `Nuevo ${cfg.singular || 'registro'}`])
    : null;
  const btnActualizar = crear('button', { type: 'button', class: 'btn btn-outline-secondary', 'aria-label': 'Actualizar lista', title: 'Actualizar' }, icono('bi-arrow-clockwise'));

  const inBuscar = crear('input', { type: 'search', class: 'form-control', placeholder: cfg.placeholderBuscar || 'Buscar…', 'aria-label': 'Buscar', maxlength: 100 });
  const selects = (cfg.filtros || []).map((f) => {
    const s = crear('select', { class: 'form-select av-filtro', 'aria-label': f.etiqueta }, [crear('option', { value: '' }, `${f.etiqueta}: todos`)]);
    for (const o of f.opciones) s.append(crear('option', { value: o.valor }, o.texto));
    s.addEventListener('change', () => { estado.filtros[f.campo] = s.value; estado.pagina = 1; pintar(); });
    return s;
  });

  const thead = crear('tr');
  for (const c of cfg.columnas) thead.append(crear('th', { scope: 'col', class: c.ocultarMovil ? 'd-none d-md-table-cell' : null }, c.titulo));
  thead.append(crear('th', { scope: 'col', class: 'text-end' }, 'Acciones'));
  const tbody = crear('tbody');
  const tabla = crear('div', { class: 'table-responsive' }, crear('table', { class: 'table table-hover align-middle mb-0 av-tabla' }, [crear('thead', {}, thead), tbody]));
  const zonaEstado = crear('div', { 'aria-live': 'polite' });
  const pie = crear('div', { class: 'd-flex flex-wrap align-items-center justify-content-between gap-2 p-3 border-top' });

  contenedor.replaceChildren(
    crear('div', { class: 'd-flex flex-wrap align-items-start justify-content-between gap-3 mb-4' }, [
      crear('div', {}, [
        cfg.sinTitulo ? null : crear('h1', { class: 'h3 fw-semibold mb-1' }, cfg.titulo),
        crear('p', { class: 'text-secondary mb-0' }, cfg.subtitulo || ''),
      ].filter(Boolean)),
      crear('div', { class: 'd-flex gap-2' }, [btnActualizar, btnNuevo].filter(Boolean)),
    ]),
    crear('div', { class: 'av-tarjeta' }, [
      crear('div', { class: 'd-flex flex-wrap gap-2 p-3 border-bottom' }, [
        crear('div', { class: 'input-group av-buscador' }, [crear('span', { class: 'input-group-text bg-white' }, icono('bi-search')), inBuscar]),
        ...selects,
      ]),
      zonaEstado,
      tabla,
      pie,
    ])
  );

  // ---------- Datos ----------
  function filtradas() {
    const q = normalizar(estado.texto.trim());
    return estado.filas.filter((f) => {
      for (const [campo, valor] of Object.entries(estado.filtros)) {
        if (valor !== '' && String(f[campo]) !== valor) return false;
      }
      return !q || (cfg.buscar || []).some((c) => normalizar(f[c]).includes(q));
    });
  }

  async function cargar() {
    estado.cargando = true;
    estado.error = null;
    pintar();
    const r = await api.get(cfg.ruta);
    estado.cargando = false;
    if (r.ok) {
      const filas = Array.isArray(r.data) ? r.data : [];
      estado.filas = cfg.transformar ? cfg.transformar(filas) : filas;
    } else {
      estado.filas = [];
      estado.error = r.mensaje;
    }
    pintar();
  }

  // ---------- Pintado ----------
  function celda(columna, fila) {
    const td = crear('td', { class: columna.ocultarMovil ? 'd-none d-md-table-cell' : null });
    const valor = columna.render ? columna.render(fila) : (fila[columna.campo] ?? '—');
    td.append(valor instanceof Node ? valor : document.createTextNode(String(valor)));
    return td;
  }

  function botonesFila(fila) {
    const grupo = crear('div', { class: 'd-flex justify-content-end gap-1' });
    const lista = [];
    if (acciones.editar) lista.push({ icono: 'bi-pencil', titulo: 'Editar', ejecutar: (f) => editar(f) });
    lista.push(...(cfg.accionesFila || []));
    for (const a of lista) {
      if (a.visible && !a.visible(fila, sesion)) continue;
      const motivo = a.deshabilitado ? a.deshabilitado(fila, sesion) : null;
      const boton = crear('button', {
        type: 'button',
        class: `btn btn-sm btn-light border ${a.clase || ''}`.trim(),
        title: motivo || a.titulo,
        'aria-label': a.titulo,
        disabled: !!motivo,
      }, icono(a.icono));
      if (!motivo) boton.addEventListener('click', () => a.ejecutar(fila, { sesion, recargar: cargar }));
      grupo.append(boton);
    }
    return crear('td', { class: 'text-end text-nowrap' }, grupo);
  }

  function mensajeEstado(iconoNombre, titulo, texto, boton = null) {
    return crear('div', { class: 'text-center py-5 px-3' }, [
      crear('div', { class: 'av-estado-icono mb-3' }, icono(iconoNombre)),
      crear('h2', { class: 'h6 fw-semibold' }, titulo),
      crear('p', { class: 'text-secondary small mb-3' }, texto),
      boton,
    ].filter(Boolean));
  }

  function pintar() {
    tbody.replaceChildren();
    pie.replaceChildren();

    if (estado.cargando) {
      tabla.hidden = true;
      zonaEstado.replaceChildren(crear('div', { class: 'text-center py-5 text-secondary' }, [
        crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }), 'Cargando…',
      ]));
      return;
    }
    if (estado.error) {
      tabla.hidden = true;
      const reintentar = crear('button', { type: 'button', class: 'btn btn-outline-primary btn-sm' }, 'Reintentar');
      reintentar.addEventListener('click', cargar);
      zonaEstado.replaceChildren(mensajeEstado('bi-exclamation-triangle', 'No se pudo cargar la lista', estado.error, reintentar));
      return;
    }

    const lista = filtradas();
    if (lista.length === 0) {
      tabla.hidden = true;
      const hayFiltro = estado.texto.trim() !== '' || Object.values(estado.filtros).some((v) => v !== '');
      let limpiar = null;
      if (hayFiltro) {
        limpiar = crear('button', { type: 'button', class: 'btn btn-outline-secondary btn-sm' }, [icono('bi-arrow-counterclockwise', 'me-1'), 'Limpiar filtros']);
        limpiar.addEventListener('click', () => {
          estado.texto = ''; estado.filtros = {}; estado.pagina = 1;
          inBuscar.value = ''; selects.forEach((s) => { s.value = ''; });
          pintar();
        });
      }
      zonaEstado.replaceChildren(mensajeEstado(
        'bi-inbox',
        hayFiltro ? 'No encontramos resultados' : `Aún no hay ${cfg.plural || 'registros'}`,
        hayFiltro ? 'Pruebe con otra búsqueda o limpie los filtros.' : 'Cuando agregue el primero, aparecerá aquí.',
        limpiar
      ));
      return;
    }

    zonaEstado.replaceChildren();
    tabla.hidden = false;

    const paginas = Math.ceil(lista.length / POR_PAGINA);
    estado.pagina = Math.min(Math.max(1, estado.pagina), paginas);
    const desde = (estado.pagina - 1) * POR_PAGINA;
    const visibles = lista.slice(desde, desde + POR_PAGINA);

    for (const fila of visibles) {
      const tr = crear('tr');
      for (const c of cfg.columnas) tr.append(celda(c, fila));
      tr.append(botonesFila(fila));
      tbody.append(tr);
    }

    pie.append(crear('small', { class: 'text-secondary' }, `Mostrando ${desde + 1}–${desde + visibles.length} de ${lista.length} ${cfg.plural || 'registros'}`));
    if (paginas > 1) {
      const ant = crear('button', { type: 'button', class: 'btn btn-sm btn-outline-secondary', disabled: estado.pagina === 1, 'aria-label': 'Página anterior' }, icono('bi-chevron-left'));
      const sig = crear('button', { type: 'button', class: 'btn btn-sm btn-outline-secondary', disabled: estado.pagina === paginas, 'aria-label': 'Página siguiente' }, icono('bi-chevron-right'));
      ant.addEventListener('click', () => { estado.pagina -= 1; pintar(); });
      sig.addEventListener('click', () => { estado.pagina += 1; pintar(); });
      pie.append(crear('div', { class: 'd-flex align-items-center gap-2' }, [ant, crear('small', {}, `Página ${estado.pagina} de ${paginas}`), sig]));
    }
  }

  // ---------- Acciones ----------
  const valoresDe = (campos, fila) =>
    Object.fromEntries(campos.map((c) => [c.nombre, String(c.valorDe ? c.valorDe(fila) : (fila[c.nombre] ?? ''))]));

  async function nuevo() {
    // Un módulo puede reemplazar el formulario simple por su propia pantalla (p. ej. kits).
    if (cfg.alCrear) { await cfg.alCrear({ sesion, recargar: cargar }); return; }
    const campos = cfg.campos.filter((c) => !c.soloEditar);
    const guardado = await abrirFormulario({
      titulo: `Nuevo ${cfg.singular || 'registro'}`,
      campos,
      valores: Object.fromEntries(campos.filter((c) => c.valorInicial !== undefined).map((c) => [c.nombre, c.valorInicial])),
      enviar: (d) => api.post(cfg.ruta, cfg.cuerpoCrear ? cfg.cuerpoCrear(d) : d),
      campoDeError: cfg.campoDeError,
    });
    if (guardado) cargar();
  }

  async function editar(fila) {
    const campos = cfg.campos
      .filter((c) => !c.soloCrear)
      .map((c) => ({ ...c, deshabilitado: c.bloqueado ? !!c.bloqueado(fila, sesion) : false }));
    const guardado = await abrirFormulario({
      titulo: `Editar ${cfg.singular || 'registro'}`,
      campos,
      valores: valoresDe(campos, fila),
      enviar: (d) => api.put(`${cfg.ruta}/${idDe(fila)}`, cfg.cuerpoEditar ? cfg.cuerpoEditar(d, fila) : d),
      campoDeError: cfg.campoDeError,
    });
    if (guardado) cargar();
  }

  // ---------- Eventos ----------
  inBuscar.addEventListener('input', () => { estado.texto = inBuscar.value; estado.pagina = 1; pintar(); });
  btnActualizar.addEventListener('click', cargar);
  if (btnNuevo) btnNuevo.addEventListener('click', nuevo);

  cargar();
  return { recargar: cargar };
}
