// login.js — CU-01 Iniciar sesión.

import { CONFIG } from './config.js';
import { api } from './api.js';
import { guardarSesion, haySesion } from './auth.js';
import { mostrarAlerta, limpiarAlerta, setCargando, marcarInvalido, esCorreoValido } from './ui.js';

const MAX_CAMPO = 100;

const form = document.getElementById('formLogin');
const inCorreo = document.getElementById('correo');
const inClave = document.getElementById('clave');
const btnVer = document.getElementById('btnVer');
const btnIngresar = document.getElementById('btnIngresar');
const zonaAlerta = document.getElementById('zonaAlerta');

let bloqueado = false;

// Si ya hay una sesión vigente, no tiene sentido ver el login.
if (haySesion()) {
  window.location.replace(CONFIG.PAGINA_INICIO);
}

// Mensajes cuando llegamos aquí desde otra página (?motivo=...).
const MOTIVOS = {
  vencida: ['warning', 'Su sesión venció. Inicie sesión de nuevo.'],
  requerida: ['info', 'Inicie sesión para continuar.'],
  salio: ['success', 'Sesión cerrada correctamente.'],
};
const motivo = new URLSearchParams(window.location.search).get('motivo');
if (motivo && MOTIVOS[motivo]) {
  mostrarAlerta(zonaAlerta, ...MOTIVOS[motivo]);
}

// Mostrar/ocultar contraseña.
btnVer.addEventListener('click', () => {
  const visible = inClave.type === 'text';
  inClave.type = visible ? 'password' : 'text';
  btnVer.querySelector('i').className = visible ? 'bi bi-eye-slash' : 'bi bi-eye';
  btnVer.setAttribute('aria-label', visible ? 'Mostrar contraseña' : 'Ocultar contraseña');
});

function estadoBloqueado(si) {
  bloqueado = si;
  btnIngresar.disabled = si;
  btnIngresar.replaceChildren();
  const icono = document.createElement('i');
  icono.className = si ? 'bi bi-lock me-2' : 'bi bi-arrow-right me-2';
  btnIngresar.append(icono, document.createTextNode(si ? 'Cuenta bloqueada' : 'Ingresar'));
  btnIngresar.dataset.original = btnIngresar.innerHTML;
}

// Si el usuario cambia de correo, el bloqueo (que es de OTRA cuenta) ya no aplica.
inCorreo.addEventListener('input', () => {
  marcarInvalido(inCorreo, false);
  if (bloqueado) {
    estadoBloqueado(false);
    limpiarAlerta(zonaAlerta);
  }
});
inClave.addEventListener('input', () => marcarInvalido(inClave, false));

form.addEventListener('submit', async (e) => {
  e.preventDefault();
  if (bloqueado || btnIngresar.disabled) return;

  const correo = inCorreo.value.trim();
  const clave = inClave.value; // la clave NO se recorta ni se guarda en ningún sitio

  // Validación en el navegador (la API vuelve a validar todo).
  const correoOk = esCorreoValido(correo, MAX_CAMPO);
  const claveOk = clave.length > 0 && clave.length <= MAX_CAMPO;
  marcarInvalido(inCorreo, !correoOk);
  marcarInvalido(inClave, !claveOk);
  if (!correoOk || !claveOk) {
    mostrarAlerta(
      zonaAlerta,
      'danger',
      !correoOk ? 'Ingrese un correo electrónico válido.' : 'Ingrese su contraseña.'
    );
    return;
  }

  setCargando(btnIngresar, true, 'Ingresando…');
  mostrarAlerta(zonaAlerta, 'info', 'Verificando sus credenciales. Espere un momento.');

  const r = await api.post('auth', { correo, clave }, { auth: false });

  if (r.ok && r.data && typeof r.data.token === 'string') {
    const guardada = guardarSesion({
      token: r.data.token,
      nombre: r.data.nombre,
      idRol: r.data.id_rol,
    });
    if (guardada) {
      inClave.value = '';
      window.location.replace(CONFIG.PAGINA_INICIO);
      return;
    }
    setCargando(btnIngresar, false);
    mostrarAlerta(zonaAlerta, 'danger', 'No se pudo iniciar la sesión en este navegador. Intente de nuevo.');
    return;
  }

  setCargando(btnIngresar, false);

  if (r.codigo === 403) {
    // A3: cuenta bloqueada tras intentos fallidos.
    estadoBloqueado(true);
    mostrarAlerta(
      zonaAlerta,
      'warning',
      'Cuenta bloqueada por intentos fallidos. Contacte al administrador.'
    );
  } else if (r.codigo === 401) {
    // A1/A2: mensaje genérico, sin decir qué dato falló ni si la cuenta está inactiva.
    marcarInvalido(inClave, true);
    inClave.value = '';
    inClave.focus();
    mostrarAlerta(zonaAlerta, 'danger', 'Usuario o contraseña incorrectos.');
  } else if (r.codigo === 0) {
    mostrarAlerta(zonaAlerta, 'danger', r.mensaje);
  } else if (r.codigo === 400) {
    mostrarAlerta(zonaAlerta, 'danger', r.mensaje);
  } else {
    mostrarAlerta(zonaAlerta, 'danger', 'No fue posible iniciar sesión. Intente de nuevo más tarde.');
  }
});
