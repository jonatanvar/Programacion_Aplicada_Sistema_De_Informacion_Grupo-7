# Informe de Desarrollo Frontend — Bloque 3 (CU-09, CU-10, CU-11 y CU-12)

- **Responsable:** César
- **Ubicación:** `Public/app/`
- **Stack:** Vanilla JavaScript (ES Modules), HTML5, Bootstrap 5 y Bootstrap Icons locales (sin frameworks externos).
- **Guía aplicada:** `Public/app/docs/GUIA_FRONTEND_COMPANEROS_v2.md`

---

## 1. Casos de uso implementados

- **CU-09 — Confirmar reserva con anticipo:** Validación de anticipo mínimo del 30 % y máximo del 100 % del total, selección de forma de pago (`Efectivo`, `Transferencia`, `Tarjeta`, `Cheque`), validación de disponibilidad y generación automática de la Versión 1 (`V1`) del contrato.
- **CU-10 — Consultar e imprimir contratos:** Listado con filtros por vigencia (`Vigente` / `Reemplazada`), vista previa sin consumir impresiones (`GET ?route=contrato/{id}`), emisión oficial (`POST ?route=contrato/{id}/imprimir`) con sellos `ORIGINAL` (1.ª impresión) y `COPIA` (2.ª impresión en adelante), y bloqueo de versiones reemplazadas o reservas canceladas.
- **CU-11 — Cambiar fechas y cancelar reserva:**
  - *Cambio de fechas:* Flujo en dos pasos con vista previa de recálculo (`confirmar: false`) antes de aplicar (`confirmar: true`), emisión de nueva versión vigente del contrato (`V2`) y opción de exoneración exclusiva para Administrador (`idRol === 1`).
  - *Cancelación:* Cálculo previo de liquidación según tramos vigentes, registro obligatorio de motivo de cancelación, exoneración exclusiva para Administrador y liberación de equipos.
- **CU-12 — Consultar y editar política de cancelación:** Tabla de consulta para Administrador, Ventas y Bodega, y editor dinámico exclusivo para Administrador (`PUT ?route=politica`) con validación de continuidad desde día `0`.

---

## 2. Archivos desarrollados

1. **`Public/app/js/modulos/reservas.js`:** Controlador principal del módulo (`export function montar(contenedor, sesion)`), navegación por pestañas (*Reservas*, *Contratos*, *Política de cancelación*), listado, detalle y modales operativos de CU-09 y CU-11.
2. **`Public/app/js/modulos/contratos.js`:** Submódulo dedicado a consulta, vista previa y emisión oficial de contratos (CU-10).
3. **`Public/app/js/modulos/politica.js`:** Submódulo dedicado a visualización y edición de tramos de penalización (CU-12).
4. **`Public/app/css/modulos/reservas.css`:** Hoja de estilos encapsulada para tarjetas resumen, sellos `ORIGINAL` / `COPIA` y formato de impresión (`@media print`).
5. **`Public/app/docs/NOTAS_BACKEND_reservas.md` y `Public/app/docs/REGISTRO_reservas.md`:** Documentación técnica de endpoints consumidos y registro de entrega.

---

## 3. Estándares cumplidos

- **Cero modificaciones invasivas:** No se alteraron archivos base del proyecto (`api.js`, `auth.js`, `config.js`, `crud.js`, `ui.js`, `app.css`), dejando únicamente la referencia `modulo: './modulos/reservas.js'` en `Public/app/js/shell.js`.
- **Seguridad contra XSS:** Se evitó el uso de `innerHTML` con datos provenientes de la API, construyendo el DOM con `document.createElement`, `textContent` y los helpers oficiales de `ui.js`.
