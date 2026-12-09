# Evidencia de Pruebas de Integración — Indicadores de operación (módulo auxiliar)
Proyecto: Sistema de Alquiler Audiovisual (Backend PHP Nativo + MySQL)
Módulo evaluado: Indicadores de operación (`indicador/bodega`, `indicador/operacion/{desde}/{hasta}`)
Herramienta de prueba: script automatizado por HTTP (`indicadores/t_indicador.py`) y navegador real
Fecha de ejecución: diciembre de 2026
Estado general: Completado y validado (44 de 44 pruebas correctas)

## 1. Resumen Ejecutivo
Se ejecutó la suite del módulo de indicadores contra un servidor PHP y una base MariaDB con un caso armado a mano: los valores esperados se calcularon aparte (a mano) y se compararon con los devueltos por la API. Además se verificó el control de acceso por rol, el estado de la bodega contra conteos directos en la base y la validación de fechas. El resultado completo está en `indicadores/resultado_pruebas_indicador.txt`.

## 2. Matriz de Resultados de Ejecución
| ID Caso | Descripción de la Prueba | Endpoint y Método | Resultado Esperado | Resultado Obtenido | Estado |
|---|---|---|---|---|---|
| IND-1 | Indicadores por equipo (OPE-003): días disponibles 209, alquilados 11, ingreso del periodo 750, ingreso acumulado 950, gasto de mantenimiento 150, utilización 5.26 %, retorno de inversión 47.5 % y costo relativo 20 %. | GET /?route=indicador/operacion/{desde}/{hasta} | 200 OK con los valores calculados a mano | Todos los valores coinciden. | PASS |
| IND-2 a IND-4 | Equipo sin ingresos (ingreso 0, costo relativo nulo, utilización 0), equipo adquirido a mitad del periodo (31 días disponibles) y equipo con días alquilados por dos reservas. | GET /?route=indicador/operacion/{desde}/{hasta} | 200 OK | Valores coinciden con los esperados. | PASS |
| IND-5 a IND-7 | Resumen coherente con las filas por equipo; tasa de incidentes (3 reservas devueltas, 1 con incidente, 33.33 %); el retraso se muestra aparte y no cuenta como incidente. | GET /?route=indicador/operacion/{desde}/{hasta} | 200 OK | Cumplido. | PASS |
| IND-8 a IND-10 | Otro periodo: el ingreso se reparte por los días dentro del periodo, el retorno de inversión sigue siendo acumulado, sin devoluciones la tasa es nula y un periodo futuro no tiene días ni ingresos. | GET /?route=indicador/operacion/{desde}/{hasta} | 200 OK | Cumplido. | PASS |
| IND-11 a IND-13 | Rol Bodega: consulta con éxito; no recibe ingresos, utilización ni retorno de inversión (ni por equipo ni en el resumen) y sí recibe gasto y costo relativo. | GET /?route=indicador/operacion/{desde}/{hasta} | 200 OK sin campos de dinero | El servidor retira los campos según el rol del token. | PASS |
| IND-14 y IND-15 | Control de acceso: Ventas y Técnico no pueden consultar. | GET /?route=indicador/… | 403 Forbidden | 403 en ambas rutas para ambos roles. | PASS |
| IND-16 y IND-17 | Sin token y token inválido. | GET /?route=indicador/… | 400 sin token; 401 inválido | Cumplido. | PASS |
| IND-20 y IND-21 | Estado de la bodega: coincide con los conteos directos en la base; Bodega también lo consulta. | GET /?route=indicador/bodega | 200 OK | Cumplido. | PASS |
| IND-F (11 casos) | Fechas inválidas: texto, sin ceros, 30 de febrero, mes 13, desde mayor que hasta, año 1999, año 9999, rango mayor a 5 años, inyección SQL, formato europeo y falta de la fecha final. | GET /?route=indicador/operacion/{desde}/{hasta} | 400 Bad Request (404 si falta la fecha final) | Rechazadas con mensaje descriptivo. | PASS |
| IND-31 a IND-33 | Mismo día (desde = hasta) se acepta; POST y rutas inexistentes responden 404. | GET/POST /?route=indicador/… | 200 / 404 | Cumplido. | PASS |

## 3. Evidencias Destacadas
Respuesta del caso IND-6 (tasa de incidentes):
```json
{"reservas_devueltas": 3, "reservas_con_incidente": 1, "incidentes_dano": 1,
 "incidentes_faltante": 0, "incidentes_retraso": 1, "tasa_incidentes_pct": "33.33"}
```
Respuesta del caso IND-5 (resumen del periodo):
```json
{"gasto_mantenimiento": "150.00", "costo_relativo_pct": "11.11", "ingreso_periodo": "1350.00",
 "dias_alquilados": 17, "dias_disponibles": 3450, "utilizacion_pct": "0.49",
 "retorno_inversion_pct": "1.15", "equipos_con_ingreso": 2}
```
Capturas de la pantalla: `capturas_frontend/indicadores_admin.png`, `indicadores_bodega.png` e `indicadores_movil.png`.

## 4. Hallazgos y Observaciones
- Las rutas nuevas deben agregarse a la lista blanca `$lista` de `Public/index.php` (línea `'indicador',`).
- La base no guarda la fecha de baja de un equipo; un equipo de Baja sigue contando días disponibles (documentado).
