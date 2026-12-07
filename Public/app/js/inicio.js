// inicio.js — lógica de la página provisional app.html.

import { protegerPagina, cerrarSesion } from './auth.js';

const sesion = protegerPagina();

if (sesion) {
  document.getElementById('dNombre').textContent = sesion.nombre || '—';
  document.getElementById('dRol').textContent = `${sesion.rol} (${sesion.idRol})`;
  document.getElementById('dId').textContent = sesion.idUsuario ?? '—';
  document.getElementById('dExp').textContent = sesion.exp
    ? new Date(sesion.exp * 1000).toLocaleString('es-HN')
    : 'sin fecha de vencimiento';

  document.getElementById('btnSalir').addEventListener('click', () => cerrarSesion('salio'));
}
