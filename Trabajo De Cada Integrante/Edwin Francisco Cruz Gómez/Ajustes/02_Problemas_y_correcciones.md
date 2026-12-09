# Evidencia 2 — Problemas encontrados y cómo se corrigieron

| # | Problema | Cómo se detectó | Corrección / resultado |
|---|---|---|---|
| 1 | La guía original (§5.6) abría dos conexiones y los parámetros OUT de los procedimientos llegaban vacíos. | Pruebas automatizadas del primer ciclo. | Se usó una sola conexión para `CALL` y `SELECT @var`. Se reportó al responsable de la integración. |
| 2 | Las reglas del negocio llegaron después de entregar el primer ciclo. | Mensaje del responsable del proyecto con la imagen de reglas. | Se revisó cada regla contra el código; las que faltaban se agregaron en los procedimientos y modelos (no en `Reglas.php`). |
| 3 | RN-06: una salida incompleta debía requerir autorización del Administrador y liquidarse sin exigir los equipos que nunca salieron. | Corrección solicitada por el responsable del proyecto. | Nuevo `sp_liquidacion_liquidar` (reemplaza a `sp_liquidar_reserva`), `sp_salida_autorizada` y la ruta `salida/autorizar/{id}`; la liquidación exige devolver solo lo que salió. La suite se amplió a 225 pruebas, todas correctas. |
| 4 | Error "Solicitud incorrecta" (400) al probar. | Prueba con la URL `…?route=` vacía. | Se documentó la notación de la guía ("GET salida" = URL terminada en `?route=salida`). |
| 5 | El archivo `.env` quedó dentro de `vendor` y el inicio de sesión daba error 500. | Registro de errores de PHP. | Se movió a la raíz del proyecto; el inicio de sesión respondió 200. |
| 6 | Errores 500 con identificadores mayores al máximo entero (`99999999999999`). | Pruebas de datos extremos en el proyecto integrado. | Se reportó con archivo, línea y causa. Se agregaron `MAX_INT_ID` e `idEnRango()` en los cuatro controladores; se verificó que ya devuelven 400. |
| 7 | Se aceptaban rutas de foto absolutas, más de 10 fotos por `/foto` y `fecha_fin: 9999-12-31`. | Pruebas de seguridad y validación. | Se reportó al responsable de la integración para su revisión. |
| 8 | Regresión en `LiquidacionController.php:88`: `round($num, 2) !== round($num, 2)` compara el número consigo mismo, por lo que `monto: 10.123` se aceptaba y se guardaba como 10.12. | Al correr las 225 pruebas contra el backend integrado (falló LIQ-32). | Se reportó con la corrección sugerida (`round($m, 2) != $m`). Mientras tanto el formulario del frontend bloquea más de 2 decimales. |
| 9 | Diferencia entre la duración del JWT (6 h) y la regla RN-15 (2 h). | Revisión de reglas. | Se reportó al responsable de la integración. |
| 10 | (Frontend) Tras la primera salida la reserva pasa a "En curso" y la pantalla no dejaba registrar los demás equipos. | Prueba en navegador. | La pestaña Salida ahora lista las reservas Confirmadas y En curso y permite registrar mientras queden equipos pendientes. |
| 11 | (Frontend) El backend rechaza una devolución con daño si no hay foto. | Prueba en navegador. | El formulario exige al menos una foto cuando se marca daño. |
| 12 | (Frontend) La lista de mantenimientos no trae la falla; al editar se habría borrado. | Revisión del contrato de la API. | Antes de editar se pide el detalle (`GET mantenimiento/{id}`). |
| 13 | (Frontend) Al abrir un modal sobre otro se perdía el bloqueo de desplazamiento. | Prueba en navegador. | Se restablece al cerrar el modal superior (`mantenerBloqueo`). |

Los procesos de fondo (servidor y base de datos) se reiniciaron varias veces durante las pruebas automatizadas; no afectaron los resultados.
