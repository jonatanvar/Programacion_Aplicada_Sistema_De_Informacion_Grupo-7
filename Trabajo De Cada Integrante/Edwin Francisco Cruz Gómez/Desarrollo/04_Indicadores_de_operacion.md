# Evidencia 4 — Indicadores de operación para el Dashboard

**Origen:** el enunciado del proyecto pide indicadores para la toma de decisiones. Para los módulos de Operación y mantenimiento se definieron: estado de la bodega, costo de mantenimiento relativo y tasa de incidentes, y además utilización, ingreso por equipo y retorno de inversión (misma familia "por equipo"). Es un módulo auxiliar: no registra datos, solo lee lo que ya registran Bodega y Mantenimiento.

## Decisiones acordadas con el coordinador del proyecto
1. **Alcance:** esos seis indicadores. Conversión de cotizaciones, clientes recurrentes e ingreso por temporada quedan para otros módulos.
2. **Entrega:** archivo nuevo `indicadores_operacion.js` con `montarIndicadoresOperacion(...)` para el Dashboard y `montar(...)` para uso independiente; no se modifican archivos existentes del frontend.
3. **Periodo:** rango Desde/Hasta (por defecto, 12 meses). El retorno de inversión es acumulado de toda la vida del equipo.
4. **Ingreso:** solo el de alquiler.
5. **Tasa de incidentes:** sobre alquileres devueltos en el periodo; el retraso se muestra aparte y no cuenta.
6. **Roles:** validados en el servidor. El Administrador ve todo; Bodega ve estado de la bodega, costo de mantenimiento e incidentes (sin ingresos); Ventas y Técnico no tienen acceso.
7. **Sin librerías ni CDN:** tablas y barras con HTML y CSS.

## Qué se hizo
- 3 procedimientos de solo lectura, ruta `indicador/…`, controlador y modelo (3 capas, JWT, validación de fechas y roles).
- Pantalla con estado de la bodega, resumen del periodo, tasa de incidentes, top 10, tabla por equipo (ordenable y con buscador), explicación de cada cálculo, estados de carga y error con "Reintentar" y vista de celular.

## Cómo se probó
- 44 pruebas HTTP, todas correctas: caso armado a mano con resultados calculados aparte, permisos (Administrador, Bodega, Ventas 403, Técnico 403, sin token), estado de la bodega contra conteos directos y 11 formatos de fecha inválida. Detalle en `Pruebas/05_Indicadores.md`.
- Navegador real con Administrador, Bodega y Ventas (sin acceso) y vista de celular; sin errores de consola.

## Problemas y decisiones durante el trabajo
| # | Situación | Solución |
|---|---|---|
| 1 | `detalle_reserva` ya trae los equipos de los kits uno por uno con su subtotal. | El ingreso por equipo se toma directo de esa tabla, sin repartir tarifas de kits. |
| 2 | La lista blanca de rutas de `index.php` bloquea rutas nuevas. | Se avisó la línea `'indicador',` que debe agregarse. |
| 3 | El ingreso de una reserva que cruza el borde del periodo. | Se reparte por los días dentro del periodo (probado con una reserva del 29-jul al 2-ago). |
| 4 | Bodega no debe ver dinero. | El modelo quita ingresos, utilización y retorno de inversión según el rol del JWT (probado). |
| 5 | La base no guarda la fecha de baja de un equipo. | Se documenta que un equipo de Baja sigue contando días disponibles. |
