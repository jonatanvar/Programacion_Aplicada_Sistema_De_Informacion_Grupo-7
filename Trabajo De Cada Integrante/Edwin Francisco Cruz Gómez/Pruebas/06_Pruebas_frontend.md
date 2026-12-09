# Evidencia de Pruebas del Frontend — Bodega, Mantenimiento e Indicadores
Proyecto: Sistema de Alquiler Audiovisual (frontend JavaScript puro + Bootstrap 5.3)
Herramienta de prueba: navegador real (Chrome) contra el backend integrado; vista de celular de 390 px
Fecha de ejecución: diciembre de 2026
Estado general: Completado y validado (sin errores de consola)

## 1. Resumen Ejecutivo
Se probaron en navegador los flujos completos de los casos de uso CU-13 a CU-17 y de los indicadores, con los roles Administrador, Bodega y Ventas (que no debe ver estas pantallas), verificando las validaciones del formulario, los avisos del sistema y los permisos por rol. Las capturas están en `capturas_frontend/`.

## 2. Matriz de Resultados de Ejecución
| ID | Descripción de la Prueba | Rol | Resultado Esperado | Resultado Obtenido | Captura | Estado |
|---|---|---|---|---|---|---|
| FE-01 | Lista de reservas por entregar en Bodega → Salida. | Bodega | Reservas Confirmadas y En curso | Lista visible con botón de salida | `b1_salida_lista.png` | PASS |
| FE-02 | Formulario de salida con condición, accesorios, fotos y firma; sin firma no se registra. | Bodega | Registro solo con firma | Salida registrada con la firma marcada | `b3_form_salida.png` | PASS |
| FE-03 | RN-06: reserva con un equipo en mantenimiento muestra aviso y Bodega no puede autorizar. | Bodega | Aviso amarillo sin botón de autorizar | Cumplido | `c1_rn06_bodega.png` | PASS |
| FE-04 | El Administrador autoriza la salida incompleta con un motivo. | Administrador | "Salida incompleta autorizada" | Cumplido | `c2_autorizada.png` | PASS |
| FE-05 | Salida completa de todos los equipos y registro en el historial. | Bodega | Reserva En curso; salidas en el historial | Cumplido | `c3_salida_completa.png`, `c4_hist_salida.png` | PASS |
| FE-06 | Contrato de devolución con los equipos por devolver. | Bodega | Equipos "Por devolver" | Cumplido | `c6_dev_contrato.png` | PASS |
| FE-07 | Devolución con daño sin foto: el formulario lo rechaza. | Bodega | Aviso "Con daño debe adjuntar al menos una foto" | Cumplido | `c7_dev_sin_desc.png` | PASS |
| FE-08 | Devolución con daño y foto: resumen con el incidente y el equipo a mantenimiento correctivo. | Bodega | Resumen con incidente | Cumplido | `c8_dev_resultado.png` | PASS |
| FE-09 | Resumen de liquidación con depósito, cargos y saldo. | Bodega | Valores coherentes con el backend | Cumplido | `c10_liq_resumen.png` | PASS |
| FE-10 | Liquidar y registrar el pago o cobro del saldo. | Bodega | Reserva Finalizada y pago registrado | Cumplido | `c13_liquidada.png`, `c14_pago.png` | PASS |
| FE-11 | Lista de mantenimientos con filtros y acciones por estado. | Administrador | Tabla con tipo, estado y costo | Cumplido | `m1_lista.png` | PASS |
| FE-12 | Programar un preventivo con fechas y proveedor. | Administrador | Preventivo Programado | Cumplido | `m2_form_prev.png` | PASS |
| FE-13 | Finalizar con más de 2 decimales: error en el campo. | Administrador | Aviso rojo y campo marcado | Cumplido | `m6_fin_error.png` | PASS |
| FE-14 | Historial de un equipo con costo acumulado. | Administrador | Lista de mantenimientos del equipo | Cumplido | `m4_hist.png` | PASS |
| FE-15 | Proveedores: lista y alta. | Administrador | Proveedor creado | Cumplido | `m8_prov.png` | PASS |
| FE-16 | Mantenimiento con rol Bodega: solo correctivos. | Bodega | Sin opción de preventivo | Cumplido | `m9_bodega.png` | PASS |
| FE-17 | Indicadores con rol Administrador. | Administrador | Todos los indicadores | Cumplido | `indicadores_admin.png` | PASS |
| FE-18 | Indicadores con rol Bodega: sin ingresos, utilización ni retorno. | Bodega | Solo estado de bodega, mantenimiento e incidentes | Cumplido | `indicadores_bodega.png` | PASS |
| FE-19 | Indicadores en pantalla de celular (390 px). | Administrador | Diseño adaptado | Cumplido | `indicadores_movil.png` | PASS |
| FE-20 | Rol Ventas: las pantallas de Bodega, Mantenimiento e Indicadores no están disponibles. | Ventas | Sin acceso | Cumplido | — | PASS |

## 3. Verificaciones adicionales
- Sin `innerHTML` con datos de la API ni `console.log` en los archivos entregados.
- Sin errores en la consola del navegador en ninguno de los recorridos.

## 4. Hallazgos y correcciones
Las correcciones realizadas durante estas pruebas están en `Ajustes/02_Problemas_y_correcciones.md`, filas 10 a 13.
