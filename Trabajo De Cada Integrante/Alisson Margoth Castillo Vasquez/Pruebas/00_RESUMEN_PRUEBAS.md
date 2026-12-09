# Resumen de pruebas — Margoth (módulos 13, 14, 15 y 17)

Resultado del script: **99 OK, 2 FALLA, 0 errores 500.**

| Prueba | Qué pasó | Explicación |
|---|---|---|
| ASG-007c | Esperado 400, obtenido 201: una tarifa de 99,999,999 por 2 días desbordaba el pago | Pasó en una copia anterior del proyecto. Se corrigió con el límite monetario nuevo (`sp_asignacion_guardar` y `sp_asignacion_disponibles`) del PROYECTO actualizado |
| MIS-003b | Al rechazar, el estado queda "Rechazada" y el caso de uso dice "vuelve a Pendiente" | No es un error de código. Es una decisión pendiente del grupo |

También se probó con Postman: CU-18 15/15, CU-19 15/15, CU-20 13/13.
No cubierto: técnico sin ficha, cuenta inactiva, evento pasado o reserva cancelada, concurrencia en dos pestañas y vencimiento del token.
No apareció ningún error 500.

## Capturas de pantalla
Ver `capturas/` (las agrega Margoth).
