# Evidencia 3 — Desarrollo del frontend de Operación y mantenimiento

**Tecnología:** JavaScript puro (módulos ES) y Bootstrap 5.3, reutilizando `crud.js`, `ui.js` y `api.js` del proyecto base; sin `innerHTML` con datos de la API.

## Proceso
1. **Análisis previo:** se revisó la guía de frontend y el proyecto base, y se acordaron las dudas antes de programar (prototipos, fotos, firma, menú).
2. **Decisiones acordadas:** las fotos se eligen con un selector de archivos (el backend solo guarda la ruta); la salida exige la casilla "el cliente firmó la recepción"; las dos entradas del menú (Bodega y Mantenimiento) se agregan en `shell.js` y se informan al responsable de la integración.
3. **Prototipos:** los prototipos entregados no incluyen pantallas de Bodega ni de Mantenimiento; se siguió el estilo visual del resto del sistema.
4. **Construcción por partes:**
   - Bodega: lista de reservas → contrato → registro por equipo → acciones especiales (autorizar salida incompleta, registrar cargos, liquidar, registrar pagos).
   - Mantenimiento: lista, formularios, acciones por estado, historial del equipo y proveedores.
5. **Pruebas:** en navegador real contra el backend integrado, con los roles Administrador, Bodega y Ventas; vista de celular de 390 px; revisión de seguridad (sin `innerHTML` ni `console.log`). El detalle está en `Pruebas/06_Pruebas_frontend.md`.

## Pantallas entregadas
- **Bodega** (pestañas Salida, Devolución y Liquidación, cada una con su lista y su historial): `bodega.js`, `bodega_comun.js`, `bodega_salida.js`, `bodega_devolucion.js`, `bodega_liquidacion.js`.
- **Mantenimiento** (pestañas Mantenimientos y Proveedores): `mantenimiento.js`.
- Documentos de apoyo para la integración: notas sobre el backend y resumen del frontend.

Las correcciones hechas durante las pruebas están en `Ajustes/02_Problemas_y_correcciones.md` (filas 10 a 13).
