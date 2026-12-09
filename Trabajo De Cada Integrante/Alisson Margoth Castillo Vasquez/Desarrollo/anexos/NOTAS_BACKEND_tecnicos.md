# NOTAS_BACKEND_tecnicos.md — módulo `tecnicos` (CU-18 y CU-19) — Margoth — 05/12/2026

### asignacion — POST — Pago que no cabe en la columna se guarda sin error
- Cuerpo enviado: `{"id_evento":3,"id_tecnico":<técnico con tarifa 99999999>}` (evento de 2 días).
- Respuesta real: **201** (se crea la asignación).
- Lo que se esperaba: **400** con un mensaje claro, porque `tarifa × días` (≈199,999,998) supera `DECIMAL(10,2)` (99,999,999.99).
- Cómo lo evité en el frontend: no puedo; el formulario de técnicos acepta tarifas hasta 99,999,999 (igual que la API). Pendiente de corrección en `sp_asignacion_guardar` (reportado en las pruebas del backend).

### tecnico — POST/PUT — Tarifa con 3 decimales
- Cuerpo enviado: `"tarifa_dia": 333.339` · Respuesta real: 201 (MySQL redondea). Esperado: 400.
- Frontend: el formulario exige máximo 2 decimales.

### mis_asignaciones/rechazar — PATCH — Estado tras rechazar
- Respuesta real: la asignación queda **"Rechazada"**. El CU-19 A3 y el CU-20 A1 dicen "vuelve a pendiente". Decisión del grupo pendiente.
- Frontend: muestra el estado que devuelve la API. La pestaña Asignaciones permite **reasignar** una asignación Rechazada (PUT).

### user — GET — Lista de cuentas para enlazar a un técnico
- El formulario de técnico ofrece "Cuenta de acceso" usando `GET user` filtrado por `id_rol = 4` y `activo = 1`. No existe un endpoint de "cuentas de técnico sin enlazar", así que se listan todas y la API rechaza (400) las ya enlazadas, con su mensaje.
- Es la única llamada que necesita rol Administrador además de las de `tecnico` y `asignacion`.

### asignacion/disponibles — GET — Lista vacía
- Sin técnicos libres responde **200** con `data: []` y el mensaje "No hay técnicos disponibles…". El frontend lo muestra como aviso amarillo.

## Observaciones al frontend base
1. `crud.js` arma el botón como "Nuevo {singular}". Con un singular femenino ("asignación") queda "Nuevo asignación". En `tecnicos.js` lo resolví con un botón propio. Sugerencia: una opción `textoNuevo` en `crud.js`.
2. El menú (`shell.js`) muestra "Pronto" para `tecnicos`; para probar hay que poner `modulo: './modulos/tecnicos.js'` (ver `REGISTRO_tecnicos.md`).
