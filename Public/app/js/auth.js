// auth.js — sesión del navegador. NO hace peticiones (eso es de api.js).
// Importante: el rol/exp leídos del token sirven SOLO para la interfaz.
// La seguridad real la valida siempre la API.

import { CONFIG, NOMBRES_ROL } from './config.js';

/** Decodifica el payload (parte central) de un JWT. Devuelve null si es inválido. */
function decodificarPayload(token) {
  try {
    const partes = String(token).split('.');
    if (partes.length !== 3) return null;
    const b64 = partes[1].replace(/-/g, '+').replace(/_/g, '/');
    const relleno = b64 + '='.repeat((4 - (b64.length % 4)) % 4);
    const binario = atob(relleno);
    const bytes = Uint8Array.from(binario, (c) => c.charCodeAt(0));
    const json = new TextDecoder('utf-8').decode(bytes);
    const payload = JSON.parse(json);
    return payload && typeof payload === 'object' ? payload : null;
  } catch {
    return null;
  }
}

/** Guarda la sesión. Devuelve false si el token no tiene el formato esperado. */
export function guardarSesion({ token, nombre, idRol }) {
  const payload = decodificarPayload(token);
  if (!payload) return false;
  try {
    sessionStorage.setItem(CONFIG.CLAVE_TOKEN, token);
    sessionStorage.setItem(CONFIG.CLAVE_NOMBRE, String(nombre ?? ''));
    sessionStorage.setItem(CONFIG.CLAVE_ROL, String(Number(idRol)));
    return true;
  } catch {
    return false;
  }
}

export function obtenerToken() {
  try {
    return sessionStorage.getItem(CONFIG.CLAVE_TOKEN);
  } catch {
    return null;
  }
}

/** Datos de la sesión para pintar la interfaz (o null si no hay). */
export function obtenerSesion() {
  const token = obtenerToken();
  if (!token) return null;
  const payload = decodificarPayload(token);
  if (!payload) return null;
  const datos = payload.data && typeof payload.data === 'object' ? payload.data : {};
  const idRol = Number(sessionStorage.getItem(CONFIG.CLAVE_ROL) ?? datos.id_rol);
  return {
    nombre: sessionStorage.getItem(CONFIG.CLAVE_NOMBRE) || '',
    idRol,
    rol: NOMBRES_ROL[idRol] || 'Usuario',
    idUsuario: datos.id_usuario !== undefined ? Number(datos.id_usuario) : null,
    exp: typeof payload.exp === 'number' ? payload.exp : null, // segundos Unix
  };
}

/** ¿Hay token y todavía no vence? */
export function haySesion() {
  const s = obtenerSesion();
  if (!s) return false;
  if (s.exp !== null && Date.now() >= s.exp * 1000) return false;
  return true;
}

function limpiarSesion() {
  try {
    sessionStorage.removeItem(CONFIG.CLAVE_TOKEN);
    sessionStorage.removeItem(CONFIG.CLAVE_NOMBRE);
    sessionStorage.removeItem(CONFIG.CLAVE_ROL);
  } catch {
    /* sin acceso a sessionStorage: nada que limpiar */
  }
}

/**
 * Cierra la sesión y vuelve al login.
 * motivo: 'salio' (cierre voluntario) | 'vencida' | 'requerida'
 */
export function cerrarSesion(motivo = 'salio') {
  limpiarSesion();
  const url = new URL(CONFIG.PAGINA_LOGIN, window.location.href);
  url.searchParams.set('motivo', motivo);
  window.location.replace(url.toString());
}

let temporizador = null;

/** Revisa periódicamente si el token venció (A4: token vencido durante el uso). */
function vigilarExpiracion() {
  if (temporizador) return;
  temporizador = setInterval(() => {
    if (!haySesion()) cerrarSesion('vencida');
  }, CONFIG.REVISION_EXP_MS);
  // Al volver a la pestaña (equipo suspendido, etc.) se revisa de inmediato.
  document.addEventListener('visibilitychange', () => {
    if (!document.hidden && !haySesion()) cerrarSesion('vencida');
  });
}

/**
 * Llamar al inicio de toda página privada.
 * roles: arreglo de roles permitidos (opcional). Devuelve la sesión.
 */
export function protegerPagina(roles = null) {
  if (!haySesion()) {
    cerrarSesion(obtenerToken() ? 'vencida' : 'requerida');
    return null;
  }
  const sesion = obtenerSesion();
  if (roles && !roles.includes(sesion.idRol)) {
    window.location.replace(CONFIG.PAGINA_INICIO);
    return null;
  }
  vigilarExpiracion();
  return sesion;
}
