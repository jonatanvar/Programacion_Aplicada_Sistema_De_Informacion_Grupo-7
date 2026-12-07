// config.js — ÚNICO lugar para ajustar valores globales del frontend.

export const CONFIG = {
  NOMBRE_APP: 'AudioVisual Pro',

  // La API vive en el mismo origen: http://localhost:8000/?route=<ruta>
  // Si algún día se sirve bajo una subcarpeta (ej. XAMPP: /Proyecto/Public/),
  // cambia solo esta línea (debe terminar en "/").
  API_BASE: '/',
  API_TIMEOUT_MS: 15000,

  // Páginas (relativas a Public/app/)
  PAGINA_LOGIN: 'index.html',
  PAGINA_INICIO: 'app.html',

  // Logo: cuando lo tengas, copia el archivo aquí y ajusta la ruta/extensión.
  LOGO_RUTA: 'assets/img/logo.svg',

  // Claves de sessionStorage (nunca guardar la contraseña).
  CLAVE_TOKEN: 'av_token',
  CLAVE_NOMBRE: 'av_nombre',
  CLAVE_ROL: 'av_rol',

  // Cada cuántos ms se revisa si el token ya venció.
  // (No usamos un solo setTimeout: con tokens de 1000 h se desbordaría.)
  REVISION_EXP_MS: 15000,
};

export const ROLES = Object.freeze({
  ADMINISTRADOR: 1,
  VENTAS: 2,
  BODEGA: 3,
  TECNICO: 4,
});

export const NOMBRES_ROL = Object.freeze({
  1: 'Administrador',
  2: 'Ventas',
  3: 'Bodega',
  4: 'Técnico',
});
