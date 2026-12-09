# Manual de usuario — Personal técnico (AudioVisual Pro)

Autora: Alisson Margoth Castillo Vásquez — Grupo #7 — DIA 117 Programación Aplicada

Este manual explica cómo usar los módulos de personal técnico: **Técnicos**, **Asignaciones** y **Mis asignaciones**.

| Módulo | Quién lo usa | Dónde está en el menú |
|---|---|---|
| Técnicos (ficha del técnico) | Administrador | Menú → Técnicos → pestaña "Técnicos" |
| Asignaciones (técnicos a eventos) | Administrador | Menú → Técnicos → pestaña "Asignaciones" |
| Mis asignaciones y pagos | Técnico | Menú → Mis asignaciones |

> Para entrar al sistema se usa la pantalla de Login (correo y contraseña). El menú muestra solo lo que cada rol puede usar.

---

## 1. Gestionar técnicos (CU-18) — Administrador

**Para qué sirve:** registrar al personal técnico, su especialidad, su teléfono y su tarifa por día.

### 1.1 Ver la lista
1. Inicie sesión como Administrador.
2. En el menú lateral haga clic en **Técnicos**.
3. Se abre la pestaña **Técnicos** con una tabla: nombre, especialidad, teléfono, tarifa por día y estado.
4. Use el buscador o los filtros (especialidad y estado) para encontrar a un técnico.

*[Captura 1: lista de técnicos]*

### 1.2 Registrar un técnico
1. Haga clic en **Nuevo técnico**.
2. Llene el formulario:
   - **Nombre** (obligatorio).
   - **Especialidad** (se elige de la lista).
   - **Tarifa por día** (número mayor que 0, hasta 2 decimales, por ejemplo 800 o 850.50).
   - **Teléfono**.
   - **Usuario** (opcional): la cuenta con rol Técnico que usará para entrar al sistema. Es necesaria para que el técnico vea sus asignaciones.
3. Haga clic en **Guardar**. Aparece un mensaje verde y el técnico queda en la lista.

*[Captura 2: formulario de nuevo técnico]*

**Mensajes de error comunes**
- Si la tarifa no es válida, el formulario lo avisa en rojo antes de enviar.
- Si la cuenta ya está enlazada a otro técnico, el sistema muestra el error y no guarda.

### 1.3 Editar un técnico
1. En la fila del técnico haga clic en el ícono de **Editar** (lápiz).
2. Cambie los datos necesarios. Aquí también aparece el campo **Activo**.
3. Haga clic en **Guardar**.

### 1.4 Dar de baja a un técnico
1. En la fila haga clic en **Dar de baja**.
2. Confirme en la ventana que aparece.
3. El técnico queda **Inactivo** y deja de aparecer como disponible para nuevos eventos. Sus asignaciones anteriores se conservan.

---

## 2. Asignar técnicos a eventos (CU-19) — Administrador

**Para qué sirve:** elegir qué técnico trabaja en cada evento. El sistema calcula el pago: tarifa por día × días del evento.

### 2.1 Ver las asignaciones
1. En **Técnicos**, abra la pestaña **Asignaciones**.
2. Verá cada asignación con: evento, técnico, fechas, estado (Pendiente, Confirmada o Rechazada) y pago.

*[Captura 3: lista de asignaciones]*

### 2.2 Crear una asignación
1. Haga clic en **Nueva asignación**. Existe también el botón de asignar en la fila de cada técnico.
2. Elija el **evento**. Solo aparecen eventos con reserva vigente (no cancelados ni finalizados).
3. Elija la **especialidad** si quiere filtrar. El sistema muestra solo los técnicos **disponibles** en esas fechas, con su pago estimado.
4. Seleccione al técnico y haga clic en **Asignar**, luego **Confirmar**.
5. La asignación queda en estado **Pendiente** hasta que el técnico responda.

*[Captura 4: ventana de nueva asignación]*

**Reglas que el sistema cumple solo**
- Un técnico no puede estar en dos eventos con fechas que se cruzan.
- Un técnico inactivo no aparece como disponible.
- Si el pago calculado supera el límite permitido, el sistema lo rechaza con un mensaje.

### 2.3 Reasignar
1. En la fila de la asignación haga clic en **Reasignar**.
2. Elija otro técnico disponible y confirme.
3. La asignación vuelve a quedar **Pendiente** para el nuevo técnico.

---

## 3. Mis asignaciones y pagos (CU-20) — Técnico

**Para qué sirve:** que el técnico vea sus eventos, cuánto le corresponde cobrar y responda a cada asignación.

### 3.1 Ver mis asignaciones
1. Inicie sesión con la cuenta del técnico.
2. En el menú haga clic en **Mis asignaciones**.
3. Arriba aparecen tres tarjetas:
   - **Pago confirmado**: suma de las asignaciones que ya confirmó.
   - **Pago pendiente**: suma de las que esperan su respuesta.
   - **Asignaciones**: cantidad total (las rechazadas no suman al pago).
4. Abajo está la tabla con evento, fechas, estado, pago y acciones.

*[Captura 5: pantalla Mis asignaciones]*

### 3.2 Confirmar una asignación
1. En una asignación **Pendiente** haga clic en **Confirmar**.
2. Acepte la ventana de confirmación.
3. El estado cambia a **Confirmada** y su pago pasa a "Pago confirmado".

### 3.3 Rechazar una asignación
1. En una asignación **Pendiente** haga clic en **Rechazar**.
2. Acepte la ventana de confirmación.
3. El estado cambia a **Rechazada** y el Administrador debe asignar a otro técnico.

> Si el evento ya terminó, la asignación pendiente muestra "El evento ya terminó" y ya no se puede responder.
> Si todavía no tiene asignaciones, la pantalla muestra "Aún no tiene asignaciones".

### 3.4 Problemas frecuentes
| Mensaje | Qué significa | Qué hacer |
|---|---|---|
| "Su cuenta no está enlazada a ningún técnico." | Su usuario no tiene ficha de técnico | Pida al Administrador que enlace su cuenta en Técnicos |
| "No tiene permiso" | Su rol no puede abrir ese módulo | Use el menú de su rol |
| Pantalla con "Reintentar" | No se pudo conectar con el servidor | Revise la conexión y pulse **Reintentar** |

---

## 4. Referencia técnica (CRUD, procedimientos y API)

### 4.1 Procedimientos almacenados
`sp_tecnico_*` (listar, obtener, guardar, actualizar, dar de baja, especialidades), `sp_asignacion_*` (eventos, disponibles, guardar, reasignar, listar) y `sp_mis_asignaciones_*` (listar, pagos, confirmar, rechazar). Archivos: `40_procedimientos_personal_tecnico.sql` y `41_datos_prueba_personal_tecnico.sql`.

### 4.2 Rutas de la API
| Método | Ruta | Rol | Acción |
|---|---|---|---|
| GET | `tecnico` | Administrador | Lista de técnicos |
| POST | `tecnico` | Administrador | Crear técnico |
| PUT | `tecnico/{id}` | Administrador | Editar técnico |
| DELETE | `tecnico/{id}` | Administrador | Dar de baja |
| GET | `tecnico/especialidades` | Administrador | Lista de especialidades |
| GET | `asignacion` | Administrador | Lista de asignaciones |
| GET | `asignacion/eventos` | Administrador | Eventos asignables |
| GET | `asignacion/disponibles/{evento}[/{especialidad}]` | Administrador | Técnicos disponibles |
| POST | `asignacion` | Administrador | Crear asignación |
| PUT | `asignacion/{id}` | Administrador | Reasignar |
| GET | `mis_asignaciones` | Técnico | Mis asignaciones |
| GET | `mis_asignaciones/pagos` | Técnico | Totales de pago |
| PATCH | `mis_asignaciones/confirmar/{id}` | Técnico | Confirmar |
| PATCH | `mis_asignaciones/rechazar/{id}` | Técnico | Rechazar |

*(Revisar con Jonatan los nombres exactos de las rutas del PROYECTO final antes de entregar.)*

---

## 5. Pendiente (se agrega al terminar)
- **Dashboard e indicadores (CU-21)**: sección de reportes, en desarrollo.
- Las capturas de pantalla marcadas con *[Captura N]* se toman en el sistema real con el servidor corriendo.
