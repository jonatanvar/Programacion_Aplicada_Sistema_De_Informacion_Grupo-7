# PLANTILLA_MODULO.md — Cómo agregar un módulo en 6 pasos

Pensado para quien **no conoce el código**. Si el módulo es de tipo "lista + crear + editar" (clientes, equipos, kits...), casi todo se hace **llenando una configuración**; no se escribe HTML ni `fetch`.

> Referencia viva: `js/modulos/user.js` (módulo Usuarios). Cópielo y cámbielo.

## Piezas del frontend (qué hace cada archivo)

| Archivo | Para qué sirve | ¿Se toca? |
|---|---|---|
| `js/config.js` | Valores globales (URL de la API, roles, claves de sesión) | Casi nunca |
| `js/api.js` | **Único** lugar con `fetch`. Pone el token y maneja 401/403/500 | No |
| `js/auth.js` | Sesión, token, cierre por vencimiento | No |
| `js/ui.js` | Alertas, toasts, confirmaciones, insignias | Solo para agregar utilidades |
| `js/crud.js` | El molde: lista, buscador, filtros, paginación, modal crear/editar | No |
| `js/shell.js` | Menú por rol y carga de módulos | **Sí** (paso 4) |
| `js/modulos/<nombre>.js` | Configuración de cada módulo | **Sí** (pasos 2–3) |

## Los 6 pasos

### 1. Confirme el contrato del backend
Antes de escribir una línea, anote para su módulo (sale de `CONTEXTO_FRONTEND.md` y de sus pruebas en Thunder Client):
- La **ruta** (`?route=cliente`) y qué **roles** pueden leer / escribir.
- Un ejemplo **real** de la respuesta de `GET` (nombres exactos de los campos).
- Qué campos pide `POST` y `PUT`, sus **máximos** y reglas (para repetirlas en el formulario).
- El mensaje y código de los errores esperables (duplicados, etc.).

> Si el backend falla o no coincide, **no lo toque**: anótelo en `FRONTEND_NOTAS_BACKEND.md` (ruta, método, cuerpo enviado, respuesta real, lo esperado).

### 2. Copie `js/modulos/user.js` con el nombre del módulo
Ejemplo: `js/modulos/cliente.js`. Borre lo específico de usuarios.

### 3. Llene la configuración
Opciones disponibles (las marcadas con * son obligatorias):

```js
export default {
  titulo*: 'Clientes',            singular*: 'cliente',     plural: 'clientes',
  subtitulo: 'Texto bajo el título',
  ruta*: 'cliente',               // valor de ?route=
  idCampo*: 'id_cliente',         // campo que identifica cada fila en la API
  placeholderBuscar: 'Buscar…',

  columnas*: [
    { campo: 'nombre', titulo: 'Nombre' },
    { campo: 'estado', titulo: 'Estado', ocultarMovil: true,
      render: (fila) => insignia(fila.estado, 'success') },   // render opcional
  ],
  buscar: ['nombre', 'correo'],                // campos que usa el buscador
  filtros: [{ campo: 'activo', etiqueta: 'Estado',
              opciones: [{ valor: '1', texto: 'Activos' }, { valor: '0', texto: 'Inactivos' }] }],

  acciones*: { crear: true, editar: true },

  campos*: [                                    // campos del formulario
    { nombre: 'nombre', etiqueta: 'Nombre', tipo: 'texto',   // texto | correo | clave | select
      requerido: true, min: 2, max: 100,
      patron: /^[\p{L} ]+$/u, mensajePatron: 'Solo letras y espacios.',
      soloCrear: false, soloEditar: false,
      ayuda: 'Texto de ayuda',
      valorDe: (fila) => fila.id_rol,                       // si el campo se llama distinto en la API
      bloqueado: (fila, sesion) => false,                   // deshabilita el campo en "Editar"
      motivoBloqueo: 'Por qué está bloqueado',
      validar: (valor, datos) => null },                    // devuelve un mensaje si hay error
  ],
  // tipo 'select' además necesita: opciones: [{ valor: '1', texto: 'Texto' }]

  cuerpoCrear: (datos) => ({ ... }),            // arma el JSON del POST
  cuerpoEditar: (datos, fila) => ({ ... }),     // arma el JSON del PUT
  campoDeError: (mensaje) => 'correo' | null,   // marca un campo cuando la API devuelve un error suyo

  accionesFila: [                               // botones extra por fila
    { icono: 'bi-key', titulo: 'Texto del botón', clase: 'text-danger',
      visible: (fila, sesion) => true,
      deshabilitado: (fila, sesion) => null,    // devuelva el MOTIVO (texto) para deshabilitar
      ejecutar: async (fila, { sesion, recargar }) => { /* ... */ } },
  ],
};
```

Reglas de oro al escribir `ejecutar`:
- Llame a la API **solo** con `api.get/post/put/patch/delete` (viene de `../api.js`).
- Muestre resultados con `toast(r.mensaje, r.ok ? 'success' : 'danger')`.
- Para pedir confirmación use `confirmar(titulo, texto, { peligro: true })`.
- **Nunca** use `innerHTML` con datos de la API; use `crear(...)` o `textContent`.

### 4. Regístrelo en el menú (`js/shell.js`)
Busque el módulo en la lista `MENU` y cambie `modulo: null` por la ruta de su archivo:

```js
{ id: 'clientes', titulo: 'Clientes', icono: 'bi-people', roles: [1, 2, 3], modulo: './modulos/cliente.js' },
```
`roles` solo decide **quién ve el botón**; la seguridad real la pone la API.

### 5. Pruebe estos casos (con la API real)
- [ ] Carga la lista (y muestra el estado "vacío" si no hay datos).
- [ ] Buscar y filtrar funcionan; "Limpiar filtros" aparece cuando no hay resultados.
- [ ] Crear: valida en el navegador y muestra el error de la API (duplicados, etc.).
- [ ] Editar: carga los valores actuales; guardar actualiza la lista.
- [ ] Cada botón extra hace lo esperado y se deshabilita cuando corresponde.
- [ ] Entre con **otro rol**: no ve el módulo en el menú y, si escribe la dirección `#id`, ve "No tiene permiso".
- [ ] Con el servidor apagado se muestra un mensaje claro (no pantalla en blanco).
- [ ] Actualice con **Ctrl + F5** si el navegador sigue mostrando una versión vieja del JS.

### 6. Anote lo que encuentre
Todo fallo del backend o diferencia con el prototipo va en `FRONTEND_NOTAS_BACKEND.md`.

---

## Opciones extra de `crud.js` (agregadas con Equipos y kits)
Todas son opcionales y no afectan a los módulos que no las usan.

| Opción | Para qué sirve |
|---|---|
| campo `tipo: 'numero'` | Texto con teclado numérico. Valide el formato con `validar` (ej. `errorTarifa` en `kits.js`). |
| campo `tipo: 'fecha'` | Selector de fecha; el valor llega como `AAAA-MM-DD`. Vacío = no se envió. |
| campo `valorInicial` | Valor que trae el formulario al **crear** (ej. estado "Disponible"). |
| campo `validarVacio` | `true` → `validar(valor, datos)` también corre con el campo vacío (reglas entre campos, ej. "teléfono o correo"). |
| `transformar(filas)` | Arregla/completa las filas que llegan de la API antes de pintarlas y filtrarlas. |
| `alCrear({sesion, recargar})` | Reemplaza el formulario simple de "Nuevo" por una pantalla propia (se usa en Kits). |
| `sinTitulo: true` | No dibuja el `<h1>`; útil cuando la lista va dentro de una pestaña. |
| Advertencias de la API | Si la respuesta trae `data.advertencia`/`data.advertencias`, el formulario las muestra solo como **aviso amarillo**. En botones propios use `avisarAdvertencias(r.data)` de `ui.js`. |

Utilidades nuevas en `ui.js`: `abrirModal(titulo, {tamano})` (modal propio: detalles, listas), `formatearMoneda(valor)` ("L 1,250.00"), `extraerAvisos`, `avisarAdvertencias`.

**Pantalla con pestañas** (ver `js/modulos/equipos.js`): exporte `montar(contenedor, sesion)`, dibuje las pestañas de Bootstrap y llame a `iniciarCrud(panel, config, sesion)` en cada panel (la segunda, al abrirse la pestaña). Si la config depende del rol, hágala una función `config(sesion)`.

## Cuando el módulo NO es una lista simple
Pantallas especiales (cotización con líneas dinámicas, contrato imprimible, lector de código de barras, calendario, dashboard) **no usan `crud.js`**. En su archivo de módulo exporte una función `montar` en lugar de la configuración y `shell.js` la llamará:

```js
export function montar(contenedor, sesion) {
  // Construya aquí la pantalla con crear(...) de ui.js y llame a la API con api.js
}
```

## Seguridad (recordatorio)
- Datos de la API → siempre con `textContent`/`crear()`, nunca `innerHTML`.
- El token vive en `sessionStorage`; nunca se imprime en consola.
- Ocultar un botón por rol es comodidad; el 403 de la API es lo que protege.
