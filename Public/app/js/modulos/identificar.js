// modulos/identificar.js — CU-23 Identificar equipo por código (Módulo Salida y devolución).
// Actor: Bodega (3) y Administrador (1). El lector de código de barras funciona como un teclado:
// escribe el código y pulsa Enter, así que este formulario sirve igual para escribir o escanear.
// FUERA DE ALCANCE: generar o imprimir etiquetas; solo se identifica a partir de un código ya existente.
//
// Ruta: GET equipo/codigo/{codigo}  (1, 3)
//   200 → equipo (+ "alerta": texto si está de Baja o en Mantenimiento, o null)
//   400 → "No existe un equipo con ese código." (A1) o "Código inválido: …"
//
// `crearIdentificador({ alIdentificar })` es reutilizable: Salida y Devolución pueden incrustarlo
// y recibir el equipo en `alIdentificar(equipo)`.

import { api } from '../api.js';
import { crear, insignia, setCargando, formatearMoneda, abrirModal } from '../ui.js';
import { fotoPorNombre, fotoEquipo } from '../fotos.js';
import { insigniaEstado } from './kits.js';

const PATRON_CODIGO = /^[A-Za-z0-9-]{1,20}$/;
const MAX_RECIENTES = 5;

const icono = (n, extra = '') => crear('i', { class: `bi ${n} ${extra}`.trim(), 'aria-hidden': 'true' });
const hora = () => new Date().toLocaleTimeString('es-HN', { hour: '2-digit', minute: '2-digit' });

export function crearIdentificador({ alIdentificar } = {}) {
  let consulta = 0; // evita que una respuesta lenta pise a una más nueva (escaneos seguidos)
  const recientes = [];

  const input = crear('input', {
    type: 'text', class: 'form-control form-control-lg av-codigo-grande', id: 'codigoEquipo',
    maxlength: 20, autocomplete: 'off', autocapitalize: 'off', spellcheck: 'false',
    placeholder: 'Escanee o escriba el código (ej. SON-001)',
  });
  const feedback = crear('div', { class: 'invalid-feedback' });
  const boton = crear('button', { type: 'submit', class: 'btn btn-primary btn-lg' }, [icono('bi-upc-scan', 'me-2'), 'Buscar']);
  const zonaResultado = crear('div', { class: 'mt-3', 'aria-live': 'polite' });
  const zonaRecientes = crear('div', { class: 'mt-4' });

  const form = crear('form', { novalidate: '' }, [
    crear('label', { for: 'codigoEquipo', class: 'form-label fw-medium' }, 'Código del equipo'),
    crear('div', { class: 'input-group has-validation' }, [input, boton, feedback]),
    crear('div', { class: 'form-text' }, 'Letras, números y guiones (máx. 20). Con el lector, el código se envía solo al terminar de escanear.'),
  ]);

  const marcar = (msg) => { input.classList.toggle('is-invalid', !!msg); feedback.textContent = msg || ''; };
  input.addEventListener('input', () => marcar(null));

  function alerta(tipo, hijos) {
    return crear('div', { class: `alert alert-${tipo} mb-3`, role: tipo === 'danger' ? 'alert' : 'status' }, hijos);
  }

  function pintarEquipo(e, mensaje) {
    const dato = (etiqueta, valor) => (valor === undefined || valor === null || valor === '' ? null
      : crear('div', { class: 'col-sm-6' }, [
        crear('div', { class: 'text-secondary small' }, etiqueta),
        crear('div', { class: 'fw-medium' }, valor instanceof Node ? valor : String(valor)),
      ]));
       // 1. Buscamos la foto SIN la clase que la recorta ('av-foto-card')
    const foto = e.categoria 
      ? fotoPorNombre(e.categoria, e.codigo, '', 'img-fluid rounded-top') 
      : fotoEquipo(e.id_categoria, e.codigo, '', 'img-fluid rounded-top');

    // 2. Le damos un toque para que se vea completa, centrada y sin ocupar toda la pantalla
    foto.style.cursor = 'pointer'; // Para que el mouse cambie a una manito
    foto.style.maxHeight = '250px'; // Altura máxima en la tarjeta
    foto.style.objectFit = 'contain'; // ¡Esta es la magia! Evita que se recorte
    foto.style.backgroundColor = '#f8f9fa'; // Un fondo gris claro por si la imagen es transparente

    // 3. Agregamos el evento para abrirla en grande
    foto.addEventListener('click', () => {
      const modal = abrirModal(`Foto: ${e.codigo} - ${e.nombre}`, { tamano: 'modal-lg' });
      const imgGrande = crear('img', { src: foto.src, class: 'img-fluid rounded w-100' });
      modal.cuerpo.append(imgGrande);
      modal.pie.append(crear('button', { class: 'btn btn-secondary', 'data-bs-dismiss': 'modal' }, 'Cerrar'));
    });
    // A2: baja → alerta roja; mantenimiento (RN-01) → alerta amarilla.
    const avisoEstado = e.alerta
      ? alerta(e.estado === 'Baja' ? 'danger' : 'warning', [icono('bi-exclamation-triangle-fill', 'me-2'), String(e.alerta)])
      : alerta('success', [icono('bi-check-circle-fill', 'me-2'), mensaje || 'Equipo identificado.']);

    zonaResultado.replaceChildren(avisoEstado, crear('div', { class: 'card' }, [
      foto,
      crear('div', { class: 'card-body' }, [
        crear('div', { class: 'd-flex flex-wrap justify-content-between align-items-start gap-2 mb-3' }, [
          crear('div', {}, [
            crear('div', { class: 'fw-semibold av-codigo-grande' }, e.codigo),
            crear('div', {}, e.nombre),
          ]),
          insigniaEstado(e.estado),
        ]),
        crear('div', { class: 'row g-3' }, [
          dato('Número de serie', e.numero_serie),
          dato('Categoría', e.categoria),
          dato('Tarifa por día', e.tarifa_dia !== undefined ? formatearMoneda(e.tarifa_dia) : null),
        ].filter(Boolean)),
      ]),
    ]));
  }

  function pintarRecientes() {
    if (recientes.length === 0) { zonaRecientes.replaceChildren(); return; }
    zonaRecientes.replaceChildren(
      crear('div', { class: 'fw-medium small mb-2' }, 'Últimos identificados'),
      crear('ul', { class: 'list-group' }, recientes.map((r) => {
        const b = crear('button', { type: 'button', class: 'list-group-item list-group-item-action d-flex align-items-center gap-2' }, [
          crear('span', { class: 'fw-semibold' }, r.codigo),
          crear('span', { class: 'flex-grow-1 text-truncate' }, r.nombre ?? ''),
          insigniaEstado(r.estado),
          crear('small', { class: 'text-secondary' }, r.hora),
        ]);
        b.addEventListener('click', () => { input.value = r.codigo; buscar(); });
        return crear('li', { class: 'list-group-item p-0 border-0' }, b);
      }))
    );
  }

  async function buscar() {
    const codigo = input.value.trim();
    if (codigo === '') { marcar('Escriba o escanee un código.'); input.focus(); return; }
    if (!PATRON_CODIGO.test(codigo)) { marcar('Código inválido: use hasta 20 letras, números o guiones.'); input.focus(); return; }

    const mia = ++consulta;
    setCargando(boton, true, 'Buscando…');
    const r = await api.get(`equipo/codigo/${codigo}`);
    if (mia !== consulta) return;
    setCargando(boton, false);

    if (!r.ok) {
      // A1: código inexistente (o 403 / error de conexión): se muestra el mensaje de la API.
      zonaResultado.replaceChildren(alerta('danger', [icono('bi-x-circle-fill', 'me-2'), r.mensaje]));
    } else {
      pintarEquipo(r.data, r.mensaje);
      recientes.unshift({ codigo: r.data.codigo ?? codigo, nombre: r.data.nombre, estado: r.data.estado, hora: hora() });
      const vistos = new Set();
      const unicos = recientes.filter((x) => (vistos.has(x.codigo) ? false : vistos.add(x.codigo)));
      recientes.length = 0; recientes.push(...unicos.slice(0, MAX_RECIENTES));
      pintarRecientes();
      if (typeof alIdentificar === 'function') alIdentificar(r.data);
    }
    input.focus();
    input.select(); // el siguiente escaneo reemplaza al anterior
  }

  form.addEventListener('submit', (ev) => { ev.preventDefault(); buscar(); });

  const raiz = crear('div', {}, [form, zonaResultado, zonaRecientes]);
  setTimeout(() => input.focus(), 0); // listo para escanear al abrir
  return raiz;
}

export function montar(contenedor) {
  contenedor.replaceChildren(
    crear('div', { class: 'mb-3' }, [
      crear('h1', { class: 'h3 fw-semibold mb-1' }, 'Identificar equipo'),
      crear('p', { class: 'text-secondary mb-0' }, 'Escanee o escriba el código de un equipo para ver sus datos y su estado antes de la salida o la devolución.'),
    ]),
    crear('div', { class: 'av-tarjeta p-3 p-md-4', style: 'max-width: 760px' }, crearIdentificador())
  );
}
