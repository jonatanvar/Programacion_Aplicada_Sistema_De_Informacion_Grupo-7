// shell.js — estructura de la aplicación: menú por rol, barra superior y cargador de módulos.
// El menú por rol es COMODIDAD, no seguridad: la API valida cada petición.

import { CONFIG, ROLES } from './config.js';
import { protegerPagina, cerrarSesion } from './auth.js';
import { crear, mostrarAlerta } from './ui.js';
import { iniciarCrud } from './crud.js';

// Para agregar un módulo: ponle `modulo: './modulos/<nombre>.js'` (ver docs/PLANTILLA_MODULO.md).
// Sin `modulo` se muestra "en construcción".
const MENU = [
  { id: 'dashboard', titulo: 'Dashboard', icono: 'bi-grid', roles: [1], modulo: './modulos/dashboard.js' },
  { id: 'equipos', titulo: 'Equipos y kits', icono: 'bi-box-seam', roles: [1, 2, 3], modulo: './modulos/equipos.js' },
  { id: 'catalogo', titulo: 'Catálogo', icono: 'bi-journal-richtext', roles: [1, 2, 3], modulo: './modulos/catalogo.js' },
  { id: 'identificar', titulo: 'Identificar equipo', icono: 'bi-upc-scan', roles: [1, 3], modulo: './modulos/identificar.js' },
  { id: 'clientes', titulo: 'Clientes', icono: 'bi-people', roles: [1, 2, 3], modulo: './modulos/clientes.js' },
  { id: 'cotizaciones', titulo: 'Cotizaciones', icono: 'bi-file-earmark-text', roles: [1, 2], modulo: './modulos/cotizaciones.js' },
  { id: 'reservas', titulo: 'Reservas', icono: 'bi-calendar-check', roles: [1, 2, 3], modulo: './modulos/reservas.js' },
  { id: 'bodega', titulo: 'Bodega', icono: 'bi-building', roles: [1, 3], modulo: './modulos/bodega.js' },
  { id: 'indicadores', titulo: 'Indicadores', icono: 'bi-bar-chart-line', roles: [1, 3], modulo: './modulos/indicadores_operacion.js' },
  { id: 'mantenimiento', titulo: 'Mantenimiento', icono: 'bi-wrench', roles: [1, 3], modulo: './modulos/mantenimiento.js' },
  { id: 'user', titulo: 'Usuarios', icono: 'bi-shield-check', roles: [1], modulo: './modulos/user.js' },
  { id: 'tecnicos', titulo: 'Técnicos', icono: 'bi-headset', roles: [1], modulo: './modulos/tecnicos.js' },
  { id: 'mis_asignaciones', titulo: 'Mis asignaciones', icono: 'bi-clipboard-check', roles: [4], modulo: './modulos/mis_asignaciones.js' },
  
];
const sesion = protegerPagina();
if (sesion) arrancar();

function arrancar() {
  const itemsPermitidos = MENU.filter((m) => m.roles.includes(sesion.idRol));
  const nav = document.getElementById('menu');
  const contenido = document.getElementById('contenido');
  const migas = document.getElementById('migas');
  let vista = 0; // evita que un módulo lento pise a otro si el usuario navega rápido

  // ---------- Menú ----------
  for (const item of itemsPermitidos) {
    const enlace = crear('a', { class: `av-nav-link${item.modulo ? '' : ' av-pendiente'}`, href: `#${item.id}`, 'data-id': item.id }, [
      crear('i', { class: `bi ${item.icono}`, 'aria-hidden': 'true' }),
      crear('span', {}, item.titulo),
      item.modulo ? null : crear('small', { class: 'av-pronto' }, 'Pronto'),
    ].filter(Boolean));
    nav.append(crear('li', {}, enlace));
  }

  // ---------- Barra superior ----------
  const iniciales = (sesion.nombre || '?').split(/\s+/).filter(Boolean).slice(0, 2).map((p) => p[0].toUpperCase()).join('') || '?';
  document.getElementById('avatar').textContent = iniciales;
  document.getElementById('nombreUsuario').textContent = sesion.nombre || 'Usuario';
  document.getElementById('rolUsuario').textContent = sesion.rol;
  document.getElementById('btnSalir').addEventListener('click', () => cerrarSesion('salio'));
  document.getElementById('btnSalirMenu').addEventListener('click', () => cerrarSesion('salio'));

  // ---------- Vistas ----------
  function pintarInicio() {
    contenido.replaceChildren(
      crear('div', { class: 'av-tarjeta p-4', style: 'max-width: 640px;' }, [
        crear('h1', { class: 'h4 fw-semibold mb-1' }, `Bienvenido, ${sesion.nombre || 'usuario'}`),
        crear('p', { class: 'text-secondary mb-3' }, `Ingresó como ${sesion.rol}. Elija un módulo del menú.`),
        crear('p', { class: 'small text-secondary mb-0' },
          sesion.exp
            ? `Su sesión vence el ${new Date(sesion.exp * 1000).toLocaleString('es-HN')}.`
            : 'Su sesión no tiene fecha de vencimiento.'),
      ])
    );
  }

  function pintarEnConstruccion(item) {
    contenido.replaceChildren(
      crear('div', { class: 'av-tarjeta text-center py-5 px-3' }, [
        crear('div', { class: 'av-estado-icono mb-3' }, crear('i', { class: 'bi bi-hammer', 'aria-hidden': 'true' })),
        crear('h1', { class: 'h5 fw-semibold' }, item.titulo),
        crear('p', { class: 'text-secondary mb-0' }, 'Este módulo está en construcción.'),
      ])
    );
  }

  function pintarSinPermiso() {
    const caja = crear('div');
    mostrarAlerta(caja, 'warning', 'No tiene permiso para ver este módulo.');
    contenido.replaceChildren(caja);
  }

  async function mostrar() {
    const id = decodeURIComponent(window.location.hash.slice(1));
    const mia = ++vista;

    for (const a of nav.querySelectorAll('.av-nav-link')) {
      const activo = a.dataset.id === id;
      a.classList.toggle('activo', activo);
      if (activo) a.setAttribute('aria-current', 'page'); else a.removeAttribute('aria-current');
    }
    // En pantallas pequeñas, cerrar el menú al navegar.
    const panel = document.getElementById('menuLateral');
    window.bootstrap.Offcanvas.getInstance(panel)?.hide();

    if (!id) {
      migas.textContent = 'Inicio';
      document.title = `Inicio · ${CONFIG.NOMBRE_APP}`;
      pintarInicio();
      return;
    }

    const item = MENU.find((m) => m.id === id);
    if (!item || !item.roles.includes(sesion.idRol)) {
      migas.textContent = 'Sin acceso';
      pintarSinPermiso();
      return;
    }

    migas.textContent = item.titulo;
    document.title = `${item.titulo} · ${CONFIG.NOMBRE_APP}`;

    if (!item.modulo) {
      pintarEnConstruccion(item);
      return;
    }

    try {
      const mod = await import(item.modulo);
      if (mia !== vista) return; // el usuario ya cambió de módulo
      if (typeof mod.montar === 'function') mod.montar(contenido, sesion); // módulo con pantalla propia
      else iniciarCrud(contenido, mod.default, sesion); // módulo de tipo lista/CRUD
    } catch {
      if (mia !== vista) return;
      const caja = crear('div');
      mostrarAlerta(caja, 'danger', 'No se pudo cargar el módulo. Actualice la página (Ctrl + F5).');
      contenido.replaceChildren(caja);
    }
  }

  window.addEventListener('hashchange', mostrar);
  mostrar();
}