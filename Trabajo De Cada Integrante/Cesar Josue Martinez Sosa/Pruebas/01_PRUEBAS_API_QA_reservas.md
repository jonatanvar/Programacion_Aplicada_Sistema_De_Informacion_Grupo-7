# Informe de Pruebas QA de API — Bloque 3 (Reservas, Contratos, Política y Clientes)

- **Responsable:** César
- **Sistema:** AudioVisual Pro (Backend API REST en PHP puro + PDO + JWT)
- **Base de datos:** MySQL en puerto `3307`, esquema `alquiler_audiovisual`
- **Entorno local:** `http://localhost:8080/PROYECTO/Public/`
- **Herramienta de pruebas:** Thunder Client
- **Resultado global:** **42 / 42 casos ejecutados** — **0 errores HTTP 500**

---

## 1. Metodología de ejecución

Para validar la integridad funcional, el control de permisos por rol y el manejo de errores del Bloque 3 se ejecutaron pruebas de caja negra directamente contra los endpoints REST utilizando tokens JWT generados para cada perfil del sistema:

- **Administrador (`id_rol = 1`):** `admin@alquiler.local`
- **Ventas (`id_rol = 2`):** `ventas@alquiler.local`
- **Bodega (`id_rol = 3`):** `bodega@alquiler.local`
- **Técnico (`id_rol = 4`):** `tecnico1@alquiler.local`

En cada caso se verificaron tres aspectos:
1. Código de estado HTTP esperado (`200`, `201`, `400`, `401`, `403`, `404`, `409`).
2. Estructura de la respuesta JSON (`ok`, `datos`, `mensaje` o detalle de conflictos).
3. Persistencia real en base de datos (`reserva`, `reserva_equipo`, `pago`, `contrato`, `politica_cancelacion` y `bitacora`).

---

## 2. Cobertura por módulo probado

| Especificación | Casos ejecutados | Cantidad | Estado | Principales escenarios validados |
| :--- | :--- | :---: | :---: | :--- |
| **Reservas** (`06 reserva.md`) | `RES-001` a `RES-020` | 20 / 20 | Aprobado | Consulta general y detalle; confirmación con anticipo mínimo del 30 % (`POST ?route=reserva/{id}/confirmar`); rechazo por monto insuficiente o excedido; bloqueo por conflicto de fechas/mantenimiento; cambio de fechas (`POST ?route=reserva/{id}/fechas`); cancelación con cálculo de tramos (`POST ?route=reserva/{id}/cancelar`) y excepción `exonerar_penalizacion: true` exclusiva de Administrador. |
| **Contratos** (`07 contrato.md`) | `CON-001` a `CON-008` | 8 / 8 | Aprobado | Listado y vista previa (`GET ?route=contrato/{id}`) sin incrementar contador de impresión; emisión oficial (`POST ?route=contrato/{id}/imprimir`) con sello `ORIGINAL` en 1.ª impresión y `COPIA` desde la 2.ª; bloqueo de versiones `Reemplazada` y reservas canceladas. |
| **Política de cancelación** (`08 politica.md`) | `POL-001` a `POL-007` | 7 / 7 | Aprobado | Lectura de tramos vigentes (`GET ?route=politica`) para roles autorizados; actualización (`PUT ?route=politica`) restringida exclusivamente a Administrador; rechazo HTTP `403` para Ventas/Bodega y validaciones de rangos. |
| **Clientes** (`16 cliente.md`) | `CLI-001` a `CLI-007` | 7 / 7 | Aprobado | Listado con filtros, creación, actualización, validación de campos obligatorios/duplicados y permisos por rol. |
| **Total** | **42 casos** | **42 / 42** | **100 %** | **Sin errores no controlados (HTTP 500)** |
