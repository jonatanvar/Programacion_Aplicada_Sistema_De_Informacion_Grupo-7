// fotos.js — imágenes del catálogo con fallback inteligente.
import { crear } from './ui.js';

const BASE = 'assets/img/equipos/';
const POR_CATEGORIA = { 1: 'sonido', 2: 'iluminacion', 3: 'camaras', 4: 'pantallas', 5: 'mobiliario' };
const FOTO_GENERICA = `${BASE}generico.svg`;

/**
 * Busca la foto específica usando el código (ej: cam-001.jpg).
 * Si no existe, usa la de la categoría (ej: camaras.jpg).
 * Si tampoco, usa generico.svg.
 */
export function fotoEquipo(idCategoria, codigo = null, alt = '', clase = 'av-foto-mini') {
    // Si nos dan un código, intentamos con él primero
    let nombreArchivo = codigo ? String(codigo).toLowerCase() : null;
    
    // Si no hay código, o falla, usamos la categoría
    if (!nombreArchivo) {
        nombreArchivo = POR_CATEGORIA[Number(idCategoria)];
    }

    const rutaInicial = nombreArchivo ? `${BASE}${nombreArchivo}.jpg` : FOTO_GENERICA;
    const img = crear('img', { src: rutaInicial, alt, class: clase, loading: 'lazy' });

    let intentos = 0;
    img.addEventListener('error', () => {
        // Fallback 1: Si falló el código específico, probar la categoría
        if (intentos === 0 && codigo) {
            intentos++;
            const archivoCat = POR_CATEGORIA[Number(idCategoria)];
            img.src = archivoCat ? `${BASE}${archivoCat}.jpg` : FOTO_GENERICA;
        } 
        // Fallback 2: Si falló la categoría (o ya intentamos), usar genérico
        else if (intentos <= 1) {
            intentos++;
            img.src = FOTO_GENERICA;
        }
    });

    return img;
}

export const fotoKit = (codigo = null, alt = '', clase = 'av-foto-mini') => {
    const archivoBase = codigo ? String(codigo).toLowerCase() : 'kit';
    const img = crear('img', { src: `${BASE}${archivoBase}.jpg`, alt, class: clase, loading: 'lazy' });
    
    let intento = 0;
    img.addEventListener('error', () => {
        if (intento === 0 && codigo) {
            intento++;
            img.src = `${BASE}kit.jpg`;
        } else if (intento <= 1) {
            intento++;
            img.src = FOTO_GENERICA;
        }
    });
    return img;
};

const sinTildes = (t) => String(t ?? '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().trim();
const POR_NOMBRE = { sonido: 'sonido', iluminacion: 'iluminacion', camaras: 'camaras', pantallas: 'pantallas', mobiliario: 'mobiliario' };

export const fotoPorNombre = (nombreCategoria, codigo = null, alt = '', clase = 'av-foto-mini') => {
    if (codigo) return fotoEquipo(0, codigo, alt, clase); // Reutiliza la lógica de código
    const archivo = POR_NOMBRE[sinTildes(nombreCategoria)];
    const img = crear('img', { src: archivo ? `${BASE}${archivo}.jpg` : FOTO_GENERICA, alt, class: clase, loading: 'lazy' });
    img.addEventListener('error', () => { img.src = FOTO_GENERICA; });
    return img;
};