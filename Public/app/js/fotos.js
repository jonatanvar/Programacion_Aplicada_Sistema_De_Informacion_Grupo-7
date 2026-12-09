// fotos.js — imágenes del catálogo con fallback inteligente.
import { crear } from './ui.js';

const BASE = 'assets/img/equipos/';
const POR_CATEGORIA = {
  1: 'sonido',
  2: 'iluminacion',
  3: 'camaras',
  4: 'pantallas',
  5: 'mobiliario',
};
const FALLBACK_POR_CATEGORIA = {
  1: `${BASE}son-001.jpg`,
  2: `${BASE}ilu-001.jpg`,
  3: `${BASE}cam-001.jpg`,
  4: `${BASE}pan-001.jpg`,
  5: `${BASE}mob-001.jpg`,
};
const POR_PREFIJO = {
  son: `${BASE}son-001.jpg`,
  ilu: `${BASE}ilu-001.jpg`,
  cam: `${BASE}cam-001.jpg`,
  pan: `${BASE}pan-001.jpg`,
  mob: `${BASE}mob-001.jpg`,
  ope: `${BASE}ope-001.jpg`,
  kit: `${BASE}kit-001.jpg`,
};
const FOTO_GENERICA = `${BASE}generico.svg`;
const FOTO_LOGO = 'assets/img/logo.svg';

const sinTildes = (t) =>
  String(t ?? '')
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .trim();

const POR_NOMBRE = {
  sonido: 1,
  iluminacion: 2,
  camaras: 3,
  pantallas: 4,
  mobiliario: 5,
};

function resolverCategoria(idCategoria, nombreCategoria = '', codigo = '') {
  const numCat = Number(idCategoria);
  if (FALLBACK_POR_CATEGORIA[numCat]) return numCat;

  const porNombre = POR_NOMBRE[sinTildes(nombreCategoria)];
  if (porNombre) return porNombre;

  const prefijo = String(codigo ?? '').trim().toLowerCase().split('-')[0];
  if (prefijo === 'son') return 1;
  if (prefijo === 'ilu') return 2;
  if (prefijo === 'cam') return 3;
  if (prefijo === 'pan') return 4;
  if (prefijo === 'mob') return 5;
  return 0;
}

function aplicarFallbackSeguro(img, candidatos) {
  const cola = [...new Set(candidatos.filter(Boolean))];
  let idx = 0;

  if (cola.length === 0) {
    cola.push(FOTO_LOGO);
  }

  img.src = cola[0];

  img.addEventListener('error', () => {
    idx += 1;
    if (idx < cola.length) {
      img.src = cola[idx];
    } else if (img.src !== FOTO_LOGO && !img.src.endsWith('/assets/img/logo.svg')) {
      img.src = FOTO_LOGO;
    }
  });
}

/**
 * Busca la foto específica usando el código (ej: cam-001.jpg).
 * Si no existe, usa una foto base de su categoría/prefijo y luego generico.svg / logo.svg.
 */
export function fotoEquipo(idCategoria, codigo = null, alt = '', clase = 'av-foto-mini', nombreCategoria = '') {
  const codLimpio = codigo ? String(codigo).trim().toLowerCase() : '';
  const prefijo = codLimpio.split('-')[0];
  const catResuelta = resolverCategoria(idCategoria, nombreCategoria, codLimpio);

  const candidatos = [
    codLimpio ? `${BASE}${codLimpio}.jpg` : null,
    FALLBACK_POR_CATEGORIA[catResuelta] ?? null,
    POR_PREFIJO[prefijo] ?? null,
    POR_CATEGORIA[catResuelta] ? `${BASE}${POR_CATEGORIA[catResuelta]}.jpg` : null,
    FOTO_GENERICA,
    FOTO_LOGO,
  ];

  const img = crear('img', { alt, class: clase, loading: 'lazy' });
  aplicarFallbackSeguro(img, candidatos);
  return img;
}

export const fotoKit = (codigo = null, alt = '', clase = 'av-foto-mini') => {
  const codLimpio = codigo ? String(codigo).trim().toLowerCase() : '';
  const candidatos = [
    codLimpio ? `${BASE}${codLimpio}.jpg` : null,
    `${BASE}kit-001.jpg`,
    `${BASE}kit-res.jpg`,
    `${BASE}kit.jpg`,
    FOTO_GENERICA,
    FOTO_LOGO,
  ];

  const img = crear('img', { alt, class: clase, loading: 'lazy' });
  aplicarFallbackSeguro(img, candidatos);
  return img;
};

export const fotoPorNombre = (nombreCategoria, codigo = null, alt = '', clase = 'av-foto-mini', idCategoria = 0) => {
  const catResuelta = resolverCategoria(idCategoria, nombreCategoria, codigo);
  if (codigo || catResuelta) {
    return fotoEquipo(catResuelta, codigo, alt, clase, nombreCategoria);
  }

  const archivo = POR_NOMBRE[sinTildes(nombreCategoria)];
  const candidatos = [
    archivo ? `${BASE}${POR_CATEGORIA[archivo]}.jpg` : null,
    FOTO_GENERICA,
    FOTO_LOGO,
  ];
  const img = crear('img', { alt, class: clase, loading: 'lazy' });
  aplicarFallbackSeguro(img, candidatos);
  return img;
};
