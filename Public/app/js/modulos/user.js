// modulos/user.js — CU-02 Gestionar usuarios y roles (solo Administrador).
// Este archivo es SOLO configuración: la lista, el modal y los botones los pone crud.js.
// Contrato de la API: ver CONTEXTO_FRONTEND.md, sección 6.

import { api } from '../api.js';
import { NOMBRES_ROL } from '../config.js';
import { insignia, formatearFechaHora, confirmar, toast, crear } from '../ui.js';
import { abrirFormulario } from '../crud.js';

// Si la API rechaza "rol" o "activo" con 400, prueba cambiar a String (una sola línea).
const aNumero = (valor) => Number(valor);

const OPCIONES_ROL = Object.entries(NOMBRES_ROL).map(([valor, texto]) => ({ valor, texto }));

const esMismoUsuario = (fila, sesion) =>
  sesion.idUsuario !== null && Number(fila.id_usuario) === sesion.idUsuario;

const estaActivo = (fila) => Number(fila.activo) === 1;

const CAMPOS_CLAVE = [
  { nombre: 'clave', etiqueta: 'Nueva contraseña', tipo: 'clave', requerido: true, min: 8, max: 100, ayuda: 'Mínimo 8 caracteres.' },
  {
    nombre: 'confirmaClave', etiqueta: 'Confirmar contraseña', tipo: 'clave', requerido: true, max: 100,
    validar: (valor, datos) => (valor !== datos.clave ? 'Las contraseñas no coinciden.' : null),
  },
];

export default {
  titulo: 'Usuarios',
  singular: 'usuario',
  plural: 'usuarios',
  subtitulo: 'Cree usuarios, asigne su rol y controle su acceso al sistema.',
  ruta: 'user',
  idCampo: 'id_usuario',
  roles: [1],
  placeholderBuscar: 'Buscar por nombre, correo o rol…',

  columnas: [
    { campo: 'nombre', titulo: 'Nombre', render: (f) => crear('span', { class: 'fw-semibold' }, f.nombre) },
    { campo: 'correo', titulo: 'Correo', ocultarMovil: true },
    { campo: 'rol', titulo: 'Rol', render: (f) => insignia(f.rol, 'primary') },
    { campo: 'activo', titulo: 'Estado', render: (f) => (estaActivo(f) ? insignia('Activo', 'success') : insignia('Inactivo', 'secondary')) },
    { campo: 'ultimo_acceso', titulo: 'Último acceso', ocultarMovil: true, render: (f) => formatearFechaHora(f.ultimo_acceso) || 'Nunca' },
  ],

  buscar: ['nombre', 'correo', 'rol'],
  filtros: [
    { campo: 'id_rol', etiqueta: 'Rol', opciones: OPCIONES_ROL },
    { campo: 'activo', etiqueta: 'Estado', opciones: [{ valor: '1', texto: 'Activos' }, { valor: '0', texto: 'Inactivos' }] },
  ],

  acciones: { crear: true, editar: true },

  campos: [
    {
      nombre: 'nombre', etiqueta: 'Nombre completo', tipo: 'texto', requerido: true, max: 100,
      patron: /^[\p{L} ]+$/u, mensajePatron: 'Use solo letras y espacios.',
    },
    { nombre: 'correo', etiqueta: 'Correo electrónico', tipo: 'correo', requerido: true, max: 100 },
    {
      nombre: 'rol', etiqueta: 'Rol', tipo: 'select', requerido: true, opciones: OPCIONES_ROL,
      valorDe: (f) => f.id_rol,
      bloqueado: (f, s) => esMismoUsuario(f, s),
      motivoBloqueo: 'No puede cambiar su propio rol.',
    },
    {
      nombre: 'activo', etiqueta: 'Estado', tipo: 'select', requerido: true, soloEditar: true,
      opciones: [{ valor: '1', texto: 'Activo' }, { valor: '0', texto: 'Inactivo' }],
      valorDe: (f) => f.activo,
      bloqueado: (f, s) => esMismoUsuario(f, s),
      motivoBloqueo: 'No puede desactivar su propia cuenta.',
    },
    { nombre: 'clave', etiqueta: 'Contraseña', tipo: 'clave', requerido: true, min: 8, max: 100, soloCrear: true, ayuda: 'Mínimo 8 caracteres. Se guarda cifrada.' },
    {
      nombre: 'confirmaClave', etiqueta: 'Confirmar contraseña', tipo: 'clave', requerido: true, max: 100, soloCrear: true,
      validar: (valor, datos) => (valor !== datos.clave ? 'Las contraseñas no coinciden.' : null),
    },
  ],

  cuerpoCrear: (d) => ({ nombre: d.nombre, correo: d.correo, rol: aNumero(d.rol), clave: d.clave, confirmaClave: d.confirmaClave }),
  cuerpoEditar: (d) => ({ nombre: d.nombre, correo: d.correo, rol: aNumero(d.rol), activo: aNumero(d.activo) }),

  // A1: usuario duplicado → la API responde 400 "El correo ya está registrado en la BD."
  campoDeError: (mensaje) => (/correo/i.test(mensaje) ? 'correo' : null),

  accionesFila: [
    {
      icono: 'bi-key', titulo: 'Cambiar contraseña',
      ejecutar: async (fila) => {
        await abrirFormulario({
          titulo: `Cambiar contraseña de ${fila.nombre}`,
          textoGuardar: 'Cambiar contraseña',
          campos: CAMPOS_CLAVE,
          aviso: 'La nueva contraseña reemplaza a la actual de inmediato.',
          enviar: (d) => api.patch(`user/password/${fila.id_usuario}`, { clave: d.clave, confirmaClave: d.confirmaClave }),
        });
      },
    },
    {
      // A2: desactivar → el usuario pierde el acceso de inmediato.
      icono: 'bi-person-dash', titulo: 'Desactivar usuario', clase: 'text-danger',
      visible: (f) => estaActivo(f),
      deshabilitado: (f, s) => (esMismoUsuario(f, s) ? 'No puede desactivar su propia cuenta.' : null),
      ejecutar: async (fila, { recargar }) => {
        const si = await confirmar('Desactivar usuario', `¿Desactivar a ${fila.nombre}? Perderá el acceso de inmediato.`, { textoOk: 'Desactivar', peligro: true });
        if (!si) return;
        const r = await api.delete(`user/${fila.id_usuario}`);
        toast(r.mensaje, r.ok ? 'success' : 'danger');
        if (r.ok) recargar();
      },
    },
    {
      icono: 'bi-person-check', titulo: 'Activar usuario', clase: 'text-success',
      visible: (f) => !estaActivo(f),
      ejecutar: async (fila, { recargar }) => {
        const si = await confirmar('Activar usuario', `¿Activar a ${fila.nombre}? Podrá iniciar sesión de nuevo.`, { textoOk: 'Activar' });
        if (!si) return;
        const r = await api.put(`user/${fila.id_usuario}`, { nombre: fila.nombre, correo: fila.correo, rol: aNumero(fila.id_rol), activo: aNumero(1) });
        toast(r.mensaje, r.ok ? 'success' : 'danger');
        if (r.ok) recargar();
      },
    },
  ],
};
