// modulos/politica.js — CU-12 Gestionar política de cancelación (pestaña dentro de Reservas).
// Consultar (GET politica): Administrador (1), Ventas (2) y Bodega (3).
// Actualizar (PUT politica): solo Administrador (1). Reemplaza todos los tramos vigentes.

import { api } from '../api.js';
import {
  crear, insignia, mostrarAlerta, limpiarAlerta, setCargando, toast, confirmar,
} from '../ui.js';

const PATRON_ENTERO = /^\d+$/;
const PATRON_PORCENTAJE = /^\d+(\.\d{1,2})?$/;

function formatoPorcentaje(v) {
  const num = Number(v);
  return Number.isNaN(num) ? '0 %' : `${num.toFixed(2).replace(/\.00$/, '')} %`;
}

function formatoRango(t) {
  const min = Number(t.dias_min);
  if (t.dias_max === null || t.dias_max === undefined || t.dias_max === '') {
    return `${min} días o más`;
  }
  const max = Number(t.dias_max);
  return min === max ? `${min} días` : `${min} a ${max} días`;
}

/** Valida los tramos antes de enviarlos a PUT politica (mismas reglas que PoliticaController). */
function validarTramos(filas) {
  if (!Array.isArray(filas) || filas.length === 0) {
    return 'Debe definir al menos un tramo de penalización.';
  }

  const limpios = [];
  for (let i = 0; i < filas.length; i++) {
    const n = i + 1;
    const minTxt = String(filas[i].dias_min ?? '').trim();
    const maxTxt = String(filas[i].dias_max ?? '').trim();
    const pctTxt = String(filas[i].porcentaje_penalizacion ?? '').trim();

    if (!PATRON_ENTERO.test(minTxt)) {
      return `El día mínimo del tramo ${n} debe ser un número entero mayor o igual a 0.`;
    }
    const min = Number(minTxt);
    if (min < 0 || min > 3650) {
      return `El día mínimo del tramo ${n} debe estar entre 0 y 3650.`;
    }

    let max = null;
    if (maxTxt !== '') {
      if (!PATRON_ENTERO.test(maxTxt)) {
        return `El día máximo del tramo ${n} debe ser un entero o dejarse vacío para "sin límite".`;
      }
      max = Number(maxTxt);
      if (max < min || max > 3650) {
        return `El día máximo del tramo ${n} debe ser mayor o igual al mínimo (${min}) y menor o igual a 3650.`;
      }
    }

    if (!PATRON_PORCENTAJE.test(pctTxt)) {
      return `El porcentaje del tramo ${n} debe ser un número entre 0 y 100 (máx. 2 decimales).`;
    }
    const pct = Number(pctTxt);
    if (pct < 0 || pct > 100) {
      return `El porcentaje del tramo ${n} debe estar entre 0 y 100.`;
    }

    limpios.push({ dias_min: min, dias_max: max, porcentaje_penalizacion: pct });
  }

  limpios.sort((a, b) => a.dias_min - b.dias_min);

  if (limpios[0].dias_min !== 0) {
    return 'La cobertura de la política debe comenzar en el día 0.';
  }

  for (let i = 1; i < limpios.length; i++) {
    const maxAnt = limpios[i - 1].dias_max;
    const minAct = limpios[i].dias_min;
    if (maxAnt === null) {
      return 'No puede haber otro tramo después de uno sin límite superior.';
    }
    if (minAct <= maxAnt) {
      return 'Los tramos no pueden superponerse entre sí.';
    }
    if (minAct !== maxAnt + 1) {
      return `Hay un hueco entre el día ${maxAnt} y el día ${minAct}. Los tramos deben ser continuos.`;
    }
  }

  if (limpios[limpios.length - 1].dias_max !== null) {
    return 'El último tramo debe dejar el día máximo vacío para cubrir todos los días restantes.';
  }

  return limpios;
}

export async function montarPolitica(contenedor, sesion) {
  const esAdmin = sesion.idRol === 1;
  const alertaZona = crear('div');
  const contenido = crear('div', { class: 'text-center py-4 text-secondary' }, [
    crear('div', { class: 'spinner-border spinner-border-sm me-2', 'aria-hidden': 'true' }),
    'Cargando política de cancelación…',
  ]);

  contenedor.replaceChildren(alertaZona, contenido);

  let tramosActuales = [];
  let editando = false;

  async function cargar() {
    limpiarAlerta(alertaZona);
    const r = await api.get('politica');
    if (!r.ok) {
      mostrarAlerta(alertaZona, 'danger', r.mensaje);
      contenido.replaceChildren();
      return;
    }
    tramosActuales = Array.isArray(r.data) ? r.data : [];
    editando = false;
    renderizar();
  }

  function renderizar() {
    if (!editando) {
      const btnEditar = esAdmin
        ? crear('button', {
            type: 'button',
            class: 'btn btn-primary btn-sm',
            onClick: () => { editando = true; renderizar(); },
          }, [crear('i', { class: 'bi bi-pencil me-1', 'aria-hidden': 'true' }), 'Editar tramos'])
        : null;

      const tabla = tramosActuales.length === 0
        ? crear('p', { class: 'text-secondary mb-0' }, 'No hay tramos de política configurados.')
        : crear('div', { class: 'table-responsive' }, crear('table', { class: 'table align-middle av-tabla mb-0' }, [
            crear('thead', {}, crear('tr', {}, [
              crear('th', { scope: 'col' }, 'Anticipación antes del evento'),
              crear('th', { scope: 'col' }, 'Días mínimos'),
              crear('th', { scope: 'col' }, 'Días máximos'),
              crear('th', { scope: 'col' }, 'Retención del anticipo'),
            ])),
            crear('tbody', {}, tramosActuales.map((t) => {
              const pct = Number(t.porcentaje_penalizacion) || 0;
              const tono = pct >= 50 ? 'danger' : pct > 0 ? 'warning' : 'success';
              return crear('tr', {}, [
                crear('td', { class: 'fw-medium' }, formatoRango(t)),
                crear('td', {}, `${t.dias_min} días`),
                crear('td', {}, t.dias_max === null || t.dias_max === '' ? 'Sin límite' : `${t.dias_max} días`),
                crear('td', {}, insignia(formatoPorcentaje(pct), tono)),
              ]);
            })),
          ]));

      contenido.replaceChildren(
        crear('div', { class: 'av-tarjeta p-3 p-md-4' }, [
          crear('div', { class: 'd-flex flex-wrap justify-content-between align-items-start gap-2 mb-3' }, [
            crear('div', {}, [
              crear('h2', { class: 'h5 fw-semibold mb-1' }, 'Tramos vigentes de cancelación y cambio de fechas'),
              crear('p', { class: 'text-secondary small mb-0' },
                'Define el porcentaje del anticipo que se retiene según los días de anticipación. Los cambios aplican solo a futuras operaciones.'),
            ]),
            ...(btnEditar ? [btnEditar] : []),
          ]),
          tabla,
        ])
      );
      return;
    }

    // Modo edición (solo Administrador)
    const borrador = tramosActuales.length > 0
      ? tramosActuales.map((t) => ({
          dias_min: String(t.dias_min ?? 0),
          dias_max: t.dias_max === null || t.dias_max === undefined ? '' : String(t.dias_max),
          porcentaje_penalizacion: String(t.porcentaje_penalizacion ?? 0),
        }))
      : [
          { dias_min: '0', dias_max: '6', porcentaje_penalizacion: '50' },
          { dias_min: '7', dias_max: '15', porcentaje_penalizacion: '25' },
          { dias_min: '16', dias_max: '', porcentaje_penalizacion: '0' },
        ];

    const alertaForm = crear('div');
    const tbody = crear('tbody');

    function pintarFilas() {
      tbody.replaceChildren(...borrador.map((fila, idx) => {
        const inpMin = crear('input', {
          type: 'number', class: 'form-control form-control-sm', min: '0', max: '3650', step: '1',
          value: fila.dias_min, 'aria-label': `Días mínimos tramo ${idx + 1}`,
          onInput: (e) => { fila.dias_min = e.target.value; },
        });
        const inpMax = crear('input', {
          type: 'number', class: 'form-control form-control-sm', min: '0', max: '3650', step: '1',
          value: fila.dias_max, placeholder: 'Vacío = sin límite', 'aria-label': `Días máximos tramo ${idx + 1}`,
          onInput: (e) => { fila.dias_max = e.target.value; },
        });
        const inpPct = crear('input', {
          type: 'number', class: 'form-control form-control-sm', min: '0', max: '100', step: '0.01',
          value: fila.porcentaje_penalizacion, 'aria-label': `Porcentaje tramo ${idx + 1}`,
          onInput: (e) => { fila.porcentaje_penalizacion = e.target.value; },
        });
        const btnQuitar = crear('button', {
          type: 'button', class: 'btn btn-outline-danger btn-sm', title: 'Quitar tramo',
          disabled: borrador.length <= 1,
          onClick: () => { borrador.splice(idx, 1); pintarFilas(); },
        }, crear('i', { class: 'bi bi-trash', 'aria-hidden': 'true' }));

        return crear('tr', {}, [
          crear('td', {}, inpMin),
          crear('td', {}, inpMax),
          crear('td', {}, inpPct),
          crear('td', { class: 'text-end' }, btnQuitar),
        ]);
      }));
    }

    pintarFilas();

    const btnAgregar = crear('button', {
      type: 'button', class: 'btn btn-outline-primary btn-sm',
      onClick: () => {
        const ultimo = borrador[borrador.length - 1];
        const sigMin = ultimo && PATRON_ENTERO.test(String(ultimo.dias_max).trim())
          ? String(Number(ultimo.dias_max) + 1)
          : '';
        borrador.push({ dias_min: sigMin, dias_max: '', porcentaje_penalizacion: '0' });
        pintarFilas();
      },
    }, [crear('i', { class: 'bi bi-plus-lg me-1', 'aria-hidden': 'true' }), 'Agregar tramo']);

    const btnCancelar = crear('button', {
      type: 'button', class: 'btn btn-outline-secondary',
      onClick: () => { editando = false; renderizar(); },
    }, 'Cancelar');

    const btnGuardar = crear('button', {
      type: 'button', class: 'btn btn-primary',
      onClick: async () => {
        limpiarAlerta(alertaForm);
        const validado = validarTramos(borrador);
        if (typeof validado === 'string') {
          mostrarAlerta(alertaForm, 'danger', validado);
          return;
        }
        const ok = await confirmar(
          'Actualizar política de cancelación',
          'Se reemplazarán los tramos vigentes. Las reservas ya confirmadas conservan sus condiciones anteriores.',
          { textoOk: 'Guardar política' }
        );
        if (!ok) return;

         setCargando(btnGuardar, true, 'Guardando…');
        const r = await api.put('politica', { tramos: validado });
        setCargando(btnGuardar, false);

        if (!r.ok) {
          mostrarAlerta(alertaForm, 'danger', r.mensaje);
          return;
        }
        toast(r.mensaje, 'success');
        tramosActuales = Array.isArray(r.data) ? r.data : validado;
        editando = false;
        renderizar();
      },
    }, 'Guardar cambios');

    contenido.replaceChildren(
      crear('div', { class: 'av-tarjeta p-3 p-md-4' }, [
        crear('div', { class: 'mb-3' }, [
          crear('h2', { class: 'h5 fw-semibold mb-1' }, 'Editar política de cancelación'),
          crear('p', { class: 'text-secondary small mb-0' },
            'Reglas: debe comenzar en día 0, los tramos deben ser continuos (sin huecos ni cruces) y el último tramo debe dejar el día máximo vacío.'),
        ]),
        alertaForm,
        crear('div', { class: 'table-responsive mb-3' }, crear('table', { class: 'table align-middle av-tabla mb-0' }, [
          crear('thead', {}, crear('tr', {}, [
            crear('th', { scope: 'col' }, 'Días mínimos *'),
            crear('th', { scope: 'col' }, 'Días máximos (vacío = sin límite)'),
            crear('th', { scope: 'col' }, 'Penalización (%) *'),
            crear('th', { scope: 'col', class: 'text-end' }, 'Quitar'),
          ])),
          tbody,
        ])),
        crear('div', { class: 'd-flex flex-wrap justify-content-between align-items-center gap-2' }, [
          btnAgregar,
          crear('div', { class: 'd-flex gap-2' }, [btnCancelar, btnGuardar]),
        ]),
      ])
    );
  }

  await cargar();
}