

import { crear } from '../ui.js';
import { montarSalida } from './bodega_salida.js';
import { montarDevolucion } from './bodega_devolucion.js';
import { montarLiquidacion } from './bodega_liquidacion.js';

export function montar(contenedor, sesion) {
  const panes = {
    tabSalida: crear('div', { class: 'tab-pane fade show active', id: 'tabSalida', role: 'tabpanel', tabindex: '0' }),
    tabDevolucion: crear('div', { class: 'tab-pane fade', id: 'tabDevolucion', role: 'tabpanel', tabindex: '0' }),
    tabLiquidacion: crear('div', { class: 'tab-pane fade', id: 'tabLiquidacion', role: 'tabpanel', tabindex: '0' }),
  };
  const pestana = (id, texto, icono, activa) => crear('li', { class: 'nav-item', role: 'presentation' },
    crear('button', {
      class: `nav-link${activa ? ' active' : ''}`, id: `${id}-btn`, type: 'button', role: 'tab',
      'data-bs-toggle': 'tab', 'data-bs-target': `#${id}`, 'aria-controls': id, 'aria-selected': activa ? 'true' : 'false',
    }, [crear('i', { class: `bi ${icono} me-2`, 'aria-hidden': 'true' }), texto]));

  contenedor.replaceChildren(
    crear('div', { class: 'mb-3' }, [
      crear('h1', { class: 'h3 fw-semibold mb-1' }, 'Bodega'),
      crear('p', { class: 'text-secondary mb-0' }, 'Entrega y recepción de equipos y liquidación del depósito.'),
    ]),
    crear('ul', { class: 'nav nav-tabs mb-3', role: 'tablist' }, [
      pestana('tabSalida', 'Salida', 'bi-box-arrow-right', true),
      pestana('tabDevolucion', 'Devolución', 'bi-box-arrow-in-left', false),
      pestana('tabLiquidacion', 'Liquidación', 'bi-calculator', false),
    ]),
    crear('div', { class: 'tab-content' }, Object.values(panes))
  );

  // Cada pestaña se carga la primera vez que se abre.
  montarSalida(panes.tabSalida, sesion);
  const cargadas = new Set();
  const perezosa = (idPane, fn) => contenedor.querySelector(`#${idPane}-btn`).addEventListener('shown.bs.tab', () => {
    if (cargadas.has(idPane)) return;
    cargadas.add(idPane);
    fn(panes[idPane], sesion);
  });
  perezosa('tabDevolucion', montarDevolucion);
  perezosa('tabLiquidacion', montarLiquidacion);
}
