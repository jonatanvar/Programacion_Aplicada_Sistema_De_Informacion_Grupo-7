# FRONTEND_NOTAS_BACKEND.md — Observaciones del frontend sobre el backend

Regla: el frontend **no modifica** el backend. Aquí se anota lo que conviene revisar. Una entrada por problema.

## Módulo Usuarios (CU-02)
1. `GET user` no expone si la cuenta está **bloqueada** (5 intentos fallidos, RN-15) y no existe endpoint para **desbloquear**. Hoy solo se puede desbloquear desde la base de datos.
2. `PATCH user/password/{id}` (cambio de clave de otro usuario) está bien, pero el cambio de la **propia** clave no pide la clave actual.
3. Verificar tipos: el frontend envía `rol` y `activo` como **número**. Si la API devolviera 400 por tipo, cambiar `aNumero` a `String` en `js/modulos/user.js`.

## Módulo Equipos y kits (CU-03)
1. **Sin endpoint de categorías ni de estados.** Los IDs (Sonido 1, Iluminación 2, Cámaras 3, Pantallas 4, Mobiliario 5; Disponible 1, Alquilado 2, Mantenimiento 3, Baja 4) están fijos en `js/modulos/equipos.js`. Si la base se crea en otro orden, hay que cambiarlos allí. Sugerencia: `GET categoria` y `GET estado_equipo`.
2. **Por verificar con una respuesta real** de `GET equipo` / `GET kit`: el frontend asume los campos `id_equipo, codigo, numero_serie, nombre, categoria (o id_categoria), estado, costo_adquisicion, tarifa_dia, fecha_adquisicion` y, en kits, `id_kit, codigo, nombre, tarifa_dia, activo, total_equipos`; y en `GET kit/{id}` → `equipos[{id_equipo, codigo, nombre, estado}]`. Si algún nombre difiere, se ajusta en un solo lugar.
3. Las advertencias no tienen el mismo formato: equipos devuelven `data.advertencia` (texto) y kits `data.advertencias` (lista). El frontend maneja ambos (`ui.extraerAvisos`).
4. En las advertencias de kits el equipo se nombra por **ID** ("El equipo 3 ya está en: …"); sería más claro con el **código** ("EQ-003").
5. `POST kit`: el controlador pide "al menos un equipo" pero el modelo exige 2. El frontend ya exige 2, así que el usuario no lo nota; solo es una inconsistencia de mensajes.
6. El código de equipo se valida en el formulario con `^[A-Za-z0-9-]+$` porque `GET equipo/codigo/{codigo}` (lector de código de barras) solo acepta eso. El backend de `POST/PUT equipo` no lo exige: un código con espacios se guardaría pero no se podría buscar con el lector.
7. Fotos de equipos: pendiente (no está en el backend ni en CU-03). Dejado como mejora futura.

## Módulo Clientes (CU-04)
1. **Por verificar con una respuesta real de `GET cliente/{id}`:** el campo `historial` (sp_cliente_historial). El frontend arma la tabla con las columnas que llegue, así que funciona con cualquier forma; si trae campos con nombres técnicos, se puede dar formato fijo en `js/modulos/clientes.js`.
2. A2 ("saldo pendiente: se muestra alerta **al cotizar**"): este módulo ya muestra la alerta en la lista y el detalle. En Cotizaciones hay que reutilizar `insigniaSaldo` (exportada por `clientes.js`) o el campo `alerta` de `GET cliente/{id}`.
3. `calificacion` y `saldo` no se calculan desde el frontend: la calificación se edita a mano (1 a 5) y el saldo es solo lectura.
4. El backend no permite desactivar ni eliminar clientes (no hay DELETE). Correcto para conservar historial; solo se anota.
5. La búsqueda de la lista es en el navegador (la lista completa ya viene de `GET cliente`). `GET cliente/buscar/{texto}` queda para cuando haya miles de clientes.

## Fotos de equipos (CU-03) — actualización
Las fotos son **ilustrativas por categoría** (5 imágenes + 1 de kits), guardadas como archivos en `assets/img/equipos/`. El backend no guarda una foto por equipo. Para fotos individuales haría falta una columna `foto` (o tabla) y un endpoint de subida: queda como mejora futura.

## Catálogo (CU-22) e Identificar equipo (CU-23)
1. **Por verificar con respuesta real de `GET equipo/codigo/{codigo}`** (no se recibió): el frontend espera `codigo, nombre, estado, alerta` y, si vienen, `numero_serie, categoria (o id_categoria), tarifa_dia`. Muestra solo los campos que lleguen. Si la categoría viene solo como ID, la foto se resuelve por `id_categoria`.
2. `GET catalogo` no trae `id_categoria` ni `numero_serie`; la foto se elige por el **nombre** de categoría (sin tildes: Camaras, Iluminacion…). Si algún día cambian los nombres, ajustar `POR_NOMBRE` en `js/fotos.js`.
3. `GET catalogo/disponibles/{inicio}/{fin}` existe pero el visor no lo usa (forma de respuesta sin confirmar); la disponibilidad se consulta por equipo/kit con `catalogo/disponibilidad/...`.
4. `catalogo/*` responde **404** para inexistente (A3) mientras que `equipo/*` y `kit/*` responden **400**. Es una inconsistencia entre módulos; el frontend muestra el mensaje en ambos casos.
5. **Fuera de alcance:** generar o imprimir etiquetas de código de barras. CU-23 solo identifica equipos por un código ya existente.
6. CU-22 describe un consumo por sistemas externos (sitio web). El visor del frontend es un apoyo interno para Ventas, Bodega y Administrador; el consumo externo se prueba con Postman o Thunder Client.
