// api.js — ÚNICO lugar del frontend que hace fetch.
//
// Todas las funciones devuelven SIEMPRE el mismo objeto (nunca lanzan por HTTP):
//   { ok, codigo, mensaje, data }
//   codigo = código HTTP (0 si no hubo conexión). Se decide por el código HTTP,
//   no por el campo "status" (que llega como texto).

import { CONFIG } from './config.js';
import { obtenerToken, haySesion, cerrarSesion } from './auth.js';

const MENSAJES_POR_CODIGO = {
  0: 'No se pudo conectar con el servidor. Verifique su conexión e intente de nuevo.',
  400: 'La solicitud no es válida.',
  401: 'Su sesión no es válida o venció.',
  403: 'No tiene permiso para realizar esta acción.',
  404: 'No se encontró lo solicitado.',
  500: 'Ocurrió un error en el servidor. Intente de nuevo más tarde.',
};

function construirUrl(ruta) {
  // ruta: 'auth', 'user/5', 'equipo/codigo/CAM-001', ...
  return `${CONFIG.API_BASE}?route=${encodeURI(ruta)}`;
}

/**
 * @param {string} metodo  GET | POST | PUT | PATCH | DELETE
 * @param {string} ruta    valor del parámetro ?route=
 * @param {object|null} cuerpo  se envía como JSON
 * @param {{auth?: boolean}} opciones  auth=false solo para el login
 */
export async function peticion(metodo, ruta, cuerpo = null, { auth = true } = {}) {
  const cabeceras = { Accept: 'application/json' };

  if (auth) {
    // Un token ausente da 400 en el backend: lo evitamos aquí.
    if (!haySesion()) {
      cerrarSesion(obtenerToken() ? 'vencida' : 'requerida');
      return { ok: false, codigo: 401, mensaje: MENSAJES_POR_CODIGO[401], data: null };
    }
    cabeceras.Authorization = `Bearer ${obtenerToken()}`;
  }

  const opciones = { method: metodo, headers: cabeceras };
  if (cuerpo !== null && cuerpo !== undefined) {
    cabeceras['Content-Type'] = 'application/json';
    opciones.body = JSON.stringify(cuerpo);
  }

  const control = new AbortController();
  opciones.signal = control.signal;
  const limite = setTimeout(() => control.abort(), CONFIG.API_TIMEOUT_MS);

  let respuesta;
  try {
    respuesta = await fetch(construirUrl(ruta), opciones);
  } catch {
    return { ok: false, codigo: 0, mensaje: MENSAJES_POR_CODIGO[0], data: null };
  } finally {
    clearTimeout(limite);
  }

  let json = null;
  try {
    json = await respuesta.json();
  } catch {
    /* respuesta sin JSON */
  }

  const codigo = respuesta.status;
  const mensaje =
    (json && typeof json.message === 'string' && json.message) ||
    MENSAJES_POR_CODIGO[codigo] ||
    'Ocurrió un error inesperado.';

  // 401 con token enviado = sesión inválida o vencida → al login.
  if (codigo === 401 && auth) {
    cerrarSesion('vencida');
  }

  return {
    ok: respuesta.ok,
    codigo,
    mensaje,
    data: json && 'data' in json ? json.data : null,
  };
}

export const api = {
  get: (ruta, opc) => peticion('GET', ruta, null, opc),
  post: (ruta, cuerpo, opc) => peticion('POST', ruta, cuerpo, opc),
  put: (ruta, cuerpo, opc) => peticion('PUT', ruta, cuerpo, opc),
  patch: (ruta, cuerpo, opc) => peticion('PATCH', ruta, cuerpo, opc),
  delete: (ruta, opc) => peticion('DELETE', ruta, null, opc),
};
