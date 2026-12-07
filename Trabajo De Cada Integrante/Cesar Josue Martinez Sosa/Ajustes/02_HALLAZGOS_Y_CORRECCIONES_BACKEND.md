# Registro de Hallazgos Técnicos y Correcciones en Backend — Bloque 3

- **Responsable:** César
- **Origen:** Ejecución de suite QA de 42 casos en Thunder Client e inspección de procedimientos almacenados (`02 procedimientos.sql`) y controladores PHP (`SRC/Controllers/`).
- **Documentación previa:** `Reporte_Pruebas_API_Reserva_Contrato_Politica_Cliente.docx`

---

## 1. Resumen de incidencias detectadas

Durante la verificación de reglas de negocio y casos borde se identificaron **4 hallazgos** en la lógica de servidor y base de datos:

| ID Caso | Archivo / Línea | Severidad | Descripción del hallazgo | Estado actual |
| :--- | :--- | :---: | :--- | :--- |
| **`RES-013`** | `02 procedimientos.sql:586-600`<br>`ReservaController.php:213-217` | Media | Al cambiar fechas de una reserva confirmada (`sp_reserva_cambiar_fechas`), el sistema recalcula el total y el depósito de garantía, pero no revalida si el anticipo pagado sigue cubriendo el 30 % mínimo cuando se amplían días ni ajusta saldo a favor al reducir días. | Documentado para ajuste de regla financiera |
| **`RES-017`** | `02 procedimientos.sql:667-685` | Media | Al cancelar una reserva con retención (`sp_reserva_cancelar`), el monto penalizado queda registrado en la tabla `bitacora`, pero no genera un asiento contable explícito en la tabla `pago`. | Documentado para conciliación de caja |
| **`CON-006`** | `02 procedimientos.sql:702-718`<br>`ContratoController.php:101-107` | Alta | En la revisión inicial de contratos, si una reserva pasaba a estado `Cancelada` después de generar su contrato, el endpoint de impresión permitía emitir copia del contrato cancelado. | **Corregido en backend (`DEF-07`)** |
| **`POL-004`** | `PoliticaController.php:83-105` | Alta | En la primera versión del endpoint `PUT ?route=politica`, la validación aceptaba configuraciones de tramos que no iniciaban en día `0` o que dejaban huecos entre el `dias_max` de un tramo y el `dias_min` del siguiente. | **Corregido en backend (`DEF-17`)** |

---

## 2. Verificación posterior a correcciones

1. **Verificación de `DEF-07` (`CON-006`):** Se repitió la prueba intentando ejecutar `POST ?route=contrato/{id}/imprimir` sobre una reserva previamente cancelada (`CU-11`). El backend respondió correctamente rechazando la emisión e impidiendo imprimir documentos sin validez operativa.
2. **Verificación de `DEF-17` (`POL-004`):** Se enviaron payloads con huecos entre rangos (ej. `0-5` y `8-15`) y sin inicio en día `0`. El controlador rechazó ambas peticiones hasta recibir una secuencia continua desde `0` hasta `dias_max: null`.
