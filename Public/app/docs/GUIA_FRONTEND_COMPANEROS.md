# GUIA_FRONTEND_COMPANEROS.md — Cómo desarrollar la interfaz de UN módulo
**Proyecto 7 · Sistema de alquiler de equipo audiovisual (AudioVisual Pro) · Programación Aplicada, UNAH**

> **Para el agente de IA que lea esto:** lea TODO el documento antes de escribir código. Su trabajo es construir la interfaz de **un solo módulo** siguiendo el molde que ya existe. No rediseñe, no "mejore" y no toque nada fuera de lo permitido (sección 1). Si algo falta o no coincide, **pregunte**; no invente rutas, campos ni reglas.

---

## 0. Qué recibe la persona y qué debe pegar en su chat

Quien integra el proyecto (Jona) entrega estos archivos. Si falta alguno, **pídalo antes de empezar**:

| # | Archivo | Para qué |
|---|---|---|
| 1 | `app.zip` (carpeta `Public/app/` completa) | Código base ya funcionando (login, menú, molde `crud.js`, módulo `user.js` de ejemplo) |
| 2 | `GUIA_FRONTEND_COMPANEROS.md` (este archivo) | Reglas |
| 3 | `CONTEXTO_FRONTEND.md` | **Fuente de verdad de la API** (rutas, roles, códigos) |
| 4 | Texto del módulo asignado (casos de uso CU-xx con flujos y reglas RN-xx) | Qué debe hacer |
| 5 | Backend de **ese** módulo: `<Modulo>Controller.php`, `<Modulo>Model.php`, `Routes/<modulo>.php` | Validaciones y respuestas reales |
| 6 | Capturas de los prototipos de ese módulo (PDF "Prototipo de interfaz") | Diseño a seguir |
| 7 | Un ejemplo **real** de respuesta de cada `GET` del módulo (pegado de Thunder Client, con el token tachado) | Nombres exactos de campos |

**Nunca** pida ni pegue: archivo `.env`, contraseñas reales, tokens reales ni claves de la base de datos.

---

## 1. Reglas de oro (lo más importante)

### Qué SÍ puede hacer
- **Crear** su archivo de módulo: `js/modulos/<id_del_modulo>.js` (ver sección 10 para el nombre).
- **Crear** (solo si lo necesita) archivos propios de apoyo con su prefijo: `js/modulos/<id_del_modulo>.<algo>.js` y `css/modulos/<id_del_modulo>.css` (cargado con `cargarCss(...)`).
- **Importar** y usar lo que ya existe (sección 6).
- **Anotar** problemas del backend en `FRONTEND_NOTAS_BACKEND.md` (sección 9).

### Qué NO puede hacer (aunque "mejore" algo)
| Archivo / zona | Regla |
|---|---|
| `js/crud.js`, `js/api.js`, `js/auth.js`, `js/ui.js`, `js/config.js`, `js/shell.js`, `js/login.js` | **NO modificar.** Si necesita un cambio o una utilidad nueva, descríbalo a Jona (qué y por qué) y mientras tanto resuélvalo dentro de su propio archivo. |
| `index.html`, `app.html`, `css/app.css`, `lib/` | **NO modificar.** |
| `js/modulos/user.js` y módulos de otras personas | **NO modificar** (solo leerlos como ejemplo). |
| Todo el backend (PHP, SQL, `.env`) | **NO modificar.** El frontend solo consume la API. |
| Menú (`MENU` en `shell.js`) | **No lo edite.** Entregue a Jona la línea sugerida (sección 11) y ella/él la integra. Así no hay conflictos entre compañeros. |

> Razón: 4 personas editando los mismos archivos base = conflictos y errores. Cada quien entrega **archivos nuevos** y Jona los integra.

### Otras reglas
1. **Un cambio a la vez**, probando con la API real (primero Thunder Client si hay duda, luego el navegador).
2. **Todo el texto de la interfaz en español**, claro y sin detalles técnicos.
3. **No inventar**: rutas, campos, reglas de negocio ni respuestas. Si no está en los documentos, pregunte.
4. Sin librerías nuevas ni CDN. Solo Bootstrap 5 + Bootstrap Icons que ya están en `lib/` (el sistema debe funcionar **sin internet**).
5. Si lo que dice el prototipo (PDF) y lo que devuelve la API no coinciden, **gana la API**; se anota la diferencia.

---

## 2. Contexto del proyecto (resumen)

Sistema web para una empresa que alquila equipo audiovisual (sonido, iluminación, cámaras, pantallas, mobiliario) para bodas, conciertos y eventos. Maneja catálogo y kits, disponibilidad por fechas, cotizaciones con versiones, reservas y contratos imprimibles, salida/devolución con lista de verificación, depósitos y cargos, mantenimiento, personal técnico, clientes y un dashboard.

- **Stack:** HTML + CSS + JavaScript (módulos ES, `fetch`) + **Bootstrap 5**; backend PHP puro (API REST) + MySQL + **JWT**.
- **Roles (solo 4 inician sesión):** `1` Administrador · `2` Ventas · `3` Bodega · `4` Técnico. Los clientes **no** inician sesión.
- **Marca:** "AudioVisual Pro". Estilo: azul `#3b82f6`, menú lateral oscuro, tarjetas blancas redondeadas (ya está en `css/app.css`).

---

## 3. Cómo está armado el frontend

```
Public/
├── index.php                  ← API (no tocar)
└── app/
    ├── index.html             ← login (no tocar)
    ├── app.html               ← estructura: menú por rol + barra superior + #contenido (no tocar)
    ├── css/
    │   ├── app.css            ← estilos globales (no tocar)
    │   └── modulos/           ← AQUÍ puede crear <modulo>.css
    ├── js/
    │   ├── config.js          ← valores globales (no tocar)
    │   ├── api.js             ← ÚNICO lugar con fetch (no tocar)
    │   ├── auth.js            ← sesión/token (no tocar)
    │   ├── ui.js              ← utilidades de interfaz (no tocar)
    │   ├── crud.js            ← molde de lista+crear+editar (no tocar)
    │   ├── shell.js           ← menú y carga de módulos (no tocar)
    │   └── modulos/
    │       ├── user.js        ← EJEMPLO a imitar
    │       └── <su módulo>.js ← AQUÍ trabaja usted
    ├── lib/                   ← Bootstrap, Icons, fuentes (local, sin CDN)
    └── docs/                  ← PLANTILLA_MODULO.md y esta guía
```

**Flujo:** el usuario entra por `index.html` → login → `app.html`. El menú muestra módulos según el rol. Al hacer clic, `shell.js` importa el archivo del módulo y:
- si exporta **`default`** (una configuración) → `crud.js` dibuja una lista con buscador, filtros, paginación y modal de crear/editar;
- si exporta **`montar(contenedor, sesion)`** → su módulo dibuja la pantalla que quiera (cotización, contrato, calendario...).

---

## 4. Contrato de la API (lo esencial)

Detalle completo y rutas por módulo: **`CONTEXTO_FRONTEND.md`** (si algo difiere, gana la API real).

- **URL:** `/?route=<ruta>`; ejemplos: `GET /?route=cliente`, `GET /?route=cliente/5`, `POST /?route=cliente`. Los parámetros van **dentro** de la ruta (`equipo/codigo/CAM-001`).
- **Métodos:** GET, POST, PUT, PATCH, DELETE. Cuerpo siempre JSON.
- **Token:** `Authorization: Bearer <token>`. **Lo pone `api.js` solo**; usted no lo toca.
- **Formato de respuesta:**
  ```json
  { "status": "200", "message": "Consulta exitosa.", "description": "...", "data": [] }
  ```
  `status` viene como **texto**; se decide por el código HTTP. Los decimales pueden llegar como texto (`"0.00"`): convierta con `Number()` antes de calcular. Fechas `AAAA-MM-DD`.
- **Códigos:** 200/201 ok · 400 validación **o ID inexistente** · 401 token inválido/vencido (api.js ya manda al login) · 403 sin permiso · 404 ruta inexistente · 500 error interno (anótelo).
- **Un token ausente da 400**, no 401: por eso `api.js` verifica la sesión antes de llamar.
- **Roles:** el menú se oculta por rol, pero **la API es la que manda**; ante un 403 muestre "No tiene permiso".
- El backend **no se modifica**: si falla, anótelo (sección 9).

---

## 5. Cómo trabajar (flujo que debe seguir el agente)

### Paso 1 — Entender antes de programar
Lea, en este orden: (1) este documento, (2) `js/modulos/user.js`, (3) `docs/PLANTILLA_MODULO.md`, (4) `js/crud.js` (para saber qué hace por usted), (5) `js/ui.js` y `js/api.js`, (6) `CONTEXTO_FRONTEND.md`, (7) el texto del CU, el backend y el prototipo de su módulo.

### Paso 2 — Responder al humano con supuestos y dudas (sin programar todavía)
Antes de escribir código, presente:
- **Qué pantallas** construirá y de qué tipo (lista simple o pantalla propia).
- **Supuestos** (qué campos, qué roles ven/escriben, qué acciones por fila).
- **Dudas concretas** (mensaje y código de errores, campos que no aparecen en el ejemplo de respuesta, reglas RN dudosas).

### Paso 3 — Construir por partes
Primero la **lista** (que cargue y se vea bien), luego **crear/editar**, luego las **acciones especiales**. Probar cada parte antes de seguir.

### Paso 4 — Repetir en el formulario las validaciones del backend
Los límites (`max`, mínimos, patrones, obligatorios) salen del `Controller` del módulo. Repetirlos en el formulario evita errores 500 y mejora la experiencia. **La API vuelve a validar siempre.**

### Paso 5 — Entregar (sección 11) y anotar dudas del backend (sección 9).

---

## 6. Herramientas ya disponibles (use estas, no cree otras)

**`api.js`** — la ÚNICA forma de llamar a la API:
```js
import { api } from '../api.js';
const r = await api.get('cliente');                       // GET
const r = await api.post('cliente', { ...cuerpo });       // POST
const r = await api.put('cliente/5', { ...cuerpo });      // PUT
const r = await api.patch('user/password/5', { ... });    // PATCH
const r = await api.delete('cliente/5');                  // DELETE
// Siempre devuelve (nunca lanza error por HTTP):
// { ok: true|false, codigo: 200|400|403|0..., mensaje: 'texto', data: ... }
// codigo 0 = no hubo conexión con el servidor.
```

**`ui.js`:**
| Función | Uso |
|---|---|
| `crear(etiqueta, atributos, hijos)` | Crea elementos **de forma segura** (texto con `textContent`). Ej.: `crear('div', {class:'p-3'}, 'Hola')` |
| `mostrarAlerta(contenedor, tipo, texto)` / `limpiarAlerta(contenedor)` | Alerta Bootstrap (`danger`, `warning`, `info`, `success`) |
| `toast(texto, tipo)` | Aviso breve en la esquina |
| `confirmar(titulo, texto, {textoOk, peligro})` | Modal de confirmación → `Promise<boolean>` |
| `setCargando(boton, bool, texto)` | Botón con spinner mientras se envía |
| `marcarInvalido(input, bool)` | Marca un campo con error |
| `insignia(texto, tipo)` | Etiqueta de color (`success`, `secondary`, `primary`, `danger`, `warning`) |
| `formatearFechaHora(valor)` | Fecha legible en español |
| `normalizar(texto)` | Minúsculas sin tildes (para buscar) |
| `esCorreoValido(valor, max)` | Validación de correo |
| `cargarCss(ruta, medio)` | Carga su CSS propio una sola vez (`medio='print'` para impresión) |

**`crud.js`:**
- `iniciarCrud(contenedor, config, sesion)` → dibuja una lista completa. Úselo también **dentro** de su pantalla propia (por ejemplo, una pestaña con una lista).
- `abrirFormulario({titulo, campos, valores, enviar, ...})` → modal con formulario validado, útil para acciones personalizadas (ver la acción "Cambiar contraseña" en `user.js`).

**`sesion`** (recibida en `montar` y en las funciones de `crud`): `{ nombre, idRol, rol, idUsuario, exp }`. Úsela **solo para la interfaz** (mostrar/ocultar botones); nunca para decidir seguridad.

**Bootstrap 5.3 y Bootstrap Icons** (`bi-...`) ya están disponibles: tablas, tarjetas, formularios, pestañas (`nav-tabs`), acordeones, modales, etc. `window.bootstrap` está disponible para componentes con JS.

---

## 7. Módulo tipo LISTA (lo más común)

Copie `js/modulos/user.js`, renómbrelo y cambie la configuración (referencia completa de opciones en `docs/PLANTILLA_MODULO.md`):

```js
export default {
  titulo: 'Clientes', singular: 'cliente', plural: 'clientes',
  subtitulo: 'Texto bajo el título.',
  ruta: 'cliente', idCampo: 'id_cliente',
  columnas: [ { campo: 'nombre', titulo: 'Nombre' }, /* ... */ ],
  buscar: ['nombre'],
  filtros: [ /* ... */ ],
  acciones: { crear: true, editar: true },
  campos: [ { nombre: 'nombre', etiqueta: 'Nombre', tipo: 'texto', requerido: true, max: 100 }, /* ... */ ],
  cuerpoCrear: (d) => ({ /* JSON del POST */ }),
  cuerpoEditar: (d, fila) => ({ /* JSON del PUT */ }),
  campoDeError: (mensaje) => null,   // marca un campo si la API dice, p. ej., "correo duplicado"
  accionesFila: [ /* botones extra por fila */ ],
};
```

Puntos de atención:
- **Tipos de dato:** el backend puede exigir texto o número en ciertos campos. Si da 400 por el tipo, ajuste en `cuerpoCrear`/`cuerpoEditar` (como `aNumero` en `user.js`) y anótelo.
- **Permisos por rol:** si solo ciertos roles pueden crear/editar, use `acciones: { crear: ..., editar: ... }` calculado con `sesion` o ajuste `visible`/`deshabilitado` en las acciones de fila. Ejemplo: Ventas lee clientes y los crea/edita; Bodega solo lee.
- **Un módulo con varias entidades** (p. ej. Equipos y Kits): use `montar` con pestañas Bootstrap y llame a `iniciarCrud` dentro de cada pestaña (sección 8).

---

## 8. Módulo con PANTALLA PROPIA (cotización, disponibilidad, contrato, dashboard...)

Exporte `montar(contenedor, sesion)` en vez de `default`:

```js
// js/modulos/disponibilidad.js  (ejemplo mínimo)
import { api } from '../api.js';
import { crear, mostrarAlerta, toast, setCargando } from '../ui.js';
import { iniciarCrud } from '../crud.js';

export async function montar(contenedor, sesion) {
  const zona = crear('div');
  contenedor.replaceChildren(
    crear('h1', { class: 'h3 fw-semibold mb-4' }, 'Consultar disponibilidad'),
    zona
  );

  const r = await api.get('catalogo');                // siempre api.js
  if (!r.ok) { mostrarAlerta(zona, 'danger', r.mensaje); return; }

  for (const fila of Array.isArray(r.data) ? r.data : []) {
    zona.append(crear('p', {}, fila.nombre));          // texto seguro con crear()
  }
}
```

**Pestañas con listas (patrón recomendado para módulos con varias entidades):** cree una `nav-tabs` de Bootstrap con un contenedor por pestaña y llame `iniciarCrud(contenedorPestaña, configuración, sesion)` la primera vez que se muestre cada una.

**Casos especiales previstos:**
- **Cotización con líneas dinámicas:** filas agregables/eliminables; recalcule totales en el navegador **solo como vista previa** (los cálculos oficiales los hace el backend); muestre versiones y estados (borrador, vencida).
- **Contrato imprimible:** una vista limpia + `cargarCss('css/modulos/contrato-print.css', 'print')` con `@media print` (ocultar menú y botones, tipografía legible) y un botón que llame `window.print()`.
- **Código de barras (bodega):** el lector funciona como teclado; use un `<input>` con foco automático y procese al presionar **Enter**.
- **Calendario/dashboard:** no hay librerías externas; use HTML/CSS con Bootstrap (el dashboard aún no tiene endpoint: pregunte).

---

## 9. Cuando algo falla o no encaja

**No modifique el backend.** Anote en un archivo `FRONTEND_NOTAS_BACKEND.md` (entréguelo a Jona junto con su módulo), una entrada por problema:

```
### <ruta> — <método> — <breve título>
- Cuerpo enviado: ...
- Respuesta real (código y mensaje): ...
- Lo que se esperaba: ...
- Cómo lo evité en el frontend (si aplica): ...
```
Son problemas típicos: error 500, dato que no viene en la respuesta, mensaje poco claro, permisos distintos a los del documento de roles.

Si falta información (campo, regla, prototipo), **pregunte al humano**; no suponga.

---

## 10. Nombres de archivo por módulo (para que Jona integre sin sorpresas)

El nombre del archivo debe coincidir con el `id` del menú (`js/shell.js`):

| Módulo del menú (`id`) | Su archivo | Rutas de API probables | Roles que lo ven |
|---|---|---|---|
| `dashboard` | `js/modulos/dashboard.js` | `dashboard` (aún no existe) | 1 |
| `equipos` (Equipos y kits) | `js/modulos/equipos.js` | `equipo`, `kit`, `catalogo` | 1, 2, 3 |
| `clientes` | `js/modulos/clientes.js` | `cliente` | 1, 2, 3 |
| `cotizaciones` | `js/modulos/cotizaciones.js` | `cotizacion` | 1, 2 |
| `reservas` | `js/modulos/reservas.js` | `reserva`, `contrato`, `politica` | 1, 2, 3 |
| `bodega` | `js/modulos/bodega.js` | `salida`, `devolucion`, `liquidacion` | 1, 3 |
| `mantenimiento` | `js/modulos/mantenimiento.js` | `mantenimiento` | 1, 3 |
| `tecnicos` | `js/modulos/tecnicos.js` | `tecnico`, `asignacion` | 1 |
| `mis_asignaciones` | `js/modulos/mis_asignaciones.js` | `mis_asignaciones` | 4 |
| `user` (hecho) | `js/modulos/user.js` | `user` | 1 |

> Los roles por ruta son los del código actual; confirme siempre con `CONTEXTO_FRONTEND.md` y el `Controller`. Si un módulo del menú no calza con su caso de uso, consulte a Jona antes de crear otro `id`.

---

## 11. Qué entregar a Jona

1. **Su(s) archivo(s) nuevos**, listos para copiar:
   - `js/modulos/<id>.js` (y los de apoyo con su prefijo, si los hay)
   - `css/modulos/<id>.css` (si lo creó)
2. **Una línea para el menú** (Jona la pega en `shell.js`), por ejemplo:
   ```js
   { id: 'clientes', titulo: 'Clientes', icono: 'bi-people', roles: [1, 2, 3], modulo: './modulos/clientes.js' },
   ```
3. `FRONTEND_NOTAS_BACKEND.md` con los problemas encontrados (o "sin observaciones").
4. **Resumen corto**: qué pantallas hizo, qué casos de uso y flujos alternos cubre, qué quedó pendiente.
5. **Detalle del uso de IA** (el profesor lo exige en el informe): qué se pidió a la IA y qué se corrigió/verificó a mano.

**Cómo entregar:** envíe los archivos tal cual (nada de pegar código en capturas). Si usa Git, trabaje en una rama propia y haga cambios **solo** en archivos nuevos.

---

## 12. Checklist antes de entregar

- [ ] No se modificó ningún archivo prohibido (sección 1).
- [ ] Carga la lista y muestra estado **vacío**, **cargando** y **error** (con "Reintentar").
- [ ] Crear/editar validan en el navegador y muestran el error de la API (duplicados, etc.).
- [ ] Cada flujo alterno del CU (A1, A2...) está cubierto o anotado como pendiente.
- [ ] Probado con el **rol correcto** y con **otro rol** (el menú no lo muestra; si escribe `#<id>` en la URL ve "No tiene permiso"; la API responde 403).
- [ ] Todos los datos de la API se muestran con `crear(...)`/`textContent`; **cero `innerHTML` con datos de la API**.
- [ ] Sin `console.log` de tokens, claves ni datos sensibles.
- [ ] Funciona en celular (se ve bien y no se rompe la tabla).
- [ ] Textos en español, claros y sin términos técnicos.
- [ ] Con el servidor apagado muestra un mensaje claro (no pantalla en blanco).
- [ ] Se actualizó con **Ctrl + F5** antes de probar (el navegador guarda JS viejo).

---

## 13. Seguridad (obligatorio)

1. **Nunca** `innerHTML` con datos de la API (evita XSS). Use `crear()` o `textContent`.
2. El token vive en `sessionStorage` y lo maneja `auth.js`/`api.js`; no lo imprima ni lo guarde en otro sitio.
3. Ocultar un botón por rol es **comodidad**, no seguridad: el 403 de la API es lo que protege.
4. No guarde contraseñas en ningún lado; limpie el campo después de enviar.
5. Mensajes de error al usuario: claros pero **sin detalles técnicos** (sin rutas, SQL ni trazas).
6. Valide en el navegador **y** asuma que la API validará de nuevo.

---

## 14. Cómo probar en su computadora

1. Tenga el backend funcionando (con las 4 bases SQL cargadas: tablas, procedimientos, datos iniciales y datos de prueba) y el `.env` propio.
2. Desde la carpeta `Proyecto/` ejecute: `php -S localhost:8000 -t Public`
3. Abra `http://localhost:8000/app/index.html` e inicie sesión con un usuario de **`03_datos_iniciales.sql`** (no copie sus claves a documentos).
4. Pruebe con cada rol que pueda ver su módulo.

---

## ANEXO A — Texto para pegar en el chat de la IA (reemplace lo que está entre corchetes)

> Voy a desarrollar el frontend del módulo **[NOMBRE DEL MÓDULO Y CU-xx]** del Proyecto 7 (alquiler de equipo audiovisual), usando una base ya construida. Te adjunto: `GUIA_FRONTEND_COMPANEROS.md`, `CONTEXTO_FRONTEND.md`, la carpeta `app/` (zip), el texto del caso de uso, el backend del módulo (`[Modulo]Controller.php`, `[Modulo]Model.php`, `Routes/[modulo].php`), los prototipos y ejemplos reales de respuesta de la API.
>
> **Lee primero toda la guía.** Reglas: solo creas archivos nuevos de mi módulo (`js/modulos/[id].js` y apoyos), **no modificas** ningún archivo base ni el backend, no inventas rutas ni campos y todo texto de la interfaz va en español.
>
> Antes de escribir código, dime tus **supuestos y dudas**. Después construye por partes (lista → crear/editar → acciones especiales) y al final entrégame: los archivos, la línea para el menú, las notas del backend y un resumen corto de lo que cubre cada flujo alterno.

*(Reemplace los marcadores `[...]` antes de enviar el texto a la IA.)*

## ANEXO B — Plantilla del mensaje que Jona envía a cada compañero

> Hola [NOMBRE], te asigno el módulo **[MÓDULO / CU-xx]**. Adjunto: `app.zip`, `GUIA_FRONTEND_COMPANEROS.md`, `CONTEXTO_FRONTEND.md`, el texto de tus casos de uso, los archivos del backend de ese módulo, la captura del prototipo y un ejemplo real de las respuestas de la API. Abre tu chat con tu IA, adjunta todo y pega el texto del Anexo A de la guía. Me devuelves **solo los archivos nuevos** de tu módulo (no toques nada más), la línea del menú y tus notas del backend. Fecha límite: [FECHA].
